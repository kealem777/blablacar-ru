import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/home/presentation/home_screen.dart';

class ProfileLoadingScreen extends StatefulWidget {
  final String userName;
  final String phoneNumber;
  final String selectedCity;
  final UserTripRole role;

  const ProfileLoadingScreen({
    super.key,
    required this.userName,
    required this.phoneNumber,
    this.selectedCity = 'Москва',
    this.role = UserTripRole.passenger,
  });

  @override
  State<ProfileLoadingScreen> createState() => _ProfileLoadingScreenState();
}

class _ProfileLoadingScreenState extends State<ProfileLoadingScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    // Simulate loading/saving profile and navigate to next screen
    _navigationTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              userName: widget.userName,
              phoneNumber: widget.phoneNumber,
              selectedCity: widget.selectedCity,
              role: widget.role,
            ),
          ),
          (route) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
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
