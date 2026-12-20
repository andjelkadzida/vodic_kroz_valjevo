// The OpenStreetMap map, which handles going offline and failed map tiles
// by showing connection guidance instead of a broken map.

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../core/network/connection_problem_view.dart';
import '../../core/widgets/photo_widget.dart';
import '../../core/network/internet_connectivity.dart';
import '../../core/layout/responsive_layout.dart';
import '../../localization/supported_languages.dart';
import 'map_controls.dart';
import 'map_credits.dart';

class ConnectivityAwareMap extends StatefulWidget {
  const ConnectivityAwareMap({
    super.key,
    this.markers = const [],
    this.restrictZoom = false,
    this.tileProvider,
  });

  final List<Marker> markers;
  final bool restrictZoom;
  final TileProvider? tileProvider;

  @override
  State<ConnectivityAwareMap> createState() => _ConnectivityAwareMapState();
}

class _ConnectivityAwareMapState extends State<ConnectivityAwareMap> {
  final MapController _mapController = MapController();
  final NetworkStatusMonitor _networkStatus = NetworkStatusMonitor.instance;
  TileProvider? _activeTileProvider;
  final Set<ImageProvider> _failedTileImages = {};
  MapCamera? _lastCamera;
  bool _mapReady = false;
  bool _mapVisible = false;
  bool _tileConnectionFailure = false;
  bool _retryingTiles = false;
  bool _retryTilesAgain = false;
  int _tileRevision = 0;

  @override
  void initState() {
    super.initState();
    _networkStatus.addListener(_onNetworkStatusChanged);
  }

