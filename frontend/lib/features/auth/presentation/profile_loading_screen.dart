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

  const ProfileLoadingScreen({
    super.key,
    required this.userName,
    required this.phoneNumber,
    this.selectedCity = 'Москва',
    this.role = UserTripRole.passenger,
    this.avatarUrl,
  });

  @override
  ConsumerState<ProfileLoadingScreen> createState() =>
      _ProfileLoadingScreenState();
}

class _ProfileLoadingScreenState extends ConsumerState<ProfileLoadingScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_saveProfileAndOpenHome);
  }

  Future<void> _saveProfileAndOpenHome() async {
    String finalName = widget.userName;
    String finalPhone = widget.phoneNumber;
    UserTripRole finalRole = widget.role;

    try {
      final updated =
          await ref.read(authControllerProvider.notifier).updateProfile(
                fullName: widget.userName,
                role: widget.role == UserTripRole.driver
                    ? 'driver'
                    : 'passenger',
                avatarUrl: widget.avatarUrl,
              );
      finalName = updated.displayName;
      finalPhone = updated.phone;
      finalRole =
          updated.isDriver ? UserTripRole.driver : UserTripRole.passenger;
    } catch (_) {
      // If network hiccup occurs, proceed with entered data
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(
          userName: finalName,
          phoneNumber: finalPhone,
          selectedCity: widget.selectedCity,
          role: finalRole,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: const Scaffold(
        backgroundColor: Color(0xFFF1F2F3),
        body: SafeArea(
          child: Center(
            child: SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                strokeWidth: 3.5,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1EB74D)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
