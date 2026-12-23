import 'package:material_ui/material_ui.dart';

import '../../localization/supported_languages.dart';
import '../network/connection_problem_view.dart';
import '../network/internet_connectivity.dart';

ImageProvider<Object> photoWidgetProvider(String image, {int? cacheWidth}) {
  if (cacheWidth != null && cacheWidth <= 0) {
    throw ArgumentError.value(cacheWidth, 'cacheWidth', 'Must be positive.');
  }
  final uri = Uri.tryParse(image);
  final ImageProvider<Object> provider;
  if (uri != null &&
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      uri.host.isNotEmpty) {
    provider = NetworkImage(image);
  } else {
    provider = AssetImage(image);
  }
  return ResizeImage.resizeIfNeeded(cacheWidth, null, provider);
}

Widget photoWidgetLoadingBuilder(
  BuildContext context,
  Widget child,
  ImageChunkEvent? progress,
) {
  if (progress == null) return child;
  final total = progress.expectedTotalBytes;
  return Center(
    child: CircularProgressIndicator(
      value: total != null && total > 0
          ? progress.cumulativeBytesLoaded / total
          : null,
      semanticsLabel: context.l10n.loading,
    ),
  );
}

Widget photoWidgetErrorBuilder(
  BuildContext context,
  Object error,
  StackTrace? stackTrace, {
  VoidCallback? onRetry,
  bool iconOnly = false,
}) {
  return PhotoWidgetFailure(
    error: error,
    onRetry: onRetry,
    compact: true,
    iconOnly: iconOnly,
  );
}

Future<void> retryPhotoWidget({
  required BuildContext context,
  required String image,
  required VoidCallback onEvicted,
  int? cacheWidth,
}) => retryImageProviders(
  context: context,
  providers: () => [photoWidgetProvider(image, cacheWidth: cacheWidth)],
  onEvicted: onEvicted,
);

Future<void> retryImageProviders({
  required BuildContext context,
  required Iterable<ImageProvider> Function() providers,
  required VoidCallback onEvicted,
}) async {
  try {
    await Future.wait(providers().map((provider) => provider.evict()));
    if (context.mounted) onEvicted();
  } catch (error, stackTrace) {
    if (!context.mounted) {
      debugPrint('Image retry failed: ${error.runtimeType}');
      return;
    }
    await showOperationFailure(
      context,
      error: error,
      stackTrace: stackTrace,
      operation: 'Image retry',
      message: (context) => context.l10n.errorLoadingData,
    );
  }
}

class PhotoWidget extends StatefulWidget {
  const PhotoWidget({
    super.key,
    required this.image,
    this.cacheWidth,
    this.width,
    this.fit,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.iconOnlyFailure = false,
    this.onAspectRatio,
  });

  final String image;
  final int? cacheWidth;
  final double? width;
  final BoxFit? fit;
  final String? semanticLabel;

  /// Hides the photo from screen readers when the text around it already says
  /// what it shows. Loading and failure messages stay available.
  final bool excludeFromSemantics;

  /// Shows a retry button instead of a message when there is no connection, for
  /// photos too small to hold the message.
  final bool iconOnlyFailure;

  /// Called with the width of the photo divided by its height once it is loaded.
  final ValueChanged<double>? onAspectRatio;

  @override
  State<PhotoWidget> createState() => _PhotoWidgetState();
}

class _PhotoWidgetState extends State<PhotoWidget> {
  int _revision = 0;
  bool _retrying = false;
  ImageStream? _stream;
  late final ImageStreamListener _streamListener = ImageStreamListener(
    _onLoaded,
    // The image below shows the failure and the retry action.
    onError: (Object error, StackTrace? stackTrace) {},
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observePhoto();
  }

  @override
  void didUpdateWidget(covariant PhotoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image ||
        oldWidget.cacheWidth != widget.cacheWidth ||
        (oldWidget.onAspectRatio == null) != (widget.onAspectRatio == null)) {
      _observePhoto();
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(_streamListener);
    super.dispose();
  }

  /// Shares the image that the widget shows, so it is not downloaded twice.
  void _observePhoto() {
    final stream = widget.onAspectRatio == null
        ? null
        : photoWidgetProvider(
            widget.image,
            cacheWidth: widget.cacheWidth,
          ).resolve(createLocalImageConfiguration(context));
    if (stream != null && stream.key == _stream?.key) return;
    _stream?.removeListener(_streamListener);
    _stream = stream;
    stream?.addListener(_streamListener);
  }

  void _onLoaded(ImageInfo info, bool synchronousCall) {
    final aspectRatio = info.image.width / info.image.height;
    info.dispose();
    if (!synchronousCall) {
      widget.onAspectRatio?.call(aspectRatio);
      return;
    }
    // The photo was still in memory and this widget is being built, so its
    // parent cannot rebuild yet.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onAspectRatio?.call(aspectRatio);
    });
  }

  Future<void> _retry() async {
    if (_retrying) return;
    _retrying = true;
    final image = widget.image;
    final cacheWidth = widget.cacheWidth;
    try {
      await retryPhotoWidget(
        context: context,
        image: image,
        cacheWidth: cacheWidth,
        onEvicted: () {
          if (widget.image == image && widget.cacheWidth == cacheWidth) {
            setState(() {
              _revision++;
              _observePhoto();
            });
          }
        },
      );
    } finally {
      _retrying = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Image(
      key: ValueKey(_revision),
      image: photoWidgetProvider(widget.image, cacheWidth: widget.cacheWidth),
      width: widget.width,
      fit: widget.fit,
      semanticLabel: widget.semanticLabel,
      excludeFromSemantics: widget.excludeFromSemantics,
      loadingBuilder: photoWidgetLoadingBuilder,
      errorBuilder: (context, error, stackTrace) => photoWidgetErrorBuilder(
        context,
        error,
        stackTrace,
        onRetry: () => _retry(),
        iconOnly: widget.iconOnlyFailure,
      ),
    );
  }
}

class PhotoWidgetFailure extends StatelessWidget {
  const PhotoWidgetFailure({
    super.key,
    required this.error,
    this.onRetry,
    this.compact = false,
    this.iconOnly = false,
    this.networkStatus,
  });

  final Object error;
  final VoidCallback? onRetry;
  final bool compact;
  final bool iconOnly;
  final NetworkStatusMonitor? networkStatus;

  @override
  Widget build(BuildContext context) {
    if (isPossibleConnectionFailure(error)) {
      return ConnectionAwareFailure(
        onRetry: onRetry,
        compact: compact,
        iconOnly: iconOnly,
        networkStatus: networkStatus,
      );
    }
    final message = context.l10n.errorLoadingData;
    if (compact) {
      return Center(
        child: Tooltip(
          message: message,
          child: Icon(Icons.broken_image_outlined, semanticLabel: message),
        ),
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image_outlined, semanticLabel: message),
            Semantics(
              liveRegion: true,
              child: Text(message, textAlign: TextAlign.center),
            ),
            if (onRetry != null)
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.retryImage),
              ),
          ],
        ),
      ),
    );
  }
}
