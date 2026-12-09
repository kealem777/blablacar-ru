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
      final records =
          await ref.read(profileExtrasRepositoryProvider).listVehicles();
      if (!mounted) return;
      setState(() {
        _vehicles = records
            .map(
              (v) => DriverVehicleItem(
                id: v.id,
                modelName: v.fullName,
                plateNumber: v.plateNumber,
                color: v.color ?? '',
                seatsCount: v.seatsCount,
                vehicleType: v.vehicleType == 'bus' ? 'Автобус' : 'Легковой',
                isVerified: v.isVerified,
                photoUrl: v.photoUrl,
                stsDocumentUrl: v.stsDocumentUrl,
              ),
            )
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось загрузить список ТС: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  Future<void> _onAddVehicle() async {
    final added = await Navigator.of(context).push<DriverVehicleItem>(
      MaterialPageRoute(
        builder: (_) => const DriverAddVehicleScreen(),
      ),
    );
    if (added == null || !mounted) return;

    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      setState(() => _vehicles.insert(0, added));
      return;
    }

    final parts = added.modelName.trim().split(RegExp(r'\s+'));
    final brand =
        parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'Авто';
    final model = parts.length > 1 ? parts.sublist(1).join(' ') : brand;
    final isBus =
        added.seatsCount > 8 || added.vehicleType.toLowerCase().contains('автобус');

    setState(() => _isLoading = true);
    try {
      String? uploadedPhotoUrl = added.photoUrl;
      if (added.photoBytes != null) {
        uploadedPhotoUrl = await ref
            .read(mediaRepositoryProvider)
            .uploadImageBytes(added.photoBytes!, kind: 'vehicle_photo');
      }

      String? uploadedStsUrl = added.stsDocumentUrl;
      if (added.stsBytes != null) {
        uploadedStsUrl = await ref
            .read(mediaRepositoryProvider)
            .uploadImageBytes(added.stsBytes!, kind: 'sts_document');
      }

      final created =
          await ref.read(profileExtrasRepositoryProvider).createVehicle(
                brand: brand,
                model: model,
                vehicleType: isBus ? 'bus' : 'car',
                plateNumber: added.plateNumber,
                color: added.color,
                seatsCount: added.seatsCount,
                photoUrl: uploadedPhotoUrl,
                stsDocumentUrl: uploadedStsUrl,
              );
      await ref.read(authControllerProvider.notifier).refreshProfile();
      if (!mounted) return;
      final itemToAdd = DriverVehicleItem(
        id: created.id,
        modelName: created.fullName,
        plateNumber: created.plateNumber,
        color: created.color ?? added.color,
        seatsCount: created.seatsCount,
        vehicleType: created.vehicleType == 'bus' ? 'Автобус' : 'Легковой',
        isVerified: created.isVerified,
        photoBytes: added.photoBytes,
        photoUrl: created.photoUrl ?? uploadedPhotoUrl,
        stsBytes: added.stsBytes,
        stsDocumentUrl: created.stsDocumentUrl ?? uploadedStsUrl,
      );
      setState(() {
        _vehicles.insert(0, itemToAdd);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось сохранить ТС в базе данных: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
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
      itemBuilder: (_, index) {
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
                if (removed.id != null) {
                  try {
                    await ref.read(profileExtrasRepositoryProvider).deleteVehicle(removed.id!);
                    await ref.read(authControllerProvider.notifier).refreshProfile();
                    if (mounted) setState(() => _vehicles.removeAt(index));
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Не удалось удалить ТС: $e'),
                          backgroundColor: const Color(0xFFEB4244),
                        ),
                      );
                    }
                  }
                } else {
                  setState(() => _vehicles.removeAt(index));
                }
              } else if (result is DriverVehicleItem) {
                final targetId = result.id ?? v.id;
                if (targetId != null) {
                  try {
                    String? uploadedPhotoUrl = result.photoUrl;
                    if (result.photoBytes != null && result.photoBytes != v.photoBytes) {
                      uploadedPhotoUrl = await ref
                          .read(mediaRepositoryProvider)
                          .uploadImageBytes(result.photoBytes!, kind: 'vehicle_photo');
                    }
                    String? uploadedStsUrl = result.stsDocumentUrl;
                    if (result.stsBytes != null && result.stsBytes != v.stsBytes) {
                      uploadedStsUrl = await ref
                          .read(mediaRepositoryProvider)
                          .uploadImageBytes(result.stsBytes!, kind: 'sts_document');
                    }

                    final parts = result.modelName.trim().split(RegExp(r'\s+'));
                    final brand =
                        parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'Авто';
                    final model = parts.length > 1 ? parts.sublist(1).join(' ') : brand;
                    final isBus = result.seatsCount > 8 ||
                        result.vehicleType.toLowerCase().contains('автобус');

                    final updated = await ref
                        .read(profileExtrasRepositoryProvider)
                        .updateVehicle(
                          id: targetId,
                          brand: brand,
                          model: model,
                          vehicleType: isBus ? 'bus' : 'car',
                          plateNumber: result.plateNumber,
                          color: result.color,
                          seatsCount: result.seatsCount,
                          photoUrl: uploadedPhotoUrl ?? '',
                          stsDocumentUrl: uploadedStsUrl ?? '',
                        );
                    await ref.read(authControllerProvider.notifier).refreshProfile();
                    if (!mounted) return;
                    setState(() {
                      _vehicles[index] = DriverVehicleItem(
                        id: updated.id,
                        modelName: updated.fullName,
                        plateNumber: updated.plateNumber,
                        color: updated.color ?? result.color,
                        seatsCount: updated.seatsCount,
                        vehicleType: updated.vehicleType == 'bus' ? 'Автобус' : 'Легковой',
                        isVerified: updated.isVerified,
                        photoBytes: result.photoBytes,
                        photoUrl: updated.photoUrl,
                        stsBytes: result.stsBytes,
                        stsDocumentUrl: updated.stsDocumentUrl,
                      );
                    });
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Не удалось обновить ТС: $e'),
                          backgroundColor: const Color(0xFFEB4244),
                        ),
                      );
                    }
                  }
                } else {
                  setState(() => _vehicles[index] = result);
                }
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
                  SizedBox(
                    width: 42,
                    height: 42,
                    child: AppVehiclePhoto(
                      height: 42,
                      borderRadius: BorderRadius.circular(8),
                      memoryBytes: v.photoBytes,
                      photoUrl: v.photoUrl,
                      modelName: v.modelName,
                      colorLabel: v.color,
                      isBus: v.seatsCount > 8,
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
                            Flexible(
                              child: Text(
                                v.color.trim().isNotEmpty
                                    ? '${v.color.trim()} · ${v.seatsCount} ${_pluralSeats(v.seatsCount)}'
                                    : '${v.seatsCount} ${_pluralSeats(v.seatsCount)}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0x7F0C0C0C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                  height: 1.33,
                                ),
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
  final String color;
  final int seatsCount;
  final String vehicleType;
  final bool isVerified;
  final Uint8List? photoBytes;
  final String? photoUrl;
  final Uint8List? stsBytes;
  final String? stsDocumentUrl;

  const DriverVehicleItem({
    this.id,
    required this.modelName,
    required this.plateNumber,
    this.color = '',
    this.seatsCount = 4,
    this.vehicleType = 'Легковой',
    this.isVerified = true,
    this.photoBytes,
    this.photoUrl,
    this.stsBytes,
    this.stsDocumentUrl,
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
