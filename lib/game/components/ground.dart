import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' show Alignment, LinearGradient;

import 'level_theme.dart';

/// Chão do jogo — temático, com hitbox para colisão.
class Ground extends PositionComponent {
  static const double groundHeight = 180.0;
  static const double surfaceHeight = 14.0;

  final LevelTheme theme;
  final List<Rect>? waterGaps;

  late final Paint _basePaint;
  late final Paint _surfacePaint;
  late final Paint _borderPaint;
  late final Paint _detailPaint;

  Ground({
    required double screenWidth,
    required double screenHeight,
    this.theme = LevelTheme.grass,
    this.waterGaps,
  }) : super(
         size: Vector2(screenWidth, groundHeight),
         position: Vector2(0, screenHeight - groundHeight),
       );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final palette = ThemePalette.palettes[theme]!;
    final rect = size.toRect();
    final surf = Rect.fromLTWH(0, 0, size.x, surfaceHeight);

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
      ).createShader(surf);

    _borderPaint = Paint()..color = palette.topBorder;

    _detailPaint = Paint()
      ..color = palette.detailColor ?? palette.topLight
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    add(RectangleHitbox(size: size, collisionType: CollisionType.passive));
  }

  @override
  void render(Canvas canvas) {
    if (waterGaps != null && waterGaps!.isNotEmpty) {
      canvas.save();
      // Criar um path que exclui os vãos de água
      final groundPath = Path()..addRect(size.toRect());
      for (final gap in waterGaps!) {
        groundPath.addRect(gap);
      }
      // Usar even-odd wrap para subtrair os retângulos do chão
      canvas.clipPath(groundPath, doAntiAlias: true);
      
      // ── Base (corpo do chão) ──────────────────────────────────────
      canvas.drawRect(size.toRect(), _basePaint);

      // ── Linhas de tijolinho ───────────────────────────────────────
      _drawBrickPattern(canvas);

      // ── Superfície (camada de topo) ───────────────────────────────
      canvas.drawRect(Rect.fromLTWH(0, 0, size.x, surfaceHeight), _surfacePaint);

      // ── Borda superior ────────────────────────────────────────────
      canvas.drawRect(Rect.fromLTWH(0, 0, size.x, 3), _borderPaint);

      // ── Detalhes por tema ─────────────────────────────────────────
      _renderThemeDetail(canvas);
      
      canvas.restore();

      // Renderizar água nos vãos (sem clipping)
      final waterPaint = Paint()..color = const Color(0xFF42A5F5);
      final waterDeepPaint = Paint()..color = const Color(0xFF1E88E5);
      
      for (final gap in waterGaps!) {
         // Água na superfície
         canvas.drawRect(Rect.fromLTWH(gap.left, 0, gap.width, surfaceHeight), waterPaint);
         // Água profunda
         canvas.drawRect(Rect.fromLTWH(gap.left, surfaceHeight, gap.width, groundHeight - surfaceHeight), waterDeepPaint);
         
         // Ondas simples na água
         final wavePaint = Paint()
           ..color = const Color(0xFFBBDEFB)
           ..style = PaintingStyle.stroke
           ..strokeWidth = 1.5;
         
         for (double wx = gap.left + 5; wx < gap.right - 5; wx += 20) {
           canvas.drawArc(
             Rect.fromLTWH(wx, surfaceHeight * 0.4, 10, 5),
             0, 3.14, false, wavePaint
           );
         }
      }
    } else {
      // ── Base (corpo do chão) ──────────────────────────────────────
      canvas.drawRect(size.toRect(), _basePaint);

      // ── Linhas de tijolinho ───────────────────────────────────────
      _drawBrickPattern(canvas);

      // ── Superfície (camada de topo) ───────────────────────────────
      canvas.drawRect(Rect.fromLTWH(0, 0, size.x, surfaceHeight), _surfacePaint);

      // ── Borda superior ────────────────────────────────────────────
      canvas.drawRect(Rect.fromLTWH(0, 0, size.x, 3), _borderPaint);

      // ── Detalhes por tema ─────────────────────────────────────────
      _renderThemeDetail(canvas);
    }
  }

  void _drawBrickPattern(Canvas canvas) {
    final linePaint = Paint()
      ..color = const Color(0x22000000)
      ..strokeWidth = 1.0;
    // linha horizontal separando superfície da base
    canvas.drawLine(
      Offset(0, surfaceHeight),
      Offset(size.x, surfaceHeight),
      linePaint,
    );
    // grade de tijolinhos na base
    const rowH = 16.0;
    final rows = ((groundHeight - surfaceHeight) / rowH).ceil();
    for (int row = 0; row < rows; row++) {
      final y = surfaceHeight + row * rowH;
      final offset = (row % 2 == 0) ? 0.0 : 12.0;
      canvas.drawLine(Offset(0, y), Offset(size.x, y), linePaint);
      int col = 0;
      while (true) {
        final x = offset + col * 24.0;
        if (x >= size.x) break;
        canvas.drawLine(Offset(x, y), Offset(x, y + rowH), linePaint);
        col++;
      }
    }
  }

  void _renderThemeDetail(Canvas canvas) {
    switch (theme) {
      case LevelTheme.grass:
        // Floresta: Tufos de grama, raízes, pequenos riachos e pontes de corda
        final bladeCount = (size.x / 14).floor();
        for (int i = 0; i < bladeCount; i++) {
          final x = 7.0 + i * 14.0;
          if (i % 3 == 0) {
            canvas.drawLine(Offset(x, 0), Offset(x - 4, -8), _detailPaint);
            canvas.drawLine(Offset(x + 3, 0), Offset(x + 6, -7), _detailPaint);
          }
          // Raízes intrincadas na base
          if (i % 5 == 0) {
            final rootPath = Path()
              ..moveTo(x, surfaceHeight)
              ..quadraticBezierTo(
                x + 10,
                surfaceHeight + 20,
                x - 5,
                surfaceHeight + 45,
              );
            canvas.drawPath(rootPath, _detailPaint..strokeWidth = 1.5);
          }
        }

        // O código anterior de drawBridge foi removido para deixar apenas a ponte central do jogo.
      case LevelTheme.beach:
        // Ondas tropicais + brilho turquesa
        final wavePaint = Paint()
          ..color = const Color(0xFFFFF9C4)
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 18).floor(); i++) {
          canvas.drawArc(
            Rect.fromLTWH(i * 18.0, 3, 16, 7),
            0,
            3.14,
            false,
            wavePaint,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight * 0.4),
          Paint()..color = const Color(0x3300BFFF),
        );
      case LevelTheme.sand:
        // Deserto: Ondas de areia e dunas sutis
        final wavePaint = Paint()
          ..color =
              ThemePalette.palettes[theme]!.detailColor ??
              const Color(0xFFDEB887)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 20).floor(); i++) {
          canvas.drawArc(
            Rect.fromLTWH(i * 20.0, 4, 18, 7),
            0,
            3.14,
            false,
            wavePaint,
          );
        }
        // Dunas na base
        final dunePaint = Paint()..color = const Color(0x33A0784F);
        for (int i = 0; i < 8; i++) {
          final dx = i * (size.x / 8);
          final path = Path()
            ..moveTo(dx, groundHeight)
            ..quadraticBezierTo(
              dx + size.x / 16,
              surfaceHeight + 40,
              dx + size.x / 8,
              groundHeight,
            );
          canvas.drawPath(path, dunePaint);
        }
      case LevelTheme.fire:
        // Chamas sobre a superfície
        final flamePaint = Paint()
          ..color = const Color(0xFFFFCC02)
          ..strokeWidth = 2.2
          ..style = PaintingStyle.stroke;
        final flamePaint2 = Paint()
          ..color = const Color(0xFFFF6600)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        final count = (size.x / 12).floor();
        for (int i = 0; i < count; i++) {
          final x = 6.0 + i * 12.0;
          final h = (i % 3 == 0) ? 12.0 : (i % 3 == 1 ? 8.0 : 10.0);
          canvas.drawLine(Offset(x, 0), Offset(x - 2, -h), flamePaint);
          canvas.drawLine(
            Offset(x + 3, 0),
            Offset(x + 2, -(h * 0.7)),
            flamePaint2,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight + 4),
          Paint()..color = const Color(0x22FF6600),
        );
      case LevelTheme.water:
        // Oceano: Ondas, corais e algas
        final wavePaint = Paint()
          ..color = const Color(0xAAB2EBF2)
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 16).floor(); i++) {
          canvas.drawArc(
            Rect.fromLTWH(i * 16.0, 4, 16, 7),
            3.14,
            3.14,
            false,
            wavePaint,
          );
        }
        // Algas e Corais na base
        final coralPaint = Paint()
          ..color = ThemePalette.palettes[theme]!.detailColor!
          ..strokeWidth = 2;
        for (int i = 0; i < 10; i++) {
          final cx = 15.0 + i * (size.x / 10);
          // Alga
          final algaPath = Path()
            ..moveTo(cx, groundHeight)
            ..quadraticBezierTo(
              cx + 5,
              surfaceHeight + 50,
              cx,
              surfaceHeight + 20,
            );
          canvas.drawPath(algaPath, coralPaint..style = PaintingStyle.stroke);
          // Coral pequeno
          canvas.drawCircle(
            Offset(cx + 8, groundHeight - 10),
            4,
            coralPaint..style = PaintingStyle.fill,
          );
        }
      case LevelTheme.snow:
        // Camada de neve branca brilhante
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight * 0.6),
          Paint()..color = const Color(0xCCFFFFFF),
        );
        final snowPaint = Paint()
          ..color = const Color(0xAAB3D9F5)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 18).floor(); i++) {
          final x = 9.0 + i * 18.0;
          canvas.drawLine(Offset(x, 0), Offset(x, -7), snowPaint);
          canvas.drawLine(Offset(x - 4, -3), Offset(x + 4, -3), snowPaint);
        }
      case LevelTheme.night:
        // Brilho de lua roxa + pó estelar
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight + 3),
          Paint()..color = const Color(0x44AA88FF),
        );
        final starPaint = Paint()
          ..color = const Color(0xBBB0A0FF)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 16).floor(); i++) {
          final x = 8.0 + i * 16.0;
          if (i % 2 == 0) {
            canvas.drawLine(Offset(x, 0), Offset(x - 3, -6), starPaint);
            canvas.drawLine(Offset(x, 0), Offset(x + 3, -6), starPaint);
          }
        }
      case LevelTheme.ruins:
        // Pedras e rachaduras sépia
        final crackPaint = Paint()
          ..color = const Color(0xFFBBAAA0)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 22).floor(); i++) {
          final x = 11.0 + i * 22.0;
          canvas.drawLine(
            Offset(x, 0),
            Offset(x + 4, surfaceHeight),
            crackPaint,
          );
          canvas.drawLine(
            Offset(x + 4, surfaceHeight / 2),
            Offset(x + 8, surfaceHeight * 0.8),
            crackPaint,
          );
        }
        final stonePaint = Paint()..color = const Color(0x44585048);
        for (int i = 0; i < 10; i++) {
          final cx = 18.0 + i * (size.x / 10);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, surfaceHeight + 18),
              width: 16,
              height: 9,
            ),
            stonePaint,
          );
        }
      case LevelTheme.storm:
        // Faíscas elétricas azuis
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight * 0.5),
          Paint()..color = const Color(0x334488FF),
        );
        final boltPaint = Paint()
          ..color = const Color(0xAAB0BEC5)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        for (int i = 0; i < (size.x / 18).floor(); i++) {
          if (i % 3 == 0) {
            final x = 9.0 + i * 18.0;
            canvas.drawLine(Offset(x, 0), Offset(x - 3, -7), boltPaint);
            canvas.drawLine(Offset(x - 3, -7), Offset(x + 3, -12), boltPaint);
          }
        }
      case LevelTheme.death:
        // Morte: Chamas de sangue e lápides
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.x, surfaceHeight + 4),
          Paint()..color = const Color(0x44FF0000),
        );
        final tombPaint = Paint()..color = const Color(0xFF333333);
        final count = (size.x / 40).floor();
        for (int i = 0; i < count; i++) {
          if (i % 2 == 0) {
            final x = 20.0 + i * 40.0;
            // Lápide simples
            canvas.drawRRect(
              RRect.fromRectAndCorners(
                Rect.fromLTWH(x, surfaceHeight + 10, 20, 30),
                topLeft: const Radius.circular(10),
                topRight: const Radius.circular(10),
              ),
              tombPaint,
            );
          }
        }
    }
  }
}
