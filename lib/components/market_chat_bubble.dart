import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app_navigation.dart';

class MarketChatBubble extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String uid;

  MarketChatBubble({
    super.key,
    required this.userData,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    final String currentUserId =
        FirebaseAuth.instance.currentUser?.uid ?? "";

    bool showAlarm =
        (userData['targetPartnerId'] == currentUserId) &&
            ((userData['individualSell'] ?? 0) > 0 ||
                (userData['indivudualBuy'] ?? 0) > 0);

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppNavigation.twoPersonTrade,
          arguments: {
            'nickname': userData['nickname'],
            'uid': uid,
          },
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: showAlarm
              ? Border.all(color: Colors.red, width: 1)
              : null,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: NetworkImage(userData['avatar'] ?? ''),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        userData['nickname'] ?? '',
                        style: TextStyle(
                          color: Colors.purple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (showAlarm)
                        Icon(Icons.notifications_active,
                            color: Colors.red, size: 18),
                    ],
                  ),
                  Text(
                    "For sale: ${userData['sales']}",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "I'll buy: ${userData['buying']}",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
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