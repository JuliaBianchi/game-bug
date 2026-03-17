import 'dart:ui';

import 'package:flame/components.dart';

class Flag extends PositionComponent {
  static const double flagWidth = 32;
  static const double flagHeight = 48;

  Flag({required Vector2 position})
    : super(position: position, size: Vector2(flagWidth, flagHeight), anchor: Anchor.bottomCenter);

  @override
  void render(Canvas canvas) {
    // Mastro
    final polePaint = Paint()..color = const Color(0xFFBDBDBD);
    canvas.drawRect(Rect.fromLTWH(size.x / 2 - 2, 0, 4, size.y), polePaint);

    // Bandeira (Verde)
    final flagPath = Path()
      ..moveTo(size.x / 2, 0)
      ..lineTo(size.x, 10)
      ..lineTo(size.x / 2, 20)
      ..close();

    final flagPaint = Paint()..color = const Color(0xFF4CAF50);
    canvas.drawPath(flagPath, flagPaint);
  }

  bool checkContact(Rect other) {
    // Como o anchor é bottomCenter, o topo-esquerda está em (x - w/2, y - h)
    final rect = Rect.fromLTWH(
      position.x - size.x / 2,
      position.y - size.y,
      size.x,
      size.y,
    );
    return rect.overlaps(other);
  }
}
