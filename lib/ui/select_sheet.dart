import 'package:flutter/material.dart';
import '../theme.dart';
import '../game/cards.dart';
import 'widgets.dart';

/// 推理 / 告発のためにカテゴリごと1枚ずつ計3枚を選ぶボトムシート。
class SelectSheet extends StatefulWidget {
  final bool accuse;
  const SelectSheet({super.key, required this.accuse});
  @override
  State<SelectSheet> createState() => _SelectSheetState();
}

class _SelectSheetState extends State<SelectSheet> {
  final Map<CardCategory, int> _picked = {};

  bool get _complete => _picked.length == 3;

  @override
  Widget build(BuildContext context) {
    final accent = widget.accuse ? DeduxColors.crimson : DeduxColors.gold;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(widget.accuse ? Icons.gavel : Icons.search,
                  color: accent, size: 20),
              const SizedBox(width: 8),
              Text(widget.accuse ? '告発する' : '推理する',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: accent)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            widget.accuse
                ? '真相を1枚ずつ指名。誤ると脱落します。'
                : '容疑者・場所・手段を1枚ずつ指名します。',
            style: const TextStyle(fontSize: 12, color: DeduxColors.inkDim),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final cat in kCategories) _categoryBlock(cat),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: accent),
              onPressed: _complete
                  ? () => Navigator.of(context).pop([
                        _picked[CardCategory.suspect]!,
                        _picked[CardCategory.place]!,
                        _picked[CardCategory.method]!,
                      ])
                  : null,
              child: Text(widget.accuse ? 'この内容で告発' : 'この内容で推理'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryBlock(CardCategory cat) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CategoryHeader(cat),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in cardsOf(cat))
              CardChip(
                card: c,
                selected: _picked[cat] == c.id,
                onTap: () => setState(() => _picked[cat] = c.id),
              ),
          ],
        ),
      ],
    );
  }
}
