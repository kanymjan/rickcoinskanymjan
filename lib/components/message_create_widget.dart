import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';

class MessageCreateWidget extends StatefulWidget {
  @override
  State<MessageCreateWidget> createState() => _MessageCreateWidgetState();
}

class _MessageCreateWidgetState extends State<MessageCreateWidget> {
  late TextEditingController _mController;

  @override
  void initState() {
    super.initState();
    _mController = TextEditingController();
  }

  @override
  void dispose() {
    _mController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE94560).withOpacity(0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE94560).withOpacity(0.15),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.edit_note_rounded, color: Color(0xFFE94560), size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _mController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              onChanged: (text) {
                userProvider.updateMarketMessage(text);
              },
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(
                hintText: "Ваше сообщение на рынке...",
                hintStyle: TextStyle(color: Colors.white38, fontSize: 14),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
