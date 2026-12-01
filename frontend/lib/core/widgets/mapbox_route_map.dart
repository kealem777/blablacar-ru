import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../config/app_config.dart';
import '../models/trip_model.dart';
import '../theme/app_theme.dart';

/// Виджет карты маршрута Mapbox (посадка А -> высадка Б + линия маршрута).
///
/// Использует тайлы и Directions API Mapbox при наличии публичного токена
/// `AppConfig.effectiveMapboxToken` (`pk.*`), а при его отсутствии автоматически
/// переключается на публичные тайлы Carto Voyager / OSM — работает стабильно
/// за пределами РФ без VPN.
class MapboxRouteMap extends StatefulWidget {
  final GeoCoords? fromCoords;
  final GeoCoords? toCoords;
  final String fromLabel;
  final String toLabel;
  final double height;
  final BorderRadius borderRadius;
  final bool interactive;

  const MapboxRouteMap({
    super.key,
    this.fromCoords,
    this.toCoords,
    required this.fromLabel,
    required this.toLabel,
    this.height = 200,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.interactive = true,
  });

  @override
  State<MapboxRouteMap> createState() => _MapboxRouteMapState();
}

class _MapboxRouteMapState extends State<MapboxRouteMap> {
  List<LatLng>? _roadPolyline;

  LatLng get _start => widget.fromCoords != null
      ? LatLng(widget.fromCoords!.lat, widget.fromCoords!.lng)
      : const LatLng(50.4572, 40.1105); // с. Заречное / Павловск

  LatLng get _end => widget.toCoords != null
      ? LatLng(widget.toCoords!.lat, widget.toCoords!.lng)
      : const LatLng(51.6608, 39.2003); // Воронеж

  bool get _hasMapboxToken =>
      AppConfig.effectiveMapboxToken.trim().startsWith('pk.') &&
      AppConfig.effectiveMapboxToken.trim().length > 20;

  @override
  void initState() {
    super.initState();
    _loadDirectionsIfAvailable();
  }

  @override
  void didUpdateWidget(covariant MapboxRouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fromCoords?.lat != widget.fromCoords?.lat ||
        oldWidget.toCoords?.lat != widget.toCoords?.lat) {
      _loadDirectionsIfAvailable();
    }
  }

  Future<void> _loadDirectionsIfAvailable() async {
    if (!_hasMapboxToken) return;
    final token = AppConfig.effectiveMapboxToken.trim();
    final url =
        'https://api.mapbox.com/directions/v5/mapbox/driving/'
        '${_start.longitude},${_start.latitude};${_end.longitude},${_end.latitude}'
        '?geometries=geojson&overview=simplified&access_token=$token';
    try {
      final res = await Dio(
        BaseOptions(connectTimeout: const Duration(seconds: 6)),
      ).get<Map<String, dynamic>>(url);
      final routes = res.data?['routes'] as List<dynamic>?;
      if (routes != null && routes.isNotEmpty) {
        final coords =
            (routes.first as Map)['geometry']?['coordinates'] as List<dynamic>?;
        if (coords != null && coords.length >= 2 && mounted) {
          setState(() {
            _roadPolyline = coords
                .whereType<List<dynamic>>()
                .map((c) => LatLng(
                      (c[1] as num).toDouble(),
                      (c[0] as num).toDouble(),
                    ))
                .toList();
          });
        }
      }
    } catch (_) {
      // Fallback to direct/curved line if Directions API is unreachable
    }
  }

  List<LatLng> _buildFallbackArc() {
    final midLat = (_start.latitude + _end.latitude) / 2;
    final midLng = (_start.longitude + _end.longitude) / 2;
    final dLat = _end.latitude - _start.latitude;
    final dLng = _end.longitude - _start.longitude;
    // Slight curve for clean visual route line
    final control = LatLng(midLat + dLng * 0.08, midLng - dLat * 0.08);
    return [_start, control, _end];
  }

  double _computeZoom() {
    final dLat = (_start.latitude - _end.latitude).abs();
    final dLng = (_start.longitude - _end.longitude).abs();
    final span = dLat > dLng ? dLat : dLng;
    if (span < 0.02) return 13.0;
    if (span < 0.08) return 11.2;
    if (span < 0.3) return 9.6;
    if (span < 1.0) return 7.8;
    if (span < 2.5) return 6.6;
    return 5.5;
  }

  @override
  Widget build(BuildContext context) {
    final center = LatLng(
      (_start.latitude + _end.latitude) / 2,
      (_start.longitude + _end.longitude) / 2,
    );
    final polylinePoints = _roadPolyline ?? _buildFallbackArc();
    final tileUrl = _hasMapboxToken
        ? 'https://api.mapbox.com/styles/v1/mapbox/streets-v12/tiles/256/{z}/{x}/{y}@2x?access_token=${AppConfig.effectiveMapboxToken.trim()}'
        : 'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png';

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: _computeZoom(),
                interactionOptions: InteractionOptions(
                  flags: widget.interactive
                      ? InteractiveFlag.all & ~InteractiveFlag.rotate
                      : InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: tileUrl,
                  userAgentPackageName: 'ru.blablacar.app',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: polylinePoints,
                      strokeWidth: 4.5,
                      color: AppTheme.primaryGreen,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _start,
                      width: 36,
                      height: 36,
                      child: const _RoutePointPin(
                        label: 'А',
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    Marker(
                      point: _end,
                      width: 36,
                      height: 36,
                      child: const _RoutePointPin(
                        label: 'Б',
                        color: AppTheme.accentBlack,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.circle,
                      size: 9,
                      color: Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        widget.fromLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const Icon(
                      Icons.circle,
                      size: 9,
                      color: AppTheme.accentBlack,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        widget.toLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _hasMapboxToken ? 'Mapbox' : 'Mapbox • Маршрут',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutePointPin extends StatelessWidget {
  final String label;
  final Color color;

  const _RoutePointPin({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
