import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class CurrencyDisplay extends StatelessWidget {
  final VoidCallback? onTap;

  const CurrencyDisplay({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final content = Row(
          children: [
            _buildCurrencyItem(
              context,
              Icons.monetization_on,
              userProvider.user.gold.toString(),
              Colors.amber,
            ),
            const SizedBox(width: 16),
            _buildCurrencyItem(
              context,
              Icons.diamond,
              userProvider.user.diamond.toString(),
              Colors.cyan,
            ),
          ],
        );

        if (onTap != null) {
          return GestureDetector(
            onTap: onTap,
            child: content,
          );
        }

        return content;
      },
    );
  }

  Widget _buildCurrencyItem(
    BuildContext context,
    IconData icon,
    String amount,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Text(
            amount,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
