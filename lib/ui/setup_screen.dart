import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../state/game_state.dart';
import 'game_screen.dart';

const _cpuNames = ['ワトソン警部', 'ホームズ', 'ポアロ補佐', 'デュパン', 'マープル女史'];

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int _opponents = 3; // CPU人数（1〜5） → 合計2〜6

  @override
  Widget build(BuildContext context) {
    final total = _opponents + 1;
    return Scaffold(
      appBar: AppBar(title: const Text('捜査の設定')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('対戦相手（CPU）の人数',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('合計人数が多いほど手がかりが分散し、難度が上がります。',
                  style: TextStyle(color: DeduxColors.inkDim, fontSize: 13)),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                children: List.generate(5, (i) {
                  final n = i + 1;
                  final sel = n == _opponents;
                  return ChoiceChip(
                    label: Text('$n人'),
                    selected: sel,
                    onSelected: (_) => setState(() => _opponents = n),
                    selectedColor: DeduxColors.gold.withValues(alpha: 0.25),
                    labelStyle: TextStyle(
                      color: sel ? DeduxColors.gold : DeduxColors.ink,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('参加者 $total 名',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 10),
                      _seatRow('あなた', true),
                      for (int i = 0; i < _opponents; i++)
                        _seatRow(_cpuNames[i], false),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _startGame(total),
                  child: const Text('事件ファイルを開く'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _seatRow(String name, bool human) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(human ? Icons.person : Icons.smart_toy_outlined,
                size: 18,
                color: human ? DeduxColors.gold : DeduxColors.inkDim),
            const SizedBox(width: 8),
            Text(name, style: const TextStyle(fontSize: 14)),
            if (human) ...[
              const SizedBox(width: 6),
              const Text('（探偵）',
                  style:
                      TextStyle(fontSize: 12, color: DeduxColors.inkDim)),
            ],
          ],
        ),
      );

  void _startGame(int total) {
    final names = <String>['あなた'];
    final isHuman = <bool>[true];
    for (int i = 0; i < _opponents; i++) {
      names.add(_cpuNames[i]);
      isHuman.add(false);
    }
    final gs = GameState()
      ..start(numPlayers: total, names: names, isHuman: isHuman);
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider.value(
        value: gs,
        child: const GameScreen(),
      ),
    ));
  }
}
