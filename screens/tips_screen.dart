// lib/screens/tips_screen.dart
import 'package:flutter/material.dart';
import '../colors/app_colors.dart';

class TipsScreen extends StatelessWidget {
  final String moodTitle;
  final List<String> tipsList;
  final Color moodColor;

  const TipsScreen({
    super.key,
    required this.moodTitle,
    required this.tipsList,
    required this.moodColor,
  });

  Color _darken(Color color, [double amount = 0.16]) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  @override
  Widget build(BuildContext context) {
    final Color appBarColor = _darken(moodColor);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          children: [
            Text(
              'Tips for: $moodTitle',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Small actions to support your mood',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          itemCount: tipsList.length,
          itemBuilder: (context, index) {
            return _BeautifulTipCard(
              index: index,
              text: tipsList[index],
              moodColor: moodColor,
            );
          },
        ),
      ),
    );
  }
}

class _BeautifulTipCard extends StatelessWidget {
  final int index;
  final String text;
  final Color moodColor;

  const _BeautifulTipCard({
    required this.index,
    required this.text,
    required this.moodColor,
  });

  IconData get _icon {
    switch (index % 4) {
      case 0:
        return Icons.self_improvement;      // relax
      case 1:
        return Icons.favorite_border;       // self‑care
      case 2:
        return Icons.menu_book_outlined;    // learning / Quran
      default:
        return Icons.light_mode_outlined;   // hope
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color border = moodColor.withOpacity(0.35);
    final Color badgeBg = moodColor.withOpacity(0.08);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // top badge: icon + label
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _icon,
                        size: 18,
                        color: moodColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Tip ${index + 1}',
                        style: TextStyle(
                          color: moodColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // tip text
            Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                height: 1.7,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
