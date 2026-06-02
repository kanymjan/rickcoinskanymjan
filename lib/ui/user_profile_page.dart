import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../components/pdf_viewer.dart';
import '../components/word_viewer.dart';
import 'chat_page.dart';

class UserProfilePage extends StatelessWidget {
  final String uid;
  final String nickname;
  final String avatar;

  const UserProfilePage({
    super.key,
    required this.uid,
    required this.nickname,
    required this.avatar,
  });

  static const _purple = Color(0xFF9B59B6);
  static const _purpleLight = Color(0xFFBB6BD9);
  static const _cardBg = Color(0xFF1E1E35);
  static const _darkBg = Color(0xFF13132A);
  static const _teal = Color(0xFF4ECDC4);

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: _darkBg,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('user_persons')
            .doc(uid)
            .snapshots(),
        builder: (context, userSnap) {
          final userData =
              (userSnap.data?.data() as Map<String, dynamic>?) ?? {};
          final realNickname =
              userData['nickname'] as String? ?? nickname;
          final realAvatar =
              userData['avatar'] as String? ?? avatar;
          final coins = userData['coins'] as int? ?? 0;

          return CustomScrollView(
            slivers: [
              // ── Header ──────────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: _purple,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_purple, _purpleLight],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          // Avatar
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: _buildAvatar(realAvatar, realNickname),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            realNickname,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Stats card ─────────────────────────────────────
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 24),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('scenarios')
                              .where('uid', isEqualTo: uid)
                              .snapshots(),
                          builder: (context, scenSnap) {
                            final scenCount =
                                scenSnap.data?.docs.length ?? 0;
                            return Row(
                              children: [
                                Expanded(
                                    child: _statItem(
                                  Icons.monetization_on_rounded,
                                  '$coins',
                                  'Ricoins',
                                  _purple,
                                )),
                                Container(
                                    width: 1,
                                    height: 50,
                                    color: Colors.white12),
                                Expanded(
                                    child: _statItem(
                                  Icons.description_rounded,
                                  '$scenCount',
                                  'Scenarios',
                                  _teal,
                                )),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Start Chat button ──────────────────────────────
                      if (uid != myUid)
                        ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatPage(
                                partnerUid: uid,
                                partnerNickname: realNickname,
                                partnerAvatar: realAvatar,
                              ),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _purple,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 4,
                          ),
                          icon: const Icon(Icons.chat_rounded,
                              color: Colors.white),
                          label: const Text(
                            "Start Chat",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),

                      const SizedBox(height: 24),

                      // ── Published Scenarios ────────────────────────────
                      const Text(
                        "Published Scenarios",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),

              // ── Scenarios list ─────────────────────────────────────────
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('scenarios')
                    .where('uid', isEqualTo: uid)
                    .snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData || snap.data!.docs.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: Center(
                          child: Text(
                            "Сценариев нет",
                            style: TextStyle(
                                color: Colors.white38, fontSize: 14),
                          ),
                        ),
                      ),
                    );
                  }

                  final myUidLocal =
                      FirebaseAuth.instance.currentUser?.uid ?? '';
                  final docs = snap.data!.docs;

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final data =
                            docs[index].data() as Map<String, dynamic>;
                        return _ScenarioItem(
                          data: data,
                          myUid: myUidLocal,
                          ownerUid: uid,
                        );
                      },
                      childCount: docs.length,
                    ),
                  );
                },
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvatar(String avatarUrl, String name) {
    if (avatarUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: avatarUrl,
        imageBuilder: (ctx, img) => CircleAvatar(
          radius: 50,
          backgroundImage: img,
        ),
        errorWidget: (ctx, url, err) => _defaultAvatar(name),
        placeholder: (ctx, url) => _defaultAvatar(name),
      );
    }
    return _defaultAvatar(name);
  }

  Widget _defaultAvatar(String name) {
    return CircleAvatar(
      radius: 50,
      backgroundColor: Colors.white.withValues(alpha: 0.2),
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 36,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _statItem(
      IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white38, fontSize: 12),
        ),
      ],
    );
  }
}

// ── Scenario item card ────────────────────────────────────────────────────────
class _ScenarioItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final String myUid;
  final String ownerUid;

  static const _cardBg = Color(0xFF1E1E35);
  static const _purple = Color(0xFF9B59B6);
  static const _teal = Color(0xFF4ECDC4);
  static const _accent = Color(0xFFE94560);

  const _ScenarioItem({
    required this.data,
    required this.myUid,
    required this.ownerUid,
  });

  bool get isMine => ownerUid == myUid;
  bool get isBought =>
      List<String>.from(data['buyers'] ?? []).contains(myUid);
  bool get canOpen => isMine || isBought;
  bool get isPdf => (data['fileType'] ?? '') == 'pdf';

  @override
  Widget build(BuildContext context) {
    final title = data['title'] as String? ?? 'Без названия';
    final desc = data['description'] as String? ?? '';
    final price = data['price'] as int? ?? 0;
    final url = data['downloadUrl'] as String? ?? '';
    final fileName = data['fileName'] as String? ?? title;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMine
              ? _purple.withValues(alpha: 0.4)
              : isBought
                  ? _teal.withValues(alpha: 0.4)
                  : Colors.white10,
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isMine)
                      _badge("Your Scenario", _purple)
                    else if (isBought)
                      _badge("Owned", _teal),
                  ],
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    desc,
                    style:
                        const TextStyle(color: Colors.white38, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.monetization_on_rounded,
                        color: _purple, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      price == 0 ? "Бесплатно" : "$price RC",
                      style: const TextStyle(
                          color: _purple,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    canOpen
                        ? _actionBtn(
                            "Open",
                            isMine ? _purple : _teal,
                            () => _open(context, url, fileName),
                          )
                        : _actionBtn(
                            "Buy Now",
                            _purple,
                            price == 0
                                ? () => _open(context, url, fileName)
                                : () => _buy(context, price, url, fileName),
                          ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.bold)),
      );

  Widget _actionBtn(String label, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12),
          ),
        ),
      );

  void _open(BuildContext context, String url, String fileName) {
    if (url.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isPdf
            ? PDFViewScreen(
                url: url, title: fileName, authorId: ownerUid)
            : WordReadingPage(
                url: url, title: fileName, authorId: ownerUid),
      ),
    );
  }

  void _buy(
      BuildContext context, int price, String url, String fileName) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            "Перейдите на вкладку Сценарии в Рынке для покупки"),
        backgroundColor: Color(0xFF9B59B6),
      ),
    );
  }
}
