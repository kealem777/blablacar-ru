import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/review_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/app_media.dart';
import '../../../core/widgets/figma_icons.dart';
import '../../auth/presentation/phone_auth_screen.dart';
import '../../onboarding/presentation/role_selection_screen.dart';
import 'driver_vehicles_screen.dart';
import 'passenger_profile_screen.dart';
import 'profile_personal_data_screen.dart';
import 'profile_sub_screens.dart';

/// Screen: "Мой профиль" (Driver / Passenger Profile Hub)
class DriverProfileScreen extends ConsumerWidget {
  final String userName;
  final String rating;
  final int reviewsCount;
  final int tripsCount;
  final int unreadNotificationsCount;
  final String? avatarUrl;
  final bool isDriverMode;
  final VoidCallback? onSwitchRole;
  final VoidCallback? onPersonalDataTap;
  final VoidCallback? onLogout;

  const DriverProfileScreen({
    super.key,
    this.userName = 'Анастасия',
    this.rating = '5,0',
    this.reviewsCount = 0,
    this.tripsCount = 120,
    this.unreadNotificationsCount = 1,
    this.avatarUrl,
    this.isDriverMode = true,
    this.onSwitchRole,
    this.onPersonalDataTap,
    this.onLogout,
  });

  UserRatingSummary get _ratingSummary => UserRatingSummary(
        averageRating: reviewsCount > 0
            ? double.tryParse(rating.replaceAll(',', '.'))
            : null,
        reviewsCount: reviewsCount,
      );

  String _pluralTrips(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'поездка';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'поездки';
    }
    return 'поездок';
  }

  void _showComingSoon(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title — скоро откроется'),
        backgroundColor: const Color(0xFF1EB74D),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localAvatarBytes = ref.watch(localAvatarBytesProvider);
    final isGuest = ref.watch(authControllerProvider).user == null;
    return Container(
      color: const Color(0xFFF1F2F3),
      child: Column(
        children: [
          // Header: "Мой профиль"
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F2F3),
              border: Border(
                bottom: BorderSide(
                  color: Color(0xFFE4E5E6),
                  width: 1,
                ),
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

          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(top: 16, bottom: 24),
              child: Column(
                children: [
                  // Avatar (96x96)
                  AppUserAvatar(
                    name: userName,
                    size: 96,
                    avatarUrl: avatarUrl,
                    memoryBytes: localAvatarBytes,
                  ),
                  const SizedBox(height: 8),

                  // Name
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

                  // Rating + Trips count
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
                                  role: UserTripRole.driver,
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

                  // Menu Items
                  _ProfileMenuTile(
                    iconKind: FigmaIconKind.switchRole,
                    title: isDriverMode
                        ? 'Перейти в режим пассажира'
                        : 'Перейти в режим водителя',
                    onTap: onSwitchRole ??
                        () => _showComingSoon(context, 'Смена режима'),
                  ),
                  const SizedBox(height: 10),
                  _ProfileMenuTile(
                    iconKind: FigmaIconKind.profile,
                    title: 'Личные данные',
                    subtitle: 'Имя, фото',
                    onTap: onPersonalDataTap ??
                        () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProfilePersonalDataScreen(
                                initialName: userName,
                              ),
                            ),
                          );
                        },
                  ),
                  const SizedBox(height: 10),
                  if (isDriverMode) ...[
                    _ProfileMenuTile(
                      iconKind: FigmaIconKind.car,
                      title: 'Транспортные средства',
                      subtitle: 'Информация о ТС пользователя',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DriverVehiclesScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  _ProfileMenuTile(
                    iconKind: FigmaIconKind.map,
                    title: 'Сохраненные маршруты',
                    subtitle: 'Избранные адреса и поездки',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SavedRoutesScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _ProfileMenuTile(
                    iconKind: FigmaIconKind.clipboard,
                    title: 'История заказов',
                    subtitle: 'Прошлые поездки и детали',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const OrderHistoryScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _ProfileMenuTile(
                    iconKind: FigmaIconKind.alertCircle,
                    title: 'Жалобы',
                    subtitle: 'Список жалоб',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ComplaintsScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _ProfileMenuTile(
                    iconKind: FigmaIconKind.bell,
                    title: 'Уведомления',
                    subtitle: 'Push-уведомления',
                    badgeCount: unreadNotificationsCount,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const NotificationsSettingsScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _ProfileMenuTile(
                    iconKind: FigmaIconKind.wallet,
                    title: 'Способ оплаты',
                    subtitle: 'Карты и способы оплаты',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PaymentMethodsScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _ProfileMenuTile(
                    iconKind: FigmaIconKind.smartphone,
                    title: 'Частые вопросы',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const FaqScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _ProfileMenuTile(
                    iconKind: FigmaIconKind.smartphone,
                    title: 'О приложении',
                    subtitle: 'Версия, информация',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AboutAppScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Logout Button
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
                            if (onLogout != null) {
                              onLogout!();
                            } else {
                              _showComingSoon(context, 'Выйти из аккаунта');
                            }
                          }
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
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
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final FigmaIconKind iconKind;
  final String title;
  final String? subtitle;
  final int badgeCount;
  final VoidCallback onTap;

  const _ProfileMenuTile({
    required this.iconKind,
    required this.title,
    this.subtitle,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Circular grey icon container (48x48) matching Figma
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
              const SizedBox(width: 8),

              // Title + optional badge + optional subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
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
                        if (badgeCount > 0) ...[
                          const SizedBox(width: 8),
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
                      ],
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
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

              // Right bordered chevron button (38x38)
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFFE4E5E6),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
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
}
