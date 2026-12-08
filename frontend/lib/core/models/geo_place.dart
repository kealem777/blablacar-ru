import 'trip_model.dart';

/// Реальный географический объект из геокодера (Mapbox / OSM) с place_id и координатами.
class GeoPlace {
  final String placeId;
  final String title;
  final String subtitle;
  final String fullName;
  final double lat;
  final double lng;

  const GeoPlace({
    required this.placeId,
    required this.title,
    required this.subtitle,
    required this.fullName,
    required this.lat,
    required this.lng,
  });

  GeoCoords get coords => GeoCoords(lat: lat, lng: lng);

  String get displayLabel {
    final t = title.trim();
    final f = fullName.trim();
    if (f.isNotEmpty && f.length <= 48) return f;
    if (subtitle.trim().isNotEmpty) {
      final firstSub = subtitle.split(',').first.trim();
      if (firstSub.isNotEmpty &&
          !t.toLowerCase().contains(firstSub.toLowerCase())) {
        return '$t, $firstSub';
      }
    }
    return t.isNotEmpty ? t : f;
  }

  factory GeoPlace.fromJson(Map<String, dynamic> json) {
    return GeoPlace(
      placeId: (json['place_id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['name'] ?? json['title'] ?? '').toString(),
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'place_id': placeId,
        'title': title,
        'subtitle': subtitle,
        'full_name': fullName,
        'name': displayLabel,
        'lat': lat,
        'lng': lng,
      };
}
