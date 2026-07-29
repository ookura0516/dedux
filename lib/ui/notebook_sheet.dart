import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../game/cards.dart';
import '../game/knowledge.dart';
import '../state/game_state.dart';
import 'widgets.dart';

/// 推理ノート：カード（行）× 所有者（列）のマトリクス。
/// 直接観測した事実はロック表示、空きセルはタップで手動メモ。
class NotebookSheet extends StatelessWidget {
  const NotebookSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.watch<GameState>();
    final holders = gs.caseHolderColumn;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  const Icon(Icons.menu_book_outlined,
                      color: DeduxColors.gold, size: 20),
                  const SizedBox(width: 8),
                  const Text('推理ノート',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  IconButton(
      tooltip: '閉じる',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'タップで ○（持つ）／✗（持たない）。色付きは確定した事実。',
                  style: TextStyle(fontSize: 11, color: DeduxColors.inkDim),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _HeaderRow(gs, holders),
            const Divider(height: 1, color: Color(0x18FFFFFF)),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  children: [
                    for (final cat in kCategories)
                      _CategoryRows(gs: gs, category: cat, holders: holders),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

const double _kLabelW = 96;
const double _kCellW = 38;

class _HeaderRow extends StatelessWidget {
  final GameState gs;
  final List<int> holders;
  const _HeaderRow(this.gs, this.holders);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const SizedBox(width: _kLabelW),
          for (final h in holders)
            SizedBox(
              width: _kCellW,
              child: Text(
                _shortName(gs, h),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: h == gs.engine.numPlayers
                      ? DeduxColors.crimson
                      : (h == gs.humanIndex
                          ? DeduxColors.gold
                          : DeduxColors.inkDim),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _shortName(GameState gs, int h) {
    if (h == gs.engine.numPlayers) return '解';
    if (h == gs.humanIndex) return '自分';
    final n = gs.engine.players[h].name;
    return n.length > 3 ? n.substring(0, 3) : n;
  }
}

class _CategoryRows extends StatelessWidget {
  final GameState gs;
  final CardCategory category;
  final List<int> holders;
  const _CategoryRows(
      {required this.gs, required this.category, required this.holders});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
          child: Row(
            children: [
              Container(width: 3, height: 12, color: categoryColor(category)),
              const SizedBox(width: 6),
              Text(category.label,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: categoryColor(category))),
            ],
          ),
        ),
        for (final c in cardsOf(category))
          _CardRow(gs: gs, card: c, holders: holders),
      ],
    );
  }
}

class _CardRow extends StatelessWidget {
  final GameState gs;
  final GameCard card;
  final List<int> holders;
  const _CardRow(
      {required this.gs, required this.card, required this.holders});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
      child: Row(
        children: [
          SizedBox(
            width: _kLabelW,
            child: Text(card.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13)),
          ),
          for (final h in holders) _cell(context, h),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, int holder) {
    final locked = gs.isLocked(card.id, holder);
    final mark = gs.displayMark(card.id, holder);
    Widget child;
    if (mark == Cell.yes) {
      child = Icon(Icons.circle_outlined,
          size: 16,
          color: locked ? DeduxColors.ok : DeduxColors.ink);
    } else if (mark == Cell.no) {
      child = Icon(Icons.close,
          size: 16,
          color: locked ? DeduxColors.crimson : DeduxColors.inkDim);
    } else {
      child = const SizedBox.shrink();
    }
    return GestureDetector(
      onTap: locked ? null : () => gs.cycleNote(card.id, holder),
      child: Container(
        width: _kCellW,
        height: 30,
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: locked
              ? (mark == Cell.yes
                  ? DeduxColors.ok.withValues(alpha: 0.14)
                  : DeduxColors.crimson.withValues(alpha: 0.10))
              : DeduxColors.surfaceAlt,
          borderRadius: BorderRadius.circular(5),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
