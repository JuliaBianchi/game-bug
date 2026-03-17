import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Lava extends PositionComponent {
  Lava({required double width, required double y})
    : super(size: Vector2(width, 40), position: Vector2(0, y));

  @override
  void render(Canvas canvas) {
    final rect = size.toRect();
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.deepOrange, Colors.red, Colors.yellow],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);
    canvas.drawRect(rect, paint);

    // Ondas de lava (simples)
    final wavePaint = Paint()
      ..color = Colors.orange.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (int i = 0; i < size.x; i += 30) {
      canvas.drawArc(
        Rect.fromLTWH(i.toDouble(), size.y - 18, 24, 18),
        0,
        3.14,
        false,
        wavePaint,
      );
    }
  }
}
