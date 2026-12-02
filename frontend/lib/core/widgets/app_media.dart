import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Возвращает путь к аватару из макетов Figma по имени пользователя.
String resolveAvatarAsset(String name) {
  final lower = name.trim().toLowerCase();
  if (lower.contains('виктор')) {
    return 'assets/images/avatar_viktor.png';
  }
  const femalePrefixes = [
    'анастаси',
    'мария',
    'анна',
    'елен',
    'ольг',
    'натал',
    'екатерин',
    'светлан',
    'татьян',
    'ирин',
    'юли',
    'дарь',
    'полин',
    'ксен',
    'виктори',
    'алин',
    'софи',
  ];
  for (final prefix in femalePrefixes) {
    if (lower.contains(prefix)) {
      return 'assets/images/avatar_anastasia.png';
    }
  }
  return 'assets/images/avatar_alexey.png';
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
    return 'assets/images/car_largus_green.png';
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
    final isLargus = assetPath == 'assets/images/car_largus_green.png';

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
