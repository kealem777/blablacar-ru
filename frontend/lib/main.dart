import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/config/app_config.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/core/theme/app_theme.dart';
import 'package:blablacar_ru/features/home/presentation/home_screen.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/onboarding/presentation/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.loadRuntimeConfig();
  runApp(const ProviderScope(child: BlaBlaCarApp()));
}

class BlaBlaCarApp extends StatelessWidget {
  const BlaBlaCarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Путь — попутчики и посылки',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const _SessionBootstrapScreen(),
    );
  }
}

class _SessionBootstrapScreen extends ConsumerStatefulWidget {
  const _SessionBootstrapScreen();

  @override
  ConsumerState<_SessionBootstrapScreen> createState() =>
      _SessionBootstrapScreenState();
}

class _SessionBootstrapScreenState
    extends ConsumerState<_SessionBootstrapScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(authControllerProvider.notifier).restoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isRestored) {
      return const Scaffold(
        backgroundColor: Color(0xFF1EB74D),
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    final user = auth.user;
    if (user != null) {
      return HomeScreen(
        userName: user.displayName,
        phoneNumber: user.phone,
        selectedCity: user.city ?? 'Москва',
        role: user.isDriver ? UserTripRole.driver : UserTripRole.passenger,
      );
    }

    return const WelcomeScreen();
  }
}
