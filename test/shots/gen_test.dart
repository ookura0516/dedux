// Soft-render Google Play screenshots for DEDUX: MYSTERY FILES without a
// simulator. Renders the real app screens into 1242x2688 PNGs with proper
// Japanese text + emoji (no tofu, no black screens).
//
// Run: flutter test test/shots/gen_test.dart  -> PNGs land in test/shots/out/
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dedux/theme.dart';
import 'package:dedux/game/cards.dart';
import 'package:dedux/state/game_state.dart';
import 'package:dedux/state/stats.dart';
import 'package:dedux/ui/home_screen.dart';
import 'package:dedux/ui/howto_screen.dart';
import 'package:dedux/ui/setup_screen.dart';
import 'package:dedux/ui/game_screen.dart';
import 'package:dedux/ui/result_screen.dart';

import 'package:provider/provider.dart';

const _fallback = ['AppleEmoji'];

/// Re-apply 'JP' font to theme + button/chip themes so Material labels fall back
/// to the CJK font instead of rendering tofu.
ThemeData _themed() {
  final base = buildDeduxTheme();
  const label = TextStyle(
    fontFamily: 'JP',
    fontFamilyFallback: _fallback,
    fontWeight: FontWeight.w700,
    fontSize: 16,
  );
  return base.copyWith(
    textTheme:
        base.textTheme.apply(fontFamily: 'JP', fontFamilyFallback: _fallback),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DeduxColors.gold,
        foregroundColor: const Color(0xFF1A1206),
        textStyle: label,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DeduxColors.ink,
        side: const BorderSide(color: Color(0x44FFFFFF)),
        textStyle: label,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: label),
    ),
    chipTheme: base.chipTheme.copyWith(
      labelStyle:
          const TextStyle(fontFamily: 'JP', fontFamilyFallback: _fallback),
    ),
  );
}

Future<void> _capture(WidgetTester tester, Widget home, String name) async {
  final key = GlobalKey();
  tester.view.physicalSize = const Size(414, 896);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _themed(),
        home: DefaultTextStyle(
          style: const TextStyle(
              fontFamily: 'JP', fontFamilyFallback: _fallback),
          child: home,
        ),
      ),
    ),
  );
  // Drain any plugin exceptions (SharedPreferences etc.) from initState.
  tester.takeException();
  await tester.pump(const Duration(milliseconds: 60));
  await tester.pump(const Duration(milliseconds: 350));
  tester.takeException();

  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  late final Uint8List bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = png!.buffer.asUint8List();
    image.dispose();
  });
  final dir = Directory('test/shots/out')..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes);
}

/// Build a game seeded deterministically, then drive it to a mid-game state so
/// the log + hand strip are populated.
GameState _midGame() {
  final gs = GameState();
  gs.start(
    numPlayers: 4,
    names: const ['あなた', 'ワトソン警部', 'ホームズ', 'ポアロ補佐'],
    isHuman: const [true, false, false, false],
    seed: 7,
  );
  // If CPUs went first, they auto-run; ensure it's the human's turn by
  // performing a couple of human suggestions to fill the log.
  int guard = 0;
  while (gs.phase != GamePhase.humanChoosing && guard++ < 8) {
    // CPU thinking uses async delays; in tests those never fire, so just fall
    // through — start() already ran synchronous CPU turns up to the human.
    break;
  }
  return gs;
}

/// Perform a human suggestion (deterministic card pick per category) to build
/// clue log entries, ending in the revealing phase.
void _humanSuggest(GameState gs, List<int> cards) {
  if (gs.phase == GamePhase.humanChoosing && gs.isHumanTurn) {
    gs.humanSuggest(cards);
  }
}

void main() {
  setUpAll(() async {
    // Mock SharedPreferences so Stats.load() returns real numbers.
    SharedPreferences.setMockInitialValues({
      'dedux_played': 24,
      'dedux_wins': 15,
      'dedux_best_turns': 6,
    });
    const fonts = {
      'JP': 'test/shots/jp.ttc',
      'MaterialIcons': 'test/shots/micons.otf',
      'AppleEmoji': '/System/Library/Fonts/Apple Color Emoji.ttc',
    };
    for (final e in fonts.entries) {
      final f = File(e.value);
      if (!f.existsSync()) continue;
      final b = f.readAsBytesSync();
      await (FontLoader(e.key)
            ..addFont(Future.value(ByteData.view(b.buffer))))
          .load();
    }
  });

  testWidgets('01 home', (t) async {
    await _capture(t, const HomeScreen(), '01_home');
  });

  testWidgets('02 howto', (t) async {
    await _capture(t, const HowToScreen(), '02_howto');
  });

  testWidgets('03 setup', (t) async {
    await _capture(t, const SetupScreen(), '03_setup');
  });

  testWidgets('04 game', (t) async {
    final gs = _midGame();
    // Seed some deduction: suspect / place / method ids.
    _humanSuggest(gs, [0, 6, 12]);
    await _capture(
      t,
      ChangeNotifierProvider<GameState>.value(
        value: gs,
        child: const GameScreen(),
      ),
      '04_game',
    );
  });

  testWidgets('05 result', (t) async {
    final gs = _midGame();
    // Drive to a human win: accuse the true solution.
    gs.humanAccuse(gs.engine.solution);
    await _capture(
      t,
      ChangeNotifierProvider<GameState>.value(
        value: gs,
        child: const ResultScreen(),
      ),
      '05_result',
    );
  });
}
