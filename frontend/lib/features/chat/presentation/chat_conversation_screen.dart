import 'package:flutter/material.dart';

class ChatMessageItem {
  final String id;
  final String text;
  final String timeLabel;
  final bool isMe;

  const ChatMessageItem({
    required this.id,
    required this.text,
    required this.timeLabel,
    required this.isMe,
  });
}

/// Screen: Individual Chat Conversation (Driver <-> Passenger)
/// Styled strictly with app design tokens (#F1F2F3 bg, #1EB74D outgoing bubbles,
/// white incoming bubbles, radius 12, Gilroy typography).
class ChatConversationScreen extends StatefulWidget {
  final String peerName;
  final String peerRoleLabel;
  final String routeSummary;
  final bool isTripCompleted;
  final List<ChatMessageItem> initialMessages;

  const ChatConversationScreen({
    super.key,
    required this.peerName,
    this.peerRoleLabel = 'Водитель',
    this.routeSummary = '',
    this.isTripCompleted = false,
    this.initialMessages = const [],
  });

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  late final List<ChatMessageItem> _messages;
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _messages = List.of(widget.initialMessages);
    _inputController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty || widget.isTripCompleted) return;
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');

    setState(() {
      _messages.add(
        ChatMessageItem(
          id: 'msg_${now.millisecondsSinceEpoch}',
          text: text,
          timeLabel: '$hh:$mm',
          isMe: true,
        ),
      );
      _inputController.clear();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final canSend =
        _inputController.text.trim().isNotEmpty && !widget.isTripCompleted;

    return PopScope<List<ChatMessageItem>>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_messages);
        }
      },
      child: Scaffold(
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
                    onTap: () => Navigator.of(context).pop(_messages),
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
                  const SizedBox(width: 10),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F8ED),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.peerName.isNotEmpty
                          ? widget.peerName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Color(0xFF1EB74D),
                        fontSize: 16,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.peerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 16,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        Text(
                          widget.peerRoleLabel,
                          style: const TextStyle(
                            color: Color(0x7F0C0C0C),
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Route banner
            if (widget.routeSummary.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.route_rounded,
                      size: 16,
                      color: Color(0xFF1EB74D),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.routeSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Messages list
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, index) => _buildBubble(_messages[index]),
              ),
            ),

            // Composer bar
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + bottomInset),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE4E5E6), width: 1),
                ),
              ),
              child: widget.isTripCompleted
                  ? const Text(
                      'Чат недоступен для завершённых поездок',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0x7F0C0C0C),
                        fontSize: 13,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w400,
                      ),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F2F3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: _inputController,
                              minLines: 1,
                              maxLines: 4,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _sendMessage(),
                              cursorColor: const Color(0xFF1EB74D),
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Сообщение...',
                                hintStyle: TextStyle(
                                  color: Color(0xFF95969C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: canSend ? _sendMessage : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: canSend
                                  ? const Color(0xFF1EB74D)
                                  : const Color(0xFFE4E5E6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.send_rounded,
                              size: 20,
                              color: canSend
                                  ? Colors.white
                                  : const Color(0xFF95969C),
                            ),
                          ),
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

  Widget _buildBubble(ChatMessageItem msg) {
    final isMe = msg.isMe;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF1EB74D) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(isMe ? 12 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              msg.text,
              style: TextStyle(
                color: isMe ? Colors.white : const Color(0xFF0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              msg.timeLabel,
              style: TextStyle(
                color: isMe
                    ? Colors.white.withValues(alpha: 0.75)
                    : const Color(0x7F0C0C0C),
                fontSize: 11,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
