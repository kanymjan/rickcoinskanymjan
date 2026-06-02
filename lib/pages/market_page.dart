import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../components/market_chat_bubble.dart';
import '../components/rikkoins_sales_bay.dart';
import '../components/top_bar_widget.dart';
import '../components/message_create_widget.dart';

class MarketPageLegacy extends StatefulWidget {
  const MarketPageLegacy({super.key});

  @override
  State<MarketPageLegacy> createState() => _MarketPageLegacyState();
}

class _MarketPageLegacyState extends State<MarketPageLegacy> {
  bool isSaleBuyCardShown = false;
  bool isMessageCardShown = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 18),
              const Text(
                "RiCoins Market",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              TopBarWidget(showLogoutButton: false),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Торги: ", style: TextStyle(color: Colors.white70)),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isSaleBuyCardShown = !isSaleBuyCardShown;
                        if (isSaleBuyCardShown) isMessageCardShown = false;
                      });
                    },
                    child: Icon(
                      isSaleBuyCardShown
                          ? Icons.arrow_circle_up_rounded
                          : Icons.arrow_circle_down_rounded,
                      size: 30,
                      color: const Color(0xFFE94560),
                    ),
                  ),
                  const SizedBox(width: 20),
                  const Text("Статус: ", style: TextStyle(color: Colors.white70)),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isMessageCardShown = !isMessageCardShown;
                        if (isMessageCardShown) isSaleBuyCardShown = false;
                      });
                    },
                    child: Icon(
                      isMessageCardShown
                          ? Icons.arrow_circle_up_rounded
                          : Icons.arrow_circle_down_rounded,
                      size: 30,
                      color: const Color(0xFF4ECDC4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (isSaleBuyCardShown) const RickCoinsSaleBuyCardWidget(),
              if (isMessageCardShown) MessageCreateWidget(),
              const SizedBox(height: 10),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('user_persons')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final String currentUid =
                        FirebaseAuth.instance.currentUser?.uid ?? "";
                    final otherUsers = snapshot.data!.docs
                        .where((doc) => doc.id != currentUid)
                        .toList();
                    return ListView.builder(
                      itemCount: otherUsers.length,
                      itemBuilder: (context, index) {
                        var userData =
                            otherUsers[index].data() as Map<String, dynamic>;
                        String docId = otherUsers[index].id;
                        return MarketChatBubble(userData: userData, uid: docId);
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
