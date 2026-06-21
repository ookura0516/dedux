import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../game/cards.dart';
import '../state/game_state.dart';
import 'widgets.dart';
import 'notebook_sheet.dart';
import 'select_sheet.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, gs, _) {
        if (gs.phase == GamePhase.finished && !_navigated) {
          _navigated = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: gs,
                child: const ResultScreen(),
              ),
            ));
          });
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('事件ファイル'),
            actions: [
              IconButton(
                icon: const Icon(Icons.menu_book_outlined),
                tooltip: '推理ノート',
                onPressed: () => _openNotebook(context, gs),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                _TurnBanner(gs),
                Expanded(child: _LogView(gs)),
                _HandStrip(gs),
                _ActionBar(gs, onNotebook: () => _openNotebook(context, gs)),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openNotebook(BuildContext context, GameState gs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: DeduxColors.surface,
      builder: (_) => ChangeNotifierProvider.value(
        value: gs,
        child: const NotebookSheet(),
      ),
    );
  }
}

class _TurnBanner extends StatelessWidget {
  final GameState gs;
  const _TurnBanner(this.gs);
  @override
  Widget build(BuildContext context) {
    String text;
    Color color;
    switch (gs.phase) {
      case GamePhase.humanChoosing:
        text = 'あなたの手番 — 推理または告発';
        color = DeduxColors.gold;
        break;
      case GamePhase.revealing:
        text = '反証の結果';
        color = DeduxColors.crimson;
        break;
      case GamePhase.cpuThinking:
        text = '${gs.engine.currentPlayer.name} が捜査中…';
        color = DeduxColors.inkDim;
        break;
      case GamePhase.finished:
        text = '事件解決';
        color = DeduxColors.ok;
        break;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: color.withValues(alpha: 0.14),
      child: Row(
        children: [
          Container(width: 4, height: 18, color: color),
          const SizedBox(width: 10),
          Text(text,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w700, fontSize: 14)),
          if (gs.phase == GamePhase.cpuThinking) ...[
            const SizedBox(width: 10),
            const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2)),
          ],
        ],
      ),
    );
  }
}

class _LogView extends StatelessWidget {
  final GameState gs;
  const _LogView(this.gs);
  @override
  Widget build(BuildContext context) {
    final entries = gs.log.reversed.toList();
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final e = entries[i];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(
            e.text,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: e.highlight ? DeduxColors.gold : DeduxColors.inkDim,
              fontWeight: e.highlight ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        );
      },
    );
  }
}

class _HandStrip extends StatelessWidget {
  final GameState gs;
  const _HandStrip(this.gs);
  @override
  Widget build(BuildContext context) {
    final hand = gs.human.hand.map(cardById).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x18FFFFFF))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('あなたの手札（犯行に無関係）',
              style: TextStyle(fontSize: 11, color: DeduxColors.inkDim)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in hand)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: categoryColor(c.category).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                        color: categoryColor(c.category)
                            .withValues(alpha: 0.5)),
                  ),
                  child: Text(c.name,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  final GameState gs;
  final VoidCallback onNotebook;
  const _ActionBar(this.gs, {required this.onNotebook});

  @override
  Widget build(BuildContext context) {
    if (gs.phase == GamePhase.revealing) {
      return _RevealBar(gs);
    }
    final enabled = gs.phase == GamePhase.humanChoosing && gs.isHumanTurn;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: FilledButton(
              onPressed: enabled
                  ? () => _select(context, accuse: false)
                  : null,
              child: const Text('推理する'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: DeduxColors.crimson,
                side: BorderSide(
                    color: enabled
                        ? DeduxColors.crimson
                        : const Color(0x33FFFFFF)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed:
                  enabled ? () => _select(context, accuse: true) : null,
              child: const Text('告発する'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _select(BuildContext context, {required bool accuse}) async {
    final picked = await showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DeduxColors.surface,
      builder: (_) => SelectSheet(accuse: accuse),
    );
    if (picked == null) return;
    if (accuse) {
      gs.humanAccuse(picked);
    } else {
      gs.humanSuggest(picked);
    }
  }
}

class _RevealBar extends StatelessWidget {
  final GameState gs;
  const _RevealBar(this.gs);
  @override
  Widget build(BuildContext context) {
    final res = gs.lastResult;
    String msg;
    bool good = false;
    if (res == null) {
      msg = '';
    } else if (res.refuter == null) {
      msg = '誰も反証できませんでした。事件ファイルに含まれる可能性大！';
      good = true;
    } else {
      final rName = gs.engine.players[res.refuter!].name;
      final card = res.shownCard != null
          ? cardById(res.shownCard!).name
          : '？';
      msg = '$rName が「$card」を提示。これは犯行に無関係と判明。';
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x18FFFFFF))),
      ),
      child: Column(
        children: [
          Text(msg,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: good ? DeduxColors.ok : DeduxColors.ink)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: gs.dismissReveal,
              child: const Text('記録して次へ'),
            ),
          ),
        ],
      ),
    );
  }
}
