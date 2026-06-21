import 'package:flutter/foundation.dart';
import '../game/cards.dart';
import '../game/engine.dart';
import '../game/ai.dart';
import '../game/knowledge.dart';

enum GamePhase { humanChoosing, revealing, cpuThinking, finished }

class LogEntry {
  final String text;
  final bool highlight; // 反証成功/告発など強調
  LogEntry(this.text, {this.highlight = false});
}

/// 1画面ぶんのゲーム進行を司る ChangeNotifier。
class GameState extends ChangeNotifier {
  late DeduxEngine engine;
  late DeduxAI ai;
  final int humanIndex = 0;

  GamePhase phase = GamePhase.humanChoosing;
  final List<LogEntry> log = [];

  /// 人間の推理ノート補助：直接観測した事実のみ自動記入（反証ヒントの論理推理はしない）。
  late Knowledge assist;

  /// ユーザーが手動でつけるメモ（auto事実が無いセルのみ編集可）。
  late List<List<Cell>> noteMarks;

  int humanSuggestionCount = 0;

  /// 直近の推理結果（リビール表示用）。
  SuggestionResult? lastResult;

  /// 告発結果のメッセージ（result画面用）。
  bool? humanWon;

  void start({
    required int numPlayers,
    required List<String> names,
    required List<bool> isHuman,
    int? seed,
  }) {
    engine = DeduxEngine.newGame(
      numPlayers: numPlayers,
      names: names,
      isHuman: isHuman,
      seed: seed,
    );
    ai = DeduxAI(seed);
    assist = Knowledge(numPlayers, humanIndex, engine.players[humanIndex].hand);
    noteMarks = List.generate(
      kNumCards,
      (_) => List.filled(numPlayers + 1, Cell.unknown),
    );
    log.clear();
    humanSuggestionCount = 0;
    lastResult = null;
    humanWon = null;
    phase = GamePhase.humanChoosing;
    log.add(LogEntry('事件発生。${names[0]} が捜査を開始する。'));
    _maybeRunCpuFrom();
  }

  PlayerSeat get human => engine.players[humanIndex];
  bool get isHumanTurn =>
      engine.current == humanIndex && !engine.gameOver;

  List<int> get caseHolderColumn => List.generate(engine.numPlayers + 1, (i) => i);

  String holderName(int holder) {
    if (holder == engine.numPlayers) return '解';
    return engine.players[holder].name;
  }

  // ---- 人間の操作 ----

  /// 人間の推理を実行。結果をリビールフェーズで保持。
  void humanSuggest(List<int> cards) {
    if (!isHumanTurn || phase != GamePhase.humanChoosing) return;
    final res = engine.resolveSuggestion(humanIndex, cards);
    humanSuggestionCount++;
    lastResult = res;
    _recordHumanObservation(res);
    _logSuggestion(res, suggesterIsHuman: true);
    phase = GamePhase.revealing;
    notifyListeners();
  }

  /// リビールを閉じて手番を進める。
  void dismissReveal() {
    if (phase != GamePhase.revealing) return;
    lastResult = null;
    if (engine.gameOver) {
      _finish();
      return;
    }
    engine.advanceTurn();
    phase = GamePhase.humanChoosing;
    notifyListeners();
    _maybeRunCpuFrom();
  }

  /// 人間の告発。
  void humanAccuse(List<int> cards) {
    if (!isHumanTurn || phase != GamePhase.humanChoosing) return;
    final correct = engine.resolveAccusation(humanIndex, cards);
    final names = cards.map((c) => cardById(c).name).join(' / ');
    if (correct) {
      log.add(LogEntry('${human.name} の告発: $names … 正解！事件解決。',
          highlight: true));
      humanWon = true;
    } else {
      log.add(LogEntry('${human.name} の告発: $names … 誤り。捜査から外れる。',
          highlight: true));
      humanWon = false;
    }
    _finish();
  }

  // ---- CPU 自動進行 ----

  /// 現在の手番がCPUなら一連のCPU手番を進める。UIから遅延付きで呼ばれる。
  Future<void> _maybeRunCpuFrom() async {
    while (!engine.gameOver && engine.current != humanIndex) {
      phase = GamePhase.cpuThinking;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 850));
      if (engine.gameOver) break;
      _runOneCpuTurn();
      if (engine.gameOver) {
        await Future.delayed(const Duration(milliseconds: 400));
        _finish();
        return;
      }
      engine.advanceTurn();
    }
    if (!engine.gameOver) {
      phase = GamePhase.humanChoosing;
      notifyListeners();
    }
  }

  void _runOneCpuTurn() {
    final seat = engine.currentPlayer;
    // まず告発判断
    final acc = ai.decideAccusation(seat);
    if (acc != null) {
      final correct = engine.resolveAccusation(seat.index, acc);
      final names = acc.map((c) => cardById(c).name).join(' / ');
      log.add(LogEntry(
          '${seat.name} の告発: $names … ${correct ? "正解！" : "誤り。脱落。"}',
          highlight: true));
      notifyListeners();
      return;
    }
    // 推理
    final cards = ai.decideSuggestion(seat);
    final res = engine.resolveSuggestion(seat.index, cards);
    // 人間視点の観測（公開情報のみ）を補助ノートへ
    _recordHumanObservation(res);
    _logSuggestion(res, suggesterIsHuman: false);
    notifyListeners();
  }

  // ---- 補助ノートの自動記入（直接観測のみ） ----

  void _recordHumanObservation(SuggestionResult res) {
    final canSeeCard = res.suggester == humanIndex;
    assist.observe(
      suggestion: res.cards,
      passers: res.passers,
      refuter: res.refuter,
      shownCard: canSeeCard ? res.shownCard : null,
      recordClauses: false,
    );
  }

  void _logSuggestion(SuggestionResult res, {required bool suggesterIsHuman}) {
    final sName = engine.players[res.suggester].name;
    final names = res.cards.map((c) => cardById(c).name).join(' / ');
    if (res.refuter == null) {
      log.add(LogEntry('$sName の推理: $names → 誰も反証できず！'));
    } else {
      final rName = engine.players[res.refuter!].name;
      if (suggesterIsHuman && res.shownCard != null) {
        log.add(LogEntry(
            '$sName の推理: $names → $rName が「${cardById(res.shownCard!).name}」を提示',
            highlight: true));
      } else {
        log.add(LogEntry('$sName の推理: $names → $rName が反証'));
      }
    }
  }

  void _finish() {
    phase = GamePhase.finished;
    if (engine.winner == humanIndex) {
      humanWon = true;
    } else if (engine.gameOver && engine.winner != humanIndex) {
      humanWon ??= false;
    }
    notifyListeners();
  }

  // ---- ノート操作 ----

  /// 自動事実があるセルは編集不可。それ以外は blank→yes→no→blank。
  Cell autoFact(int card, int holder) => assist.grid[card][holder];

  bool isLocked(int card, int holder) =>
      assist.grid[card][holder] != Cell.unknown;

  void cycleNote(int card, int holder) {
    if (isLocked(card, holder)) return;
    final cur = noteMarks[card][holder];
    noteMarks[card][holder] =
        cur == Cell.unknown ? Cell.yes : (cur == Cell.yes ? Cell.no : Cell.unknown);
    notifyListeners();
  }

  Cell displayMark(int card, int holder) {
    final auto = assist.grid[card][holder];
    if (auto != Cell.unknown) return auto;
    return noteMarks[card][holder];
  }
}
