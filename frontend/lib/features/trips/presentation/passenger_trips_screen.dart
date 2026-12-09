import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as latlong;
import '../../../core/models/geo_place.dart';
import '../../../core/models/trip_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/app_media.dart';
import 'passenger_trip_details_screen.dart';
import 'widgets/passenger_address_picker_sheet.dart';

/// Screen: "Поездки" (Passenger Trip Search — Автомобили / Автобусы)
class PassengerTripsScreen extends ConsumerStatefulWidget {
  final bool showBottomNav;
  final List<PassengerTripOffer> initialCarTrips;
  final List<PassengerTripOffer> initialBusTrips;
  final VoidCallback? onFilterTap;

  const PassengerTripsScreen({
    super.key,
    this.showBottomNav = false,
    this.initialCarTrips = const [],
    this.initialBusTrips = const [],
    this.onFilterTap,
  });

  @override
  ConsumerState<PassengerTripsScreen> createState() =>
      _PassengerTripsScreenState();
}

class _PassengerTripsScreenState extends ConsumerState<PassengerTripsScreen> {
  static bool _locationDialogShownThisSession = false;

  int _selectedSegment = 0; // 0 = Автомобили, 1 = Автобусы
  GeoPlace? _filterFromPlace;
  GeoPlace? _filterToPlace;
  String? _filterDate;
  int? _filterSeats;
  Position? _userPosition;

