import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/review_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/app_media.dart';
import '../../../core/widgets/figma_icons.dart';
import '../../auth/presentation/phone_auth_screen.dart';
import '../../onboarding/presentation/role_selection_screen.dart';
import 'profile_personal_data_screen.dart';
import 'profile_role_selection_screen.dart';
import 'profile_sub_screens.dart';

/// Tab: "Мой профиль" (Passenger Profile Hub — Spec 10)
class PassengerProfileScreen extends ConsumerWidget {
  final String userName;
  final double rating;
  final int reviewsCount;
  final int tripsCount;
  final int unreadNotificationsCount;
  final String? avatarUrl;
  final VoidCallback? onSwitchToDriverTap;
  final VoidCallback? onPersonalDataTap;
  final VoidCallback? onSavedRoutesTap;
  final VoidCallback? onOrderHistoryTap;
  final VoidCallback? onComplaintsTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onPaymentMethodsTap;
  final VoidCallback? onFaqTap;
  final VoidCallback? onAboutAppTap;
  final VoidCallback? onLogoutTap;

  const PassengerProfileScreen({
    super.key,
    this.userName = 'Анастасия',
    this.rating = 5.0,
    this.reviewsCount = 0,
    this.tripsCount = 120,
    this.unreadNotificationsCount = 0,
    this.avatarUrl,
    this.onSwitchToDriverTap,
    this.onPersonalDataTap,
    this.onSavedRoutesTap,
    this.onOrderHistoryTap,
    this.onComplaintsTap,
    this.onNotificationsTap,
    this.onPaymentMethodsTap,
    this.onFaqTap,
    this.onAboutAppTap,
    this.onLogoutTap,
  });

