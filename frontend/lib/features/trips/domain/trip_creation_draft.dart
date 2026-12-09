import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../../core/models/geo_place.dart';

enum TripVehicleType { car, bus }

enum BookingApprovalType { standard, instant }

enum ParcelSize { s, m, l }

class DriverVehicleItem {
  final String id;
  final String makeAndModel;
  final String licensePlate;
  final String color;
  final int seatsCount;
  final bool isDefault;
  final String vehicleType; // 'car' | 'bus'
  final String? photoUrl;
  final Uint8List? photoBytes;

  const DriverVehicleItem({
    required this.id,
    required this.makeAndModel,
    required this.licensePlate,
    required this.color,
    required this.seatsCount,
    this.isDefault = false,
    this.vehicleType = 'car',
    this.photoUrl,
    this.photoBytes,
  });
}

class TripCreationDraft {
  TripVehicleType vehicleType;
  String departurePoint;
  String destinationPoint;
  List<String> intermediateStops;
  GeoPlace? departurePlace;
  GeoPlace? destinationPlace;
  List<GeoPlace?> intermediateStopPlaces;
  DateTime? departureDate;
  TimeOfDay? departureTime;
  TimeOfDay? arrivalTime;
  int passengerSeats;

  // Pricing
  double basePrice;
  double boardingMinPrice;
  Map<String, double> stopPrices; // key: "pointFrom -> pointTo", value: price

  // Vehicle
  String selectedCar;
  DriverVehicleItem? selectedVehicle;

  // Additional options with evaluated costs
  bool hasChildSeat;
  double childSeatPrice;

  bool allowsPets;
  double petsPrice;

  bool allowsLuggage;
  double luggagePrice;

  bool allowsParcel;
  ParcelSize parcelSize;
  Set<ParcelSize> selectedParcelSizes;
  double parcelPrice;
  bool parcelOnlyWithoutPassenger;

  // Booking mode
  BookingApprovalType bookingType;

  // Return trip ("обратная поездка")
  bool isRoundTrip;
  DateTime? returnDepartureDate;
  TimeOfDay? returnDepartureTime;
  TimeOfDay? returnArrivalTime;

  // Monetization switch (platform commission enabled / disabled per region/admin)
  bool isMonetizationEnabled;

  // Daily / Weekly published counters for rate limits
  int publishedTripsToday;
  int publishedTripsThisWeek;

  TripCreationDraft({
    this.vehicleType = TripVehicleType.car,
    this.departurePoint = '',
    this.destinationPoint = '',
    this.intermediateStops = const [],
    this.departurePlace,
    this.destinationPlace,
    List<GeoPlace?>? intermediateStopPlaces,
    this.departureDate,
    this.departureTime,
    this.arrivalTime,
    this.passengerSeats = 0,
    this.basePrice = 0.0,
    this.boardingMinPrice = 0.0,
    Map<String, double>? stopPrices,
    this.selectedCar = '',
    this.selectedVehicle,
    this.hasChildSeat = false,
    this.childSeatPrice = 150.0,
    this.allowsPets = false,
    this.petsPrice = 200.0,
    this.allowsLuggage = false,
    this.luggagePrice = 150.0,
    this.allowsParcel = false,
    this.parcelSize = ParcelSize.l,
    Set<ParcelSize>? selectedParcelSizes,
    this.parcelPrice = 350.0,
    this.parcelOnlyWithoutPassenger = true,
    this.bookingType = BookingApprovalType.standard,
    this.isRoundTrip = false,
    this.returnDepartureDate,
    this.returnDepartureTime,
    this.returnArrivalTime,
    this.isMonetizationEnabled = true,
    this.publishedTripsToday = 0,
    this.publishedTripsThisWeek = 0,
  })  : intermediateStopPlaces = intermediateStopPlaces ?? [],
        stopPrices = stopPrices ?? {},
        selectedParcelSizes =
            selectedParcelSizes ?? {ParcelSize.s, ParcelSize.m, ParcelSize.l};

  double get maxParcelPrice {
    if (selectedParcelSizes.contains(ParcelSize.l)) return 350.0;
    if (selectedParcelSizes.contains(ParcelSize.m)) return 250.0;
    if (selectedParcelSizes.contains(ParcelSize.s)) return 150.0;
    return 0.0;
  }

  // Platform commission (Figma: 1200 -> 50 commission -> 1150 earnings)
  double get commissionAmount => isMonetizationEnabled ? 50.0 : 0.0;
  double get priceWithCommission => basePrice + commissionAmount;
  double get driverEarnings =>
      (basePrice - commissionAmount).clamp(0.0, double.infinity);

  double getSegmentPriceWithCommission(double segmentBase) {
    return segmentBase + (segmentBase * 0.10).roundToDouble();
  }

  // Get full ordered points list
  List<String> get allRoutePoints {
    final list = <String>[];
    if (departurePoint.isNotEmpty) list.add(departurePoint);
    list.addAll(intermediateStops.where((s) => s.trim().isNotEmpty));
    if (destinationPoint.isNotEmpty) list.add(destinationPoint);
    return list;
  }

  /// Отрезки «Между остановками» строго по ТЗ и макету Figma:
  /// Для маршрута A -> S1 -> S2 -> D строятся:
  /// 1) От начальной точки до каждой промежуточной: A -> S1, A -> S2
  /// 2) От каждой промежуточной до конечной: S1 -> D, S2 -> D
  List<MapEntry<String, String>> generateRouteSegments() {
    final origin = departurePoint.trim();
    final dest = destinationPoint.trim();
    final stops =
        intermediateStops.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    final segments = <MapEntry<String, String>>[];
    if (origin.isEmpty || dest.isEmpty || stops.isEmpty) return segments;

    for (final s in stops) {
      segments.add(MapEntry(origin, s));
    }
    for (final s in stops) {
      segments.add(MapEntry(s, dest));
    }
    return segments;
  }
}
