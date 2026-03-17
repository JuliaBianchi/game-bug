import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/material.dart' show LinearGradient, Alignment;

import 'level_theme.dart';

/// Gradiente de céu temático por fase.
class SkyBackground extends PositionComponent {
  final LevelTheme theme;
  late final Paint _paint;

  SkyBackground({required Vector2 gameSize, this.theme = LevelTheme.grass})
    : super(size: gameSize, position: Vector2.zero());

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _paint = Paint()..shader = _buildShader(size.toRect());
  }

  Shader _buildShader(Rect rect) {
    switch (theme) {
      case LevelTheme.grass:
        // Floresta: Luz solar filtrando suavemente (amarelo claro no topo)
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE082), Color(0xFF42A5F5), Color(0xFFB3E5FC)],
          stops: [0.0, 0.3, 1.0],
        ).createShader(rect);

      case LevelTheme.sand:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE65100), Color(0xFFFF8F00), Color(0xFFFFE082)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(rect);

      case LevelTheme.fire:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A0000), Color(0xFF6D1A00), Color(0xFFBF360C)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(rect);

      case LevelTheme.water:
        // Oceano: Difusa e subaquática (azul profundo com gradiente suave)
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF001233), Color(0xFF002171), Color(0xFF01579B)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(rect);

      // ── Praia: céu azul tropical com horizonte turquesa ──────────
      case LevelTheme.beach:
        // Praia: Iluminação brilhante e ensolarada
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFEE58), Color(0xFF29B6F6), Color(0xFFB3E5FC)],
          stops: [0.0, 0.4, 1.0],
        ).createShader(rect);

      // ── Neve: céu branco-azulado, frio e nublado ─────────────────
      case LevelTheme.snow:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF90CAF9), Color(0xFFBBDEFB), Color(0xFFE3F2FD)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(rect);

      // ── Noite: roxo profundo com brilho de lua ────────────────────
      case LevelTheme.night:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D0720), Color(0xFF1A0A40), Color(0xFF2E1F8C)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(rect);

      // ── Ruínas: sépia escuro como entardecer em ruínas ────────────
      case LevelTheme.ruins:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A120A), Color(0xFF3E2518), Color(0xFF6A4A30)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(rect);

      // ── Tempestade: cinza-chumbo com azul elétrico ────────────────
      case LevelTheme.storm:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A0A14), Color(0xFF102027), Color(0xFF263238)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(rect);

      // ── Morte: vermelho-sangue para preto absoluto ────────────────
      case LevelTheme.death:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D0000), Color(0xFF3E0000), Color(0xFF8B0000)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(rect);
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), _paint);
  }
}
