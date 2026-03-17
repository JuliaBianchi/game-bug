import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/material.dart' show Alignment, RadialGradient;

/// Moeda colecionável com animação de rotação simulada.
class Coin extends PositionComponent with HasGameReference {
  static const double radius = 10.0;

  // ── Random compartilhado entre todas as instâncias ──────────────
  static final _rng = Random();

  bool collected = false;
  double _time = 0;

  // ── Paints pré-calculados (evita alocação a cada frame) ─────────
  late final Paint _shadowPaint;
  late final Paint _goldPaint;
  late final Paint _shinePaint;

  Coin({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(radius * 2),
        anchor: Anchor.center,
      );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Fase aleatória para não ficarem todas sincronizadas
    _time = _rng.nextDouble() * 2 * pi;

    // Pré-calcula os paints para evitar alocação no render()
    _shadowPaint = Paint()..color = const Color(0x44000000);
    _shinePaint = Paint()..color = const Color(0x88FFFFFF);
    _goldPaint = Paint()
      ..shader =
          RadialGradient(
            center: const Alignment(-0.4, -0.4),
            radius: 0.8,
            colors: const [
              Color(0xFFFFE066),
              Color(0xFFFFC200),
              Color(0xFFB8860B),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(radius, radius), radius: radius),
          );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!collected) _time += dt * 3;
  }

  @override
  void render(Canvas canvas) {
    if (collected) return;

    // Simula rotação 3D com escaleX (efeito de moeda girando)
    final scaleX = cos(_time).abs().clamp(0.15, 1.0);
    const cx = radius;
    const cy = radius;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(scaleX, 1.0);
    canvas.translate(-cx, -cy);

    // Sombra suave
    canvas.drawCircle(const Offset(cx + 1, cy + 1), radius, _shadowPaint);

    // Corpo da moeda — gradiente dourado (paint pré-calculado)
    canvas.drawCircle(const Offset(cx, cy), radius, _goldPaint);

    // Brilho interno
    canvas.drawCircle(
      const Offset(cx - radius * 0.3, cy - radius * 0.3),
      radius * 0.3,
      _shinePaint,
    );

    canvas.restore();
  }

  /// Tenta coletar a moeda. Retorna true se coletada com sucesso.
  bool tryCollect(Rect knightRect) {
    if (collected) return false;
    final coinRect = Rect.fromCircle(
      center: Offset(position.x, position.y),
      radius: radius * 0.9,
    );
    if (knightRect.overlaps(coinRect)) {
      collected = true;
      removeFromParent();
      return true;
    }
    return false;
  }
}
