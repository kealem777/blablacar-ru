import 'package:flutter/material.dart';

import 'figma_icons.dart';

/// Нижняя навигационная панель по точному макету Figma:
/// - 4 вкладки («Поездки», «Мои заказы», «Чаты», «Профиль») с векторными иконками,
/// - центральная зелёная кнопка `+` (48x48, скругление 12, внешняя обводка `#F1F2F3`),
///   выступающая над верхней границей панели.
class AppBottomTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCenterPlusTap;

  const AppBottomTabBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onCenterPlusTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Color(0xFFF1F2F3),
        border: Border(
          top: BorderSide(color: Color(0xFFE4E5E6), width: 1),
        ),
      ),
      child: SizedBox(
        height: 54,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _TabSlot(
              iconKind: FigmaIconKind.car,
              label: 'Поездки',
              isSelected: currentIndex == 0,
              onTap: () => onTabSelected(0),
            ),
            _TabSlot(
              iconKind: FigmaIconKind.ordersBox,
              label: 'Мои заказы',
              isSelected: currentIndex == 1,
              onTap: () => onTabSelected(1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Transform.translate(
                offset: const Offset(0, -10),
                child: GestureDetector(
                  onTap: onCenterPlusTap,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF1EB74D),
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(
                          width: 3,
                          strokeAlign: BorderSide.strokeAlignOutside,
                          color: Color(0xFFF1F2F3),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            _TabSlot(
              iconKind: FigmaIconKind.chats,
              label: 'Чаты',
              isSelected: currentIndex == 2,
              onTap: () => onTabSelected(2),
            ),
            _TabSlot(
              iconKind: FigmaIconKind.profile,
              label: 'Профиль',
              isSelected: currentIndex == 3,
              onTap: () => onTabSelected(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabSlot extends StatelessWidget {
  final FigmaIconKind iconKind;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabSlot({
    required this.iconKind,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? const Color(0xFF0C0C0C)
        : const Color(0x7F0C0C0C);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FigmaIcon(
                kind: iconKind,
                size: 20,
                color: color,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  height: 1.20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
