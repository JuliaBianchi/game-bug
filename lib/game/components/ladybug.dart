import 'dart:ui';

import 'package:flame/components.dart';

/// Inimigo joaninha preta — patrulha entre [patrolLeft] e [patrolRight].
/// Causa dano de meia vida ao toque.
class Ladybug extends PositionComponent {
  static const double _speed = 55.0;
  static const double _radius = 12.0;

  final double patrolLeft;
  final double patrolRight;

  double _direction = 1.0; // 1 = direita, -1 = esquerda

  // ── Paints estáticos (compartilhados) ──────────────────────────
  static final _bodyPaint = Paint()..color = const Color(0xFF1A1A1A); // corpo preto
  static final _shellPaint = Paint()..color = const Color(0xFF2C2C2C); // élitros
  static final _spotPaint = Paint()..color = const Color(0xFF0A0A0A); // pontos
  static final _eyePaint = Paint()..color = const Color(0xFFFFFFFF); // olhos
  static final _pupilPaint = Paint()..color = const Color(0xFF000000); // pupilas
  static final _legPaint = Paint()
    ..color = const Color(0xFF1A1A1A)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  static final _shinyPaint = Paint()..color = const Color(0x33FFFFFF); // brilho

  // Hitbox (rect de colisão)
  Rect get hitRect =>
      Rect.fromCircle(center: Offset(position.x + _radius, position.y + _radius), radius: _radius * 0.8);

  Ladybug({required Vector2 position, required this.patrolLeft, required this.patrolRight})
    : super(position: position, size: Vector2.all(_radius * 2));

  @override
  void update(double dt) {
    super.update(dt);

    position.x += _direction * _speed * dt;

    // Inverte ao bater nos limites da patrulha
    if (position.x + _radius * 2 >= patrolRight) {
      position.x = patrolRight - _radius * 2;
      _direction = -1.0;
    } else if (position.x <= patrolLeft) {
      position.x = patrolLeft;
      _direction = 1.0;
    }
  }

  @override
  void render(Canvas canvas) {
    final cx = _radius;
    final cy = _radius;

    // ── Pernas (atrás do corpo) ──────────────────────────────────
    final legOffsets = [
      [_radius * 0.3, _radius * 0.2],
      [_radius * 0.3, _radius * 0.6],
      [_radius * 0.3, _radius * 1.0],
      [_radius * 1.7, _radius * 0.2],
      [_radius * 1.7, _radius * 0.6],
      [_radius * 1.7, _radius * 1.0],
    ];
    for (int i = 0; i < legOffsets.length; i++) {
      final lx = legOffsets[i][0];
      final ly = legOffsets[i][1];
      final isLeft = i < 3;
      canvas.drawLine(
        Offset(lx, ly),
        Offset(isLeft ? lx - _radius * 0.7 : lx + _radius * 0.7, ly - _radius * 0.2),
        _legPaint,
      );
    }

    // ── Cabeça (pequena) ────────────────────────────────────────
    final headX = _direction >= 0 ? cx + _radius * 0.7 : cx - _radius * 0.7;
    canvas.drawCircle(Offset(headX, cy - _radius * 0.45), _radius * 0.42, _bodyPaint);

    // ── Corpo principal (elipsoide) ──────────────────────────────
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + _radius * 0.1), width: _radius * 1.8, height: _radius * 1.7),
      _bodyPaint,
    );

    // ── Élitros (dois élitros separados por linha central) ───────
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - _radius * 0.25, cy + _radius * 0.15),
        width: _radius * 0.9,
        height: _radius * 1.5,
      ),
      _shellPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + _radius * 0.25, cy + _radius * 0.15),
        width: _radius * 0.9,
        height: _radius * 1.5,
      ),
      _shellPaint,
    );

    // ── Pontos característicos (3 pontinhos) ─────────────────────
    final spots = [
      Offset(cx - _radius * 0.45, cy - _radius * 0.15),
      Offset(cx + _radius * 0.45, cy - _radius * 0.15),
      Offset(cx, cy + _radius * 0.45),
    ];
    for (final s in spots) {
      canvas.drawCircle(s, _radius * 0.18, _spotPaint);
    }

    // ── Linha central (divisão dos élitros) ──────────────────────
    canvas.drawLine(Offset(cx, cy - _radius * 0.7), Offset(cx, cy + _radius * 0.85), _legPaint);

    // ── Olhos ────────────────────────────────────────────────────
    final eyeOffsetX = _direction >= 0 ? _radius * 0.25 : -_radius * 0.25;
    canvas.drawCircle(
      Offset(headX - eyeOffsetX * 0.5 + _radius * 0.12, cy - _radius * 0.52),
      _radius * 0.15,
      _eyePaint,
    );
    canvas.drawCircle(
      Offset(headX - eyeOffsetX * 0.5 - _radius * 0.12, cy - _radius * 0.52),
      _radius * 0.15,
      _eyePaint,
    );
    canvas.drawCircle(
      Offset(headX - eyeOffsetX * 0.5 + _radius * 0.12, cy - _radius * 0.52),
      _radius * 0.07,
      _pupilPaint,
    );
    canvas.drawCircle(
      Offset(headX - eyeOffsetX * 0.5 - _radius * 0.12, cy - _radius * 0.52),
      _radius * 0.07,
      _pupilPaint,
    );

    // ── Brilho no corpo ──────────────────────────────────────────
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - _radius * 0.2, cy - _radius * 0.2),
        width: _radius * 0.5,
        height: _radius * 0.3,
      ),
      _shinyPaint,
    );
  }
}
