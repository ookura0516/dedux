import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/stats.dart';
import 'setup_screen.dart';
import 'howto_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Stats? _stats;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await Stats.load();
    if (mounted) setState(() => _stats = s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _Logo(),
                const SizedBox(height: 10),
                Text(
                  'MYSTERY FILES',
                  style: TextStyle(
                    color: DeduxColors.gold,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 6,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '情報非対称の推理対戦',
                  style: TextStyle(color: DeduxColors.inkDim, fontSize: 13),
                ),
                const SizedBox(height: 40),
                FilledButton(
                  onPressed: () async {
                    await Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const SetupScreen()));
                    _load();
                  },
                  child: const Text('捜査を始める'),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const HowToScreen())),
                  child: const Text('遊び方'),
                ),
                const SizedBox(height: 36),
                if (_stats != null) _StatsCard(_stats!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: DeduxColors.gold, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      // 46px + letterSpacing 4 のロゴは iPhone 幅で 4px はみ出す。
      // 文字拡大時も含めて必ず収まるよう縮小許容にする。
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🔍', style: TextStyle(fontSize: 30)),
            const SizedBox(width: 10),
            Text(
              'DEDUX',
              style: TextStyle(
                color: DeduxColors.ink,
                fontSize: 46,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final Stats stats;
  const _StatsCard(this.stats);
  @override
  Widget build(BuildContext context) {
    final rate = stats.played == 0
        ? '—'
        : '${(stats.wins / stats.played * 100).round()}%';
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _stat('解決', '${stats.wins}'),
            _stat('勝率', rate),
            _stat('最短',
                stats.bestTurns == 0 ? '—' : '${stats.bestTurns}手'),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) => Column(
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: DeduxColors.gold)),
          const SizedBox(height: 2),
          Text(label,
              style:
                  const TextStyle(fontSize: 12, color: DeduxColors.inkDim)),
        ],
      );
}
