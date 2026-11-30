import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum UserTripRole { driver, passenger }

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  UserTripRole _selectedRole = UserTripRole.driver;

  void _onSelectRole(UserTripRole role) {
    setState(() {
      _selectedRole = role;
    });

    final roleTitle =
        role == UserTripRole.driver ? 'Водитель' : 'Пассажир';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Выбрана роль: $roleTitle (переход к следующему шагу)'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFF1EB74D),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // Зеленая полоса под системный статус-бар
            Container(
              height: topPadding,
              color: const Color(0xFF1EB74D),
            ),

            // Верхний блок: зеленая плашка с логотипом "Путь" + авто Lada Largus
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.white,
                alignment: Alignment.topCenter,
                child: Image.asset(
                  'assets/images/onboarding_3_hero.png',
                  width: double.infinity,
                  fit: BoxFit.contain,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),

            // Нижний серый блок (#EDEDED) по макету Frame1851040205 (Онбординг 4)
            Container(
              width: double.infinity,
              decoration: const ShapeDecoration(
                color: Color(0xFFEDEDED),
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    width: 3,
                    color: Color(0xFFF6F6F7),
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Заголовок и вопрос
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 32,
                        left: 16,
                        right: 16,
                        bottom: 16,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Text.rich(
                              const TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Добро пожаловать\nв ',
                                    style: TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      height: 1.21,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Путь',
                                    style: TextStyle(
                                      color: Color(0xFF1EB74D),
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      height: 1.21,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const SizedBox(
                            width: double.infinity,
                            child: Text(
                              'От чего лица вы хотите\nсоздать поездку?',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                                height: 1.20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Две карточки выбора роли: Водитель / Пассажир
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: _RoleOptionCard(
                              title: 'Водитель',
                              imageAsset: 'assets/images/role_driver_wheel.png',
                              isSelected: _selectedRole == UserTripRole.driver,
                              onTap: () => _onSelectRole(UserTripRole.driver),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: _RoleOptionCard(
                              title: 'Пассажир',
                              imageAsset:
                                  'assets/images/role_passenger_seat.png',
                              isSelected:
                                  _selectedRole == UserTripRole.passenger,
                              onTap: () =>
                                  _onSelectRole(UserTripRole.passenger),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  final String title;
  final String imageAsset;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleOptionCard({
    required this.title,
    required this.imageAsset,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFF1EB74D) : const Color(0xFFF6F6F6),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected
                      ? const Color(0xFFF3F3F3)
                      : const Color(0xFF0C0C0C),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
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
