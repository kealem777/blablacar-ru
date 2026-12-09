import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../config/app_config.dart';

/// Возвращает встроенный аватар ТОЛЬКО для канонических тестовых водителей из ТЗ/макета.
/// Для всех новых и реальных пользователей без загруженного фото возвращает `null`,
/// чтобы никогда не подставлять чужое лицо.
String? resolveSeedAvatarAsset(String name) {
  final lower = name.trim().toLowerCase();
  if (lower == 'виктор орлов') {
    return 'assets/images/avatar_viktor.png';
  }
  if (lower == 'алексей морозов') {
    return 'assets/images/avatar_alexey.png';
  }
  if (lower == 'анастасия смирнова' || lower == 'анастасия') {
    return 'assets/images/avatar_anastasia.png';
  }
  return null;
}

/// Возвращает встроенное фото ТОЛЬКО для канонических сид-автомобилей из макета.
/// Для пользовательских машин (например Chevrolet Camaro и т.д.) возвращает `null`,
/// чтобы никогда не подменять реальное авто белой Toyota Camry!
String? resolveSeedVehicleAsset({String? modelName, bool isBus = false}) {
  final lower = (modelName ?? '').trim().toLowerCase();
  if (isBus ||
      lower.contains('starliner') ||
      lower.contains('автобус')) {
    return 'assets/images/vehicle_bus_solaris.png';
  }
  if (lower.contains('largus') || lower.contains('ларгус')) {
    return 'assets/images/car_largus_white.png';
  }
  if (lower.contains('camry') || lower.contains('камри')) {
    return 'assets/images/vehicle_camry.png';
  }
  return null;
}

/// Круглый аватар пользователя с поддержкой:
/// 1) выбранного с камеры/галереи фото (`memoryBytes`),
/// 2) сетевого фото (`avatarUrl` — в том числе `/api/v1/media/<id>`),
/// 3) встроенного фото из макетов Figma ТОЛЬКО для тестовых персонажей,
/// 4) нейтральной заглушки (без чужого лица) для новых пользователей.
class AppUserAvatar extends StatelessWidget {
  final String name;
  final double size;
  final String? avatarUrl;
  final Uint8List? memoryBytes;

  const AppUserAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.avatarUrl,
    this.memoryBytes,
  });

  Widget _neutralPlaceholder() {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFFEDEEF0),
      alignment: Alignment.center,
      child: Icon(
        Icons.person_rounded,
        size: size * 0.56,
        color: const Color(0xFF8E8E93),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final seedAsset = resolveSeedAvatarAsset(name);
    final resolvedUrl = AppConfig.resolveMediaUrl(avatarUrl);

    Widget inner;
    if (memoryBytes != null) {
      inner = Image.memory(
        memoryBytes!,
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    } else if (resolvedUrl != null) {
      inner = Image.network(
        resolvedUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => seedAsset != null
            ? Image.asset(
                seedAsset,
                width: size,
                height: size,
                fit: BoxFit.cover,
              )
            : _neutralPlaceholder(),
      );
    } else if (seedAsset != null) {
      inner = Image.asset(
        seedAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    } else {
      inner = _neutralPlaceholder();
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: inner,
      ),
    );
  }
}

/// Фото автомобиля/автобуса из камеры/галереи, сервера (`/api/v1/media/...`),
/// канонического сида или нейтральной заглушки (без чужих фото).
class AppVehiclePhoto extends StatelessWidget {
  final double height;
  final BorderRadius borderRadius;
  final Uint8List? memoryBytes;
  final String? photoUrl;
  final String? modelName;
  final String? colorLabel;
  final bool isBus;

  const AppVehiclePhoto({
    super.key,
    this.height = 160,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.memoryBytes,
    this.photoUrl,
    this.modelName,
    this.colorLabel,
    this.isBus = false,
  });

  Widget _neutralVehiclePlaceholder() {
    final isCompact = height <= 60;
    final cleanModel = (modelName ?? '').trim();
    final cleanColor = (colorLabel ?? '').trim();
    return Container(
      width: double.infinity,
      height: height,
      color: const Color(0xFFF3F4F6),
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: isCompact ? 4 : 16),
      child: isCompact
          ? Icon(
              isBus ? Icons.directions_bus_rounded : Icons.directions_car_rounded,
              size: height * 0.58,
              color: const Color(0xFF1EB74D),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isBus
                      ? Icons.directions_bus_rounded
                      : Icons.directions_car_rounded,
                  size: 44,
                  color: const Color(0xFF8E8E93),
                ),
                const SizedBox(height: 6),
                if (cleanModel.isNotEmpty)
                  Text(
                    cleanColor.isNotEmpty ? '$cleanModel · $cleanColor' : cleanModel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 14,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const SizedBox(height: 2),
                const Text(
                  'Фото не загружено',
                  style: TextStyle(
                    color: Color(0xFF8E8E93),
                    fontSize: 12,
                    fontFamily: 'Gilroy',
                  ),
                ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = AppConfig.resolveMediaUrl(photoUrl);
    final seedAsset = resolveSeedVehicleAsset(modelName: modelName, isBus: isBus);
    final isLargus = seedAsset == 'assets/images/car_largus_white.png';

    Widget child;
    if (memoryBytes != null) {
      child = Image.memory(memoryBytes!, fit: BoxFit.cover);
    } else if (resolvedUrl != null) {
      child = Image.network(
        resolvedUrl,
        fit: BoxFit.cover,
        loadingBuilder: (ctx, img, progress) {
          if (progress == null) return img;
          return Container(
            color: const Color(0xFFF3F4F6),
            alignment: Alignment.center,
            child: const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF1EB74D),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => _neutralVehiclePlaceholder(),
      );
    } else if (seedAsset != null) {
      child = isLargus
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Image.asset(seedAsset, fit: BoxFit.contain),
            )
          : Image.asset(seedAsset, fit: BoxFit.cover);
    } else {
      child = _neutralVehiclePlaceholder();
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: double.infinity,
        height: height,
        color: isLargus ? const Color(0xFFF7F7F8) : null,
        child: child,
      ),
    );
  }
}
