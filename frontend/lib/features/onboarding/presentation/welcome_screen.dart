import 'package:flutter/material.dart';
import 'package:blablacar_ru/features/onboarding/presentation/onboarding_screen.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/city_selection/presentation/city_selection_screen.dart';
import 'package:blablacar_ru/features/auth/presentation/login_screen.dart';
import 'package:blablacar_ru/features/home/presentation/home_screen.dart';
import 'package:blablacar_ru/features/legal/presentation/terms_of_use_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final logoSize = (screenSize.height * 0.34).clamp(180.0, 290.0);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF1EB74D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // Central Emblem & Logo from Figma (responsive height/width)
              Center(
                child: SizedBox(
                  width: logoSize,
                  height: logoSize,
                  child: Image.asset(
                    'assets/images/logo_pin.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Title
              const Text(
                'Путь',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 343),
                child: const Text(
                  'Попутчики и посылки по вашему маршруту',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFF3F3F3),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
              ),

              const Spacer(flex: 3),

              // Action Buttons matching Онбординг 1.png
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Button: "Начать"
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0C0C0C),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OnboardingScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Начать',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.38,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Button: "Уже есть аккаунт"
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(
                            color: Colors.white,
                            width: 1,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Уже есть аккаунт',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.38,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Button: "Перейти к каталогу без регистрации"
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (ctx) => CitySelectionScreen(
                              onCitySelected: (city) {
                                Navigator.pushAndRemoveUntil(
                                  ctx,
                                  MaterialPageRoute(
                                    builder: (_) => HomeScreen(
                                      userName: 'Гость',
                                      phoneNumber: '',
                                      selectedCity: city,
                                      role: UserTripRole.passenger,
                                    ),
                                  ),
                                  (route) => false,
                                );
                              },
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Перейти к каталогу без регистрации',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white70,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TermsOfUseScreen(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text(
                        'Условия использования',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white70,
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
    );
  }
}
