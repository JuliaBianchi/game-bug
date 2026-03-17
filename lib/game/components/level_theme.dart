import 'dart:ui';

/// Tema visual de uma fase — define as cores de plataformas, chão e céu.
enum LevelTheme {
  grass,
  beach,
  sand,
  fire,
  water,
  snow,
  night,
  ruins,
  storm,
  death,
}

// ────────────────────────────────────────────────────────────────────────────
// Paleta de cores por tema
// ────────────────────────────────────────────────────────────────────────────
class ThemePalette {
  // Cores do topo (camada "superfície")
  final Color topLight;
  final Color topDark;
  final Color topBorder;

  // Cores da base (camada "solo")
  final Color baseLight;
  final Color baseDark;

  // Detalhes/decorações na superfície (nullable = sem decoração)
  final Color? detailColor;

  // Cor de glow/brilho no topo para temas especiais
  final Color? glowColor;

  const ThemePalette({
    required this.topLight,
    required this.topDark,
    required this.topBorder,
    required this.baseLight,
    required this.baseDark,
    this.detailColor,
    this.glowColor,
  });

  static const Map<LevelTheme, ThemePalette> palettes = {
    // ── 1. Grama/Floresta (verde + terra) ────────────────────────────────────
    LevelTheme.grass: ThemePalette(
      topLight: Color(0xFF5DBB3E),
      topDark: Color(0xFF3E8E28),
      topBorder: Color(0xFF2E7D1A),
      baseLight: Color(0xFF8B5E3C),
      baseDark: Color(0xFF5C3317),
      detailColor: Color(0xFF6DD94A),
    ),

    // ── 2. Praia (areia clara + azul-turquesa) ────────────────────────────────
    LevelTheme.beach: ThemePalette(
      topLight: Color(0xFFF5E27A),
      topDark: Color(0xFFE8CA45),
      topBorder: Color(0xFFCFAD20),
      baseLight: Color(0xFFD4B44A), // Mostarda claro
      baseDark: Color(0xFF9E7E1A),  // Mostarda escuro
      detailColor: Color(0xFFFFF9C4),
      glowColor: Color(0x4400BFFF),
    ),

    // ── 3. Areia/Deserto (amarelo ocre + marrom claro) ─────────────────────────
    LevelTheme.sand: ThemePalette(
      topLight: Color(0xFFDEB887),
      topDark: Color(0xFFC49A6C),
      topBorder: Color(0xFFA0784F),
      baseLight: Color(0xFFCD853F),
      baseDark: Color(0xFF8B6914),
      detailColor: Color(0xFFE8D5AA),
    ),

    // ── 4. Fogo/Vulcão (laranja + vermelho) ────────────────────────────────────
    LevelTheme.fire: ThemePalette(
      topLight: Color(0xFFFFB300),
      topDark: Color(0xFFE65100),
      topBorder: Color(0xFFFF6F00),
      baseLight: Color(0xFF6D1A00),
      baseDark: Color(0xFF3E0000),
      detailColor: Color(0xFFFFCC02),
      glowColor: Color(0x55FF6600),
    ),

    // ── 5. Água/Oceano (ciano + azul) ──────────────────────────────────────────
    LevelTheme.water: ThemePalette(
      topLight: Color(0xFF80DEEA),
      topDark: Color(0xFF00ACC1),
      topBorder: Color(0xFF00796B),
      baseLight: Color(0xFF01579B),
      baseDark: Color(0xFF002171),
      detailColor: Color(0xAAB2EBF2),
    ),

    // ── 6. Neve/Gelo (branco + azul gelo) ─────────────────────────────────────
    LevelTheme.snow: ThemePalette(
      topLight: Color(0xFFE8F5FF),
      topDark: Color(0xFFB3D9F5),
      topBorder: Color(0xFF7EB8E0),
      baseLight: Color(0xFF90CAF9),
      baseDark: Color(0xFF1565C0),
      detailColor: Color(0xCCFFFFFF),
      glowColor: Color(0x33AADDFF),
    ),

    // ── 7. Noite/Lua (roxo escuro + cinza azulado) ─────────────────────────────
    LevelTheme.night: ThemePalette(
      topLight: Color(0xFF7B68EE),
      topDark: Color(0xFF4B3FA0),
      topBorder: Color(0xFF2E1F8C),
      baseLight: Color(0xFF2D2B55),
      baseDark: Color(0xFF111030),
      detailColor: Color(0xCCB0A0FF),
      glowColor: Color(0x44AA88FF),
    ),

    // ── 8. Ruínas (pedra marrom + cinza) ──────────────────────────────────────
    LevelTheme.ruins: ThemePalette(
      topLight: Color(0xFF9E8874),
      topDark: Color(0xFF6A5748),
      topBorder: Color(0xFF4A3828),
      baseLight: Color(0xFF585048),
      baseDark: Color(0xFF2E2820),
      detailColor: Color(0xFFBBAAA0),
    ),

    // ── 9. Tempestade (cinza escuro + roxo elétrico) ───────────────────────────
    LevelTheme.storm: ThemePalette(
      topLight: Color(0xFF78909C),
      topDark: Color(0xFF455A64),
      topBorder: Color(0xFF263238),
      baseLight: Color(0xFF37474F),
      baseDark: Color(0xFF102027),
      detailColor: Color(0xFFB0BEC5),
      glowColor: Color(0x4455AAFF),
    ),

    // ── 10. Morte/Final (preto + vermelho sangue) ─────────────────────────────
    LevelTheme.death: ThemePalette(
      topLight: Color(0xFF8B0000),
      topDark: Color(0xFF5C0000),
      topBorder: Color(0xFF3E0000),
      baseLight: Color(0xFF1A0000),
      baseDark: Color(0xFF0D0000),
      detailColor: Color(0xFFFF1A1A),
      glowColor: Color(0x55FF0000),
    ),
  };
}
