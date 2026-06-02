import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';

class RickCoinsSaleBuyCardWidget extends StatelessWidget {
  const RickCoinsSaleBuyCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTradeField(
              label: "ПРОДАТЬ",
              color: const Color(0xFF4ECDC4),
              onChanged: (value) {
                int val = value.isEmpty ? 0 : int.tryParse(value) ?? 0;
                userProvider.updateSaleIntent(val);
              },
            ),
          ),
          const SizedBox(width: 12),
          Container(width: 1, height: 40, color: Colors.white10),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTradeField(
              label: "КУПИТЬ",
              color: const Color(0xFFE94560),
              onChanged: (value) {
                int val = value.isEmpty ? 0 : int.tryParse(value) ?? 0;
                userProvider.updateBuyIntent(val);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTradeField({
    required String label,
    required Color color,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1F2937),
            borderRadius: BorderRadius.circular(6),
          ),
          child: TextField(
            onChanged: (v) => onChanged(v),
            textInputAction: TextInputAction.done,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            keyboardType: TextInputType.number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            decoration: const InputDecoration(
              hintText: "0",
              hintStyle: TextStyle(color: Colors.white24),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ],
    );
  }
}
