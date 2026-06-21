import 'dart:math';
import 'cards.dart';
import 'engine.dart';
import 'knowledge.dart';

/// CPUの手番判断。知識ベース（制約伝播）に基づき、
/// 解が全て判明していれば告発、そうでなければ情報利得の高い推理を行う。
class DeduxAI {
  final Random _rng;
  DeduxAI([int? seed]) : _rng = seed == null ? Random() : Random(seed);

  /// 告発すべきなら解の3枚、まだなら null。
  List<int>? decideAccusation(PlayerSeat seat) {
    final brain = seat.brain!;
    if (seat.eliminated) return null;
    return brain.fullSolution();
  }

  /// 推理する3枚 [suspect, place, method] を選ぶ。
  List<int> decideSuggestion(PlayerSeat seat) {
    final brain = seat.brain!;
    final pick = <int>[];
    for (final cat in kCategories) {
      pick.add(_pickForCategory(seat, brain, cat));
    }
    return pick;
  }

  int _pickForCategory(PlayerSeat seat, Knowledge brain, CardCategory cat) {
    final solved = brain.solvedCategory(cat);
    final cards = cardsOf(cat).map((g) => g.id).toList();

    if (solved != null) {
      // このカテゴリは解明済み。自分の手札を出して相手に情報を与えない。
      final mine = cards.where((c) => seat.hand.contains(c)).toList();
      if (mine.isNotEmpty) return mine[_rng.nextInt(mine.length)];
      return solved; // 手札に無ければ解そのものを使う（既知なので無害）
    }

    // 未解明：解の候補（誰も所持が確定していないカード）を優先して探る。
    final candidates = <int>[]; // 解の可能性が残るカード
    for (final c in cards) {
      if (brain.solvedCategory(cat) != null) break;
      // 自分が持っていれば解ではない。誰かが持つと判明していれば解ではない。
      if (seat.hand.contains(c)) continue;
      bool ownedBySomeone = false;
      for (int p = 0; p < brain.numPlayers; p++) {
        if (brain.knownYes(c, p)) {
          ownedBySomeone = true;
          break;
        }
      }
      if (!ownedBySomeone) candidates.add(c);
    }
    if (candidates.isNotEmpty) {
      return candidates[_rng.nextInt(candidates.length)];
    }
    // 候補が無ければ（情報的に詰み）自分の手札か任意で
    final mine = cards.where((c) => seat.hand.contains(c)).toList();
    if (mine.isNotEmpty) return mine[_rng.nextInt(mine.length)];
    return cards[_rng.nextInt(cards.length)];
  }
}
