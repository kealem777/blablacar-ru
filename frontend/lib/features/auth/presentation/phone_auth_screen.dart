import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/core/utils/input_formatters.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/auth/presentation/sms_verification_screen.dart';
import 'package:blablacar_ru/features/legal/presentation/terms_of_use_screen.dart';

class PhoneAuthScreen extends ConsumerStatefulWidget {
  final String selectedCity;
  final UserTripRole role;

  const PhoneAuthScreen({
    super.key,
    required this.selectedCity,
    required this.role,
  });

  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen> {
  final TextEditingController _phoneController = TextEditingController();
  bool _agreedToTerms = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String get _cleanPhone =>
      _phoneController.text.replaceAll(RegExp(r'\D'), '');

  bool get _isPhoneValid => _cleanPhone.length == 10;

  Future<void> _onSendCode() async {
    if (!_isPhoneValid || !_agreedToTerms || _isSubmitting) return;

    final raw = _phoneController.text.trim();
    final formattedNumber = raw.startsWith('+') ? raw : '+7 $raw';

    setState(() => _isSubmitting = true);
    try {
      await ref.read(authControllerProvider.notifier).sendCode(formattedNumber);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SmsVerificationScreen(
            phoneNumber: formattedNumber,
            selectedCity: widget.selectedCity,
            role: widget.role,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (Navigator.canPop(context))
                      Positioned(
                        left: 8,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 20,
                            color: Color(0xFF0C0C0C),
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    const Text(
                      'Регистрация',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 1.20,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      // City & Role Pill Info
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F8ED),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: Color(0xFF1EB74D),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '${widget.selectedCity} • ${widget.role == UserTripRole.driver ? 'Водитель' : 'Пассажир'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF1EB74D),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Введите номер телефона',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Мы отправим проверочный SMS-код для входа в приложение',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Phone Input Field inside Card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFE4E5E6),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF6F6F7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                '🇷🇺 +7',
                                style: TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                inputFormatters: const [
                                  RuPhoneInputFormatter(
                                    includeCountryCode: false,
                                  ),
                                ],
                                cursorColor: const Color(0xFF1EB74D),
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                ),
                                decoration: const InputDecoration(
                                  hintText: '(999) 000-00-00',
                                  hintStyle: TextStyle(
                                    color: Color(0xFF95969C),
                                    fontSize: 17,
                                    letterSpacing: 0,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  border: InputBorder.none,
                                ),
                                onChanged: (val) {
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Terms Agreement Checkbox
                      InkWell(
                        onTap: () {
                          setState(() {
                            _agreedToTerms = !_agreedToTerms;
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: Checkbox(
                                value: _agreedToTerms,
                                activeColor: const Color(0xFF1EB74D),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                onChanged: (val) {
                                  setState(() {
                                    _agreedToTerms = val ?? false;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text.rich(
                                  TextSpan(
                                    style: const TextStyle(
                                      color: Color(0x7F0C0C0C),
                                      fontSize: 13,
                                      height: 1.35,
                                    ),
                                    children: [
                                      const TextSpan(
                                        text: 'Я согласен с ',
                                      ),
                                      TextSpan(
                                        text: 'условиями использования',
                                        style: const TextStyle(
                                          color: Color(0xFF1EB74D),
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Color(0xFF1EB74D),
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const TermsOfUseScreen(),
                                              ),
                                            );
                                          },
                                      ),
                                      const TextSpan(
                                        text:
                                            ' сервиса «Путь» и обработкой персональных данных',
                                      ),
                                    ],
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
              ),

              // Bottom Sticky Button: "Получить код"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 10,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (_isPhoneValid && _agreedToTerms)
                          ? const Color(0xFF1EB74D)
                          : const Color(0xFFF1F2F3),
                      foregroundColor: (_isPhoneValid && _agreedToTerms)
                          ? Colors.white
                          : const Color(0xFF95969C),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: (_isPhoneValid && _agreedToTerms && !_isSubmitting)
                        ? _onSendCode
                        : null,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Получить код',
                            style: TextStyle(
                              color: (_isPhoneValid && _agreedToTerms)
                                  ? Colors.white
                                  : const Color(0xFF95969C),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
