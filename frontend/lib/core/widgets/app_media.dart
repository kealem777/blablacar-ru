import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Возвращает путь к аватару из макетов Figma по имени пользователя.
String resolveAvatarAsset(String name) {
  final lower = name.trim().toLowerCase();
  if (lower.contains('виктор')) {
    return 'assets/images/avatar_viktor.png';
  }
  if (lower.contains('алексей') ||
      lower.contains('дмитрий') ||
      lower.contains('александр') ||
      lower.contains('иван') ||
      lower.contains('сергей') ||
      lower.contains('михаил')) {
    return 'assets/images/avatar_alexey.png';
  }
  return 'assets/images/avatar_anastasia.png';
}

/// Возвращает путь к фото автомобиля из макетов Figma.
String resolveVehicleAsset({String? modelName, bool isBus = false}) {
  if (isBus ||
      (modelName != null &&
          (modelName.toLowerCase().contains('автобус') ||
              modelName.toLowerCase().contains('gazelle') ||
              modelName.toLowerCase().contains('solaris') ||
              modelName.toLowerCase().contains('sprinter')))) {
    return 'assets/images/vehicle_bus_solaris.png';
  }
  return 'assets/images/vehicle_camry.png';
}

/// Круглый аватар пользователя с поддержкой:
/// 1) выбранного с камеры/галереи фото (`memoryBytes`),
/// 2) сетевого фото (`avatarUrl`) с авто-подменой на фото из макета Figma,
/// 3) встроенного фото из макетов Figma (`resolveAvatarAsset(name)`).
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

  @override
  Widget build(BuildContext context) {
    final fallbackAsset = resolveAvatarAsset(name);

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
        errorBuilder: (_, _, _) => Image.asset(
          fallbackAsset,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    } else {
      inner = Image.asset(
        fallbackAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: ColoredBox(
          color: const Color(0xFFE4E5E6),
          child: inner,
        ),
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
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: memoryBytes != null
            ? Image.memory(memoryBytes!, fit: BoxFit.cover)
            : Image.asset(
                assetPath,
                fit: isBus ? BoxFit.contain : BoxFit.cover,
              ),
      ),
    );
  }
}