  UserRatingSummary get _ratingSummary => UserRatingSummary(
        averageRating: reviewsCount > 0 ? rating : null,
        reviewsCount: reviewsCount,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localAvatarBytes = ref.watch(localAvatarBytesProvider);
    final isGuest = ref.watch(authControllerProvider).user == null;
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header: "Мой профиль"
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
                ),
              ),
              child: const Text(
                'Мой профиль',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 20,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                  height: 1.20,
                ),
              ),
            ),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 16, bottom: 120),
                child: Column(
                  children: [
                    // Avatar + Name + Rating
                    AppUserAvatar(
                      name: userName,
                      size: 96,
                      avatarUrl: avatarUrl,
                      memoryBytes: localAvatarBytes,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      userName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 20,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w700,
                        height: 1.20,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: Color(0xFFFFB800),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _ratingSummary.hasReviews
                                    ? _ratingSummary.formattedRating
                                    : '5 звезд, нет отзывов',
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                  height: 1.33,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 3,
                                height: 3,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF0C0C0C),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Text(
                                '$tripsCount ${_pluralTrips(tripsCount)}',
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                  height: 1.33,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    if (isGuest) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const PhoneAuthScreen(
                                    selectedCity: 'Москва',
                                    role: UserTripRole.passenger,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                            label: const Text(
                              'Создать профиль',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1EB74D),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Menu cards
                    _buildMenuTile(
                      context,
                      iconKind: FigmaIconKind.switchRole,
                      title: 'Перейти в режим водителя',
                      onTap: onSwitchToDriverTap ??
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const ProfileRoleSelectionScreen(
                                  initialRole: AppUserRole.passenger,
                                ),
                              ),
                            );
                          },
                    ),
                    const SizedBox(height: 10),
                    _buildMenuTile(
                      context,
                      iconKind: FigmaIconKind.profile,
                      title: 'Личные данные',
                      subtitle: 'Имя, фото',
                      onTap: onPersonalDataTap ??
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProfilePersonalDataScreen(
                                  initialName: userName,
                                  avatarUrl: avatarUrl,
                                ),
                              ),
                            );
                          },
                    ),
                    const SizedBox(height: 10),
                    _buildMenuTile(
                      context,
                      iconKind: FigmaIconKind.map,
                      title: 'Сохраненные маршруты',
                      subtitle: 'Избранные адреса и поездки',
                      onTap: onSavedRoutesTap ??
                          () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SavedRoutesScreen(),
                                ),
                              ),
                    ),
                    const SizedBox(height: 10),
                    _buildMenuTile(
                      context,
                      iconKind: FigmaIconKind.clipboard,
                      title: 'История заказов',
                      subtitle: 'Прошлые поездки и детали',
                      onTap: onOrderHistoryTap ??
                          () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const OrderHistoryScreen(),
                                ),
                              ),
                    ),
                    const SizedBox(height: 10),
                    _buildMenuTile(
                      context,
                      iconKind: FigmaIconKind.alertCircle,
                      title: 'Жалобы',
                      subtitle: 'Список жалоб',
                      onTap: onComplaintsTap ??
                          () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ComplaintsScreen(),
                                ),
                              ),
                    ),
                    const SizedBox(height: 10),
                    _buildMenuTile(
                      context,
                      iconKind: FigmaIconKind.bell,
                      title: 'Уведомления',
                      subtitle: 'Push-уведомления',
                      badgeCount: unreadNotificationsCount,
                      onTap: onNotificationsTap ??
                          () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const NotificationsSettingsScreen(),
                                ),
                              ),
                    ),
                    const SizedBox(height: 10),
                    _buildMenuTile(
                      context,
                      iconKind: FigmaIconKind.wallet,
                      title: 'Способ оплаты',
                      subtitle: 'Карты и способы оплаты',
                      onTap: onPaymentMethodsTap ??
                          () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const PaymentMethodsScreen(),
                                ),
                              ),
                    ),
                    const SizedBox(height: 10),
                    _buildMenuTile(
                      context,
                      iconKind: FigmaIconKind.smartphone,
                      title: 'Частые вопросы',
                      onTap: onFaqTap ??
                          () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const FaqScreen(),
                                ),
                              ),
                    ),
                    const SizedBox(height: 10),
                    _buildMenuTile(
                      context,
                      iconKind: FigmaIconKind.smartphone,
                      title: 'О приложении',
                      subtitle: 'Версия, информация',
                      onTap: onAboutAppTap ??
                          () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const AboutAppScreen(),
                                ),
                              ),
                    ),
                    const SizedBox(height: 16),

                    // Logout button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final confirmed = await showLogoutConfirmDialog(
                              context,
                            );
                            if (confirmed == true && context.mounted) {
                              if (onLogoutTap != null) {
                                onLogoutTap!();
                              } else {
                                _showStubSnack(context, 'Выход из аккаунта');
                              }
                            }
                          },
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: const Text(
                            'Выйти из аккаунта',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.33,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1EB74D),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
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

  Widget _buildMenuTile(
    BuildContext context, {
    required FigmaIconKind iconKind,
    required String title,
    String? subtitle,
    int badgeCount = 0,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F3F3),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: FigmaIcon(
                  kind: iconKind,
                  size: 24,
                  color: const Color(0xFF757575),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.33,
                            ),
                          ),
                        ),
                        if (badgeCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1EB74D),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$badgeCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w600,
                                height: 1.18,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE4E5E6), width: 1),
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: Color(0xFF0C0C0C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStubSnack(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: const Color(0xFF1EB74D),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _pluralTrips(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'поездка';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'поездки';
    }
    return 'поездок';
  }
}

/// Compact iOS-style Logout Confirmation Dialog ("Выйти из аккаунта?")
Future<bool?> showLogoutConfirmDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: const Color(0x660C0C0C),
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF1F2F3),
      insetPadding: const EdgeInsets.symmetric(horizontal: 52),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Выйти из аккаунта?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 17,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.29,
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE4E5E6)),
          InkWell(
            onTap: () => Navigator.of(dialogContext).pop(true),
            child: const SizedBox(
              width: double.infinity,
              height: 44,
              child: Center(
                child: Text(
                  'Выйти',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 17,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w700,
                    height: 1.29,
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE4E5E6)),
          InkWell(
            onTap: () => Navigator.of(dialogContext).pop(false),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            child: const SizedBox(
              width: double.infinity,
              height: 44,
              child: Center(
                child: Text(
                  'Отмена',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 17,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.29,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
