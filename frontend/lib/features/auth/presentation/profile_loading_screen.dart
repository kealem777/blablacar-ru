import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/home/presentation/home_screen.dart';

class ProfileLoadingScreen extends ConsumerStatefulWidget {
  final String userName;
  final String phoneNumber;
  final String selectedCity;
  final UserTripRole role;
  final String? avatarUrl;
  final Uint8List? avatarBytes;

  const ProfileLoadingScreen({
    super.key,
    required this.userName,
    required this.phoneNumber,
    this.selectedCity = 'Москва',
    this.role = UserTripRole.passenger,
    this.avatarUrl,
    this.avatarBytes,
  });

  @override
  ConsumerState<ProfileLoadingScreen> createState() =>
      _ProfileLoadingScreenState();
}

class _ProfileLoadingScreenState extends ConsumerState<ProfileLoadingScreen> {
  String? _errorMessage;
  bool _isSaving = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_saveProfileAndOpenHome);
  }

  Future<void> _saveProfileAndOpenHome() async {
    if (mounted) {
      setState(() {
        _isSaving = true;
        _errorMessage = null;
      });
    }

    try {
      String? uploadedAvatarUrl = widget.avatarUrl;
      if (widget.avatarBytes != null) {
        uploadedAvatarUrl = await ref
            .read(mediaRepositoryProvider)
            .uploadImageBytes(widget.avatarBytes!, kind: 'avatar');
      }

      final updated =
          await ref.read(authControllerProvider.notifier).updateProfile(
                fullName: widget.userName,
                role: widget.role == UserTripRole.driver
                    ? 'driver'
                    : 'passenger',
                city: widget.selectedCity,
                avatarUrl: uploadedAvatarUrl,
              );

      if (uploadedAvatarUrl != null && uploadedAvatarUrl.isNotEmpty) {
        ref.read(localAvatarBytesProvider.notifier).setBytes(null);
      }

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(
            userName: updated.displayName,
            phoneNumber: updated.phone,
            selectedCity: updated.city ?? widget.selectedCity,
            role: updated.isDriver ? UserTripRole.driver : UserTripRole.passenger,
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = e.toString();
      });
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
          child: Center(
            child: _isSaving
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: CircularProgressIndicator(
                          strokeWidth: 3.5,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFF1EB74D)),
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Сохраняем профиль...',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 52,
                          color: Color(0xFFEB4244),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Не удалось сохранить профиль в базе данных',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 17,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage ?? 'Ошибка сети',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF61636B),
                            fontSize: 14,
                            fontFamily: 'Gilroy',
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _saveProfileAndOpenHome,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1EB74D),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Повторить',
                              style: TextStyle(
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (Navigator.canPop(context)) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'Назад',
                              style: TextStyle(
                                color: Color(0xFF61636B),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
