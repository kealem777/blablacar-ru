import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/core/utils/input_formatters.dart';
import 'package:blablacar_ru/features/auth/presentation/sms_verification_screen.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/legal/presentation/terms_of_use_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  bool _isFocused = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _phoneFocusNode.addListener(() {
      setState(() {
        _isFocused = _phoneFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  String get _cleanPhone =>
      _phoneController.text.replaceAll(RegExp(r'\D'), '');

  bool get _isPhoneValid => _cleanPhone.length == 11;

  Future<void> _onGetCode() async {
    if (!_isPhoneValid || _isSubmitting) return;

    final rawPhone = _phoneController.text.trim();
    final formatted = rawPhone.startsWith('+') ? rawPhone : '+7 $rawPhone';

    setState(() => _isSubmitting = true);
    try {
      await ref.read(authControllerProvider.notifier).sendCode(formatted);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SmsVerificationScreen(
            phoneNumber: formatted,
            selectedCity: 'Павловск',
            role: UserTripRole.passenger,
            isLoginFlow: true,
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
    final isValid = _isPhoneValid;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Back Button (if navigated from WelcomeScreen)
              if (Navigator.canPop(context))
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, top: 4),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: Color(0xFF0C0C0C),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),

              // Content Area
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      // Title matching Figma
                      const Text(
                        'Добро пожаловать в «Путь»!',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Subtitle matching Figma
                      const Text(
                        'Находите выгодные поездки и договаривайтесь на своих условиях',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),

                      const SizedBox(height: 48),

                      // Phone Input Field matching Figma state 1, 2, 3, and 4 (unfocused with valid number)
                      Container(
                        height: 52,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: _isFocused
                                  ? const Color(0xFF0C0C0C)
                                  : const Color(0xFFE4E5E6),
                              width: 1.0,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isFocused || _phoneController.text.isNotEmpty)
                              Text(
                                'Номер телефона',
                                style: TextStyle(
                                  color: _isFocused
                                      ? const Color(0xFF0C0C0C)
                                      : const Color(0x7F0C0C0C),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  height: 1.33,
                                ),
                              ),
                            TextField(
                              controller: _phoneController,
                              focusNode: _phoneFocusNode,
                              keyboardType: TextInputType.phone,
                              inputFormatters: const [
                                RuPhoneInputFormatter(includeCountryCode: true),
                              ],
                              cursorColor: const Color(0xFF0C0C0C),
                              cursorHeight: 20,
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                              decoration: InputDecoration(
                                hintText: _isFocused
                                    ? '+7 (999) 000-00-00'
                                    : (_phoneController.text.isNotEmpty
                                        ? null
                                        : 'Номер телефона'),
                                hintStyle: const TextStyle(
                                  color: Color(0x7F0C0C0C),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  height: 1.33,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Caption below input
                      const Text(
                        'Мы отправим вам СМС с кодом для входа в приложение',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Area matching Figma: Agreement + Button + Home Indicator
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F2F3),
                  border: Border(
                    top: BorderSide(
                      width: 1,
                      color: Color(0xFFE4E5E6),
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Terms Agreement Text
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Продолжая, я соглашаюсь с ',
                              style: TextStyle(
                                color: Color(0x7F0C0C0C),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                height: 1.38,
                              ),
                            ),
                            TextSpan(
                              text: 'условиями использования',
                              style: const TextStyle(
                                color: Color(0xFF1EB74D),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                height: 1.38,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const TermsOfUseScreen(),
                                    ),
                                  );
                                },
                            ),
                            const TextSpan(
                              text: ' и ',
                              style: TextStyle(
                                color: Color(0x7F0C0C0C),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                height: 1.38,
                              ),
                            ),
                            TextSpan(
                              text: 'политикой конфиденциальности',
                              style: const TextStyle(
                                color: Color(0xFF1EB74D),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                height: 1.38,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const TermsOfUseScreen(),
                                    ),
                                  );
                                },
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // "Получить код" Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isValid
                              ? const Color(0xFF1EB74D)
                              : Colors.transparent,
                          foregroundColor: isValid
                              ? Colors.white
                              : const Color(0x7F0C0C0C),
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          side: BorderSide(
                            color: isValid
                                ? const Color(0xFF1EB74D)
                                : const Color(0xFFE4E5E6),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: (isValid && !_isSubmitting) ? _onGetCode : null,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Получить код',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  height: 1.33,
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
    );
  }
}
