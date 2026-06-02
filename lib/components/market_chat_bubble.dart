import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../components/pdf_viewer.dart';
import '../components/word_viewer.dart';
import '../ui/two_person_trade_page.dart';

class MarketChatBubble extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String uid;

  const MarketChatBubble({
    super.key,
    required this.userData,
    required this.uid,
  });

  static const _accent = Color(0xFFE94560);
  static const _cardBg = Color(0xFF16213E);
  static const _purple = Color(0xFF9B59B6);
  static const _teal = Color(0xFF4ECDC4);

  Widget _buildUserAvatar(String? avatarUrl) {
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: avatarUrl,
        imageBuilder: (context, img) => CircleAvatar(
          radius: 35,
          backgroundImage: img,
          backgroundColor: const Color(0xFF2A2A3E),
        ),
        placeholder: (context, url) => const CircleAvatar(
          radius: 35,
          backgroundColor: Color(0xFF2A2A3E),
          child: CircularProgressIndicator(strokeWidth: 2, color: _accent),
        ),
        errorWidget: (context, url, error) => const CircleAvatar(
          radius: 35,
          backgroundColor: Color(0xFF2A2A3E),
          child: Icon(Icons.person_rounded, color: Colors.white54, size: 36),
        ),
      );
    }
    return const CircleAvatar(
      radius: 35,
      backgroundColor: Color(0xFF2A2A3E),
      child: Icon(Icons.person_rounded, color: Colors.white54, size: 36),
    );
  }

  void _showBuyDocSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BuyDocSheet(
        sellerUid: uid,
        sellerNickname: userData['nickname'] ?? 'User',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";
    final bool showAlarm =
        (userData['targetPartnerId'] == currentUserId) &&
            ((userData['individualSell'] ?? 0) > 0 ||
                (userData['indivudualBuy'] ?? 0) > 0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16213E), Color(0xFF1A1A2E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: showAlarm
              ? _accent
              : const Color(0xFFFF6B9D).withValues(alpha: 0.3),
          width: showAlarm ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: showAlarm
                ? _accent.withValues(alpha: 0.3)
                : const Color(0xFFFF6B9D).withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: avatar + info + alarm
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TwoPersonTradePage(
                  uid: uid,
                  nickname: userData['nickname'] ?? 'Пользователь',
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _accent, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withValues(alpha: 0.4),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: _buildUserAvatar(userData['avatar']),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userData['nickname'] ?? 'User',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "${userData['message'] ?? ''}",
                        style: const TextStyle(
                          color: Color(0xFFFF6B9D),
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _chip(
                            "Balance: ${userData['coins'] ?? 0} RC",
                            const LinearGradient(
                                colors: [_accent, Color(0xFFFF6B9D)]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.sell_rounded,
                              color: _teal, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            "For sale: ${userData['sales'] ?? 0}",
                            style: const TextStyle(
                                color: _teal,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.shopping_cart_rounded,
                              color: Color(0xFFFFA07A), size: 13),
                          const SizedBox(width: 4),
                          Text(
                            "Buy: ${userData['buying'] ?? 0}",
                            style: const TextStyle(
                                color: Color(0xFFFFA07A),
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (showAlarm)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _accent.withValues(alpha: 0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.notifications_active_rounded,
                        color: Colors.white, size: 22),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Buy Doc button
          GestureDetector(
            onTap: () => _showBuyDocSheet(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_purple, Color(0xFFBB6BD9)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.description_rounded,
                      color: Colors.white, size: 16),
                  SizedBox(width: 8),
                  Text(
                    "Buy Doc",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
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

  Widget _chip(String text, Gradient gradient) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }
}

// ── Buy Doc Bottom Sheet ──────────────────────────────────────────────────────
class _BuyDocSheet extends StatelessWidget {
  final String sellerUid;
  final String sellerNickname;

  const _BuyDocSheet({
    required this.sellerUid,
    required this.sellerNickname,
  });

  static const _darkBg = Color(0xFF1A1A2E);
  static const _cardBg = Color(0xFF16213E);
  static const _accent = Color(0xFFE94560);
  static const _purple = Color(0xFF9B59B6);
  static const _teal = Color(0xFF4ECDC4);

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      builder: (ctx, scrollController) => Container(
        decoration: const BoxDecoration(
          color: _darkBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.description_rounded, color: _purple),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "$sellerNickname's Documents",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white12, height: 1),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('scenarios')
                    .where('uid', isEqualTo: sellerUid)
                    .snapshots(),
                builder: (ctx, snap) {
                  if (!snap.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: _purple),
                    );
                  }
                  final docs = snap.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.description_outlined,
                              color: Colors.white24, size: 50),
                          SizedBox(height: 12),
                          Text(
                            "У этого пользователя нет документов",
                            style: TextStyle(color: Colors.white38, fontSize: 14),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    itemBuilder: (ctx, i) {
                      final data = docs[i].data() as Map<String, dynamic>;
                      final docId = docs[i].id;
                      final buyers = List<String>.from(data['buyers'] ?? []);
                      final alreadyBought = buyers.contains(myUid);
                      final isMine = sellerUid == myUid;
                      final isPdf = (data['fileType'] ?? '') == 'pdf';
                      final price = data['price'] as int? ?? 0;
                      final title = data['title'] as String? ?? 'Документ';
                      final url = data['downloadUrl'] as String? ?? '';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: alreadyBought || isMine
                                ? _teal.withValues(alpha: 0.4)
                                : Colors.white12,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: isPdf
                                    ? _accent.withValues(alpha: 0.15)
                                    : _purple.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isPdf
                                    ? Icons.picture_as_pdf_rounded
                                    : Icons.description_rounded,
                                color: isPdf ? _accent : _purple,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.monetization_on_rounded,
                                          color: _purple, size: 13),
                                      const SizedBox(width: 4),
                                      Text(
                                        price == 0 ? "Free" : "$price RC",
                                        style: const TextStyle(
                                            color: _purple,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Button
                            if (isMine || alreadyBought || price == 0)
                              _actionBtn(
                                "Open",
                                _teal,
                                () => _openDoc(context, url, title, isPdf),
                              )
                            else
                              _actionBtn(
                                "Buy",
                                _purple,
                                () => _confirmBuy(
                                    context, docId, title, price, url, myUid, isPdf),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(String label, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13),
          ),
        ),
      );

  void _openDoc(BuildContext context, String url, String title, bool isPdf) {
    if (url.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isPdf
            ? PDFViewScreen(url: url, title: title, authorId: sellerUid)
            : WordReadingPage(url: url, title: title, authorId: sellerUid),
      ),
    );
  }

  void _confirmBuy(BuildContext context, String docId, String title, int price,
      String url, String myUid, bool isPdf) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Купить документ?",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: Colors.white70, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.monetization_on_rounded, color: _purple, size: 18),
              const SizedBox(width: 6),
              Text("Цена: $price RiCoins",
                  style: const TextStyle(color: _purple, fontSize: 14)),
            ]),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Отмена",
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _purple,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await _executeBuy(context, docId, price, url, myUid, isPdf, title);
            },
            child: const Text("Купить",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _executeBuy(BuildContext context, String docId, int price,
      String url, String myUid, bool isPdf, String title) async {
    try {
      final db = FirebaseFirestore.instance;
      final buyerRef = db.collection('user_persons').doc(myUid);
      final sellerRef = db.collection('user_persons').doc(sellerUid);
      final docRef = db.collection('scenarios').doc(docId);

      await db.runTransaction((tx) async {
        final buyerSnap = await tx.get(buyerRef);
        final sellerSnap = await tx.get(sellerRef);
        final buyerCoins = (buyerSnap.data()?['coins'] as int?) ?? 0;
        final sellerCoins = (sellerSnap.data()?['coins'] as int?) ?? 0;

        if (buyerCoins < price) throw Exception("Недостаточно RiCoins");

        tx.update(buyerRef, {'coins': buyerCoins - price});
        tx.update(sellerRef, {'coins': sellerCoins + price});
        tx.update(docRef, {
          'buyers': FieldValue.arrayUnion([myUid]),
        });
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Документ куплен! Открываем..."),
            backgroundColor: _teal,
          ),
        );
        // Open via in-app viewer (same as cabinet)
        _openDoc(context, url, title, isPdf);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Ошибка: ${e.toString()}"),
            backgroundColor: _accent,
          ),
        );
      }
    }
  }
}
