import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/auth/presentation/profile_setup_screen.dart';
import 'package:blablacar_ru/features/home/presentation/home_screen.dart';

class SmsVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String selectedCity;
  final UserTripRole role;
  final bool isLoginFlow;

  const SmsVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.selectedCity = 'Москва',
    this.role = UserTripRole.passenger,
    this.isLoginFlow = false,
  });

  @override
  ConsumerState<SmsVerificationScreen> createState() =>
      _SmsVerificationScreenState();
}

class _SmsVerificationScreenState extends ConsumerState<SmsVerificationScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _secondsLeft = 59;
  Timer? _timer;
  bool _hasError = false;
  bool _isVerifying = false;
  String? _errorTitle;

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    for (final f in _focusNodes) {
      f.addListener(_onFocusChange);
    }
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _secondsLeft = 59;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 0) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.removeListener(_onFocusChange);
      f.dispose();
    }
    super.dispose();
  }

  String get _currentCode => _controllers.map((c) => c.text.trim()).join();

  bool get _isCodeComplete => _currentCode.length == 6;

  Future<void> _onVerify() async {
    if (!_isCodeComplete || _isVerifying) return;

    setState(() {
      _isVerifying = true;
      _hasError = false;
      _errorTitle = null;
    });

    try {
      final result = await ref.read(authControllerProvider.notifier).verifyCode(
            phone: widget.phoneNumber,
            code: _currentCode,
          );
      if (!mounted) return;

      final hasProfileName = result.user.fullName != null &&
          result.user.fullName!.trim().isNotEmpty;
      final effectiveRole = result.user.isDriver
          ? UserTripRole.driver
          : (widget.isLoginFlow ? UserTripRole.passenger : widget.role);

      if (!result.isNewUser && hasProfileName) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              userName: result.user.displayName,
              phoneNumber: result.user.phone,
              selectedCity: widget.selectedCity,
              role: effectiveRole,
            ),
          ),
          (route) => false,
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileSetupScreen(
              phoneNumber: result.user.phone,
              selectedCity: widget.selectedCity,
              role: effectiveRole,
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _errorTitle = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  Future<void> _resendCode() async {
    try {
      await ref.read(authControllerProvider.notifier).sendCode(
            widget.phoneNumber,
          );
      if (mounted) _startTimer();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  void _quickFillTestCode() {
    for (int i = 0; i < 6; i++) {
      _controllers[i].text = '1';
    }
    setState(() {
      _hasError = false;
      _errorTitle = null;
    });
    _onVerify();
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime =
        '0:${_secondsLeft.toString().padLeft(2, '0')}';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Header matching Figma: "СМС-код" + Round back button
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Color(0xFFE4E5E6),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: Color(0xFF1EB74D),
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'СМС-код',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balances the back icon
                  ],
                ),
              ),

              // Body Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Column(
                    children: [
                      // Subtitle matching Figma
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Введите код подтверждения из SMS, отправленного на ',
                              style: TextStyle(
                                color: Color(0x7F0C0C0C),
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                            TextSpan(
                              text: widget.phoneNumber,
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 24),

                      // 6 Digits Input Row matching Figma state with green borders (responsive 320-430dp)
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 344),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(6, (index) {
                              final text = _controllers[index].text;
                              final hasValue = text.isNotEmpty;
                              final isFocused = _focusNodes[index].hasFocus;

                              return Expanded(
                                child: Container(
                                  height: 52,
                                  margin: EdgeInsets.only(
                                    left: index == 0 ? 0 : 3,
                                    right: index == 5 ? 0 : 3,
                                  ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF1EB74D),
                                width: 1,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                if (!hasValue && isFocused)
                                  const Text(
                                    '|',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF1EB74D),
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      height: 1.29,
                                    ),
                                  )
                                else if (!hasValue)
                                  const Text(
                                    '_',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      height: 1.29,
                                    ),
                                  ),
                                TextField(
                                  controller: _controllers[index],
                                  focusNode: _focusNodes[index],
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  showCursor: false,
                                  maxLength: 1,
                                  style: const TextStyle(
                                    color: Color(0xFF0C0C0C),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    height: 1.29,
                                  ),
                                  decoration: const InputDecoration(
                                    counterText: '',
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  onChanged: (val) {
                                    if (_hasError) {
                                      setState(() {
                                        _hasError = false;
                                      });
                                    } else {
                                      setState(() {});
                                    }
                                    if (val.isNotEmpty && index < 5) {
                                      _focusNodes[index + 1].requestFocus();
                                    } else if (val.isEmpty && index > 0) {
                                      _focusNodes[index - 1].requestFocus();
                                    }
                                    if (_isCodeComplete) {
                                      _onVerify();
                                    }
                                  },
                                ),
                              ],
                            ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Resend Code / Not received Wrap matching Figma states (no overflow on 360dp)
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Text(
                            (_secondsLeft > 0 && !_isCodeComplete)
                                ? 'Выслать код повторно через:'
                                : 'Не получили SMS код?',
                            style: const TextStyle(
                              color: Color(0x7F0C0C0C),
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              height: 1.33,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              if (_secondsLeft == 0) {
                                _resendCode();
                              } else {
                                _quickFillTestCode();
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF1EB74D),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                (_secondsLeft > 0 && !_isCodeComplete)
                                    ? formattedTime
                                    : 'Отправить',
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  height: 1.33,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Test mode hint (no external SMS service)
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _isVerifying ? null : _quickFillTestCode,
                        child: const Text(
                          'Тестовый режим: код 111111',
                          style: TextStyle(
                            color: Color(0xFF1EB74D),
                            fontSize: 13,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                            height: 1.38,
                          ),
                        ),
                      ),

                      // Error Alert Pill & Message matching Figma
                      if (_hasError) ...[
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: ShapeDecoration(
                            color: const Color(0xFFEB4244),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            shadows: const [
                              BoxShadow(
                                color: Color(0x26FF453A),
                                blurRadius: 16,
                                offset: Offset(0, 8),
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  '!',
                                  style: TextStyle(
                                    color: Color(0xFFEB4244),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  _errorTitle ?? 'Неверный код подтверждения',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    height: 1.38,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Код не подходит. Проверьте правильность введённых цифр и срок действия кода. Если код устарел, запросите новый',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFEB4244),
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            height: 1.38,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Button "Вход" matching Figma
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Color(0xFFE4E5E6),
                      width: 1,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (_isCodeComplete && !_hasError)
                          ? const Color(0xFF1EB74D)
                          : Colors.transparent,
                      foregroundColor: (_isCodeComplete && !_hasError)
                          ? Colors.white
                          : const Color(0x7F0C0C0C),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      side: BorderSide(
                        color: (_isCodeComplete && !_hasError)
                            ? const Color(0xFF1EB74D)
                            : const Color(0xFFE4E5E6),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: (_isCodeComplete && !_hasError && !_isVerifying)
                        ? _onVerify
                        : null,
                    child: _isVerifying
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            widget.isLoginFlow ? 'Вход' : 'Далее',
                            style: TextStyle(
                              color: (_isCodeComplete && !_hasError)
                                  ? Colors.white
                                  : const Color(0x7F0C0C0C),
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.33,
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
