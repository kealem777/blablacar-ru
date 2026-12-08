import 'dart:typed_data';

import 'package:flutter/material.dart';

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

/// Возвращает путь к фото автомобиля или автобуса из макетов Figma.
String resolveVehicleAsset({String? modelName, bool isBus = false}) {
  final lower = (modelName ?? '').trim().toLowerCase();
  if (isBus ||
      lower.contains('автобус') ||
      lower.contains('bus') ||
      lower.contains('solaris') ||
      lower.contains('starliner') ||
      lower.contains('gazelle') ||
      lower.contains('sprinter') ||
      lower.contains('паз') ||
      lower.contains('yutong') ||
      lower.contains('higer')) {
    return 'assets/images/vehicle_bus_solaris.png';
  }
  if (lower.contains('largus') ||
      lower.contains('ларгус') ||
      lower.contains('lada') ||
      lower.contains('лада')) {
    return 'assets/images/car_largus_white.png';
  }
  return 'assets/images/vehicle_camry.png';
}

/// Круглый аватар пользователя с поддержкой:
/// 1) выбранного с камеры/галереи фото (`memoryBytes`),
/// 2) сетевого фото (`avatarUrl`),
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

    Widget inner;
    if (memoryBytes != null) {
      inner = Image.memory(
        memoryBytes!,
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    } else if (avatarUrl != null && avatarUrl!.trim().isNotEmpty) {
      inner = Image.network(
        avatarUrl!.trim(),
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

/// Фото автомобиля/автобуса из камеры, галереи или встроенного макета Figma.
class AppVehiclePhoto extends StatelessWidget {
  final double height;
  final BorderRadius borderRadius;
  final Uint8List? memoryBytes;
  final String? modelName;
  final bool isBus;

  const AppVehiclePhoto({
    super.key,
    this.height = 160,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.memoryBytes,
    this.modelName,
    this.isBus = false,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = resolveVehicleAsset(modelName: modelName, isBus: isBus);
    final isLargus = assetPath == 'assets/images/car_largus_white.png';

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: double.infinity,
        height: height,
        color: isLargus ? const Color(0xFFF7F7F8) : null,
        child: memoryBytes != null
            ? Image.memory(memoryBytes!, fit: BoxFit.cover)
            : isLargus
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Image.asset(
                      assetPath,
                      fit: BoxFit.contain,
                    ),
                  )
                : Image.asset(
                    assetPath,
                    fit: BoxFit.cover,
                  ),
      ),
    );
  }
}