  @override
  void initState() {
    super.initState();
    if (!_useStaticInitialLists && !_locationDialogShownThisSession) {
      _locationDialogShownThisSession = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _promptLocationIfNeeded();
      });
    }
  }

  Future<void> _promptLocationIfNeeded() async {
    if (!mounted) return;
    final allow = await showPassengerLocationPermissionDialog(context);
    if (allow == true && mounted) {
      await _requestGeolocation(showFeedback: true);
    }
  }

  Future<void> _requestGeolocation({bool showFeedback = true}) async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted && showFeedback) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Доступ к геолокации отклонён'),
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (!mounted) return;
      setState(() => _userPosition = pos);
      if (showFeedback) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Геолокация включена — показаны ближайшие поездки'),
            backgroundColor: Color(0xFF1EB74D),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
      // Безопасно игнорируем, если GPS отключён или браузер заблокировал
    }
  }

  bool get _hasActiveFilter =>
      _filterFromPlace != null ||
      _filterToPlace != null ||
      _filterDate != null ||
      _filterSeats != null;

  bool get _useStaticInitialLists =>
      widget.initialCarTrips.isNotEmpty || widget.initialBusTrips.isNotEmpty;

  TripsFilter get _currentFilter => TripsFilter(
        from: _filterFromPlace?.title,
        to: _filterToPlace?.title,
        fromPlaceId: _filterFromPlace?.placeId,
        fromLat: _filterFromPlace?.lat,
        fromLng: _filterFromPlace?.lng,
        toPlaceId: _filterToPlace?.placeId,
        toLat: _filterToPlace?.lat,
        toLng: _filterToPlace?.lng,
        date: _filterDate,
        seats: _filterSeats,
        vehicleType: _selectedSegment == 0 ? 'car' : 'bus',
      );

  List<PassengerTripOffer> _filterStaticTrips() {
    final base =
        _selectedSegment == 0 ? widget.initialCarTrips : widget.initialBusTrips;
    if (!_hasActiveFilter) return base;

    final fromQ = (_filterFromPlace?.title ?? '').trim().toLowerCase();
    final toQ = (_filterToPlace?.title ?? '').trim().toLowerCase();

    return base.where((trip) {
      final matchesFrom = fromQ.isEmpty ||
          trip.startPoint.toLowerCase().contains(fromQ) ||
          trip.stops.any((s) => s.toLowerCase().contains(fromQ));
      final matchesTo = toQ.isEmpty ||
          trip.endPoint.toLowerCase().contains(toQ) ||
          trip.stops.any((s) => s.toLowerCase().contains(toQ));
      final matchesSeats =
          _filterSeats == null || trip.availableSeats >= _filterSeats!;
      return matchesFrom && matchesTo && matchesSeats;
    }).toList();
  }

  Future<void> _openFilterSheet() async {
    final result = await showModalBottomSheet<
        ({GeoPlace? fromPlace, GeoPlace? toPlace, String? date, int? seats})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x660C0C0C),
      builder: (_) => _PassengerFilterBottomSheet(
        initialFromPlace: _filterFromPlace,
        initialToPlace: _filterToPlace,
        initialDate: _filterDate,
        initialSeats: _filterSeats,
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _filterFromPlace = result.fromPlace;
        _filterToPlace = result.toPlace;
        _filterDate = result.date;
        _filterSeats = result.seats;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncTrips =
        _useStaticInitialLists ? null : ref.watch(tripsSearchProvider(_currentFilter));

    return Container(
      color: const Color(0xFFF1F2F3),
      child: Column(
        children: [
          // Header: "Поездки" + Filter icon
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F2F3),
              border: Border(
                bottom: BorderSide(
                  color: Color(0xFFE4E5E6),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _requestGeolocation(showFeedback: true),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF7F7F8),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.my_location_rounded,
                      color: _userPosition != null
                          ? const Color(0xFF1EB74D)
                          : const Color(0xFF61636B),
                      size: 20,
                    ),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Поездки',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 20,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w700,
                      height: 1.20,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: widget.onFilterTap ?? _openFilterSheet,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF7F7F8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.filter_alt_rounded,
                          color: Color(0xFF61636B),
                          size: 22,
                        ),
                      ),
                      if (_hasActiveFilter)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEB4244),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Segmented Toggle: Автомобили / Автобусы
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3F3),
                border: Border.all(
                  color: const Color(0xFFC8C8C8),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSegmentButton(
                      label: 'Автомобили',
                      isSelected: _selectedSegment == 0,
                      onTap: () => setState(() => _selectedSegment = 0),
                    ),
                  ),
                  Expanded(
                    child: _buildSegmentButton(
                      label: 'Автобусы',
                      isSelected: _selectedSegment == 1,
                      onTap: () => setState(() => _selectedSegment = 1),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Body
          Expanded(
            child: _useStaticInitialLists
                ? (_filterStaticTrips().isEmpty
                    ? _buildEmptyState()
                    : _buildTripsList(_filterStaticTrips()))
                : asyncTrips!.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1EB74D),
                      ),
                    ),
                    error: (err, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.wifi_off_rounded,
                              size: 48,
                              color: Color(0xFF95969C),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              err.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF61636B),
                                fontSize: 14,
                                fontFamily: 'Gilroy',
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => ref.invalidate(
                                tripsSearchProvider(_currentFilter),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1EB74D),
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Повторить'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    data: (items) {
                      final mapped = items
                          .map(PassengerTripOffer.fromTripItem)
                          .toList();
                      return RefreshIndicator(
                        color: const Color(0xFF1EB74D),
                        onRefresh: () async {
                          ref.invalidate(tripsSearchProvider(_currentFilter));
                          await ref.read(
                            tripsSearchProvider(_currentFilter).future,
                          );
                        },
                        child: mapped.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  SizedBox(
                                    height: MediaQuery.of(context).size.height *
                                        0.55,
                                    child: _buildEmptyState(),
                                  ),
                                ],
                              )
                            : _buildTripsList(mapped),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1EB74D) : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF61636B),
            fontSize: 15,
            fontFamily: 'Gilroy',
            fontWeight: FontWeight.w400,
            height: 1.33,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 90,
              height: 80,
              child: CustomPaint(
                painter: _EmptyTripsClipboardPainter(),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Здесь ещё нет заказов',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 17,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.29,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Станьте первым — создайте поездку или проверьте чуть позже',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripsList(List<PassengerTripOffer> trips) {
    final userPos = _userPosition;
    final withGeo = trips.map((t) {
      if (userPos != null && t.fromCoords != null) {
        final km = const latlong.Distance().as(
          latlong.LengthUnit.Kilometer,
          latlong.LatLng(userPos.latitude, userPos.longitude),
          latlong.LatLng(t.fromCoords!.lat, t.fromCoords!.lng),
        );
        return t.copyWithDistance(km);
      }
      return t;
    }).toList();

    // Ranking per Spec 3: highest driver rating first, then closest geolocated departure
    final sorted = List<PassengerTripOffer>.from(withGeo)
      ..sort((a, b) {
        final rCmp = b.driverRating.compareTo(a.driverRating);
        if (rCmp != 0) return rCmp;
        if (userPos != null) {
          final aHasGeo = a.fromCoords != null;
          final bHasGeo = b.fromCoords != null;
          if (aHasGeo != bHasGeo) return aHasGeo ? -1 : 1;
        }
        return a.distanceKm.compareTo(b.distanceKm);
      });

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: sorted.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final trip = sorted[index];
        return _PassengerTripCard(
          trip: trip,
          onTap: () {
            if (!trip.isRegistrationOpen) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Бронирование откроется после заполнения приоритетной поездки',
                  ),
                  duration: Duration(seconds: 2),
                ),
              );
              return;
            }
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PassengerTripDetailsScreen(trip: trip),
              ),
            );
          },
        );
      },
    );
  }
}

