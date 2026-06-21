import 'cards.dart';

/// 1枚のカードが「ある所有者の手にあるか」の状態。
enum Cell { unknown, yes, no }

/// あるプレイヤー視点の知識ベース。公開情報＋自分の手札のみから
/// 制約伝播（constraint propagation）で論理的に確定できる事実を保持する。
///
/// 所有者(holder)のインデックス: 0..numPlayers-1 = 各プレイヤー、
/// numPlayers = ケースファイル（解）。各カードは厳密に1人の所有者を持つ。
/// 各カテゴリのうちケースファイルが持つのは厳密に1枚。
class Knowledge {
  final int numPlayers;
  final int me;
  late final int caseHolder;

  /// grid[cardId][holder]
  late final List<List<Cell>> grid;

  /// 「この所有者は次のカード集合の少なくとも1枚を持つ」制約（反証ヒント）。
  final List<_Clause> _clauses = [];

  Knowledge(this.numPlayers, this.me, List<int> myHand) {
    caseHolder = numPlayers;
    grid = List.generate(
      kNumCards,
      (_) => List.filled(numPlayers + 1, Cell.unknown),
    );
    for (final c in myHand) {
      setYes(c, me);
    }
  }

  int get _holderCount => numPlayers + 1;

  void setYes(int card, int holder) {
    if (grid[card][holder] == Cell.yes) return;
    grid[card][holder] = Cell.yes;
    // 1枚は1所有者のみ → 他は全て no
    for (int h = 0; h < _holderCount; h++) {
      if (h != holder) setNo(card, h);
    }
    // ケースファイルが確定 → 同カテゴリの他カードはケース no
    if (holder == caseHolder) {
      for (final g in cardsOf(cardById(card).category)) {
        if (g.id != card) setNo(g.id, caseHolder);
      }
    }
  }

  void setNo(int card, int holder) {
    if (grid[card][holder] == Cell.no) return;
    grid[card][holder] = Cell.no;
    // このカードの所有者候補が1つに絞れたら yes
    int unknownHolder = -1;
    int unknownCount = 0;
    bool hasYes = false;
    for (int h = 0; h < _holderCount; h++) {
      if (grid[card][h] == Cell.yes) hasYes = true;
      if (grid[card][h] == Cell.unknown) {
        unknownCount++;
        unknownHolder = h;
      }
    }
    if (!hasYes && unknownCount == 1) {
      setYes(card, unknownHolder);
    }
    // ケースファイルがあるカードに no → 同カテゴリで残り1枚ならそれが解
    if (holder == caseHolder) {
      final cat = cardById(card).category;
      int caseUnknown = -1;
      int cnt = 0;
      bool caseYes = false;
      for (final g in cardsOf(cat)) {
        final s = grid[g.id][caseHolder];
        if (s == Cell.yes) caseYes = true;
        if (s == Cell.unknown) {
          cnt++;
          caseUnknown = g.id;
        }
      }
      if (!caseYes && cnt == 1) {
        setYes(caseUnknown, caseHolder);
      }
    }
  }

  /// 反証ヒント（少なくとも1枚を所持）を追加し伝播。
  void addClause(int holder, List<int> cards) {
    _clauses.add(_Clause(holder, cards.toSet()));
    _propagate();
  }

  /// 全ての反証ヒントを評価して確定できるものを伝播。固定点まで反復。
  void _propagate() {
    bool changed = true;
    while (changed) {
      changed = false;
      for (final clause in _clauses) {
        if (clause.satisfied) continue;
        // 既に所持が判明したカードがあれば充足
        if (clause.cards.any((c) => grid[c][clause.holder] == Cell.yes)) {
          clause.satisfied = true;
          continue;
        }
        final possible = clause.cards
            .where((c) => grid[c][clause.holder] != Cell.no)
            .toList();
        if (possible.isEmpty) {
          clause.satisfied = true; // 矛盾は無視（理論上起きない）
        } else if (possible.length == 1) {
          if (grid[possible.first][clause.holder] != Cell.yes) {
            setYes(possible.first, clause.holder);
            changed = true;
          }
          clause.satisfied = true;
        }
      }
    }
  }

  /// 推理（suggestion）と反証結果を取り込む。
  /// [passers] 反証できなかったプレイヤー（このカードを1枚も持たない）。
  /// [refuter] 反証したプレイヤー（null なら誰も反証せず）。
  /// [shownCard] 反証で見せられたカード（この知識の持ち主が観測できた場合のみ非null）。
  void observe({
    required List<int> suggestion,
    required List<int> passers,
    required int? refuter,
    int? shownCard,
    bool recordClauses = true,
  }) {
    for (final p in passers) {
      for (final c in suggestion) {
        setNo(c, p);
      }
    }
    if (refuter != null) {
      if (shownCard != null) {
        setYes(shownCard, refuter);
      } else if (refuter != me && recordClauses) {
        addClause(refuter, suggestion);
      }
    }
    _propagate();
  }

  /// カテゴリの解が判明していればそのカードid、未判明なら null。
  int? solvedCategory(CardCategory cat) {
    for (final g in cardsOf(cat)) {
      if (grid[g.id][caseHolder] == Cell.yes) return g.id;
    }
    return null;
  }

  /// 3カテゴリ全ての解が判明していれば [suspect, place, method]。
  List<int>? fullSolution() {
    final s = solvedCategory(CardCategory.suspect);
    final p = solvedCategory(CardCategory.place);
    final m = solvedCategory(CardCategory.method);
    if (s != null && p != null && m != null) return [s, p, m];
    return null;
  }

  /// holder がこのカードを「持たない」と確定しているか。
  bool knownNo(int card, int holder) => grid[card][holder] == Cell.no;
  bool knownYes(int card, int holder) => grid[card][holder] == Cell.yes;
}

class _Clause {
  final int holder;
  final Set<int> cards;
  bool satisfied = false;
  _Clause(this.holder, this.cards);
}
