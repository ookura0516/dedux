import 'package:shared_preferences/shared_preferences.dart';

/// 通算成績（完全ローカル）。
class Stats {
  int played;
  int wins;
  int bestTurns; // 勝利時の最短手数（自分の推理回数）。0=未記録

  Stats({this.played = 0, this.wins = 0, this.bestTurns = 0});

  static const _kPlayed = 'dedux_played';
  static const _kWins = 'dedux_wins';
  static const _kBest = 'dedux_best_turns';

  static Future<Stats> load() async {
    final p = await SharedPreferences.getInstance();
    return Stats(
      played: p.getInt(_kPlayed) ?? 0,
      wins: p.getInt(_kWins) ?? 0,
      bestTurns: p.getInt(_kBest) ?? 0,
    );
  }

  Future<void> recordResult({required bool won, required int turns}) async {
    played++;
    if (won) {
      wins++;
      if (turns > 0 && (bestTurns == 0 || turns < bestTurns)) {
        bestTurns = turns;
      }
    }
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kPlayed, played);
    await p.setInt(_kWins, wins);
    await p.setInt(_kBest, bestTurns);
  }
}
