import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/trip_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../legal/presentation/terms_of_use_screen.dart';
import '../data/profile_extras_repository.dart';

class _SubScreenHeader extends StatelessWidget {
  final String title;

  const _SubScreenHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                color: Color(0xFFF7F7F8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: Color(0xFF0C0C0C),
                size: 24,
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 19,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

// ===========================================================================
// 1. Сохраненные маршруты
// ===========================================================================

String _formatRuDate(DateTime? dt) {
  if (dt == null) return 'Сегодня';
  final local = dt.toLocal();
  final now = DateTime.now();
  if (local.year == now.year && local.month == now.month && local.day == now.day) {
    return 'Сегодня';
  }
  const months = [
    'янв', 'фев', 'мар', 'апр', 'мая', 'июн',
    'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
  ];
  return '${local.day} ${months[local.month - 1]}';
}

class SavedRoutesScreen extends ConsumerStatefulWidget {
  const SavedRoutesScreen({super.key});

  @override
  ConsumerState<SavedRoutesScreen> createState() => _SavedRoutesScreenState();
}

class _SavedRoutesScreenState extends ConsumerState<SavedRoutesScreen> {
  List<SavedRouteRecord> _routes = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRoutes());
  }

  Future<void> _loadRoutes() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    setState(() => _isLoading = true);
    try {
      final list = await ref.read(profileExtrasRepositoryProvider).listSavedRoutes();
      if (!mounted) return;
      setState(() {
        _routes = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось загрузить маршруты: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  void _openAddRouteSheet() {
    if (ref.read(authControllerProvider).user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Войдите в аккаунт для сохранения'),
          backgroundColor: Color(0xFFEB4244),
        ),
      );
      return;
    }

    final titleCtrl = TextEditingController();
    final fromCtrl = TextEditingController();
    final toCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F2F3),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 43,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCACBCE),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Новый маршрут',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 18,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildSheetInput(
                        controller: titleCtrl,
                        hint: 'Название (например, Дача)',
                      ),
                      const SizedBox(height: 10),
                      _buildSheetInput(
                        controller: fromCtrl,
                        hint: 'Откуда (город или адрес)',
                      ),
                      const SizedBox(height: 10),
                      _buildSheetInput(
                        controller: toCtrl,
                        hint: 'Куда (город или адрес)',
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isSaving
                              ? null
                              : () async {
                                  final from = fromCtrl.text.trim();
                                  final to = toCtrl.text.trim();
                                  if (from.isEmpty || to.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Заполните пункты «Откуда» и «Куда»'),
                                        backgroundColor: Color(0xFFEB4244),
                                      ),
                                    );
                                    return;
                                  }
                                  final title = titleCtrl.text.trim().isNotEmpty
                                      ? titleCtrl.text.trim()
                                      : '$from → $to';
                                  setState(() => _isSaving = true);
                                  setSheetState(() {});
                                  try {
                                    final created = await ref
                                        .read(profileExtrasRepositoryProvider)
                                        .createSavedRoute(
                                          title: title,
                                          fromSettlement: from,
                                          toSettlement: to,
                                        );
                                    if (!mounted) return;
                                    setState(() {
                                      _routes.insert(0, created);
                                      _isSaving = false;
                                    });
                                    if (ctx.mounted) Navigator.of(ctx).pop();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Маршрут сохранён'),
                                        backgroundColor: Color(0xFF1EB74D),
                                      ),
                                    );
                                  } catch (e) {
                                    if (mounted) setState(() => _isSaving = false);
                                    if (ctx.mounted) setSheetState(() {});
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Ошибка сохранения: $e'),
                                          backgroundColor: const Color(0xFFEB4244),
                                        ),
                                      );
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1EB74D),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _isSaving ? 'Сохранение...' : 'Сохранить маршрут',
                            style: const TextStyle(
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSheetInput({
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: TextField(
        controller: controller,
        style: const TextStyle(
          color: Color(0xFF0C0C0C),
          fontSize: 15,
          fontFamily: 'Gilroy',
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF95969C),
            fontSize: 15,
            fontFamily: 'Gilroy',
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Future<void> _deleteRoute(int index, SavedRouteRecord item) async {
    setState(() => _routes.removeAt(index));
    try {
      await ref.read(profileExtrasRepositoryProvider).deleteSavedRoute(item.id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _routes.insert(index.clamp(0, _routes.length), item));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось удалить маршрут: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(authControllerProvider).user == null;
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Сохраненные маршруты'),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xFF1EB74D)),
                    )
                  : RefreshIndicator(
                      color: const Color(0xFF1EB74D),
                      onRefresh: _loadRoutes,
                      child: _routes.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(24, 120, 24, 24),
                                  child: Text(
                                    isGuest
                                        ? 'Войдите в аккаунт для сохранения частых маршрутов.'
                                        : 'Пока нет сохранённых маршрутов.\nДобавьте частые направления для быстрого поиска.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF61636B),
                                      fontSize: 15,
                                      fontFamily: 'Gilroy',
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(16),
                              itemCount: _routes.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = _routes[index];
                                return Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE8F8ED),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Icon(
                                          Icons.route_rounded,
                                          color: Color(0xFF1EB74D),
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              style: const TextStyle(
                                                color: Color(0xFF0C0C0C),
                                                fontSize: 15,
                                                fontFamily: 'Gilroy',
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${item.fromSettlement} → ${item.toSettlement}',
                                              style: const TextStyle(
                                                color: Color(0xFF61636B),
                                                fontSize: 13,
                                                fontFamily: 'Gilroy',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => _deleteRoute(index, item),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Color(0xFF95969C),
                                          size: 22,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(top: BorderSide(color: Color(0xFFE4E5E6))),
              ),
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _openAddRouteSheet,
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text(
                    'Добавить маршрут',
                    style: TextStyle(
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
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// 2. История заказов
// ===========================================================================

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);
    final driverTripsAsync = ref.watch(myDriverTripsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'История заказов'),
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFF1EB74D),
                onRefresh: () async {
                  ref.invalidate(myBookingsProvider);
                  ref.invalidate(myDriverTripsProvider);
                },
                child: _buildBody(bookingsAsync, driverTripsAsync),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    AsyncValue<List<BookingItem>> bookingsAsync,
    AsyncValue<List<TripItem>> driverTripsAsync,
  ) {
    if (bookingsAsync.isLoading && driverTripsAsync.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1EB74D)),
      );
    }

    final bookings = bookingsAsync.asData?.value ?? const <BookingItem>[];
    final trips = driverTripsAsync.asData?.value ?? const <TripItem>[];

    if (bookings.isEmpty && trips.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 60),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 48,
                  color: Color(0xFF95969C),
                ),
                SizedBox(height: 12),
                Text(
                  'Заказов и поездок пока нет',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 16,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'После бронирования или создания поездки здесь появится полная история со статусами и чеками.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF61636B),
                    fontSize: 14,
                    fontFamily: 'Gilroy',
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        if (bookings.isNotEmpty) ...[
          const Text(
            'Мои бронирования',
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 16,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...bookings.map(_buildBookingCard),
          const SizedBox(height: 16),
        ],
        if (trips.isNotEmpty) ...[
          const Text(
            'Поездки водителя',
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 16,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...trips.map(_buildDriverTripCard),
        ],
      ],
    );
  }

  Widget _buildBookingCard(BookingItem b) {
    final route = '${b.fromSettlement ?? 'Отправление'} → ${b.toSettlement ?? 'Прибытие'}';
    final statusColor = b.isCancelled
        ? const Color(0xFFEB4244)
        : (b.isPaid ? const Color(0xFF1EB74D) : const Color(0xFF61636B));
    final badgeText = b.isPaid ? 'Оплачено' : b.statusLabel;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  route,
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${b.isParcelOnly ? 'Посылка (${b.parcelSize ?? 'S'})' : 'Мест: ${b.seatsCount}'} • ${b.priceRub ?? 0} ₽',
            style: const TextStyle(
              color: Color(0xFF61636B),
              fontSize: 13,
              fontFamily: 'Gilroy',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverTripCard(TripItem t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${t.fromSettlement} → ${t.toSettlement}',
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${t.priceRub} ₽',
                style: const TextStyle(
                  color: Color(0xFF1EB74D),
                  fontSize: 15,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${t.dateLabel}, ${t.departureTimeLabel} • Свободно ${t.seatsAvailable} из ${t.seatsTotal}',
            style: const TextStyle(
              color: Color(0xFF61636B),
              fontSize: 13,
              fontFamily: 'Gilroy',
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 3. Жалобы
// ===========================================================================

class ComplaintsScreen extends ConsumerStatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  ConsumerState<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends ConsumerState<ComplaintsScreen> {
  List<ComplaintRecord> _complaints = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadComplaints());
  }

  Future<void> _loadComplaints() async {
    if (ref.read(authControllerProvider).user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    setState(() => _isLoading = true);
    try {
      final list = await ref.read(profileExtrasRepositoryProvider).listComplaints();
      if (!mounted) return;
      setState(() {
        _complaints = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось загрузить обращения: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  void _openCreateComplaintSheet() {
    if (ref.read(authControllerProvider).user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Войдите в аккаунт для сохранения'),
          backgroundColor: Color(0xFFEB4244),
        ),
      );
      return;
    }

    String selectedCategory = 'Нарушение правил поездки';
    final textCtrl = TextEditingController();
    const categories = [
      'Нарушение правил поездки',
      'Опоздание на посадку',
      'Проблема с оплатой',
      'Некорректное поведение',
      'Другое',
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F2F3),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 43,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCACBCE),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Новое обращение',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 18,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedCategory,
                            isExpanded: true,
                            items: categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      c,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontFamily: 'Gilroy',
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setSheetState(() => selectedCategory = v);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: textCtrl,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'Опишите ситуацию подробно...',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () async {
                                  final body = textCtrl.text.trim();
                                  if (body.length < 5) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Опишите причину жалобы (минимум 5 символов)'),
                                        backgroundColor: Color(0xFFEB4244),
                                      ),
                                    );
                                    return;
                                  }
                                  setState(() => _isSubmitting = true);
                                  setSheetState(() {});
                                  try {
                                    final created = await ref
                                        .read(profileExtrasRepositoryProvider)
                                        .createComplaint(
                                          category: selectedCategory,
                                          description: body,
                                        );
                                    if (!mounted) return;
                                    setState(() {
                                      _complaints.insert(0, created);
                                      _isSubmitting = false;
                                    });
                                    if (ctx.mounted) Navigator.of(ctx).pop();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Обращение отправлено в поддержку'),
                                        backgroundColor: Color(0xFF1EB74D),
                                      ),
                                    );
                                  } catch (e) {
                                    if (mounted) setState(() => _isSubmitting = false);
                                    if (ctx.mounted) setSheetState(() {});
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Ошибка отправки: $e'),
                                          backgroundColor: const Color(0xFFEB4244),
                                        ),
                                      );
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1EB74D),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _isSubmitting ? 'Отправка...' : 'Отправить жалобу',
                            style: const TextStyle(
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(authControllerProvider).user == null;
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Жалобы'),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xFF1EB74D)),
                    )
                  : RefreshIndicator(
                      color: const Color(0xFF1EB74D),
                      onRefresh: _loadComplaints,
                      child: _complaints.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(24, 120, 24, 24),
                                  child: Text(
                                    isGuest
                                        ? 'Войдите в аккаунт для просмотра и подачи обращений.'
                                        : 'У вас пока нет обращений в поддержку.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF61636B),
                                      fontSize: 15,
                                      fontFamily: 'Gilroy',
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(16),
                              itemCount: _complaints.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = _complaints[index];
                                final isResolved = item.status == 'resolved';
                                final chipColor = isResolved
                                    ? const Color(0xFF1EB74D)
                                    : const Color(0xFFFF9500);

                                return Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.category,
                                              style: const TextStyle(
                                                color: Color(0xFF0C0C0C),
                                                fontSize: 15,
                                                fontFamily: 'Gilroy',
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: chipColor.withValues(alpha: 0.14),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              item.statusLabel,
                                              style: TextStyle(
                                                color: chipColor,
                                                fontSize: 12,
                                                fontFamily: 'Gilroy',
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        item.description,
                                        style: const TextStyle(
                                          color: Color(0xFF61636B),
                                          fontSize: 14,
                                          fontFamily: 'Gilroy',
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _formatRuDate(item.createdAt),
                                        style: const TextStyle(
                                          color: Color(0xFF95969C),
                                          fontSize: 12,
                                          fontFamily: 'Gilroy',
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(top: BorderSide(color: Color(0xFFE4E5E6))),
              ),
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _openCreateComplaintSheet,
                  icon: const Icon(Icons.edit_note_rounded, size: 22),
                  label: const Text(
                    'Подать жалобу',
                    style: TextStyle(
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
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// 4. Уведомления
// ===========================================================================

class NotificationsSettingsScreen extends ConsumerStatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  ConsumerState<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends ConsumerState<NotificationsSettingsScreen> {
  NotificationPrefs _prefs = const NotificationPrefs();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPrefs());
  }

  Future<void> _loadPrefs() async {
    if (ref.read(authControllerProvider).user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final loaded =
          await ref.read(profileExtrasRepositoryProvider).getNotificationPreferences();
      if (!mounted) return;
      setState(() {
        _prefs = loaded;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updatePref(NotificationPrefs nextPrefs) async {
    if (ref.read(authControllerProvider).user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Войдите в аккаунт для сохранения'),
          backgroundColor: Color(0xFFEB4244),
        ),
      );
      return;
    }
    final prev = _prefs;
    setState(() => _prefs = nextPrefs);
    try {
      final saved = await ref
          .read(profileExtrasRepositoryProvider)
          .updateNotificationPreferences(nextPrefs);
      if (mounted) setState(() => _prefs = saved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _prefs = prev);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось сохранить настройки: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Уведомления'),
            if (_isLoading)
              const LinearProgressIndicator(
                minHeight: 2,
                color: Color(0xFF1EB74D),
                backgroundColor: Color(0xFFE4E5E6),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSwitchTile(
                    title: 'Push-уведомления',
                    subtitle: 'Включить оповещения на устройстве',
                    value: _prefs.pushEnabled,
                    onChanged: (v) => _updatePref(_prefs.copyWith(pushEnabled: v)),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchTile(
                    title: 'Новые бронирования и статусы',
                    subtitle: 'Подтверждение, отмена и напоминания о выезде',
                    value: _prefs.bookingsEnabled,
                    onChanged: (v) => _updatePref(_prefs.copyWith(bookingsEnabled: v)),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchTile(
                    title: 'Сообщения в чате',
                    subtitle: 'Новые сообщения от водителей и пассажиров',
                    value: _prefs.chatEnabled,
                    onChanged: (v) => _updatePref(_prefs.copyWith(chatEnabled: v)),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchTile(
                    title: 'Статус оплаты и чеки',
                    subtitle: 'Уведомления об оплате комиссии',
                    value: _prefs.paymentsEnabled,
                    onChanged: (v) => _updatePref(_prefs.copyWith(paymentsEnabled: v)),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchTile(
                    title: 'Новости и акции',
                    subtitle: 'Скидки на комиссию и обновления сервиса',
                    value: _prefs.promoEnabled,
                    onChanged: (v) => _updatePref(_prefs.copyWith(promoEnabled: v)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeThumbColor: const Color(0xFF1EB74D),
        activeTrackColor: const Color(0xFF1EB74D).withValues(alpha: 0.35),
        title: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF0C0C0C),
            fontSize: 15,
            fontFamily: 'Gilroy',
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFF61636B),
            fontSize: 13,
            fontFamily: 'Gilroy',
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// 5. Способ оплаты
// ===========================================================================

class PaymentMethodsScreen extends ConsumerStatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  ConsumerState<PaymentMethodsScreen> createState() =>
      _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends ConsumerState<PaymentMethodsScreen> {
  List<PaymentMethodRecord> _methods = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMethods());
  }

  Future<void> _loadMethods() async {
    if (ref.read(authControllerProvider).user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    setState(() => _isLoading = true);
    try {
      final list = await ref.read(profileExtrasRepositoryProvider).listPaymentMethods();
      if (!mounted) return;
      setState(() {
        _methods = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось загрузить способы оплаты: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  Future<void> _selectDefault(PaymentMethodRecord m) async {
    if (m.isDefault) return;
    try {
      await ref.read(profileExtrasRepositoryProvider).setDefaultPaymentMethod(m.id);
      await _loadMethods();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось выбрать способ оплаты: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  Future<void> _deleteMethod(PaymentMethodRecord m) async {
    try {
      await ref.read(profileExtrasRepositoryProvider).deletePaymentMethod(m.id);
      await _loadMethods();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось удалить способ оплаты: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  Future<void> _connectSbp() async {
    if (ref.read(authControllerProvider).user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Войдите в аккаунт для сохранения'),
          backgroundColor: Color(0xFFEB4244),
        ),
      );
      return;
    }
    try {
      await ref.read(profileExtrasRepositoryProvider).createSbpPaymentMethod(
            isDefault: _methods.isEmpty,
          );
      await _loadMethods();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('СБП подключена'),
          backgroundColor: Color(0xFF1EB74D),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка подключения СБП: $e'),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    }
  }

  void _openAddCardSheet() {
    if (ref.read(authControllerProvider).user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Войдите в аккаунт для сохранения'),
          backgroundColor: Color(0xFFEB4244),
        ),
      );
      return;
    }

    final numberCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F2F3),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 43,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCACBCE),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Добавить банковскую карту',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 18,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: numberCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(16),
                          ],
                          decoration: const InputDecoration(
                            hintText: 'Номер карты (16 цифр)',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: expiryCtrl,
                          keyboardType: TextInputType.datetime,
                          inputFormatters: [LengthLimitingTextInputFormatter(5)],
                          decoration: const InputDecoration(
                            hintText: 'Срок действия (ММ/ГГ)',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isSaving
                              ? null
                              : () async {
                                  final digits = numberCtrl.text.trim();
                                  final expiry = expiryCtrl.text.trim();
                                  if (digits.length < 16 || !RegExp(r'^\d{2}/\d{2}$').hasMatch(expiry)) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Введите 16 цифр карты и срок ММ/ГГ'),
                                        backgroundColor: Color(0xFFEB4244),
                                      ),
                                    );
                                    return;
                                  }
                                  setState(() => _isSaving = true);
                                  setSheetState(() {});
                                  try {
                                    await ref
                                        .read(profileExtrasRepositoryProvider)
                                        .createCardPaymentMethod(
                                          rawCardNumber: digits,
                                          expiryMmYy: expiry,
                                          isDefault: true,
                                        );
                                    if (!mounted) return;
                                    setState(() => _isSaving = false);
                                    if (ctx.mounted) Navigator.of(ctx).pop();
                                    await _loadMethods();
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Карта привязана'),
                                        backgroundColor: Color(0xFF1EB74D),
                                      ),
                                    );
                                  } catch (e) {
                                    if (mounted) setState(() => _isSaving = false);
                                    if (ctx.mounted) setSheetState(() {});
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Ошибка привязки карты: $e'),
                                          backgroundColor: const Color(0xFFEB4244),
                                        ),
                                      );
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1EB74D),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _isSaving ? 'Привязка...' : 'Привязать карту',
                            style: const TextStyle(
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(authControllerProvider).user == null;
    final hasSbp = _methods.any((m) => m.isSbp);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Способ оплаты'),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xFF1EB74D)),
                    )
                  : RefreshIndicator(
                      color: const Color(0xFF1EB74D),
                      onRefresh: _loadMethods,
                      child: _methods.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(24, 120, 24, 24),
                                  child: Text(
                                    isGuest
                                        ? 'Войдите в аккаунт для управления способами оплаты.'
                                        : 'У вас пока нет привязанных способов оплаты.\nДобавьте банковскую карту или подключите СБП.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF61636B),
                                      fontSize: 15,
                                      fontFamily: 'Gilroy',
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(16),
                              itemCount: _methods.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final m = _methods[index];
                                final selected = m.isDefault;
                                return InkWell(
                                  onTap: () => _selectDefault(m),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: selected
                                          ? Border.all(color: const Color(0xFF1EB74D), width: 1.5)
                                          : null,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE8F8ED),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            m.isSbp
                                                ? Icons.qr_code_2_rounded
                                                : Icons.credit_card_rounded,
                                            color: const Color(0xFF1EB74D),
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                m.displayLabel,
                                                style: const TextStyle(
                                                  color: Color(0xFF0C0C0C),
                                                  fontSize: 15,
                                                  fontFamily: 'Gilroy',
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                m.isSbp
                                                    ? 'Мгновенная оплата без ввода карты'
                                                    : 'Действует до ${m.expiryMmYy ?? '--/--'}',
                                                style: const TextStyle(
                                                  color: Color(0xFF61636B),
                                                  fontSize: 13,
                                                  fontFamily: 'Gilroy',
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () => _deleteMethod(m),
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: Color(0xFF95969C),
                                            size: 20,
                                          ),
                                        ),
                                        Icon(
                                          selected
                                              ? Icons.radio_button_checked_rounded
                                              : Icons.radio_button_off_rounded,
                                          color: selected
                                              ? const Color(0xFF1EB74D)
                                              : const Color(0xFF95969C),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(top: BorderSide(color: Color(0xFFE4E5E6))),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!hasSbp) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: _connectSbp,
                        icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                        label: const Text(
                          'Подключить СБП',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1EB74D),
                          side: const BorderSide(color: Color(0xFF1EB74D)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _openAddCardSheet,
                      icon: const Icon(Icons.add_card_rounded, size: 20),
                      label: const Text(
                        'Добавить карту',
                        style: TextStyle(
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// 6. Частые вопросы (FAQ)
// ===========================================================================

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  static const List<({String q, String a})> _items = [
    (
      q: 'Как забронировать место в поездке?',
      a: 'Выберите маршрут на вкладке «Поездки», откройте подходящий рейс и нажмите «Забронировать место». После подтверждения водителем или при мгновенной записи станет доступна оплата комиссии и откроется чат.',
    ),
    (
      q: 'Как устроена комиссия сервиса и оплата поездки?',
      a: 'В приложении пассажир оплачивает только комиссию сервиса для подтверждения бронирования. Основную стоимость поездки вы передаёте водителю при посадке наличными или переводом.',
    ),
    (
      q: 'Что будет при частых отменах поездок?',
      a: 'Если пассажир или водитель отменяет 3 поездки подряд или за последние 30 дней, аккаунт может быть временно ограничен для защиты надёжности сервиса. Всегда отменяйте бронь заранее.',
    ),
    (
      q: 'Можно ли отправить посылку без пассажира?',
      a: 'Да! В деталях поездки нажмите «Отправить посылку», выберите размер отправления (S, M или L) и передайте посылку водителю на точке отправления.',
    ),
    (
      q: 'Как стать водителем и добавить автомобиль?',
      a: 'В разделе «Мой профиль» выберите «Перейти в режим водителя», затем добавьте транспортное средство, сделайте фото авто и свидетельства СТС с камеры или из галереи.',
    ),
    (
      q: 'Почему в профиле написано «5 звезд, нет отзывов»?',
      a: 'Все новые пользователи начинают с базового рейтинга 5.0 до получения первых оценок от попутчиков. После завершения поездок рейтинг формируется по реальным отзывам.',
    ),
    (
      q: 'Как связаться со службой поддержки?',
      a: 'Если возник спорный вопрос по поездке или оплате, воспользуйтесь разделом «Жалобы» в профиле или напишите нам через форму обращения — команда отвечает круглосуточно.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Частые вопросы'),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          14,
                        ),
                        iconColor: const Color(0xFF1EB74D),
                        collapsedIconColor: const Color(0xFF61636B),
                        title: Text(
                          item.q,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        children: [
                          Text(
                            item.a,
                            style: const TextStyle(
                              color: Color(0xFF61636B),
                              fontSize: 14,
                              fontFamily: 'Gilroy',
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// 7. О приложении + Пользовательское соглашение
// ===========================================================================

class AboutAppScreen extends ConsumerStatefulWidget {
  const AboutAppScreen({super.key});

  @override
  ConsumerState<AboutAppScreen> createState() => _AboutAppScreenState();
}

class _AboutAppScreenState extends ConsumerState<AboutAppScreen> {
  bool _checking = true;
  bool _online = false;
  String _serverDetail = 'Проверка подключения к серверу...';

  @override
  void initState() {
    super.initState();
    _checkHealth();
  }

  Future<void> _checkHealth() async {
    setState(() {
      _checking = true;
      _serverDetail = 'Проверка подключения к серверу...';
    });
    try {
      final resp = await ref.read(apiClientProvider).dio.get<dynamic>('/health');
      final data = resp.data;
      final db = data is Map ? (data['db']?.toString() ?? 'ok') : 'ok';
      if (!mounted) return;
      setState(() {
        _checking = false;
        _online = true;
        _serverDetail = 'Сервер и база данных онлайн (БД: $db)';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _online = false;
        _serverDetail = 'Нет ответа от сервера. Проверьте интернет.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'О приложении'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1EB74D),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Image.asset(
                            'assets/images/logo_pin.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.directions_car_rounded,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Путь',
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 22,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Версия 1.0.1 • Междугородние поездки и посылки',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF61636B),
                            fontSize: 14,
                            fontFamily: 'Gilroy',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _checking
                              ? Icons.sync_rounded
                              : (_online
                                  ? Icons.cloud_done_rounded
                                  : Icons.cloud_off_rounded),
                          color: _checking
                              ? const Color(0xFF61636B)
                              : (_online
                                  ? const Color(0xFF1EB74D)
                                  : const Color(0xFFEB4244)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _serverDetail,
                            style: const TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 14,
                              fontFamily: 'Gilroy',
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _checking ? null : _checkHealth,
                          child: const Text(
                            'Проверить',
                            style: TextStyle(
                              color: Color(0xFF1EB74D),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TermsOfUseScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.description_outlined,
                            color: Color(0xFF0C0C0C),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                              child: Text(
                                'Условия использования и конфиденциальность',
                                style: TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFF95969C),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
