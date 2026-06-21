import 'package:flutter/material.dart';

/// DEDUX: MYSTERY FILES — ノワール調のダークテーマ。
class DeduxColors {
  static const bg = Color(0xFF12151C);
  static const surface = Color(0xFF1B2029);
  static const surfaceAlt = Color(0xFF232A35);
  static const gold = Color(0xFFD8B45A); // 主アクセント（金）
  static const crimson = Color(0xFFC1424E); // 反証・告発（緋）
  static const ink = Color(0xFFE8E6DF); // 文字（生成り）
  static const inkDim = Color(0xFF95A0B0);
  static const ok = Color(0xFF63B07A);
}

ThemeData buildDeduxTheme() {
  const seed = DeduxColors.gold;
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: DeduxColors.surface,
      primary: DeduxColors.gold,
      secondary: DeduxColors.crimson,
    ),
    scaffoldBackgroundColor: DeduxColors.bg,
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: DeduxColors.bg,
      elevation: 0,
      centerTitle: true,
      foregroundColor: DeduxColors.ink,
    ),
    cardTheme: CardThemeData(
      color: DeduxColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0x22FFFFFF)),
      ),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: DeduxColors.ink,
      displayColor: DeduxColors.ink,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DeduxColors.gold,
        foregroundColor: const Color(0xFF1A1206),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DeduxColors.ink,
        side: const BorderSide(color: Color(0x44FFFFFF)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