class _PassengerTripCard extends StatelessWidget {
  final PassengerTripOffer trip;
  final VoidCallback onTap;

  const _PassengerTripCard({
    required this.trip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final highlightBorder =
        trip.showRegistrationTag && trip.isRegistrationOpen;

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: highlightBorder
            ? const BorderSide(color: Color(0xFF1EB74D), width: 1)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Driver Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppUserAvatar(
                    name: trip.driverName,
                    size: 38,
                    avatarUrl: trip.driverAvatarUrl,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trip.driverName,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                            height: 1.33,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: Color(0xFFFFB800),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                trip.driverReviewsCount == 0
                                    ? (trip.driverRatingDisplay ??
                                        '5 звезд, нет отзывов')
                                    : trip.driverRating.toStringAsFixed(1),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF61636B),
                                  fontSize: 14,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                  height: 1.33,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.location_on_rounded,
                              size: 14,
                              color: Color(0xFF95969C),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${trip.distanceKm.toStringAsFixed(1)} км',
                              style: const TextStyle(
                                color: Color(0xFF61636B),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (trip.badgeLabel != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFF1EB74D),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (trip.badgeIcon != null) ...[
                            Icon(
                              trip.badgeIcon,
                              size: 14,
                              color: const Color(0xFF0C0C0C),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            trip.badgeLabel!,
                            style: const TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 13,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // Route timeline
              _buildPointRow(
                indicator: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C0C0C),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                label: trip.startPoint,
                color: const Color(0xFF0C0C0C),
                fontSize: 15,
              ),
              if (trip.stops.isNotEmpty) ...[
                _buildDashedConnector(),
                _buildPointRow(
                  indicator: Center(
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0C0C0C),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  label:
                      '${trip.stops.length} ${_pluralStops(trip.stops.length)}',
                  color: const Color(0x7F0C0C0C),
                  fontSize: 13,
                ),
              ],
              _buildDashedConnector(),
              _buildPointRow(
                indicator: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    border:
                        Border.all(color: const Color(0xFF0C0C0C), width: 2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                label: trip.endPoint,
                color: const Color(0xFF0C0C0C),
                fontSize: 15,
              ),
              const SizedBox(height: 12),

              // Arrival time
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: Color(0xFF95969C),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    trip.arrivalLabel,
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Options row (С животными, С багажом, Дет. кресло, N мест)
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  if (trip.allowsPets)
                    _buildOptionChip(Icons.pets_rounded, 'С животными'),
                  if (trip.allowsLuggage)
                    _buildOptionChip(Icons.work_rounded, 'С багажом'),
                  if (trip.hasChildSeat)
                    _buildOptionChip(
                      Icons.child_care_rounded,
                      'Дет. кресло',
                    ),
                  if (trip.showSeatsOption)
                    _buildOptionChip(
                      Icons.person_rounded,
                      '${trip.availableSeats} ${_pluralSeats(trip.availableSeats)}',
                    ),
                ],
              ),
              if (trip.showRegistrationTag) ...[
                const SizedBox(height: 10),
                Text(
                  trip.isRegistrationOpen
                      ? 'Идёт регистрация пассажиров'
                      : 'Ожидает заполнения предыдущей машины',
                  style: TextStyle(
                    color: trip.isRegistrationOpen
                        ? const Color(0xFF1EB74D)
                        : const Color(0xFF95969C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // Bottom Date & Price Footer Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFE4E5E6),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: Color(0xFF95969C),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              trip.departureLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${trip.totalPrice.toInt()} ₽',
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 20,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w700,
                            height: 1.20,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Text(
                          '/чел',
                          style: TextStyle(
                            color: Color(0xFF61636B),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.33,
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
      ),
    );
  }

  Widget _buildPointRow({
    required Widget indicator,
    required String label,
    required Color color,
    required double fontSize,
  }) {
    return Row(
      children: [
        SizedBox(width: 10, height: 10, child: indicator),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w400,
              height: 1.33,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDashedConnector() {
    return SizedBox(
      width: 10,
      height: 14,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          2,
          (_) => Container(
            width: 1.5,
            height: 3,
            color: const Color(0xFFCACBCE),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF95969C)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF0C0C0C),
            fontSize: 15,
            fontFamily: 'Gilroy',
            fontWeight: FontWeight.w400,
            height: 1.33,
          ),
        ),
      ],
    );
  }

  String _pluralStops(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'остановка';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'остановки';
    }
    return 'остановок';
  }

  String _pluralSeats(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'место';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'места';
    }
    return 'мест';
  }
}

class TripSegmentPrice {
  final String from;
  final String to;
  final int price;

  const TripSegmentPrice({
    required this.from,
    required this.to,
    required this.price,
  });
}

class PassengerTripOffer {
  final String? id;
  final String? driverId;
  final String driverName;
  final String? driverAvatarUrl;
  final double driverRating;
  final int driverReviewsCount;
  final String? driverRatingDisplay;
  final int driverTripsCount;
  final double distanceKm;
  final String startPoint;
  final String endPoint;
  final List<String> stops;
  final String departureLabel;
  final String arrivalLabel;
  final double totalPrice;
  final int? minBoardingPrice;
  final List<TripSegmentPrice> segmentPrices;
  final int availableSeats;
  final int totalSeats;
  final bool isBus;
  final bool isRegistrationOpen;
  final bool showRegistrationTag;
  final String? badgeLabel;
  final IconData? badgeIcon;
  final bool allowsPets;
  final bool allowsLuggage;
  final bool hasChildSeat;
  final int? luggagePrice;
  final int? petsPrice;
  final int? childSeatPrice;
  final bool showSeatsOption;
  final List<String> parcelSizes;
  final String vehicleName;
  final String vehiclePlate;
  final String? vehicleColor;
  final String? vehiclePhotoUrl;
  final GeoCoords? fromCoords;
  final GeoCoords? toCoords;

  const PassengerTripOffer({
    this.id,
    this.driverId,
    required this.driverName,
    this.driverAvatarUrl,
    required this.driverRating,
    this.driverReviewsCount = 0,
    this.driverRatingDisplay,
    this.driverTripsCount = 127,
    this.distanceKm = 3.2,
    required this.startPoint,
    required this.endPoint,
    this.stops = const [],
    required this.departureLabel,
    this.arrivalLabel = 'Прибытие ~18:00',
    required this.totalPrice,
    this.minBoardingPrice,
    this.segmentPrices = const [],
    required this.availableSeats,
    required this.totalSeats,
    this.isBus = false,
    this.isRegistrationOpen = true,
    this.showRegistrationTag = false,
    this.badgeLabel,
    this.badgeIcon,
    this.allowsPets = false,
    this.allowsLuggage = false,
    this.hasChildSeat = false,
    this.luggagePrice,
    this.petsPrice,
    this.childSeatPrice,
    this.showSeatsOption = false,
    this.parcelSizes = const ['S', 'M'],
    this.vehicleName = 'Автомобиль',
    this.vehiclePlate = '—',
    this.vehicleColor,
    this.vehiclePhotoUrl,
    this.fromCoords,
    this.toCoords,
  });

  factory PassengerTripOffer.fromTripItem(TripItem item) {
    final driver = item.driver;
    final rawCar = driver?.carModel;
    final resolvedVehicle = (item.isBus &&
            (rawCar == null ||
                rawCar.trim().isEmpty ||
                rawCar.toLowerCase().contains('camry')))
        ? 'Solaris StarLiner'
        : (rawCar ?? (item.isBus ? 'Solaris StarLiner' : 'Легковой автомобиль'));
    final rawPlate = driver?.carPlate;
    final resolvedPlate = (item.isBus &&
            (rawPlate == null ||
                rawPlate.trim().isEmpty ||
                rawPlate.contains('7777')))
        ? '7841HX-7'
        : (rawPlate ?? '—');

    return PassengerTripOffer(
      id: item.id,
      driverId: item.driverId,
      driverName: driver?.fullName ?? 'Водитель',
      driverAvatarUrl: driver?.avatarUrl,
      driverRating: driver?.ratingAvg ?? 5.0,
      driverReviewsCount: driver?.reviewsCount ?? 0,
      driverRatingDisplay: driver?.ratingDisplay ?? '5 звезд, нет отзывов',
      driverTripsCount: 0,
      startPoint: item.fromSettlement,
      endPoint: item.toSettlement,
      stops: item.intermediateStops,
      departureLabel: '${item.dateLabel}, ${item.departureTimeLabel}',
      arrivalLabel: 'Прибытие ~${item.arrivalTimeLabel}',
      totalPrice: item.priceRub.toDouble(),
      minBoardingPrice:
          item.boardingMinPriceRub > 0 ? item.boardingMinPriceRub : null,
      availableSeats: item.seatsAvailable,
      totalSeats: item.seatsTotal,
      isBus: item.isBus,
      allowsLuggage: item.allowsLuggage,
      allowsPets: item.allowsPets,
      hasChildSeat: item.hasChildSeat,
      luggagePrice: item.allowsLuggage ? 150 : null,
      petsPrice: item.allowsPets ? 150 : null,
      childSeatPrice: item.hasChildSeat ? 150 : null,
      parcelSizes: item.allowsParcel ? item.parcelSizes : const [],
      vehicleName: resolvedVehicle,
      vehiclePlate: resolvedPlate,
      vehicleColor: driver?.carColor,
      vehiclePhotoUrl: driver?.carPhotoUrl,
      fromCoords: item.fromCoords,
      toCoords: item.toCoords,
    );
  }

  PassengerTripOffer copyWithDistance(double km) {
    return PassengerTripOffer(
      id: id,
      driverId: driverId,
      driverName: driverName,
      driverAvatarUrl: driverAvatarUrl,
      driverRating: driverRating,
      driverReviewsCount: driverReviewsCount,
      driverRatingDisplay: driverRatingDisplay,
      driverTripsCount: driverTripsCount,
      distanceKm: km,
      startPoint: startPoint,
      endPoint: endPoint,
      stops: stops,
      departureLabel: departureLabel,
      arrivalLabel: arrivalLabel,
      totalPrice: totalPrice,
      minBoardingPrice: minBoardingPrice,
      segmentPrices: segmentPrices,
      availableSeats: availableSeats,
      totalSeats: totalSeats,
      isBus: isBus,
      isRegistrationOpen: isRegistrationOpen,
      showRegistrationTag: showRegistrationTag,
      badgeLabel: badgeLabel,
      badgeIcon: badgeIcon,
      allowsPets: allowsPets,
      allowsLuggage: allowsLuggage,
      hasChildSeat: hasChildSeat,
      luggagePrice: luggagePrice,
      petsPrice: petsPrice,
      childSeatPrice: childSeatPrice,
      showSeatsOption: showSeatsOption,
      parcelSizes: parcelSizes,
      vehicleName: vehicleName,
      vehiclePlate: vehiclePlate,
      vehicleColor: vehicleColor,
      vehiclePhotoUrl: vehiclePhotoUrl,
      fromCoords: fromCoords,
      toCoords: toCoords,
    );
  }

  static const List<PassengerTripOffer> sampleCarTrips = [
    PassengerTripOffer(
      driverName: 'Виктор О.',
      driverRating: 4.5,
      distanceKm: 3.2,
      startPoint: 'Улица Солнечная, дом 1',
      stops: ['Улица Ленина, дом 5', 'Улица Пушкина, дом 10'],
      endPoint: 'Улица Лунная, дом 2',
      departureLabel: '15 мая, 09:00',
      arrivalLabel: 'Прибытие ~18:00',
      totalPrice: 1800,
      availableSeats: 3,
      totalSeats: 4,
      badgeLabel: 'Топ',
      badgeIcon: Icons.star_rounded,
      allowsPets: true,
      allowsLuggage: true,
    ),
    PassengerTripOffer(
      driverName: 'Александр П.',
      driverRating: 3.8,
      distanceKm: 4.0,
      startPoint: 'Улица Солнечная, дом 5',
      endPoint: 'Проспект Мечты, дом 12',
      departureLabel: '15 мая, 09:00',
      arrivalLabel: 'Прибытие ~18:00',
      totalPrice: 1800,
      availableSeats: 1,
      totalSeats: 4,
      badgeLabel: 'Ближайший',
      badgeIcon: Icons.access_time_filled_rounded,
      allowsPets: true,
      hasChildSeat: true,
      showSeatsOption: true,
    ),
    PassengerTripOffer(
      driverName: 'Дмитрий С.',
      driverRating: 2.1,
      distanceKm: 5.0,
      startPoint: 'Улица Солнечная, дом 1',
      endPoint: 'Улица Лунная, дом 2',
      departureLabel: '15 мая, 09:00',
      arrivalLabel: 'Прибытие ~18:00',
      totalPrice: 1800,
      availableSeats: 1,
      totalSeats: 4,
      allowsPets: true,
      hasChildSeat: true,
      showSeatsOption: true,
    ),
  ];
}

class _EmptyTripsClipboardPainter extends CustomPainter {
  const _EmptyTripsClipboardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF95969C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final fillLight = Paint()
      ..color = const Color(0xFFE4E5E6)
      ..style = PaintingStyle.fill;

    // Calendar card slightly tilted behind left
    canvas.save();
    canvas.translate(28, 48);
    canvas.rotate(-0.22);
    final calRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-18, -16, 36, 32),
      const Radius.circular(4),
    );
    canvas.drawRRect(calRect, fillWhite);
    canvas.drawRRect(calRect, stroke);
    canvas.drawLine(const Offset(-18, -8), const Offset(18, -8), stroke);
    canvas.restore();

    // Clipboard slightly tilted right
    canvas.save();
    canvas.translate(52, 44);
    canvas.rotate(-0.18);
    final boardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-20, -24, 40, 48),
      const Radius.circular(5),
    );
    canvas.drawRRect(boardRect, fillWhite);
    canvas.drawRRect(boardRect, stroke);

    // Clip at top
    final clipRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-8, -28, 16, 8),
      const Radius.circular(3),
    );
    canvas.drawRRect(clipRect, fillLight);
    canvas.drawRRect(clipRect, stroke);

    // Simple car silhouette inside clipboard
    final carBody = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-11, -3, 22, 9),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(carBody, fillLight);
    canvas.drawRRect(carBody, stroke);
    final carRoof = Path()
      ..moveTo(-8, -3)
      ..lineTo(-5, -9)
      ..lineTo(5, -9)
      ..lineTo(8, -3);
    canvas.drawPath(carRoof, stroke);
    canvas.drawCircle(const Offset(-6, 7), 2.2, fillWhite);
    canvas.drawCircle(const Offset(-6, 7), 2.2, stroke);
    canvas.drawCircle(const Offset(6, 7), 2.2, fillWhite);
    canvas.drawCircle(const Offset(6, 7), 2.2, stroke);
    canvas.restore();

    // Sparkles
    _drawSparkle(canvas, const Offset(20, 18), 4.0, stroke);
    _drawSparkle(canvas, const Offset(72, 16), 3.5, stroke);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// BottomSheet: "Фильтры" (Маршрут через реальный геокодер + Дата + Места + Сбросить + Применить)
