import 'package:flutter/material.dart';
import '../game/cards.dart';
import '../theme.dart';

/// カテゴリの色。
Color categoryColor(CardCategory c) {
  switch (c) {
    case CardCategory.suspect:
      return const Color(0xFFCF6E6E);
    case CardCategory.place:
      return const Color(0xFF6EA9CF);
    case CardCategory.method:
      return const Color(0xFFB6A05E);
  }
}

/// 選択可能なカードチップ。
class CardChip extends StatelessWidget {
  final GameCard card;
  final bool selected;
  final VoidCallback? onTap;
  final bool dim;
  const CardChip({
    super.key,
    required this.card,
    required this.selected,
    this.onTap,
    this.dim = false,
  });

  @override
  Widget build(BuildContext context) {
    final col = categoryColor(card.category);
    return Material(
      color: selected ? col.withValues(alpha: 0.22) : DeduxColors.surfaceAlt,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? col : const Color(0x22FFFFFF),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Opacity(
            opacity: dim ? 0.4 : 1,
            child: Text(
              card.name,
              style: TextStyle(
                color: selected ? Colors.white : DeduxColors.ink,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// カテゴリ見出し。
class CategoryHeader extends StatelessWidget {
  final CardCategory category;
  const CategoryHeader(this.category, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Row(
        children: [
          Container(width: 4, height: 16, color: categoryColor(category)),
          const SizedBox(width: 8),
          Text(
            category.label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}
