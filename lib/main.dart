import 'package:fluent_tts/fluent_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/preference_keys.dart';
import 'core/theme/app_colors.dart';
import 'data/back4app_config_loader.dart';
import 'core/theme/app_theme.dart';
import 'core/network/connection_problem_view.dart';
import 'core/network/internet_connectivity.dart';
import 'core/layout/responsive_layout.dart';
import 'core/theme/theme_controller.dart';
import 'localization/l10n_extension.dart';
import 'localization/locale_controller.dart';
import 'l10n/app_localizations.dart';
import 'features/home/home_page.dart';
import 'text_to_speech/speech_language_scope.dart';

const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ApplicationBootstrap());
}

Future<bool> initializeApplication() async {
  final prefs = await SharedPreferences.getInstance();
  final isFirstRun = prefs.getBool(PreferenceKeys.isFirstRun) ?? true;

  final back4App = await loadBack4AppConfig();

  await Future.wait([
    () async {
      try {
        await FluentTts().configureAudio(
          otherAudio: OtherAudio.mix,
          iosSession: const IosAudioSession(
            category: IosAudioCategory.playback,
            options: {IosAudioOption.mixWithOthers},
            mode: IosAudioMode.voicePrompt,
          ),
        );
      } catch (error, stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'Configuring speech audio',
          ),
        );
      }
    }(),
    Parse().initialize(
      back4App.applicationId,
      back4App.serverUrl.toString(),
      clientKey: back4App.clientKey,
    ),
  ]);

  return isFirstRun;
}

class ApplicationBootstrap extends StatefulWidget {
  const ApplicationBootstrap({
    super.key,
    this.initialize = initializeApplication,
  });

  final Future<bool> Function() initialize;

  @override
  State<ApplicationBootstrap> createState() => _ApplicationBootstrapState();
}

class _ApplicationBootstrapState extends State<ApplicationBootstrap> {
  late Future<bool> _initialization;
  final ThemeController _themeController = ThemeController();

  @override
  void initState() {
    super.initState();
    _initialization = _initialize();
  }

  Future<bool> _initialize() async {
    final initialization = widget.initialize();
    await Future.wait<void>([
      initialization.then((_) {}),
      _themeController.load().catchError((Object error, StackTrace stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'Loading appearance',
          ),
        );
      }),
    ], eagerError: true);
    return initialization;
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _initialization = _initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, _) => FutureBuilder<bool>(
        future: _initialization,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.hasData) {
            return VodicKrozValjevo(
              isFirstRun: snapshot.data!,
              themeController: _themeController,
            );
          }

          return MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            debugShowCheckedModeBanner: false,
            theme: appTheme(Brightness.light),
            darkTheme: appTheme(Brightness.dark),
            themeMode: _themeController.mode,
            builder: (context, child) => FoldableLayout(child: child!),
            home: Builder(
              builder: (context) {
                final messages = context.l10n;
                final hasError =
                    snapshot.connectionState == ConnectionState.done &&
                    snapshot.hasError;
                return Scaffold(
                  backgroundColor: hasError
                      ? null
                      : isDarkInterface(context)
                      ? darkScaffoldColor
                      : Colors.white,
                  body: !hasError
                      ? const _LaunchSplash()
                      : Center(
                          child: isPossibleConnectionFailure(snapshot.error!)
                              ? ConnectionAwareFailure(onRetry: _retry)
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(messages.errorLoadingData),
                                    IconButton(
                                      onPressed: _retry,
                                      tooltip: MaterialLocalizations.of(context)
                                          .refreshIndicatorSemanticLabel,
                                      icon: Icon(
                                        Icons.refresh,
                                        semanticLabel: MaterialLocalizations.of(
                                          context,
                                        ).refreshIndicatorSemanticLabel,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _LaunchSplash extends StatelessWidget {
  const _LaunchSplash();

  @override
  Widget build(BuildContext context) {
    final messages = context.l10n;
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final logoSize = (constraints.biggest.shortestSide * 0.5).clamp(
            0.0,
            168.0,
          );
          final cacheWidth = (logoSize * MediaQuery.devicePixelRatioOf(context))
              .ceil()
              .clamp(1, 672);
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'images/splash_logo.png',
                    width: logoSize,
                    height: logoSize,
                    cacheWidth: cacheWidth,
                    fit: BoxFit.contain,
                    semanticLabel: messages.appLogo,
                  ),
                  const SizedBox(height: 24),
                  CircularProgressIndicator(
                    color: adaptiveAccentColor(context, AppColors.splashAccent),
                    semanticsLabel: messages.loading,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class VodicKrozValjevo extends StatefulWidget {
  final bool isFirstRun;
  final ThemeController? themeController;

  const VodicKrozValjevo({
    super.key,
    required this.isFirstRun,
    this.themeController,
  });

  @override
  State<VodicKrozValjevo> createState() => _VodicKrozValjevo();
}

class _VodicKrozValjevo extends State<VodicKrozValjevo> {
  late final LocaleController _localeController;
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _localeController = LocaleController()..load();
    _themeController = widget.themeController ?? ThemeController();
    if (widget.themeController == null) {
      _themeController.load().catchError((Object error, StackTrace stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'Loading appearance',
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _localeController.dispose();
    if (widget.themeController == null) _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: LocaleScope(
        controller: _localeController,
        child: AnimatedBuilder(
          animation: Listenable.merge([_localeController, _themeController]),
          builder: (context, _) => MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            locale: _localeController.locale,
            debugShowCheckedModeBanner: false,
            builder: (context, child) =>
                SpeechLanguageScope(child: FoldableLayout(child: child!)),
            theme: appTheme(Brightness.light),
            darkTheme: appTheme(Brightness.dark),
            themeMode: _themeController.mode,
            home: const HomePage(),
          ),
        ),
      ),
    );
  }
}
