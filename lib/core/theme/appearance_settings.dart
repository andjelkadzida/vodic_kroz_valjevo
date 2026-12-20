import 'package:material_ui/material_ui.dart';
import 'package:vodic_kroz_valjevo/core/layout/dimensions.dart';

import '../../localization/supported_languages.dart';
import '../network/connection_problem_view.dart';
import 'theme_controller.dart';

Future<void> showSettingsDialog(BuildContext context) => showDialog<void>(
  context: context,
  animationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (context) {
    final messages = localization(context);
    return AlertDialog(
      scrollable: true,
      insetPadding: AppDimensions.dialogInset,
      constraints: const BoxConstraints(maxWidth: AppDimensions.dialogMaxWidth),
      title: Semantics(
        header: true,
        child: SizedBox(
          width: double.infinity,
          child: Text(messages.settings, textAlign: TextAlign.center),
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: const AppearanceSettings(),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: AppDimensions.minTapTargetSize,
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(messages.close),
        ),
      ],
    );
  },
);

class AppearanceSettings extends StatefulWidget {
  const AppearanceSettings({super.key});

  @override
  State<AppearanceSettings> createState() => _AppearanceSettingsState();
}

class _AppearanceSettingsState extends State<AppearanceSettings> {
  bool _saving = false;

  Future<void> _select(ThemeController controller, ThemeMode mode) async {
    setState(() => _saving = true);
    try {
      await controller.select(mode);
    } catch (error, stackTrace) {
      if (!mounted) {
        debugPrint('Saving appearance failed: ${error.runtimeType}');
        return;
      }
      await showOperationFailure(
        context,
        error: error,
        stackTrace: stackTrace,
        operation: 'Saving appearance',
        message: (context) => localization(context).appearanceSaveFailed,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.maybeOf(context);
    if (controller == null) return const SizedBox.shrink();
    final messages = localization(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Semantics(
            header: true,
            child: Text(
              messages.appearance,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        RadioGroup<ThemeMode>(
          groupValue: controller.mode,
          onChanged: (mode) {
            if (!_saving && mode != null) _select(controller, mode);
          },
          child: Column(
            children: [
              for (final option in {
                ThemeMode.system: messages.themeSystem,
                ThemeMode.light: messages.themeLight,
                ThemeMode.dark: messages.themeDark,
              }.entries)
                Builder(
                  builder: (context) => RadioListTile<ThemeMode>(
                    title: Text(option.value),
                    value: option.key,
                    enabled: true,
                    contentPadding: const EdgeInsetsDirectional.fromSTEB(
                      8,
                      0,
                      16,
                      0,
                    ),
                    horizontalTitleGap: 8,
                    minTileHeight: 48,
                    onFocusChange: (focused) {
                      // RadioGroup's arrow keys bypass traversal scrolling.
                      if (focused && context.mounted) {
                        context.findRenderObject()?.showOnScreen();
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
