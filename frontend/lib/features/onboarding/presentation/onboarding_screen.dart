import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final int initialPage;
  final VoidCallback? onCompleted;

  const OnboardingScreen({
    super.key,
    this.initialPage = 0,
    this.onCompleted,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(0, 1);
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextSlide() {
    if (_currentPage == 0) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      if (widget.onCompleted != null) {
        widget.onCompleted!();
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const RoleSelectionScreen(),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSecondSlide = _currentPage == 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor:
            isSecondSlide ? const Color(0xFF1EB74D) : Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
          },
          children: [
            _OnboardingStepOne(onContinue: _nextSlide),
            _OnboardingStepTwo(onContinue: _nextSlide),
          ],
        ),
      ),
    );
  }
}

/// Онбординг 2 (class 1): Белый экран "Добро пожаловать в Путь" с картой в пине
class _OnboardingStepOne extends StatelessWidget {
  final VoidCallback onContinue;

  const _OnboardingStepOne({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Заголовок: "Добро пожаловать\nв Путь"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const Text(
                    'Добро пожаловать',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  Text.rich(
                    const TextSpan(
                      children: [
                        TextSpan(
                          text: 'в ',
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        TextSpan(
                          text: 'Путь',
                          style: TextStyle(
                            color: Color(0xFF1EB74D),
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Центральная иллюстрация (Онбординг 2.png)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Image.asset(
                    'assets/images/onboarding_2_art.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // Нижний белый блок с текстом, индикатором и кнопкой "Продолжить >"
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          width: double.infinity,
                          child: Text(
                            'Находите нужное направление, создавайте поездки\nили бронируйте места,\nэкономьте время и деньги',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Индикатор: [40x8 зеленый] [12x8 серый]
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 40,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1EB74D),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 12,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE4E5E6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _ContinueButton(onTap: onContinue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Онбординг 3 (class 2): Верхняя зеленая шапка + авто Lada Largus + черная карточка снизу
class _OnboardingStepTwo extends StatelessWidget {
  final VoidCallback onContinue;

  const _OnboardingStepTwo({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ColoredBox(
      color: Colors.white,
      child: Column(
        children: [
          // Заливка статус-бара фирменным зеленым цветом
          Container(
            height: topPadding,
            color: const Color(0xFF1EB74D),
          ),

          // Верхняя секция с зеленой плашкой, логотипом "Путь" и автомобилем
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

          // Нижняя черная карточка (#0C0C0C) по макету Онбординг 3
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF0C0C0C),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 28, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Text.rich(
                            const TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Добро пожаловать\nв ',
                                  style: TextStyle(
                                    color: Colors.white,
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
                        const SizedBox(height: 10),
                        const SizedBox(
                          width: double.infinity,
                          child: Text(
                            'Зарегистрируйтесь,\nчтобы начать\nпользоваться\nприложением.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Индикатор: [12x8 полупрозрачный серый] [40x8 зеленый]
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0x33E4E5E6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 40,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1EB74D),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _ContinueButton(onTap: onContinue),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ContinueButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: Material(
        color: const Color(0xFF1EB74D),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Продолжить',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.38,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
