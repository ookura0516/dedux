import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../game/cards.dart';
import '../state/game_state.dart';
import '../state/stats.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    final gs = context.read<GameState>();
    final won = gs.humanWon ?? (gs.engine.winner == gs.humanIndex);
    Stats.load().then((s) =>
        s.recordResult(won: won, turns: gs.humanSuggestionCount));
  }

  @override
  Widget build(BuildContext context) {
    final gs = context.read<GameState>();
    final won = gs.humanWon ?? (gs.engine.winner == gs.humanIndex);
    final sol = gs.engine.solution;
    final winnerName = gs.engine.winner != null
        ? gs.engine.players[gs.engine.winner!].name
        : '該当者なし';
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(won ? '🏆' : '🕯',
                  style: const TextStyle(fontSize: 64)),
              const SizedBox(height: 12),
              Text(
                won ? '事件解決！' : '迷宮入り…',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: won ? DeduxColors.gold : DeduxColors.crimson,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                won ? 'あなたが真相を突き止めた。' : '解決したのは $winnerName。',
                style: const TextStyle(color: DeduxColors.inkDim),
              ),
              const SizedBox(height: 28),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('事件の真相',
                          style: TextStyle(
                              fontSize: 12, color: DeduxColors.inkDim)),
                      const SizedBox(height: 12),
                      _solRow(CardCategory.suspect, sol[0]),
                      const SizedBox(height: 8),
                      _solRow(CardCategory.place, sol[1]),
                      const SizedBox(height: 8),
                      _solRow(CardCategory.method, sol[2]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context)
                        .popUntil((route) => route.isFirst);
                  },
                  child: const Text('ホームへ戻る'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _solRow(CardCategory cat, int cardId) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('${cat.label}：',
            style: const TextStyle(fontSize: 13, color: DeduxColors.inkDim)),
        Text(cardById(cardId).name,
            style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.w800)),
      ],
    );
  }
}
