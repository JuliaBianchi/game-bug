import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/material.dart' show Alignment, LinearGradient;

import 'level_theme.dart';

/// Plataforma sólida temática — suporta 4 temas visuais.
class Platform extends PositionComponent {
  static const double surfaceHeight = 10.0;

  final LevelTheme theme;

  late final Paint _basePaint;
  late final Paint _surfacePaint;
  late final Paint _borderPaint;

  Platform({
    required Vector2 position,
    required double width,
    this.theme = LevelTheme.grass,
  }) : super(
         position: position,
         size: Vector2(width, 24),
         anchor: Anchor.topLeft,
       );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final palette = ThemePalette.palettes[theme]!;
    final rect = size.toRect();
    final surfaceRect = Rect.fromLTWH(0, 0, size.x, surfaceHeight);

    _basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.baseLight, palette.baseDark],
      ).createShader(rect);

    _surfacePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.topLight, palette.topDark],
      ).createShader(surfaceRect);

    _borderPaint = Paint()..color = palette.topBorder;
  }

  @override
  void render(Canvas canvas) {
    const rounding = Radius.circular(4);
    final rect = size.toRect();

    // ── Base (corpo da plataforma) ────────────────────────────────
    _drawPixelBlock(canvas, rect, _basePaint);

    // ── Superfície (topo) ─────────────────────────────────────────
    final surfaceRect = Rect.fromLTWH(0, 0, size.x, surfaceHeight);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        surfaceRect,
        topLeft: rounding,
        topRight: rounding,
      ),
      _surfacePaint,
    );

    // ── Borda superior ────────────────────────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, 0, size.x, 3),
        topLeft: rounding,
        topRight: rounding,
      ),
      _borderPaint,
    );

    // ── Detalhes por tema ─────────────────────────────────────────
    _renderThemeDetail(canvas);

    // ── Linhas de tijolinho (pixel-art) ───────────────────────────
    _drawBrickLines(canvas, rect);
  }

  void _drawPixelBlock(Canvas canvas, Rect rect, Paint paint) {
    const r = Radius.circular(4);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, r), paint);
  }

  void _drawBrickLines(Canvas canvas, Rect rect) {
    final linePaint = Paint()
      ..color = const Color(0x22000000)
      ..strokeWidth = 1.0;
    // linha horizontal separando superfície da base
    canvas.drawLine(
      Offset(0, surfaceHeight),
      Offset(rect.width, surfaceHeight),
      linePaint,
    );
    // linhas verticais "tijolos" na base
    final cols = (size.x / 16).floor();
    for (int i = 1; i < cols; i++) {
      final x = i * 16.0 + (((i ~/ 2) % 2 == 0) ? 0 : 8);
      if (x < size.x) {
        canvas.drawLine(
          Offset(x, surfaceHeight + 2),
          Offset(x, rect.height - 2),
          linePaint,
        );
      }
    }
  }

  void _renderThemeDetail(Canvas canvas) {
    switch (theme) {
      case LevelTheme.grass:
        // Floresta: Tufos de grama e pequenas raízes
        final bladePaint = Paint()
          ..color =
              ThemePalette.palettes[theme]!.detailColor ??
              const Color(0xFF6DD94A)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        final bladeCount = (size.x / 10).floor();
        for (int i = 0; i < bladeCount; i++) {
          final x = 5.0 + i * 10.0;
          if (i % 2 == 0) {
            canvas.drawLine(Offset(x, 0), Offset(x - 3, -6), bladePaint);
            canvas.drawLine(Offset(x + 2, 0), Offset(x + 4, -5), bladePaint);
          }
          // Raízes pequenas penduradas
          if (i % 4 == 0) {
            canvas.drawLine(Offset(x, 10), Offset(x + 2, 18), bladePaint..strokeWidth = 1);
          }
        }
      case LevelTheme.beach:
        // Ondas tropicais turquesa
        final wavePaint = Paint()
          ..color = const Color(0xFFFFF9C4)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 12).floor(); i++) {
          final x = i * 12.0;
          canvas.drawArc(Rect.fromLTWH(x, 2, 12, 5), 0, 3.14, false, wavePaint);
        }
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight * 0.4),
          Paint()..color = const Color(0x3300BFFF),
        );
      case LevelTheme.sand:
        // Ondas de areia
        final wavePaint = Paint()
          ..color = const Color(0xFFE8D5AA)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 14).floor(); i++) {
          final x = i * 14.0 + 3;
          canvas.drawArc(Rect.fromLTWH(x, 2, 10, 5), 0, 3.14, false, wavePaint);
        }
      case LevelTheme.fire:
        // Chamas no topo
        final flamePaint = Paint()
          ..color = const Color(0xFFFFCC02)
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 10).floor(); i++) {
          final x = 5.0 + i * 10.0;
          if (i % 2 == 0) {
            canvas.drawLine(Offset(x, 0), Offset(x - 2, -7), flamePaint);
          } else {
            canvas.drawLine(Offset(x, 0), Offset(x + 1, -5), flamePaint);
          }
        }
        final glowPaint = Paint()..color = const Color(0x33FF6600);
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight + 2),
          glowPaint,
        );
      case LevelTheme.water:
        // Oceano: Ondas e corais pequenos pendurados
        final wavePaint = Paint()
          ..color = const Color(0xAAB2EBF2)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 12).floor(); i++) {
          final x = i * 12.0;
          canvas.drawArc(
            Rect.fromLTWH(x, 3, 12, 5),
            3.14,
            3.14,
            false,
            wavePaint,
          );
        }
        // Coral pequeno pendurado
        final coralPaint = Paint()..color = ThemePalette.palettes[theme]!.detailColor!..style = PaintingStyle.fill;
        for (int i = 0; i < (size.x / 30).floor(); i++) {
          canvas.drawCircle(Offset(10 + i * 30.0, 18), 3, coralPaint);
        }
      case LevelTheme.snow:
        // Cristais de gelo / brilho branco
        final shinePaint = Paint()..color = const Color(0xCCFFFFFF);
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight * 0.5),
          shinePaint,
        );
        final crystalPaint = Paint()
          ..color = const Color(0xAAB3D9F5)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 10).floor(); i++) {
          final x = 5.0 + i * 10.0;
          if (i % 3 == 0) {
            canvas.drawLine(Offset(x, 0), Offset(x, -5), crystalPaint);
            canvas.drawLine(Offset(x - 3, -2), Offset(x + 3, -2), crystalPaint);
          }
        }
      case LevelTheme.night:
        // Brilho roxo lunar
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight + 2),
          Paint()..color = const Color(0x44AA88FF),
        );
        final starPaint = Paint()
          ..color = const Color(0xCCB0A0FF)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 14).floor(); i++) {
          final x = 7.0 + i * 14.0;
          if (i % 2 == 0) {
            canvas.drawLine(Offset(x, 0), Offset(x - 2, -4), starPaint);
            canvas.drawLine(Offset(x + 1, 0), Offset(x + 3, -4), starPaint);
          }
        }
      case LevelTheme.ruins:
        // Rachaduras na pedra
        final crackPaint = Paint()
          ..color = const Color(0xFFBBAAA0)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 20).floor(); i++) {
          final x = 10.0 + i * 20.0;
          if (i % 3 != 2) {
            canvas.drawLine(
              Offset(x, 0),
              Offset(x + 3, surfaceHeight),
              crackPaint,
            );
          }
        }
      case LevelTheme.storm:
        // Brilho elétrico azul
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight * 0.5),
          Paint()..color = const Color(0x334488FF),
        );
        final boltPaint = Paint()
          ..color = const Color(0xAAB0BEC5)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 16).floor(); i++) {
          final x = 8.0 + i * 16.0;
          if (i % 4 == 0) {
            canvas.drawLine(Offset(x, 0), Offset(x - 2, -6), boltPaint);
            canvas.drawLine(Offset(x - 2, -6), Offset(x + 2, -10), boltPaint);
          }
        }
      case LevelTheme.death:
        // Chamas vermelhas
        final flamePaint = Paint()
          ..color = const Color(0xFFFF1A1A)
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 9).floor(); i++) {
          final x = 4.0 + i * 9.0;
          canvas.drawLine(
            Offset(x, 0),
            Offset(x + (i.isEven ? -3 : 2), -8),
            flamePaint,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight + 2),
          Paint()..color = const Color(0x44FF0000),
        );
    }
  }

  bool checkLanding({
    required double prevBottom,
    required double newBottom,
    required double objLeft,
    required double objRight,
  }) {
    final top = position.y;
    final left = position.x;
    final right = position.x + size.x;
    if (prevBottom > top + 15) return false;
    if (newBottom < top) return false;
    return objRight > left && objLeft < right;
  }
}
