import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/trip_model.dart';
import '../../../core/providers/app_providers.dart';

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

class _SavedRouteItem {
  final String id;
  final String title;
  final String from;
  final String to;

  const _SavedRouteItem({
    required this.id,
    required this.title,
    required this.from,
    required this.to,
  });
}

class SavedRoutesScreen extends StatefulWidget {
  const SavedRoutesScreen({super.key});

  @override
  State<SavedRoutesScreen> createState() => _SavedRoutesScreenState();
}

class _SavedRoutesScreenState extends State<SavedRoutesScreen> {
  final List<_SavedRouteItem> _routes = [
    const _SavedRouteItem(
      id: '1',
      title: 'Выходные в Питере',
      from: 'Москва',
      to: 'Санкт-Петербург',
    ),
    const _SavedRouteItem(
      id: '2',
      title: 'Поездка в Казань',
      from: 'Москва',
      to: 'Казань',
    ),
  ];

  void _openAddRouteSheet() {
    final titleCtrl = TextEditingController();
    final fromCtrl = TextEditingController();
    final toCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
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
                      onPressed: () {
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
                        setState(() {
                          _routes.insert(
                            0,
                            _SavedRouteItem(
                              id: DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString(),
                              title: title,
                              from: from,
                              to: to,
                            ),
                          );
                        });
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Маршрут сохранён'),
                            backgroundColor: Color(0xFF1EB74D),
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
                        'Сохранить маршрут',
                        style: TextStyle(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Сохраненные маршруты'),
            Expanded(
              child: _routes.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Пока нет сохранённых маршрутов.\nДобавьте частые направления для быстрого поиска.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF61636B),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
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
                                      '${item.from} → ${item.to}',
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
                                onPressed: () {
                                  setState(() => _routes.removeAt(index));
                                },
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

class _ComplaintItem {
  final String category;
  final String text;
  final String status;
  final String date;

  const _ComplaintItem({
    required this.category,
    required this.text,
    required this.status,
    required this.date,
  });
}

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final List<_ComplaintItem> _complaints = [
    const _ComplaintItem(
      category: 'Опоздание на посадку',
      text: 'Водитель задержался на 25 минут без предупреждения в чате.',
      status: 'Решено',
      date: '12 мая',
    ),
  ];

  void _openCreateComplaintSheet() {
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
                          onPressed: () {
                            final body = textCtrl.text.trim();
                            if (body.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Опишите причину жалобы'),
                                  backgroundColor: Color(0xFFEB4244),
                                ),
                              );
                              return;
                            }
                            setState(() {
                              _complaints.insert(
                                0,
                                _ComplaintItem(
                                  category: selectedCategory,
                                  text: body,
                                  status: 'На рассмотрении',
                                  date: 'Сегодня',
                                ),
                              );
                            });
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Обращение отправлено в поддержку'),
                                backgroundColor: Color(0xFF1EB74D),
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
                            'Отправить жалобу',
                            style: TextStyle(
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
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Жалобы'),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _complaints.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = _complaints[index];
                  final isResolved = item.status == 'Решено';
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
                                item.status,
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
                          item.text,
                          style: const TextStyle(
                            color: Color(0xFF61636B),
                            fontSize: 14,
                            fontFamily: 'Gilroy',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.date,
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

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen> {
  bool _pushAll = true;
  bool _bookings = true;
  bool _chat = true;
  bool _payments = true;
  bool _promo = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Уведомления'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSwitchTile(
                    title: 'Push-уведомления',
                    subtitle: 'Включить оповещения на устройстве',
                    value: _pushAll,
                    onChanged: (v) => setState(() => _pushAll = v),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchTile(
                    title: 'Новые бронирования и статусы',
                    subtitle: 'Подтверждение, отмена и напоминания о выезде',
                    value: _bookings,
                    onChanged: (v) => setState(() => _bookings = v),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchTile(
                    title: 'Сообщения в чате',
                    subtitle: 'Новые сообщения от водителей и пассажиров',
                    value: _chat,
                    onChanged: (v) => setState(() => _chat = v),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchTile(
                    title: 'Статус оплаты и чеки',
                    subtitle: 'Уведомления об оплате комиссии',
                    value: _payments,
                    onChanged: (v) => setState(() => _payments = v),
                  ),
                  const SizedBox(height: 10),
                  _buildSwitchTile(
                    title: 'Новости и акции',
                    subtitle: 'Скидки на комиссию и обновления сервиса',
                    value: _promo,
                    onChanged: (v) => setState(() => _promo = v),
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

class _PaymentMethodItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;

  const _PaymentMethodItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  String _selectedId = 'mir_4276';
  final List<_PaymentMethodItem> _methods = [
    const _PaymentMethodItem(
      id: 'mir_4276',
      title: 'Мир •••• 4276',
      subtitle: 'Основная банковская карта',
      icon: Icons.credit_card_rounded,
    ),
    const _PaymentMethodItem(
      id: 'sbp',
      title: 'СБП (Система быстрых платежей)',
      subtitle: 'Мгновенная оплата без ввода карты',
      icon: Icons.qr_code_2_rounded,
    ),
  ];

  void _openAddCardSheet() {
    final numberCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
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
                      onPressed: () {
                        final digits = numberCtrl.text.trim();
                        final expiry = expiryCtrl.text.trim();
                        if (digits.length < 16 || !expiry.contains('/')) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Введите 16 цифр карты и срок ММ/ГГ'),
                              backgroundColor: Color(0xFFEB4244),
                            ),
                          );
                          return;
                        }
                        final last4 = digits.substring(digits.length - 4);
                        final id = 'card_$last4';
                        setState(() {
                          _methods.insert(
                            0,
                            _PaymentMethodItem(
                              id: id,
                              title: 'Карта •••• $last4',
                              subtitle: 'Действует до $expiry',
                              icon: Icons.credit_card_rounded,
                            ),
                          );
                          _selectedId = id;
                        });
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Карта привязана'),
                            backgroundColor: Color(0xFF1EB74D),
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
                        'Привязать карту',
                        style: TextStyle(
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Способ оплаты'),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _methods.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final m = _methods[index];
                  final selected = m.id == _selectedId;
                  return InkWell(
                    onTap: () => setState(() => _selectedId = m.id),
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
                              m.icon,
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
                                  m.title,
                                  style: const TextStyle(
                                    color: Color(0xFF0C0C0C),
                                    fontSize: 15,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  m.subtitle,
                                  style: const TextStyle(
                                    color: Color(0xFF61636B),
                                    fontSize: 13,
                                    fontFamily: 'Gilroy',
                                  ),
                                ),
                              ],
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
                              'Пользовательское соглашение и конфиденциальность',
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

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            const _SubScreenHeader(title: 'Соглашение'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Сервис «Путь» помогает попутчикам находить совместные междугородние поездки и передавать посылки.\n\n'
                    '1. Персональные данные (имя, номер телефона, фото профиля и данные автомобиля) используются исключительно для организации поездок и связи между водителем и пассажиром.\n\n'
                    '2. Оплата комиссии подтверждает бронирование места и открывает прямую связь с водителем.\n\n'
                    '3. Водители обязаны предоставлять достоверную информацию об автомобиле и СТС и соблюдать правила дорожного движения.',
                    style: TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 14,
                      fontFamily: 'Gilroy',
                      height: 1.5,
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
