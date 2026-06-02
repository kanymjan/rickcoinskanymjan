import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../components/pdf_viewer.dart';
import '../components/top_bar_widget.dart';
import '../components/word_viewer.dart';
import 'upload_scenario_page.dart';

class CabinetPage extends StatelessWidget {
  const CabinetPage({super.key});

  static const _darkBg = Color(0xFF1A1A2E);
  static const _cardBg = Color(0xFF16213E);
  static const _accent = Color(0xFFE94560);
  static const _purple = Color(0xFF9B59B6);
  static const _teal = Color(0xFF4ECDC4);

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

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
              const SizedBox(height: 16),
              // Header
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_accent, Color(0xFFFF6B9D)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Text(
                  "Мой кабинет",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              TopBarWidget(showLogoutButton: true),
              const SizedBox(height: 8),

              // Upload button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const UploadScenarioPage()),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_purple, Color(0xFFBB6BD9)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: _purple.withValues(alpha: 0.4),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.upload_file_rounded,
                            color: Colors.white, size: 22),
                        SizedBox(width: 10),
                        Text(
                          "Upload New RC",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // List of my scenarios
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('scenarios')
                      .where('uid', isEqualTo: currentUid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          "Ошибка: ${snapshot.error}",
                          style: const TextStyle(color: Colors.white38),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(color: _purple),
                      );
                    }
                    final docs = snapshot.data!.docs.toList()
                      ..sort((a, b) {
                        final aTs = (a.data() as Map)['timestamp'];
                        final bTs = (b.data() as Map)['timestamp'];
                        if (aTs == null) return 1;
                        if (bTs == null) return -1;
                        return (bTs as Timestamp).compareTo(aTs as Timestamp);
                      });
                    if (docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.description_outlined,
                                color: Colors.white12, size: 70),
                            SizedBox(height: 16),
                            Text(
                              "У вас нет сценариев.\nЗагрузите первый!",
                              style: TextStyle(
                                  color: Colors.white38, fontSize: 15),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(
                          left: 16, right: 16, bottom: 100),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data =
                            docs[index].data() as Map<String, dynamic>;
                        return _MyScenarioCard(data: data, context: context);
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

  Widget _MyScenarioCard(
      {required Map<String, dynamic> data, required BuildContext context}) {
    final title = data['title'] as String? ?? 'Без названия';
    final desc = data['description'] as String? ?? '';
    final price = data['price'] as int? ?? 0;
    final fileType = data['fileType'] as String? ?? 'pdf';
    final url = data['downloadUrl'] as String? ?? '';
    final fileName = data['fileName'] as String? ?? title;
    final buyers = List<String>.from(data['buyers'] ?? []);
    final isPdf = fileType == 'pdf';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _purple.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 52,
            height: 52,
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
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Price badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _purple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: _purple.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        price == 0 ? "Бесплатно" : "$price RC",
                        style: const TextStyle(
                            color: _purple,
                            fontSize: 11,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Buyers count
                    if (buyers.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _teal.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Купили: ${buyers.length}",
                          style: const TextStyle(
                              color: _teal,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    const Spacer(),
                    // Open button
                    ElevatedButton.icon(
                      onPressed: url.isEmpty
                          ? null
                          : () => _openFile(context, url, fileName, isPdf,
                              data['uid'] ?? ''),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _teal,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.open_in_new_rounded,
                          color: Colors.white, size: 14),
                      label: const Text("Open",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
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

  void _openFile(BuildContext context, String url, String fileName, bool isPdf,
      String authorId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isPdf
            ? PDFViewScreen(url: url, title: fileName, authorId: authorId)
            : WordReadingPage(url: url, title: fileName, authorId: authorId),
      ),
    );
  }
}