  @override
  void didUpdateWidget(covariant ConnectivityAwareMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tileProvider != widget.tileProvider) {
      final previous = oldWidget.tileProvider;
      _activeTileProvider = null;
      _failedTileImages.clear();
      _tileRevision++;
      _tileConnectionFailure = false;
      if (previous != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      }
    }
  }

  void _retry() {
    unawaited(_networkStatus.refresh());
  }

  void _onNetworkStatusChanged() {
    if (!mounted) return;
    if (_networkStatus.status == NetworkStatus.connected &&
        _failedTileImages.isNotEmpty) {
      unawaited(_retryTiles());
      return;
    }
    setState(() {
      if (_networkStatus.status != NetworkStatus.connected) {
        _rememberCamera();
        _tileConnectionFailure = false;
        if (_activeTileProvider != null) _tileRevision++;
      }
    });
  }

  void _onTileError(int revision, TileImage tile, Object error) {
    if (revision != _tileRevision ||
        (!isPossibleConnectionFailure(error) &&
            error is! http.ClientException)) {
      return;
    }
    _failedTileImages.add(tile.imageProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          revision == _tileRevision &&
          _networkStatus.status == NetworkStatus.connected &&
          !_tileConnectionFailure) {
        setState(() => _tileConnectionFailure = true);
      }
    });
  }

  Future<void> _retryTiles() async {
    if (_retryingTiles) {
      _retryTilesAgain = true;
      return;
    }
    setState(() => _retryingTiles = true);
    final revision = _tileRevision;
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || revision != _tileRevision) return;
      await retryImageProviders(
        context: context,
        providers: () => List<ImageProvider>.of(_failedTileImages),
        onEvicted: () {
          if (revision != _tileRevision) return;
          setState(() {
            _tileConnectionFailure = false;
            _activeTileProvider = null;
            _failedTileImages.clear();
            _tileRevision++;
            _retryingTiles = false;
          });
        },
      );
    } finally {
      final retryAgain =
          mounted &&
          _retryTilesAgain &&
          _networkStatus.status == NetworkStatus.connected &&
          _failedTileImages.isNotEmpty;
      _retryTilesAgain = false;
      if (mounted && _retryingTiles) {
        setState(() => _retryingTiles = false);
      } else {
        _retryingTiles = false;
      }
      if (retryAgain) unawaited(_retryTiles());
    }
  }

  void _rememberCamera() {
    if (_mapReady) _lastCamera = _mapController.camera;
    _mapReady = false;
  }

  bool _needsFullConnectionView(
    BuildContext context,
    BoxConstraints constraints,
  ) {
    if (!_tileConnectionFailure ||
        !constraints.hasBoundedWidth ||
        !constraints.hasBoundedHeight) {
      return false;
    }
    const controlCount = 7;
    const controlExtent = 48.0;
    final columns = max(1, (constraints.maxWidth / controlExtent).floor());
    final rows = (controlCount + columns - 1) ~/ columns;
    final mapHeight =
        max(0.0, constraints.maxHeight - rows * controlExtent) * 2 / 3;
    final creditWidth = max(1.0, min(400.0, constraints.maxWidth) - 8);
    final creditStyle =
        Theme.of(context).textTheme.bodySmall ?? const TextStyle(fontSize: 12);
    final textHeight = measureTextHeight(
      context,
      mapAttribution,
      creditStyle,
      creditWidth,
    );
    final creditHeight = max(48.0, textHeight + 8);
    return mapHeight < creditHeight;
  }

  @override
  void dispose() {
    _networkStatus.removeListener(_onNetworkStatusChanged);
    _mapController.dispose();
    widget.tileProvider?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_networkStatus.status == NetworkStatus.unknown) {
      _mapVisible = false;
      return Center(
        child: CircularProgressIndicator(semanticsLabel: context.l10n.loading),
      );
    }
    if (_networkStatus.status == NetworkStatus.error) {
      _mapVisible = false;
      _activeTileProvider = null;
      return _connectionError(context);
    }
    if (_networkStatus.status == NetworkStatus.disconnected) {
      _mapVisible = false;
      _rememberCamera();
      _activeTileProvider = null;
      return ConnectionProblemView(disconnected: true, onRetry: _retry);
    }
    if (_retryingTiles) {
      _mapVisible = false;
      _rememberCamera();
      _activeTileProvider = null;
      return Center(
        child: CircularProgressIndicator(semanticsLabel: context.l10n.loading),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_needsFullConnectionView(context, constraints)) {
          _mapVisible = false;
          _rememberCamera();
          _activeTileProvider = null;
          return ConnectionProblemView(
            disconnected: false,
            onRetry: () => _retryTiles(),
          );
        }
        _mapVisible = true;
        final tileProvider = _activeTileProvider ??= widget.tileProvider == null
            ? NetworkTileProvider()
            : _BorrowedTileProvider(widget.tileProvider!);
        final tileRevision = _tileRevision;
        return Column(
          children: [
            Expanded(
              child: Column(
                children: [
                  if (_tileConnectionFailure)
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 160),
                        child: ConnectionProblemView(
                          disconnected: false,
                          compact: true,
                          onRetry: () => _retryTiles(),
                        ),
                      ),
                    ),
                  Expanded(
                    key: const ValueKey('map'),
                    flex: 2,
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter:
                            _lastCamera?.center ?? const LatLng(44.267, 19.886),
                        initialZoom: _lastCamera?.zoom ?? 13,
                        initialRotation: _lastCamera?.rotation ?? 0,
                        minZoom: widget.restrictZoom ? 10 : null,
                        maxZoom: widget.restrictZoom ? 18 : null,
                        onMapReady: () {
                          if (mounted && _mapVisible) {
                            setState(() => _mapReady = true);
                          }
                        },
                      ),
                      children: [
                        Stack(
                          children: [
                            Semantics(
                              label: context.l10n.map,
                              child: TileLayer(
                                key: ValueKey(_tileRevision),
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName:
                                    'com.andjelkadzida.vodic_kroz_valjevo',
                                tileProvider: tileProvider,
                                evictErrorTileStrategy:
                                    EvictErrorTileStrategy.dispose,
                                errorTileCallback: (tile, error, stackTrace) =>
                                    _onTileError(tileRevision, tile, error),
                              ),
                            ),
                            if (widget.markers.isNotEmpty)
                              MarkerLayer(markers: widget.markers),
                            const Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Align(
                                alignment: AlignmentDirectional.bottomEnd,
                                child: MapCredits(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            MapControls(controller: _mapController, enabled: _mapReady),
          ],
        );
      },
    );
  }

  Widget _connectionError(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.errorLoadingData),
          IconButton(
            onPressed: _retry,
            tooltip: MaterialLocalizations.of(context)
                .refreshIndicatorSemanticLabel,
            icon: Icon(
              Icons.refresh,
              semanticLabel: MaterialLocalizations.of(context)
                  .refreshIndicatorSemanticLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _BorrowedTileProvider extends TileProvider {
  _BorrowedTileProvider(this.provider) : super(headers: provider.headers);

  final TileProvider provider;

  @override
  bool get supportsCancelLoading => provider.supportsCancelLoading;

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      provider.getImage(coordinates, options);

  @override
  ImageProvider getImageWithCancelLoadingSupport(
    TileCoordinates coordinates,
    TileLayer options,
    Future<void> cancelLoading,
  ) => provider.getImageWithCancelLoadingSupport(
    coordinates,
    options,
    cancelLoading,
  );
}