class _PassengerFilterBottomSheet extends StatefulWidget {
  final GeoPlace? initialFromPlace;
  final GeoPlace? initialToPlace;
  final String? initialDate;
  final int? initialSeats;

  const _PassengerFilterBottomSheet({
    this.initialFromPlace,
    this.initialToPlace,
    this.initialDate,
    this.initialSeats,
  });

  @override
  State<_PassengerFilterBottomSheet> createState() =>
      _PassengerFilterBottomSheetState();
}

class _PassengerFilterBottomSheetState
    extends State<_PassengerFilterBottomSheet> {
  GeoPlace? _fromPlace;
  GeoPlace? _toPlace;
  String? _selectedDate;
  int? _selectedSeats;

  bool get _hasAnyFilter =>
      _fromPlace != null ||
      _toPlace != null ||
      _selectedDate != null ||
      _selectedSeats != null;

  bool get _canApply =>
      _hasAnyFilter ||
      widget.initialFromPlace != null ||
      widget.initialToPlace != null ||
      widget.initialDate != null ||
      widget.initialSeats != null;

  @override
  void initState() {
    super.initState();
    _fromPlace = widget.initialFromPlace;
    _toPlace = widget.initialToPlace;
    _selectedDate = widget.initialDate;
    _selectedSeats = widget.initialSeats;
  }

  Future<void> _pickFrom() async {
    final picked = await showPlacePickerSheet(
      context,
      initialQuery: _fromPlace?.title ?? '',
      hintText: 'Откуда (город или адрес)',
    );
    if (picked != null && mounted) {
      setState(() => _fromPlace = picked);
    }
  }

  Future<void> _pickTo() async {
    final picked = await showPlacePickerSheet(
      context,
      initialQuery: _toPlace?.title ?? '',
      hintText: 'Куда (город или адрес)',
    );
    if (picked != null && mounted) {
      setState(() => _toPlace = picked);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _selectedDate != null
        ? (DateTime.tryParse(_selectedDate!) ?? now)
        : now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate =
            '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset + safeBottom),
      decoration: const BoxDecoration(
        color: Color(0xFFF1F2F3),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 43,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFCACBCE),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Фильтры',
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 17,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                  height: 1.29,
                ),
              ),
              GestureDetector(
                onTap: _canApply
                    ? () {
                        Navigator.of(context).pop((
                          fromPlace: null,
                          toPlace: null,
                          date: null,
                          seats: null,
                        ));
                      }
                    : null,
                child: Text(
                  'Сбросить',
                  style: TextStyle(
                    color: _canApply
                        ? const Color(0xFFFF383C)
                        : const Color(0xFFCACBCE),
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.38,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Маршрут',
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 13,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w600,
              height: 1.38,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C0C0C),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                    height: 48,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        5,
                        (_) => Container(
                          width: 1.5,
                          height: 4,
                          color: const Color(0xFF95969C),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF0C0C0C),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFilterTapField(
                      place: _fromPlace,
                      hint: 'Откуда',
                      onTap: _pickFrom,
                      onClear: () => setState(() => _fromPlace = null),
                    ),
                    const SizedBox(height: 8),
                    _buildFilterTapField(
                      place: _toPlace,
                      hint: 'Куда',
                      onTap: _pickTo,
                      onClear: () => setState(() => _toPlace = null),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _selectedDate != null
                            ? const Color(0xFF1EB74D)
                            : const Color(0xFFE4E5E6),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                          color: Color(0xFF61636B),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedDate ?? 'Любая дата',
                            style: const TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 13,
                              fontFamily: 'Gilroy',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _selectedSeats != null
                        ? const Color(0xFF1EB74D)
                        : const Color(0xFFE4E5E6),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Мест:',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF61636B),
                        fontFamily: 'Gilroy',
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28),
                      icon: const Icon(Icons.remove_rounded, size: 18),
                      onPressed: () {
                        setState(() {
                          if (_selectedSeats == null || _selectedSeats! <= 1) {
                            _selectedSeats = null;
                          } else {
                            _selectedSeats = _selectedSeats! - 1;
                          }
                        });
                      },
                    ),
                    Text(
                      '${_selectedSeats ?? 'Любое'}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0C0C0C),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      onPressed: () {
                        setState(() {
                          final current = _selectedSeats ?? 0;
                          _selectedSeats = (current + 1).clamp(1, 4);
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: _canApply
                ? ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop((
                        fromPlace: _fromPlace,
                        toPlace: _toPlace,
                        date: _selectedDate,
                        seats: _selectedSeats,
                      ));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1EB74D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Применить',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.33,
                      ),
                    ),
                  )
                : OutlinedButton(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Color(0xFFE4E5E6),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Применить',
                      style: TextStyle(
                        color: Color(0x7F0C0C0C),
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.33,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTapField({
    required GeoPlace? place,
    required String hint,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    final hasValue = place != null;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasValue)
                    Text(
                      hint,
                      style: const TextStyle(
                        color: Color(0x7F0C0C0C),
                        fontSize: 12,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  Text(
                    hasValue ? place.displayLabel : hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: hasValue
                          ? const Color(0xFF0C0C0C)
                          : const Color(0x7F0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            if (hasValue)
              IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Color(0xFF95969C),
                ),
                onPressed: onClear,
              ),
          ],
        ),
      ),
    );
  }
}

/// Center Dialog: "Доступ к геолокации" (pre-permission explainer before OS prompt)
Future<bool?> showPassengerLocationPermissionDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: const Color(0x660C0C0C),
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF1F2F3),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 90,
              height: 80,
              child: CustomPaint(
                painter: _LocationMapPinPainter(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Доступ к геолокации',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 20,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.20,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Разрешите доступ к геолокации — так будет проще найти подходящий вариант',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1EB74D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Разрешить',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                    height: 1.38,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1EB74D),
                  side: const BorderSide(
                    color: Color(0xFF1EB74D),
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Пропустить',
                  style: TextStyle(
                    color: Color(0xFF1EB74D),
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                    height: 1.38,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LocationMapPinPainter extends CustomPainter {
  const _LocationMapPinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF95969C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final fillLight = Paint()
      ..color = const Color(0xFFE4E5E6)
      ..style = PaintingStyle.fill;

    // Folded map body
    final mapPath = Path()
      ..moveTo(14, 34)
      ..lineTo(34, 28)
      ..lineTo(56, 35)
      ..lineTo(76, 29)
      ..lineTo(82, 66)
      ..lineTo(60, 72)
      ..lineTo(38, 65)
      ..lineTo(18, 71)
      ..close();
    canvas.drawPath(mapPath, fillWhite);
    canvas.drawPath(mapPath, stroke);

    // Fold lines
    canvas.drawLine(const Offset(34, 28), const Offset(38, 65), stroke);
    canvas.drawLine(const Offset(56, 35), const Offset(60, 72), stroke);

    // Subtle road grid inside map
    canvas.drawLine(const Offset(22, 48), const Offset(76, 46), stroke);
    canvas.drawLine(const Offset(24, 58), const Offset(78, 56), stroke);

    // Location pin
    final pinPath = Path()
      ..moveTo(45, 50)
      ..cubicTo(45, 50, 31, 36, 31, 24)
      ..arcToPoint(
        const Offset(59, 24),
        radius: const Radius.circular(14),
        clockwise: true,
      )
      ..cubicTo(59, 36, 45, 50, 45, 50)
      ..close();
    canvas.drawPath(pinPath, fillWhite);
    canvas.drawPath(pinPath, stroke);
    canvas.drawCircle(const Offset(45, 24), 5.5, fillLight);
    canvas.drawCircle(const Offset(45, 24), 5.5, stroke);

    // Sparkles
    _drawSparkle(canvas, const Offset(18, 16), 4.0, stroke);
    _drawSparkle(canvas, const Offset(72, 18), 3.5, stroke);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
