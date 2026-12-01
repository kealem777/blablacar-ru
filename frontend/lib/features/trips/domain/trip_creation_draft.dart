import 'package:flutter/material.dart';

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

  const DriverVehicleItem({
    required this.id,
    required this.makeAndModel,
    required this.licensePlate,
    required this.color,
    required this.seatsCount,
    this.isDefault = false,
  });
}

class TripCreationDraft {
  TripVehicleType vehicleType;
  String departurePoint;
  String destinationPoint;
  List<String> intermediateStops;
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
    this.departureDate,
    this.departureTime,
    this.arrivalTime,
    this.passengerSeats = 4,
    this.basePrice = 1000.0,
    this.boardingMinPrice = 150.0,
    Map<String, double>? stopPrices,
    this.selectedCar = 'Lada Largus (А 123 ВС 777)',
    this.selectedVehicle,
    this.hasChildSeat = false,
    this.childSeatPrice = 150.0,
    this.allowsPets = false,
    this.petsPrice = 200.0,
    this.allowsLuggage = true,
    this.luggagePrice = 150.0,
    this.allowsParcel = true,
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
    this.publishedTripsThisWeek = 2,
  })  : stopPrices = stopPrices ?? {},
        selectedParcelSizes = selectedParcelSizes ?? {ParcelSize.s, ParcelSize.m, ParcelSize.l};

  double get maxParcelPrice {
    if (selectedParcelSizes.contains(ParcelSize.l)) return 350.0;
    if (selectedParcelSizes.contains(ParcelSize.m)) return 250.0;
    if (selectedParcelSizes.contains(ParcelSize.s)) return 150.0;
    return 0.0;
  }

  // Platform commission (Figma: 1200 -> 50 commission -> 1150 earnings)
  double get commissionAmount => isMonetizationEnabled ? 50.0 : 0.0;
  double get priceWithCommission => basePrice + commissionAmount;
  double get driverEarnings => (basePrice - commissionAmount).clamp(0.0, double.infinity);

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

  // Generate all forward segments (AB, AC, AD, BE, CE, etc.)
  List<MapEntry<String, String>> generateRouteSegments() {
    final points = allRoutePoints;
    final segments = <MapEntry<String, String>>[];
    if (points.length < 2) return segments;

    for (int i = 0; i < points.length; i++) {
      for (int j = i + 1; j < points.length; j++) {
        segments.add(MapEntry(points[i], points[j]));
      }
    }
    return segments;
  }
}
