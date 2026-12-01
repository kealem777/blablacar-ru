import 'package:flutter/material.dart';
import 'chat_conversation_screen.dart';

class ChatThreadItem {
  final String id;
  final String peerName;
  final String peerRoleLabel; // 'Водитель' / 'Пассажир'
  final String routeSummary;
  final String lastMessage;
  final String timeLabel;
  final int unreadCount;
  final bool isTripCompleted;
  final List<ChatMessageItem> messages;

  const ChatThreadItem({
    required this.id,
    required this.peerName,
    required this.peerRoleLabel,
    required this.routeSummary,
    required this.lastMessage,
    required this.timeLabel,
    this.unreadCount = 0,
    this.isTripCompleted = false,
    this.messages = const [],
  });

  static final List<ChatThreadItem> mockThreads = [
    ChatThreadItem(
      id: 'chat_1',
      peerName: 'Виктор О.',
      peerRoleLabel: 'Водитель',
      routeSummary: 'Улица Солнечная, дом 1 → Улица Лунная, дом 2',
      lastMessage: 'Здравствуйте! Подъеду к остановке за 5 минут.',
      timeLabel: '14:20',
      unreadCount: 1,
      messages: [
        const ChatMessageItem(
          id: 'm1',
          text: 'Добрый день! Подскажите, багажник свободен для чемодана?',
          timeLabel: '14:12',
          isMe: true,
        ),
        const ChatMessageItem(
          id: 'm2',
          text: 'Здравствуйте! Да, места хватит. Подъеду к остановке за 5 минут.',
          timeLabel: '14:20',
          isMe: false,
        ),
      ],
    ),
    ChatThreadItem(
      id: 'chat_2',
      peerName: 'Мария К.',
      peerRoleLabel: 'Пассажир',
      routeSummary: 'Улица Берёзовая, дом 10 → Улица Тихая, дом 7',
      lastMessage: 'Посылку передала, спасибо!',
      timeLabel: 'Вчера',
      unreadCount: 0,
      messages: [
        const ChatMessageItem(
          id: 'm3',
          text: 'Здравствуйте, я уже на месте у входа.',
          timeLabel: '18:05',
          isMe: false,
        ),
        const ChatMessageItem(
          id: 'm4',
          text: 'Отлично, уже выхожу к вам.',
          timeLabel: '18:06',
          isMe: true,
        ),
        const ChatMessageItem(
          id: 'm5',
          text: 'Посылку передала, спасибо!',
          timeLabel: '18:15',
          isMe: false,
        ),
      ],
    ),
  ];
}

/// Tab: "Чаты" (Clean chat list matching app design tokens:
/// #F1F2F3 background, white radius-12 cards, #1EB74D accent, Gilroy typography).
class ChatsListScreen extends StatefulWidget {
  final List<ChatThreadItem> initialThreads;

  const ChatsListScreen({
    super.key,
    List<ChatThreadItem>? initialThreads,
  }) : initialThreads = initialThreads ?? const [];

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
  late List<ChatThreadItem> _threads;

  @override
  void initState() {
    super.initState();
    _threads = widget.initialThreads.isNotEmpty
        ? List.of(widget.initialThreads)
        : List.of(ChatThreadItem.mockThreads);
  }

  Future<void> _openThread(ChatThreadItem thread) async {
    final updatedMessages = await Navigator.of(context).push<List<ChatMessageItem>>(
      MaterialPageRoute(
        builder: (_) => ChatConversationScreen(
          peerName: thread.peerName,
          peerRoleLabel: thread.peerRoleLabel,
          routeSummary: thread.routeSummary,
          isTripCompleted: thread.isTripCompleted,
          initialMessages: thread.messages,
        ),
      ),
    );

    if (!mounted) return;
    setState(() {
      final msgs = updatedMessages ?? thread.messages;
      final idx = _threads.indexWhere((t) => t.id == thread.id);
      if (idx == -1) return;
      _threads[idx] = ChatThreadItem(
        id: thread.id,
        peerName: thread.peerName,
        peerRoleLabel: thread.peerRoleLabel,
        routeSummary: thread.routeSummary,
        lastMessage: msgs.isNotEmpty ? msgs.last.text : thread.lastMessage,
        timeLabel: msgs.isNotEmpty ? msgs.last.timeLabel : thread.timeLabel,
        unreadCount: 0,
        isTripCompleted: thread.isTripCompleted,
        messages: msgs,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Per Spec 6: Chat is available only for non-completed trips
    final activeThreads =
        _threads.where((t) => !t.isTripCompleted).toList(growable: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header: "Чаты"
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
                'Чаты',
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

            Expanded(
              child: activeThreads.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(0, 12, 0, 100),
                      itemCount: activeThreads.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) =>
                          _buildThreadCard(activeThreads[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 56,
              color: Color(0xFF95969C),
            ),
            SizedBox(height: 12),
            Text(
              'Пока нет активных чатов',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 17,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.29,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Чаты с водителями и пассажирами появятся после подтверждения бронирования',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThreadCard(ChatThreadItem thread) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => _openThread(thread),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar 48x48
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F8ED),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  thread.peerName.isNotEmpty
                      ? thread.peerName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Color(0xFF1EB74D),
                    fontSize: 18,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            thread.peerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.33,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          thread.timeLabel,
                          style: const TextStyle(
                            color: Color(0x7F0C0C0C),
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      thread.routeSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1EB74D),
                        fontSize: 12,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            thread.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0x7F0C0C0C),
                              fontSize: 13,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w400,
                              height: 1.38,
                            ),
                          ),
                        ),
                        if (thread.unreadCount > 0) ...[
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
                              '${thread.unreadCount}',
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
