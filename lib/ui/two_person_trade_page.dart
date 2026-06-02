import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../services/two_chat_page_service.dart';

class TwoPersonTradePage extends StatefulWidget {
  final String nickname;
  final String uid;

  const TwoPersonTradePage({
    super.key,
    required this.nickname,
    required this.uid,
  });

  @override
  State<TwoPersonTradePage> createState() => _TwoPersonTradePageState();
}

class _TwoPersonTradePageState extends State<TwoPersonTradePage> {
  final _sellController = TextEditingController();
  final _buyController = TextEditingController();
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();
  final _chatService = TwoChatService();

  int _mySellOffer = 0;
  int _myBuyOffer = 0;

  static const _darkBg = Color(0xFF0F0F1E);
  static const _cardBg = Color(0xFF16213E);
  static const _accent = Color(0xFFE94560);
  static const _teal = Color(0xFF4ECDC4);
  static const _purple = Color(0xFF9B59B6);

  final String _myUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void dispose() {
    _sellController.dispose();
    _buyController.dispose();
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendOffer() async {
    final userProvider = context.read<UserProvider>();
    await userProvider.updateIndividualOffer(
      _mySellOffer,
      _myBuyOffer,
      widget.uid,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Предложение отправлено!"),
          backgroundColor: _teal,
        ),
      );
    }
  }

  Future<void> _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    _msgController.clear();
    await _chatService.sendMessage(widget.uid, text);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkBg,
      appBar: AppBar(
        backgroundColor: _cardBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('user_persons')
                  .doc(widget.uid)
                  .snapshots(),
              builder: (ctx, snap) {
                final avatar =
                    (snap.data?.data() as Map?)?['avatar'] as String? ?? '';
                if (avatar.isNotEmpty) {
                  return CachedNetworkImage(
                    imageUrl: avatar,
                    imageBuilder: (c, img) => CircleAvatar(
                        radius: 16, backgroundImage: img),
                    errorWidget: (c, u, e) => _defaultAvatar(),
                    placeholder: (c, u) => _defaultAvatar(),
                  );
                }
                return _defaultAvatar();
              },
            ),
            const SizedBox(width: 10),
            Text(
              widget.nickname,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── My sell offer ───────────────────────────────────────
                  _tradeCard(
                    label: "I want to sell:",
                    icon: Icons.sell_rounded,
                    color: _teal,
                    controller: _sellController,
                    onChanged: (v) =>
                        setState(() => _mySellOffer = int.tryParse(v) ?? 0),
                    buttonLabel: "Send Sell Offer",
                  ),
                  const SizedBox(height: 12),

                  // ── My buy offer ────────────────────────────────────────
                  _tradeCard(
                    label: "I want to buy:",
                    icon: Icons.shopping_cart_rounded,
                    color: _accent,
                    controller: _buyController,
                    onChanged: (v) =>
                        setState(() => _myBuyOffer = int.tryParse(v) ?? 0),
                    buttonLabel: "Send Buy Offer",
                  ),
                  const SizedBox(height: 16),

                  // Send button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ElevatedButton.icon(
                      onPressed: _sendOffer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _purple,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 18),
                      label: const Text(
                        "Отправить предложение",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Partner's offers ────────────────────────────────────
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('user_persons')
                        .doc(widget.uid)
                        .snapshots(),
                    builder: (ctx, snap) {
                      if (!snap.hasData) return const SizedBox();
                      final d =
                          snap.data!.data() as Map<String, dynamic>? ?? {};
                      final targetsMe = d['targetPartnerId'] == _myUid;
                      final sell = d['individualSell'] as int? ?? 0;
                      final buy = d['indivudualBuy'] as int? ?? 0;

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: targetsMe && (sell > 0 || buy > 0)
                                ? _teal.withValues(alpha: 0.5)
                                : Colors.white12,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${widget.nickname}'s Offers",
                              style: const TextStyle(
                                color: _teal,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (!targetsMe || (sell == 0 && buy == 0))
                              const Text(
                                "Нет активных предложений для вас",
                                style: TextStyle(
                                    color: Colors.white38, fontSize: 13),
                              )
                            else ...[
                              if (sell > 0)
                                _offerRow(
                                    Icons.sell_rounded, "Хочет продать: $sell RC", _teal),
                              if (buy > 0)
                                _offerRow(Icons.shopping_cart_rounded,
                                    "Хочет купить: $buy RC", _accent),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // ── Chat label ──────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Icon(Icons.chat_rounded,
                            color: _teal, size: 18),
                        const SizedBox(width: 8),
                        const Text(
                          "Chat",
                          style: TextStyle(
                            color: _teal,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // ── Chat messages ───────────────────────────────────────
                  SizedBox(
                    height: 260,
                    child: StreamBuilder<QuerySnapshot>(
                      stream: _chatService.getMessages(_myUid, widget.uid),
                      builder: (ctx, snap) {
                        if (!snap.hasData || snap.data!.docs.isEmpty) {
                          return const Center(
                            child: Text(
                              "Нет сообщений. Начните общение!",
                              style: TextStyle(
                                  color: Colors.white24, fontSize: 13),
                            ),
                          );
                        }
                        final docs = snap.data!.docs;
                        WidgetsBinding.instance.addPostFrameCallback(
                            (_) => _scrollToBottom());
                        return ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          itemCount: docs.length,
                          itemBuilder: (c, i) {
                            final d = docs[i].data() as Map<String, dynamic>;
                            final isMine = d['senderID'] == _myUid;
                            final ts = d['timestamp'] as Timestamp?;
                            final time = ts != null
                                ? '${ts.toDate().hour.toString().padLeft(2, '0')}:${ts.toDate().minute.toString().padLeft(2, '0')}'
                                : '';
                            return _ChatBubble(
                              text: d['message'] ?? '',
                              time: time,
                              isMine: isMine,
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // ── Message input ─────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF16213E),
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: _darkBg,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: TextField(
                        controller: _msgController,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14),
                        onSubmitted: (_) => _sendMessage(),
                        decoration: const InputDecoration(
                          hintText: "Type a message...",
                          hintStyle:
                              TextStyle(color: Colors.white24, fontSize: 14),
                          border: InputBorder.none,
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_accent, Color(0xFFFF6B9D)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 20),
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

  Widget _tradeCard({
    required String label,
    required IconData icon,
    required Color color,
    required TextEditingController controller,
    required Function(String) onChanged,
    required String buttonLabel,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: _darkBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white12),
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: "0 coins",
                hintStyle:
                    TextStyle(color: Colors.white24, fontSize: 16),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _offerRow(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _defaultAvatar() => CircleAvatar(
        radius: 16,
        backgroundColor: _accent.withValues(alpha: 0.3),
        child: Text(
          widget.nickname.isNotEmpty
              ? widget.nickname[0].toUpperCase()
              : '?',
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13),
        ),
      );
}

class _ChatBubble extends StatelessWidget {
  final String text;
  final String time;
  final bool isMine;

  const _ChatBubble(
      {required this.text, required this.time, required this.isMine});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          top: 3,
          bottom: 3,
          left: isMine ? 50 : 0,
          right: isMine ? 0 : 50,
        ),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          gradient: isMine
              ? const LinearGradient(
                  colors: [Color(0xFFE94560), Color(0xFFFF6B9D)],
                )
              : null,
          color: isMine ? null : const Color(0xFF1E1E35),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMine ? 16 : 4),
            bottomRight: Radius.circular(isMine ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: isMine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Text(text,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
            const SizedBox(height: 2),
            Text(
              time,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
