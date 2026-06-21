import 'package:flutter/material.dart';
import '../theme.dart';

class HowToScreen extends StatelessWidget {
  const HowToScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('遊び方')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: const [
            _Section('🔍 目的', [
              '事件の真相＝「犯人（容疑者）・場所・手段」の3枚を最初に正しく言い当てた探偵が勝ち。',
              '18枚のカードから各カテゴリ1枚ずつ＝計3枚が「事件ファイル」として伏せられています。',
            ]),
            _Section('🃏 手がかりの配分', [
              '残り15枚は参加者全員に配られます。あなたの手札にあるカードは「犯行に使われていない」証拠。',
              '相手の手札は見えません＝情報は非対称。推理で少しずつ削り出します。',
            ]),
            _Section('🗣 推理（サジェスト）', [
              '自分の手番で「容疑者・場所・手段」を1枚ずつ指名します。',
              '左隣から時計回りに、指名カードのいずれかを持つ最初の人が、あなただけにそれを1枚提示して反証します。',
              '誰も反証できなければ、その3枚は事件ファイルにある可能性が濃厚です。',
            ]),
            _Section('📓 推理ノート', [
              '誰が何を持つか／持たないかを記録します。あなたが直接見た事実（自分の手札・提示されたカード・反証できなかった人）は自動で記入されます。',
              '空きマスはタップで ○（持つ）／✗（持たない）を手動メモできます。',
            ]),
            _Section('⚖️ 告発（アキューズ）', [
              '確信したら手番で「告発」。3枚すべて正解なら勝利。',
              '1枚でも誤ると、あなたは捜査から脱落（以降は告発できません）。慎重に。',
            ]),
            _Section('🤖 対戦相手', [
              'CPUも公開情報から論理的に推理し、確信すると告発します。先を越されないように。',
            ]),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<String> lines;
  const _Section(this.title, this.lines);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: DeduxColors.gold)),
          const SizedBox(height: 8),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('・',
                      style: TextStyle(color: DeduxColors.inkDim)),
                  Expanded(
                    child: Text(l,
                        style: const TextStyle(
                            fontSize: 14, height: 1.5)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
