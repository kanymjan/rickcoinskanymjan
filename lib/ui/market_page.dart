import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ricoins/components/market_chat_bubble.dart';
import 'package:ricoins/components/top_bar_widget.dart';

class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  static const _darkBg = Color(0xFF1A1A2E);
  static const _cardBg = Color(0xFF16213E);
  static const _accent = Color(0xFFE94560);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_darkBg, _cardBg, Color(0xFF0F3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 18),
              // Title
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_accent, Color(0xFFFF6B9D)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withValues(alpha: 0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Text(
                  "RiCoins Market",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              TopBarWidget(showLogoutButton: false),
              const SizedBox(height: 8),

              // Users list
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("user_persons")
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      final isPermission = snapshot.error
                          .toString()
                          .contains('permission');
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isPermission
                                    ? Icons.lock_rounded
                                    : Icons.error_rounded,
                                color: _accent,
                                size: 48,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isPermission
                                    ? "Нет доступа. Обновите правила Firestore:\nallow read: if request.auth != null;"
                                    : "Ошибка: ${snapshot.error}",
                                style: const TextStyle(
                                    color: Colors.white60, fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(color: _accent),
                      );
                    }
                    final currentUid =
                        FirebaseAuth.instance.currentUser?.uid ?? "";
                    final otherUsers = snapshot.data!.docs
                        .where((doc) => doc.id != currentUid)
                        .toList();

                    if (otherUsers.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.people_outline_rounded,
                                color: Colors.white24, size: 60),
                            SizedBox(height: 12),
                            Text(
                              "Других пользователей нет.\nЗарегистрируйте другие аккаунты.",
                              style: TextStyle(
                                  color: Colors.white38, fontSize: 14),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: otherUsers.length,
                      itemBuilder: (context, index) {
                        final userData =
                            otherUsers[index].data() as Map<String, dynamic>;
                        final docId = otherUsers[index].id;
                        return MarketChatBubble(
                            userData: userData, uid: docId);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
