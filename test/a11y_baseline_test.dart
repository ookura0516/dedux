// okr a11y wire が生成。アクセシビリティの最低線を機械で守る。
//
// 落ちたら直すのはテストではなく画面のほう:
//   - タップ領域48dp未満 → MinTapTarget で包む
//   - ラベル無し → tooltip / Semantics(label:)
//   - 文字拡大で例外 → Row の子を Expanded、固定高さをやめる
import 'package:flutter_test/flutter_test.dart';
import 'package:ookura_a11y/testing.dart';
import 'package:dedux/main.dart';
import 'package:dedux/ookura/boot.dart';

void main() {
  setUpAll(() async {
    // プラグイン不在で落ちないようにしてから、アプリと同じ起動処理を通す。
    installTestChannelStubs();
    await bootOokura();
  });

  testWidgets('a11y ベースライン（dedux）', (tester) async {
    // アプリ本体（MaterialApp を含む）なので wrapInApp: false。
    await expectA11yBaseline(tester, () => const DeduxApp(), wrapInApp: false);
  });
}
