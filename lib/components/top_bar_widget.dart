import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';


class TopBarWidget extends StatelessWidget {
  final bool showLogoutButton;

  const TopBarWidget({super.key, this.showLogoutButton = false});

  @override
  Widget build(BuildContext context) {
    final auth = FirebaseAuth.instance;
    final currentUser = auth.currentUser;
    final userProvider = context.watch<UserProvider>();
    final bool isLoggedIn = currentUser != null;
    final bool isLoading = userProvider.isLoading;
    final String? avatarUrl = userProvider.userData?.avatar;
    final bool hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;

    // Display name logic: show real name, or loading spinner label, or fallback
    final String nickname = userProvider.userData?.nickname ?? '';
    final String displayName = nickname.isNotEmpty
        ? nickname
        : (isLoading ? "Загрузка..." : (isLoggedIn ? "Мой профиль" : "Гость"));

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              if (!isLoggedIn) Navigator.pushNamed(context, '/login');
            },
            child: Stack(
              children: [
                _buildAvatar(isLoading, isLoggedIn, hasAvatar, avatarUrl),
                if (isLoggedIn && !isLoading && hasAvatar)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4ECDC4),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF1A1A2E), width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isLoggedIn ? "Добро пожаловать," : "Нажмите для входа",
                  style: const TextStyle(fontSize: 11, color: Colors.white54),
                ),
                Text(
                  displayName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isLoading ? Colors.white54 : Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (isLoggedIn)
                  Text(
                    "Баланс: ${userProvider.userData?.coins ?? 0} RC",
                    style: const TextStyle(
                      color: Color(0xFF4ECDC4),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          if (isLoggedIn && showLogoutButton)
            IconButton(
              icon: const Icon(Icons.exit_to_app_rounded, color: Color(0xFFE94560)),
              onPressed: () async {
                await auth.signOut();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                }
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isLoading, bool isLoggedIn, bool hasAvatar, String? avatarUrl) {
    if (isLoading) {
      return const CircleAvatar(
        radius: 30,
        backgroundColor: Color(0xFF16213E),
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFE94560)),
        ),
      );
    }

    if (hasAvatar) {
      return CachedNetworkImage(
        imageUrl: avatarUrl!,
        imageBuilder: (context, imageProvider) => CircleAvatar(
          radius: 30,
          backgroundImage: imageProvider,
          backgroundColor: const Color(0xFF16213E),
        ),
        placeholder: (context, url) => const CircleAvatar(
          radius: 30,
          backgroundColor: Color(0xFF16213E),
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFE94560)),
          ),
        ),
        errorWidget: (context, url, error) => const CircleAvatar(
          radius: 30,
          backgroundColor: Color(0xFF16213E),
          child: Icon(Icons.person_rounded, size: 35, color: Color(0xFFE94560)),
        ),
      );
    }

    return const CircleAvatar(
      radius: 30,
      backgroundColor: Color(0xFF16213E),
      child: Icon(Icons.person_rounded, size: 35, color: Color(0xFFE94560)),
    );
  }
}
