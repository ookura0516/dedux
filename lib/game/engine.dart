import 'dart:math';
import 'cards.dart';
import 'knowledge.dart';

class PlayerSeat {
  final int index;
  final String name;
  final bool isHuman;
  final List<int> hand; // 所持カードid
  bool eliminated = false; // 誤った告発で告発権を失う（反証は継続）

  /// CPU の知識（人間は null）。
  Knowledge? brain;

  PlayerSeat({
    required this.index,
    required this.name,
    required this.isHuman,
    required this.hand,
  });
}

/// 推理1回の結果（ログ・UI用）。
class SuggestionResult {
  final int suggester;
  final List<int> cards; // [suspect, place, method]
  final int? refuter; // 反証したプレイヤー（null=全員反証不可）
  final int? shownCard; // 反証カード（人間が観測できる場合のみ非null）
  final List<int> passers;

  SuggestionResult({
    required this.suggester,
    required this.cards,
    required this.refuter,
    required this.shownCard,
    required this.passers,
  });
}

/// 純Dartのゲームエンジン。盤移動なしの自由推理方式。
class DeduxEngine {
  final Random _rng;
  final List<PlayerSeat> players;
  final List<int> solution; // [suspectId, placeId, methodId]
  int current = 0;

  DeduxEngine._(this._rng, this.players, this.solution);

  factory DeduxEngine.newGame({
    required int numPlayers,
    required List<String> names,
    required List<bool> isHuman,
    int? seed,
  }) {
    final rng = seed == null ? Random() : Random(seed);
    // 解を各カテゴリから1枚選ぶ
    final solution = <int>[];
    final dealt = <int>[];
    for (final cat in kCategories) {
      final cards = cardsOf(cat).map((g) => g.id).toList()..shuffle(rng);
      solution.add(cards.first);
      dealt.addAll(cards.skip(1));
    }
    dealt.shuffle(rng);
    // 残りカードを配る（ラウンドロビン）
    final hands = List.generate(numPlayers, (_) => <int>[]);
    for (int i = 0; i < dealt.length; i++) {
      hands[i % numPlayers].add(dealt[i]);
    }
    for (final h in hands) {
      h.sort();
    }
    final seats = <PlayerSeat>[];
    for (int i = 0; i < numPlayers; i++) {
      final seat = PlayerSeat(
        index: i,
        name: names[i],
        isHuman: isHuman[i],
        hand: hands[i],
      );
      if (!isHuman[i]) {
        seat.brain = Knowledge(numPlayers, i, hands[i]);
      }
      seats.add(seat);
    }
    return DeduxEngine._(rng, seats, solution);
  }

  int get numPlayers => players.length;
  PlayerSeat get currentPlayer => players[current];

  bool get gameOver => _winner != null;
  int? _winner;
  int? get winner => _winner;

  /// 反証の時計回り順（suggester の次から一周、suggester は含めない）。
  List<int> _refuteOrder(int suggester) {
    final order = <int>[];
    for (int k = 1; k < numPlayers; k++) {
      order.add((suggester + k) % numPlayers);
    }
    return order;
  }

  /// 推理を解決する。反証者は時計回り最初に該当カードを持つ者。
  SuggestionResult resolveSuggestion(int suggester, List<int> cards) {
    final passers = <int>[];
    int? refuter;
    int? shown;
    for (final q in _refuteOrder(suggester)) {
      final owned = cards.where((c) => players[q].hand.contains(c)).toList();
      if (owned.isEmpty) {
        passers.add(q);
      } else {
        refuter = q;
        shown = _chooseCardToShow(q, suggester, owned);
        break;
      }
    }
    // 各CPUの知識を更新。shownCard は suggester だけが実際のカードを観測。
    for (final seat in players) {
      if (seat.brain == null) continue;
      final canSee = seat.index == suggester;
      seat.brain!.observe(
        suggestion: cards,
        passers: passers,
        refuter: refuter,
        shownCard: canSee ? shown : null,
      );
    }
    return SuggestionResult(
      suggester: suggester,
      cards: cards,
      refuter: refuter,
      shownCard: shown,
      passers: passers,
    );
  }

  /// 反証カードの選択。CPUは情報漏洩を最小化（既にその相手へ見せた札を優先）。
  final Map<int, Map<int, Set<int>>> _shownHistory = {}; // refuter -> suggester -> cards

  int _chooseCardToShow(int refuter, int suggester, List<int> owned) {
    if (owned.length == 1) {
      _recordShown(refuter, suggester, owned.first);
      return owned.first;
    }
    final hist = _shownHistory[refuter]?[suggester] ?? {};
    // 既にこの相手へ見せた札があればそれを再提示
    for (final c in owned) {
      if (hist.contains(c)) {
        _recordShown(refuter, suggester, c);
        return c;
      }
    }
    // それ以外は他者に見せたことのある札を優先（新規情報を1人に限定）
    final shownToAnyone = <int>{};
    for (final m in (_shownHistory[refuter]?.values ?? const <Set<int>>[])) {
      shownToAnyone.addAll(m);
    }
    for (final c in owned) {
      if (shownToAnyone.contains(c)) {
        _recordShown(refuter, suggester, c);
        return c;
      }
    }
    final pick = owned[_rng.nextInt(owned.length)];
    _recordShown(refuter, suggester, pick);
    return pick;
  }

  void _recordShown(int refuter, int suggester, int card) {
    (_shownHistory[refuter] ??= {})[suggester] ??= {};
    _shownHistory[refuter]![suggester]!.add(card);
  }

  /// 告発の判定。正解なら勝者確定、誤りなら告発者は脱落。
  /// 戻り値: 正解かどうか。
  bool resolveAccusation(int accuser, List<int> cards) {
    final correct = cards[0] == solution[0] &&
        cards[1] == solution[1] &&
        cards[2] == solution[2];
    if (correct) {
      _winner = accuser;
    } else {
      players[accuser].eliminated = true;
      // 脱落で告発可能者が1人になったら勝者確定
      final alive = players.where((p) => !p.eliminated).toList();
      if (alive.length == 1) {
        _winner = alive.first.index;
      }
    }
    return correct;
  }

  /// 次の手番へ（脱落者はスキップ。反証はできるが手番は回さない）。
  void advanceTurn() {
    if (gameOver) return;
    for (int k = 1; k <= numPlayers; k++) {
      final n = (current + k) % numPlayers;
      if (!players[n].eliminated) {
        current = n;
        return;
      }
    }
  }
}
