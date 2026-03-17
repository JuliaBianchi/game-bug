import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

/// Nuvem procedural animada que desloca da direita para a esquerda.
class Cloud extends PositionComponent {
  final double speed;
  final double _screenWidth;
  final List<_Puff> _puffs;

  // ── Random estático compartilhado entre todas as nuvens ─────────
  static final _rng = Random();

  // ── Paint pré-calculado — recriado apenas se a opacidade mudar ──
  late final Paint _paint;

  Cloud({
    required Vector2 position,
    required double scale,
    required this.speed,
    required double screenWidth,
    double opacity = 1.0,
  }) : _screenWidth = screenWidth,
       _puffs = _buildPuffs(scale),
       super(position: position) {
    _paint = Paint()..color = Color.fromARGB((255 * opacity).round(), 255, 255, 255);
  }

  /// Forma da nuvem: lista de círculos sobrepostos
  static List<_Puff> _buildPuffs(double scale) {
    return [
      _Puff(Offset(-40 * scale, 0), 28 * scale),
      _Puff(Offset(-15 * scale, -16 * scale), 32 * scale),
      _Puff(Offset(15 * scale, -20 * scale), 36 * scale),
      _Puff(Offset(45 * scale, -12 * scale), 30 * scale),
      _Puff(Offset(68 * scale, 0), 24 * scale),
    ];
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= speed * dt;

    // Quando sai da tela pela esquerda, reposiciona na direita
    // Usa o _rng estático em vez de criar nova instância de Random()
    if (position.x < -120) {
      position.x = _screenWidth + 60 + _rng.nextDouble() * 200;
    }
  }

  @override
  void render(Canvas canvas) {
    for (final puff in _puffs) {
      canvas.drawCircle(puff.offset, puff.radius, _paint);
    }
  }
}

class _Puff {
  final Offset offset;
  final double radius;
  const _Puff(this.offset, this.radius);
}
