import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/app_media.dart';
import '../../chat/presentation/chat_conversation_screen.dart';

/// Публичная карточка участника поездки (водителя или пассажира).
///
/// Загружает актуальные данные с `GET /api/v1/users/:id`, показывая
/// фото пользователя, фото автомобиля, рейтинг («5 звезд, нет отзывов»
/// при отсутствии отзывов) и кнопку перехода в чат.
class PublicUserProfileScreen extends ConsumerStatefulWidget {
  final String? userId;
  final String fallbackName;
  final double fallbackRating;
  final int fallbackReviewsCount;
  final String? fallbackAvatarUrl;
  final String? fallbackCarModel;
  final String? fallbackCarPlate;
  final String? fallbackCarColor;
  final String? fallbackCarPhotoUrl;
  final bool isDriver;
  final bool isBus;
  final String? routeSummary;

  const PublicUserProfileScreen({
    super.key,
    this.userId,
    required this.fallbackName,
    this.fallbackRating = 5.0,
    this.fallbackReviewsCount = 0,
    this.fallbackAvatarUrl,
    this.fallbackCarModel,
    this.fallbackCarPlate,
    this.fallbackCarColor,
    this.fallbackCarPhotoUrl,
    this.isDriver = true,
    this.isBus = false,
    this.routeSummary,
  });

  @override
  ConsumerState<PublicUserProfileScreen> createState() =>
      _PublicUserProfileScreenState();
}

class _PublicUserProfileScreenState
    extends ConsumerState<PublicUserProfileScreen> {
  AppUser? _remoteUser;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final id = widget.userId;
    if (id == null || id.trim().isEmpty) return;
    try {
      final user = await ref.read(usersRepositoryProvider).getUserById(id);
      if (mounted) setState(() => _remoteUser = user);
    } catch (_) {
      // Keep fallback data if offline or mock trip
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _remoteUser?.displayName ?? widget.fallbackName;
    final avatarUrl = _remoteUser?.avatarUrl ?? widget.fallbackAvatarUrl;
    final reviewsCount =
        _remoteUser?.reviewsCount ?? widget.fallbackReviewsCount;
    final ratingAvg = _remoteUser?.ratingAvg ?? widget.fallbackRating;
    final ratingText =
        AppUser.formatRatingDisplay(ratingAvg, reviewsCount);
    final tripsCount = _remoteUser?.completedTripsCount ?? 0;
    final carModel = widget.isBus
        ? widget.fallbackCarModel
        : (_remoteUser?.carModel ?? widget.fallbackCarModel);
    final carPlate = widget.isBus
        ? widget.fallbackCarPlate
        : (_remoteUser?.carPlate ?? widget.fallbackCarPlate);
    final carColor = _remoteUser?.carColor ?? widget.fallbackCarColor;
    final carPhotoUrl = _remoteUser?.carPhotoUrl ?? widget.fallbackCarPhotoUrl;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Color(0xFF0C0C0C),
                        size: 26,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.isDriver
                          ? 'Профиль водителя'
                          : 'Профиль пассажира',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 20,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          AppUserAvatar(
                            name: name,
                            size: 96,
                            avatarUrl: avatarUrl,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 20,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F8ED),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              widget.isDriver ? 'Водитель' : 'Пассажир',
                              style: const TextStyle(
                                color: Color(0xFF1EB74D),
                                fontSize: 12,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 17,
                                color: Color(0xFFFFB800),
                              ),
                              Text(
                                ratingText,
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                ),
                              ),
                              if (tripsCount > 0) ...[
                                const Text('•'),
                                Text(
                                  '$tripsCount поездок',
                                  style: const TextStyle(
                                    color: Color(0xFF61636B),
                                    fontSize: 14,
                                    fontFamily: 'Gilroy',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (widget.isDriver &&
                        (carModel != null && carModel.trim().isNotEmpty)) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Транспортное средство',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 16,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppVehiclePhoto(
                              height: 165,
                              photoUrl: carPhotoUrl,
                              modelName: carModel,
                              colorLabel: carColor,
                              isBus: widget.isBus,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    (carColor != null && carColor.trim().isNotEmpty)
                                        ? '$carModel · ${carColor.trim()}'
                                        : carModel,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 16,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (carPlate != null &&
                                    carPlate.trim().isNotEmpty &&
                                    carPlate != '—')
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: const Color(0xFF0C0C0C),
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      carPlate,
                                      style: const TextStyle(
                                        color: Color(0xFF0C0C0C),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom CTA: Написать в чат
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, 10, 16, 12 + bottomInset),
              color: const Color(0xFFF1F2F3),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChatConversationScreen(
                          peerName: name,
                          peerRoleLabel:
                              widget.isDriver ? 'Водитель' : 'Пассажир',
                          routeSummary: widget.routeSummary ?? '',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1EB74D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Написать в чат',
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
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
}
