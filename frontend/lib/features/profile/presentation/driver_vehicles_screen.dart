import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/app_media.dart';
import 'driver_add_vehicle_screen.dart';
import 'driver_vehicle_details_screen.dart';

/// Screen: "Транспортные средства" (Driver Vehicles List & Empty State)
class DriverVehiclesScreen extends ConsumerStatefulWidget {
  final List<DriverVehicleItem> initialVehicles;

  const DriverVehiclesScreen({
    super.key,
    this.initialVehicles = const [],
  });

  @override
  ConsumerState<DriverVehiclesScreen> createState() =>
      _DriverVehiclesScreenState();
}

class _DriverVehiclesScreenState extends ConsumerState<DriverVehiclesScreen> {
  late List<DriverVehicleItem> _vehicles;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _vehicles = List<DriverVehicleItem>.from(widget.initialVehicles);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadVehicles();
    });
  }

  Future<void> _loadVehicles() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      final records = await ref.read(profileExtrasRepositoryProvider).listVehicles();
      if (!mounted) return;
      if (records.isNotEmpty) {
        setState(() {
          _vehicles = records
              .map(
                (v) => DriverVehicleItem(
                  id: v.id,
                  modelName: v.fullName,
                  plateNumber: v.plateNumber,
                  seatsCount: v.seatsCount,
                  vehicleType: v.vehicleType == 'bus' ? 'Автобус' : 'Легковой',
                  isVerified: v.isVerified,
                ),
              )
              .toList();
          _isLoading = false;
        });
        return;
      }
    } catch (_) {
      // Fallback to profile vehicle below if network unavailable.
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (_vehicles.isEmpty && user.hasVehicle) {
        _vehicles.add(
          DriverVehicleItem(
            modelName: user.carModel!,
            plateNumber: user.carPlate ?? '—',
          ),
        );
      }
    });
  }

  Future<void> _onAddVehicle() async {
    final added = await Navigator.of(context).push<DriverVehicleItem>(
      MaterialPageRoute(
        builder: (_) => const DriverAddVehicleScreen(),
      ),
    );
    if (added == null || !mounted) return;

    final user = ref.read(authControllerProvider).user;
    DriverVehicleItem itemToAdd = added;

    if (user != null) {
      final parts = added.modelName.trim().split(RegExp(r'\s+'));
      final brand = parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'Авто';
      final model = parts.length > 1 ? parts.sublist(1).join(' ') : brand;
      final isBus =
          added.seatsCount > 8 || added.vehicleType.toLowerCase().contains('автобус');
      try {
        final created = await ref.read(profileExtrasRepositoryProvider).createVehicle(
              brand: brand,
              model: model,
              vehicleType: isBus ? 'bus' : 'car',
              plateNumber: added.plateNumber,
              seatsCount: added.seatsCount,
              photoUrl: added.photoBytes != null ? 'local://vehicle_photo' : null,
              stsDocumentUrl: added.stsBytes != null ? 'local://sts_document' : null,
            );
        itemToAdd = DriverVehicleItem(
          id: created.id,
          modelName: created.fullName,
          plateNumber: created.plateNumber,
          seatsCount: created.seatsCount,
          vehicleType: created.vehicleType == 'bus' ? 'Автобус' : 'Легковой',
          isVerified: created.isVerified,
          photoBytes: added.photoBytes,
          stsBytes: added.stsBytes,
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Не удалось сохранить ТС на сервере: $e'),
              backgroundColor: const Color(0xFFEB4244),
            ),
          );
        }
      }
    }

    if (!mounted) return;
    setState(() => _vehicles.insert(0, itemToAdd));
    try {
      await ref.read(authControllerProvider.notifier).updateProfile(
            carModel: itemToAdd.modelName,
            carPlate: itemToAdd.plateNumber,
          );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            // Header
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
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF7F7F8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFF0C0C0C),
                        size: 24,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Транспортные средства',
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
                  const SizedBox(width: 40),
                ],
              ),
            ),

            // Body
            Expanded(
              child: _isLoading && _vehicles.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xFF1EB74D)),
                    )
                  : (_vehicles.isEmpty ? _buildEmptyState() : _buildListState()),
            ),

            // Sticky bottom button when list is non-empty
            if (_vehicles.isNotEmpty)
              Container(
                width: double.infinity,
                color: const Color(0xFFF1F2F3),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _onAddVehicle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1EB74D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Добавить ТС',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.33,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 90,
              height: 80,
              child: CustomPaint(
                painter: _DriverLicenseIllustrationPainter(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'У вас еще нет транспортного средства',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 17,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.29,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Добавьте информацию о ТС и берите или создавайте заказы',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _onAddVehicle,
              icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
              label: const Text(
                'Добавить ТС',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w600,
                  height: 1.38,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1EB74D),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListState() {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 12, bottom: 16),
      itemCount: _vehicles.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final v = _vehicles[index];
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: () async {
              final result = await Navigator.of(context).push<Object?>(
                MaterialPageRoute(
                  builder: (_) => DriverVehicleDetailsScreen(vehicle: v),
                ),
              );
              if (!mounted) return;
              if (result == true) {
                final removed = _vehicles[index];
                setState(() => _vehicles.removeAt(index));
                if (removed.id != null) {
                  try {
                    await ref.read(profileExtrasRepositoryProvider).deleteVehicle(removed.id!);
                  } catch (_) {}
                }
                final nextCar = _vehicles.isNotEmpty ? _vehicles.first : null;
                try {
                  await ref.read(authControllerProvider.notifier).updateProfile(
                        carModel: nextCar?.modelName ?? '',
                        carPlate: nextCar?.plateNumber ?? '',
                      );
                } catch (_) {}
              } else if (result is DriverVehicleItem) {
                setState(() => _vehicles[index] = result);
                try {
                  await ref.read(authControllerProvider.notifier).updateProfile(
                        carModel: result.modelName,
                        carPlate: result.plateNumber,
                      );
                } catch (_) {}
              }
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Vehicle thumbnail (42x42, radius 8)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: v.photoBytes != null
                          ? Image.memory(v.photoBytes!, fit: BoxFit.cover)
                          : Image.asset(
                              resolveVehicleAsset(
                                modelName: v.modelName,
                                isBus: v.seatsCount > 8,
                              ),
                              fit: v.seatsCount > 8
                                  ? BoxFit.contain
                                  : BoxFit.cover,
                            ),
                    ),
                  ),
                  const SizedBox(width: 13),

                  // Model + verified badge + Plate • Seats
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                v.modelName,
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 13,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w600,
                                  height: 1.38,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (v.isVerified) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: Color(0xFF1EB74D),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              v.plateNumber,
                              style: const TextStyle(
                                color: Color(0x7F0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                            Container(
                              width: 4,
                              height: 4,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: const BoxDecoration(
                                color: Color(0x7F0C0C0C),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Text(
                              '${v.seatsCount} ${_pluralSeats(v.seatsCount)}',
                              style: const TextStyle(
                                color: Color(0x7F0C0C0C),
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
                  const SizedBox(width: 13),

                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: Color(0xFF0C0C0C),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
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

class DriverVehicleItem {
  final String? id;
  final String modelName;
  final String plateNumber;
  final int seatsCount;
  final String vehicleType;
  final bool isVerified;
  final Uint8List? photoBytes;
  final Uint8List? stsBytes;

  const DriverVehicleItem({
    this.id,
    required this.modelName,
    required this.plateNumber,
    this.seatsCount = 4,
    this.vehicleType = 'Легковой',
    this.isVerified = true,
    this.photoBytes,
    this.stsBytes,
  });
}

class _DriverLicenseIllustrationPainter extends CustomPainter {
  const _DriverLicenseIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF95969C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final fillLight = Paint()
      ..color = const Color(0xFFE4E5E6)
      ..style = PaintingStyle.fill;

    // License card body
    final cardRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, 22, 62, 42),
      const Radius.circular(6),
    );
    canvas.drawRRect(cardRect, fillWhite);
    canvas.drawRRect(cardRect, stroke);

    // Driver silhouette head & shoulders
    canvas.drawCircle(const Offset(26, 39), 6, fillLight);
    canvas.drawCircle(const Offset(26, 39), 6, stroke);
    final shoulders = Path()
      ..moveTo(16, 56)
      ..quadraticBezierTo(26, 46, 36, 56);
    canvas.drawPath(shoulders, stroke);

    // Driver cap visor
    canvas.drawLine(const Offset(19, 34), const Offset(33, 34), stroke);

    // License text lines
    final linePaint = Paint()
      ..color = const Color(0xFFCACBCE)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(42, 34), const Offset(64, 34), linePaint);
    canvas.drawLine(const Offset(42, 40), const Offset(60, 40), linePaint);
    canvas.drawLine(const Offset(42, 46), const Offset(54, 46), linePaint);

    // Steering wheel circle bottom-right
    const wheelCenter = Offset(66, 58);
    canvas.drawCircle(wheelCenter, 13, fillWhite);
    canvas.drawCircle(wheelCenter, 13, stroke);
    canvas.drawCircle(wheelCenter, 9.5, stroke);
    canvas.drawCircle(wheelCenter, 2.5, fillLight);
    canvas.drawCircle(wheelCenter, 2.5, stroke);
    canvas.drawLine(
      const Offset(57, 56),
      const Offset(75, 56),
      stroke,
    );
    canvas.drawLine(
      const Offset(66, 60.5),
      const Offset(66, 67.5),
      stroke,
    );

    // Sparkle top-right
    _drawSparkle(canvas, const Offset(62, 10), 4.5, stroke);
    _drawSparkle(canvas, const Offset(16, 13), 3.0, stroke);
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
