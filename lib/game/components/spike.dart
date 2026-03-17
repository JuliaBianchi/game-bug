import 'dart:ui';

import 'package:flame/components.dart';

/// Espinhos que causam dano ao personagem.
/// Visual: triângulos metálicos desenhados no canvas.
class Spike extends PositionComponent with HasPaint {
  static const double _spikeW = 14.0;
  static const double _spikeH = 18.0;

  // ── Paints pré-calculados ───────────────────────────────────────
  static final _shadowPaint = Paint()..color = const Color(0x44000000);
  static final _basePaint = Paint()..color = const Color(0xFF546E7A);
  static final _fillPaint = Paint()
    ..color = const Color(0xFF78909C)
    ..style = PaintingStyle.fill;
  static final _borderPaint = Paint()
    ..color = const Color(0xFFCFD8DC)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.8;
  static final _shimmerPaint = Paint()
    ..color = const Color(0x66FFFFFF)
    ..style = PaintingStyle.fill;

  // ── Paths pré-calculados por instância ─────────────────────────
  late final List<Path> _spikePaths;
  late final List<Path> _shimmerPaths;

  Spike({required Vector2 position, required double width})
    : super(
        position: position,
        size: Vector2(width, _spikeH),
        anchor: Anchor.bottomLeft,
      );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildPaths();
  }

  void _buildPaths() {
    final count = (size.x / _spikeW).floor();
    _spikePaths = List.generate(count, (i) {
      final x = i * _spikeW;
      return Path()
        ..moveTo(x, size.y - 4)
        ..lineTo(x + _spikeW / 2, 0)
        ..lineTo(x + _spikeW, size.y - 4)
        ..close();
    });
    _shimmerPaths = List.generate(count, (i) {
      final x = i * _spikeW;
      return Path()
        ..moveTo(x + 1, size.y - 5)
        ..lineTo(x + _spikeW / 2 - 2, 2)
        ..lineTo(x + _spikeW * 0.35, size.y - 5);
    });
  }

  @override
  void render(Canvas canvas) {
    if (_spikePaths.isEmpty) return;

    // Sombra
    canvas.drawRect(Rect.fromLTWH(1, size.y - 3, size.x - 1, 3), _shadowPaint);

    // Base metálica
    canvas.drawRect(Rect.fromLTWH(0, size.y - 4, size.x, 4), _basePaint);

    // Triângulos (paths pré-calculados)
    for (int i = 0; i < _spikePaths.length; i++) {
      canvas.drawPath(_spikePaths[i], _fillPaint);
      canvas.drawPath(_spikePaths[i], _borderPaint);
      canvas.drawPath(_shimmerPaths[i], _shimmerPaint);
    }
  }

  /// Verifica se o knight está tocando neste espinho.
  bool checkContact(Rect knightRect) {
    // Zona de dano: metade superior do espinho (as pontas)
    final dangerZone = Rect.fromLTWH(
      position.x + 2,
      position.y - _spikeH + 4,
      size.x - 4,
      _spikeH - 4,
    );
    return dangerZone.overlaps(knightRect);
  }
}
