import 'package:flutter_test/flutter_test.dart';
import 'package:dedux/game/cards.dart';
import 'package:dedux/game/engine.dart';
import 'package:dedux/game/ai.dart';
import 'package:dedux/game/knowledge.dart';

void main() {
  test('カタログは18枚・各カテゴリ6枚', () {
    expect(kCatalog.length, 18);
    for (final cat in kCategories) {
      expect(cardsOf(cat).length, 6);
    }
  });

  test('配札: 解は各カテゴリ1枚、残り15枚が重複なく全員に配られる', () {
    final e = DeduxEngine.newGame(
      numPlayers: 4,
      names: ['A', 'B', 'C', 'D'],
      isHuman: [true, false, false, false],
      seed: 42,
    );
    expect(e.solution.length, 3);
    expect(cardById(e.solution[0]).category, CardCategory.suspect);
    expect(cardById(e.solution[1]).category, CardCategory.place);
    expect(cardById(e.solution[2]).category, CardCategory.method);
    final all = <int>{};
    for (final p in e.players) {
      all.addAll(p.hand);
    }
    expect(all.length, 15); // 重複なし
    expect(all.intersection(e.solution.toSet()).isEmpty, true); // 解は配られない
    expect(all.length + e.solution.length, 18);
  });

  test('反証: 解の3枚なら誰も反証できない', () {
    final e = DeduxEngine.newGame(
      numPlayers: 3,
      names: ['A', 'B', 'C'],
      isHuman: [true, false, false],
      seed: 7,
    );
    final res = e.resolveSuggestion(0, e.solution);
    expect(res.refuter, isNull);
    expect(res.passers.length, 2);
  });

  test('反証された側のカードはsuggesterに見える', () {
    final e = DeduxEngine.newGame(
      numPlayers: 3,
      names: ['A', 'B', 'C'],
      isHuman: [true, false, false],
      seed: 3,
    );
    final target = e.players[1].hand.first;
    final cat = cardById(target).category;
    // 対象カテゴリは相手の札、他カテゴリは解（誰も持たない）にして反証者を1に限定
    int forCat(CardCategory c) =>
        c == cat ? target : e.solution[kCategories.indexOf(c)];
    final res = e.resolveSuggestion(0, [
      forCat(CardCategory.suspect),
      forCat(CardCategory.place),
      forCat(CardCategory.method),
    ]);
    expect(res.refuter, 1);
    expect(res.shownCard, target);
  });

  test('告発: 正解で勝利、誤りで脱落', () {
    final e = DeduxEngine.newGame(
      numPlayers: 3,
      names: ['A', 'B', 'C'],
      isHuman: [true, false, false],
      seed: 11,
    );
    expect(e.resolveAccusation(0, e.solution), true);
    expect(e.winner, 0);

    final e2 = DeduxEngine.newGame(
      numPlayers: 3,
      names: ['A', 'B', 'C'],
      isHuman: [true, false, false],
      seed: 12,
    );
    final wrong = [
      e2.solution[0] == 0 ? 1 : 0,
      e2.solution[1],
      e2.solution[2],
    ];
    expect(e2.resolveAccusation(0, wrong), false);
    expect(e2.players[0].eliminated, true);
    expect(e2.winner, isNull);
  });

  test('知識: 自分の手札は解ではないと確定する', () {
    final k = Knowledge(3, 0, [0, 6, 12]);
    expect(k.knownYes(0, 0), true);
    expect(k.knownNo(0, k.caseHolder), true);
    expect(k.knownNo(0, 1), true);
  });

  test('知識: 全員が持たないと判明したカードは解に確定', () {
    final k = Knowledge(3, 0, []);
    k.setNo(0, 0);
    k.setNo(0, 1);
    k.setNo(0, 2);
    expect(k.knownYes(0, k.caseHolder), true);
  });

  test('知識: 反証ヒントの制約伝播で所持カードを特定', () {
    final k = Knowledge(3, 0, []);
    k.setNo(0, 1);
    k.setNo(6, 1);
    k.addClause(1, [0, 6, 12]); // 1は{0,6,12}の1枚を持つ → 残る12
    expect(k.knownYes(12, 1), true);
  });

  test('AI: 解が全判明したら告発を返す', () {
    final e = DeduxEngine.newGame(
      numPlayers: 3,
      names: ['A', 'B', 'C'],
      isHuman: [true, false, false],
      seed: 5,
    );
    final ai = DeduxAI(1);
    final cpu = e.players[1];
    cpu.brain!.setYes(e.solution[0], cpu.brain!.caseHolder);
    cpu.brain!.setYes(e.solution[1], cpu.brain!.caseHolder);
    cpu.brain!.setYes(e.solution[2], cpu.brain!.caseHolder);
    final acc = ai.decideAccusation(cpu);
    expect(acc, isNotNull);
    expect(acc!.toSet(), e.solution.toSet());
  });

  test('AIの推理は各カテゴリ1枚ずつの妥当な3枚', () {
    final e = DeduxEngine.newGame(
      numPlayers: 4,
      names: ['A', 'B', 'C', 'D'],
      isHuman: [true, false, false, false],
      seed: 99,
    );
    final ai = DeduxAI(2);
    final s = ai.decideSuggestion(e.players[1]);
    expect(s.length, 3);
    expect(cardById(s[0]).category, CardCategory.suspect);
    expect(cardById(s[1]).category, CardCategory.place);
    expect(cardById(s[2]).category, CardCategory.method);
  });

  test('フルゲーム: CPUのみでも必ず決着し、勝者の告発は正解', () {
    for (int seed = 0; seed < 40; seed++) {
      final e = DeduxEngine.newGame(
        numPlayers: 4,
        names: ['A', 'B', 'C', 'D'],
        isHuman: [false, false, false, false],
        seed: seed,
      );
      final ai = DeduxAI(seed);
      int guard = 0;
      while (!e.gameOver && guard < 1000) {
        guard++;
        final seat = e.currentPlayer;
        if (!seat.eliminated) {
          final acc = ai.decideAccusation(seat);
          if (acc != null) {
            e.resolveAccusation(seat.index, acc);
          } else {
            e.resolveSuggestion(seat.index, ai.decideSuggestion(seat));
          }
        }
        if (e.gameOver) break;
        e.advanceTurn();
      }
      expect(e.gameOver, true, reason: 'seed=$seed で決着せず');
      expect(e.winner, isNotNull);
      // 勝者は正しい解を告発しているはず
      expect(e.players[e.winner!].eliminated, false);
    }
  });
}
