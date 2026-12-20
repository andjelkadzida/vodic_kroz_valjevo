import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:vodic_kroz_valjevo/core/layout/dimensions.dart';

import 'photo_widget.dart';
import '../../localization/supported_languages.dart';

class PhotoGalleryWidget extends StatefulWidget {
  const PhotoGalleryWidget({
    super.key,
    required this.images,
    required this.semanticLabel,
    required this.height,
    this.borderRadius = BorderRadius.zero,
  });

  final List<String> images;
  final String semanticLabel;
  final double height;
  final BorderRadius borderRadius;

  @override
  State<PhotoGalleryWidget> createState() => _PhotoGalleryWidgetState();
}

class _PhotoGalleryWidgetState extends State<PhotoGalleryWidget> {
  final PageController _pages = PageController();
  late List<PhotoViewController> _photos;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;
  Size? _imageSize;
  int _current = 0;
  int _revision = 0;
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    _createControllers();
    _observeCurrentImage();
  }

  void _createControllers() {
    _photos = List.generate(widget.images.length, (_) => PhotoViewController());
  }

  void _observeCurrentImage() {
    _stopObservingImage();
    _imageSize = null;
    final index = _current;
    final stream = photoWidgetProvider(widget.images[index])
        .resolve(const ImageConfiguration());
    final listener = ImageStreamListener(
      (info, synchronousCall) {
        final size = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
        info.dispose();
        if (!mounted ||
            index != _current ||
            !identical(_imageStream, stream) ||
            _imageSize == size) {
          return;
        }
        if (synchronousCall) {
          _imageSize = size;
        } else {
          setState(() => _imageSize = size);
        }
      },
      onError: (Object error, StackTrace? stackTrace) {
        // The gallery's error builder presents the failure and retry action.
        if (mounted &&
            index == _current &&
            identical(_imageStream, stream) &&
            _imageSize != null) {
          setState(() => _imageSize = null);
        }
      },
    );
    _imageStream = stream;
    _imageListener = listener;
    stream.addListener(listener);
  }

  void _stopObservingImage() {
    final stream = _imageStream;
    final listener = _imageListener;
    if (stream != null && listener != null) {
      stream.removeListener(listener);
    }
    _imageStream = null;
    _imageListener = null;
  }

  @override
  void didUpdateWidget(covariant PhotoGalleryWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.images, widget.images)) {
      final oldControllers = _photos;
      _createControllers();
      _current = 0;
      _revision++;
      _observeCurrentImage();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final controller in oldControllers) {
          controller.dispose();
        }
        if (mounted && _pages.hasClients) _pages.jumpToPage(0);
      });
    }
  }

  @override
  void dispose() {
    _stopObservingImage();
    _pages.dispose();
    for (final controller in _photos) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changePage(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  void _zoom(double factor, double base) {
    final controller = _photos[_current];
    final scale = controller.scale;
    if (scale == null) return;
    controller.scale = (scale * factor).clamp(base, base * 5);
  }

  void _moveImage(Offset offset) {
    final controller = _photos[_current];
    controller.position = controller.position + offset;
  }

  Future<void> _retryImage(int index) async {
    if (_retrying) return;
    _retrying = true;
    final image = widget.images[index];
    try {
      await retryPhotoWidget(
        context: context,
        image: image,
        onEvicted: () {
          if (index >= widget.images.length || widget.images[index] != image) {
            return;
          }
          setState(() {
            _revision++;
            if (index == _current) _observeCurrentImage();
          });
        },
      );
    } finally {
      _retrying = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final controller = _photos[_current];
        final imageSize = _imageSize;
        final base = imageSize == null || !constraints.hasBoundedWidth
            ? null
            : math.min(
                constraints.maxWidth / imageSize.width,
                widget.height / imageSize.height,
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: widget.semanticLabel,
              child: SizedBox(
                height: widget.height,
                child: ClipRRect(
                  borderRadius: widget.borderRadius,
                  child: PhotoViewGallery.builder(
                    key: ValueKey(_revision),
                    pageController: _pages,
                    itemCount: widget.images.length,
                    onPageChanged: (page) => setState(() {
                      _current = page;
                      _observeCurrentImage();
                    }),
                    builder: (context, index) => PhotoViewGalleryPageOptions(
                      imageProvider: photoWidgetProvider(widget.images[index]),
                      controller: _photos[index],
                      errorBuilder: (context, error, stackTrace) =>
                          PhotoWidgetFailure(
                            error: error,
                            onRetry: () => _retryImage(index),
                          ),
                      maxScale: PhotoViewComputedScale.contained * 5,
                      minScale: PhotoViewComputedScale.contained,
                      initialScale: PhotoViewComputedScale.contained,
                      basePosition: Alignment.center,
                      filterQuality: FilterQuality.high,
                      heroAttributes: PhotoViewHeroAttributes(
                        tag: widget.images[index],
                      ),
                    ),
                    scrollPhysics: const BouncingScrollPhysics(),
                    backgroundDecoration: BoxDecoration(
                      color: Theme.of(context).canvasColor,
                    ),
                    loadingBuilder: (context, _) => Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: context.l10n.loading,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            StreamBuilder<PhotoViewControllerValue>(
              stream: controller.outputStateStream,
              initialData: controller.value,
              builder: (context, snapshot) {
                final scale = snapshot.data?.scale;
                return Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.minTapTarget,
                        minHeight: AppDimensions.minTapTarget,
                      ),
                      tooltip: context.l10n.previousPhoto,
                      onPressed: _current > 0
                          ? () => _changePage(_current - 1)
                          : null,
                      icon: Icon(
                        Icons.chevron_left,
                        semanticLabel: context.l10n.previousPhoto,
                      ),
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        context.l10n.positionInList(
                          _current + 1,
                          widget.images.length,
                        ),
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.minTapTarget,
                        minHeight: AppDimensions.minTapTarget,
                      ),
                      tooltip: context.l10n.nextPhoto,
                      onPressed: _current + 1 < widget.images.length
                          ? () => _changePage(_current + 1)
                          : null,
                      icon: Icon(
                        Icons.chevron_right,
                        semanticLabel: context.l10n.nextPhoto,
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.minTapTarget,
                        minHeight: AppDimensions.minTapTarget,
                      ),
                      tooltip: context.l10n.zoomOut,
                      onPressed: base != null && scale != null && scale > base
                          ? () => _zoom(1 / 1.5, base)
                          : null,
                      icon: Icon(
                        Icons.zoom_out,
                        semanticLabel: context.l10n.zoomOut,
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.minTapTarget,
                        minHeight: AppDimensions.minTapTarget,
                      ),
                      tooltip: context.l10n.zoomIn,
                      onPressed:
                          base != null && scale != null && scale < base * 5
                          ? () => _zoom(1.5, base)
                          : null,
                      icon: Icon(
                        Icons.zoom_in,
                        semanticLabel: context.l10n.zoomIn,
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.minTapTarget,
                        minHeight: AppDimensions.minTapTarget,
                      ),
                      tooltip: context.l10n.resetZoom,
                      onPressed: base == null
                          ? null
                          : () => controller.updateMultiple(
                              position: Offset.zero,
                              scale: base,
                            ),
                      icon: Icon(
                        Icons.fit_screen,
                        semanticLabel: context.l10n.resetZoom,
                      ),
                    ),
                    if (base != null && scale != null && scale > base) ...[
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: AppDimensions.minTapTarget,
                          minHeight: AppDimensions.minTapTarget,
                        ),
                        tooltip: context.l10n.movePhotoUp,
                        onPressed: () => _moveImage(const Offset(0, -48)),
                        icon: Icon(
                          Icons.arrow_upward,
                          semanticLabel: context.l10n.movePhotoUp,
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: AppDimensions.minTapTarget,
                          minHeight: AppDimensions.minTapTarget,
                        ),
                        tooltip: context.l10n.movePhotoDown,
                        onPressed: () => _moveImage(const Offset(0, 48)),
                        icon: Icon(
                          Icons.arrow_downward,
                          semanticLabel: context.l10n.movePhotoDown,
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: AppDimensions.minTapTarget,
                          minHeight: AppDimensions.minTapTarget,
                        ),
                        tooltip: context.l10n.movePhotoLeft,
                        onPressed: () => _moveImage(const Offset(-48, 0)),
                        icon: Icon(
                          Icons.arrow_back,
                          semanticLabel: context.l10n.movePhotoLeft,
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: AppDimensions.minTapTarget,
                          minHeight: AppDimensions.minTapTarget,
                        ),
                        tooltip: context.l10n.movePhotoRight,
                        onPressed: () => _moveImage(const Offset(48, 0)),
                        icon: Icon(
                          Icons.arrow_forward,
                          semanticLabel: context.l10n.movePhotoRight,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}
