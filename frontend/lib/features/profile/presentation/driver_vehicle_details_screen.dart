import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/app_media.dart';
import 'driver_add_vehicle_screen.dart';
import 'driver_vehicles_screen.dart';

/// Screen: Vehicle Details (e.g. "Chevrolet Camaro")
/// Shows photo, model, color, license plate, verification badge, СТС document with
/// "Заменить >" action, and bottom "Редактировать" / "Удалить ТС" buttons.
/// Returns `true` if the vehicle was deleted, or an updated [DriverVehicleItem].
class DriverVehicleDetailsScreen extends ConsumerStatefulWidget {
  final DriverVehicleItem vehicle;

  const DriverVehicleDetailsScreen({
    super.key,
    required this.vehicle,
  });

  @override
  ConsumerState<DriverVehicleDetailsScreen> createState() =>
      _DriverVehicleDetailsScreenState();
}

class _DriverVehicleDetailsScreenState
    extends ConsumerState<DriverVehicleDetailsScreen> {
  late DriverVehicleItem _vehicle;

  @override
  void initState() {
    super.initState();
    _vehicle = widget.vehicle;
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = _vehicle;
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
                  Expanded(
                    child: Text(
                      vehicle.modelName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 20,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w700,
                        height: 1.20,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 12, bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Vehicle Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Vehicle photo (height 150, radius 8)
                          AppVehiclePhoto(
                            height: 150,
                            borderRadius: BorderRadius.circular(8),
                            memoryBytes: vehicle.photoBytes,
                            photoUrl: vehicle.photoUrl,
                            modelName: vehicle.modelName,
                            colorLabel: vehicle.color,
                            isBus: vehicle.seatsCount > 8,
                          ),
                          const SizedBox(height: 12),

                          // Model + Plate + Verification Pill
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: 10,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      vehicle.modelName,
                                      style: const TextStyle(
                                        color: Color(0xFF0C0C0C),
                                        fontSize: 15,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w600,
                                        height: 1.33,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: const Color(0xFF0C0C0C),
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        vehicle.plateNumber,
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
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: vehicle.isVerified
                                        ? const Color(0xFF1EB74D)
                                        : const Color(0xFFDBB109),
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  vehicle.isVerified
                                      ? 'Проверен'
                                      : 'На проверке',
                                  style: const TextStyle(
                                    color: Color(0xFF0C0C0C),
                                    fontSize: 13,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w400,
                                    height: 1.38,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Type · Color · Seats
                          Text(
                            vehicle.color.trim().isNotEmpty
                                ? '${vehicle.vehicleType} · ${vehicle.color.trim()} · ${vehicle.seatsCount} ${_pluralSeats(vehicle.seatsCount)}'
                                : '${vehicle.vehicleType} · ${vehicle.seatsCount} ${_pluralSeats(vehicle.seatsCount)}',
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
                    ),
                    const SizedBox(height: 16),

                    // Section: "Документы"
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Документы',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // СТС Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'СТС (свидетельство о регистрации)',
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          InkWell(
                            onTap: () async {
                              final newStsBytes =
                                  await Navigator.of(context).push<Uint8List?>(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const DriverVehicleStsScreen(),
                                ),
                              );
                              if (newStsBytes == null || !mounted) return;
                              try {
                                String? uploadedStsUrl;
                                if (vehicle.id != null) {
                                  uploadedStsUrl = await ref
                                      .read(mediaRepositoryProvider)
                                      .uploadImageBytes(newStsBytes,
                                          kind: 'sts_document');
                                  await ref
                                      .read(profileExtrasRepositoryProvider)
                                      .updateVehicle(
                                        id: vehicle.id!,
                                        stsDocumentUrl: uploadedStsUrl,
                                      );
                                }
                                if (!mounted) return;
                                setState(() {
                                  _vehicle = DriverVehicleItem(
                                    id: vehicle.id,
                                    modelName: vehicle.modelName,
                                    plateNumber: vehicle.plateNumber,
                                    color: vehicle.color,
                                    seatsCount: vehicle.seatsCount,
                                    vehicleType: vehicle.vehicleType,
                                    isVerified: vehicle.isVerified,
                                    photoBytes: vehicle.photoBytes,
                                    photoUrl: vehicle.photoUrl,
                                    stsBytes: newStsBytes,
                                    stsDocumentUrl:
                                        uploadedStsUrl ?? vehicle.stsDocumentUrl,
                                  );
                                });
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  const SnackBar(
                                    content: Text('СТС обновлён и сохранён'),
                                    backgroundColor: Color(0xFF1EB74D),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              } catch (e) {
                                if (!mounted) return;
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content: Text('Не удалось обновить СТС: $e'),
                                    backgroundColor: const Color(0xFFEB4244),
                                  ),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 32,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFF1EB74D),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Заменить',
                                    style: TextStyle(
                                      color: Color(0xFF1EB74D),
                                      fontSize: 12,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w500,
                                      height: 1.33,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 16,
                                    color: Color(0xFF1EB74D),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Actions: Редактировать & Удалить ТС
            Container(
              width: double.infinity,
              color: const Color(0xFFF1F2F3),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () async {
                        final updated =
                            await Navigator.of(context).push<DriverVehicleItem>(
                          MaterialPageRoute(
                            builder: (_) => DriverAddVehicleScreen(
                              initialVehicle: vehicle,
                            ),
                          ),
                        );
                        if (updated != null && context.mounted) {
                          Navigator.of(context).pop(updated);
                        }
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
                        'Редактировать',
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
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Удалить транспорт?'),
                            content: Text(
                                'Удалить ${vehicle.modelName} (${vehicle.plateNumber}) из профиля?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Отмена'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFEB4244),
                                ),
                                child: const Text('Удалить'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true && context.mounted) {
                          Navigator.of(context).pop(true);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEB4244),
                        side: const BorderSide(
                          color: Color(0xFFEB4244),
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Удалить ТС',
                        style: TextStyle(
                          color: Color(0xFFEB4244),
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
          ],
        ),
      ),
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
