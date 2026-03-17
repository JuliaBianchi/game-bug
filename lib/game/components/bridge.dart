import 'dart:math';
import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

/// Uma ponte de madeira arqueada que permite cruzar vãos de água.
class Bridge extends PositionComponent {
  final double width;

  Bridge({
    required Vector2 position,
    required this.width,
  }) : super(
          position: position,
          size: Vector2(width, 40),
          anchor: Anchor.bottomCenter,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Adicionar colisão para que o knight possa caminhar sobre a ponte
    // O hitbox deve seguir o arco, mas para simplificar usaremos um retângulo
    // que cobre o topo da ponte.
    add(RectangleHitbox(
      size: Vector2(width, 10),
      position: Vector2(0, 0), // Ajustado na renderização para seguir o arco? 
      // Na verdade, o Knight colide com o Ground. Se houver um vácuo no Ground, 
      // precisamos que a ponte forneça colisão.
    ));
  }

  @override
  void render(Canvas canvas) {
    final centerX = size.x / 2;
    final archHeight = size.y * 0.4;

    final woodDark = Paint()..color = const Color(0xFF5D4037);
    final woodLight = Paint()..color = const Color(0xFF8D6E63);

    // ── Desenhar o arco base ──────────────────────────────────────
    final archPath = Path()
      ..moveTo(0, size.y)
      ..quadraticBezierTo(centerX, size.y - archHeight * 2, size.x, size.y);

    canvas.drawPath(archPath, woodDark..style = PaintingStyle.stroke..strokeWidth = 6);

    // ── Desenhar os postes verticais ────────────────────────────────
    const int postCount = 6;
    for (int i = 0; i < postCount; i++) {
      final t = i / (postCount - 1);
      final x = t * size.x;
      // Calcular Y no arco usando a mesma fórmula da Bezier quadrática
      // B(t) = (1-t)^2*P0 + 2(1-t)t*P1 + t^2*P2
      // Aqui P0=(0, size.y), P1=(centerX, size.y - archHeight*2), P2=(size.x, size.y)
      final y = pow(1 - t, 2) * size.y + 2 * (1 - t) * t * (size.y - archHeight * 2) + pow(t, 2) * size.y;
      
      // Poste
      canvas.drawRect(
        Rect.fromLTWH(x - 3, y - 25, 6, 25),
        woodDark..style = PaintingStyle.fill,
      );
      // Topo do poste
      canvas.drawRect(
        Rect.fromLTWH(x - 4, y - 27, 8, 4),
        woodLight..style = PaintingStyle.fill,
      );
    }

    // ── Desenhar o corrimão (handrail) ──────────────────────────────
    final railPath = Path()
      ..moveTo(0, size.y - 20)
      ..quadraticBezierTo(centerX, size.y - archHeight * 2 - 20, size.x, size.y - 20);
    
    canvas.drawPath(railPath, woodDark..style = PaintingStyle.stroke..strokeWidth = 4);
    canvas.drawPath(railPath, woodLight..style = PaintingStyle.stroke..strokeWidth = 2);

    // ── Desenhar as tábuas da ponte ──────────────────────────────────
    const int plankCount = 15;
    for (int i = 0; i < plankCount; i++) {
      final t = i / (plankCount - 1);
      final x = t * size.x;
      final y = pow(1 - t, 2) * size.y + 2 * (1 - t) * t * (size.y - archHeight * 2) + pow(t, 2) * size.y;
      
      canvas.save();
      canvas.translate(x, y);
      // Dy/dt = 2(1-t)(P1.y - P0.y) + 2t(P2.y - P1.y)
      final dy = 2 * (1 - t) * (-archHeight * 2) + 2 * t * (archHeight * 2);
      final dx = 2 * (1 - t) * (centerX) + 2 * t * (size.x - centerX);
      final angle = atan2(dy, dx);
      canvas.rotate(angle);
      
      canvas.drawRect(
        Rect.fromLTWH(-4, -3, 8, 6),
        woodLight..style = PaintingStyle.fill,
      );
      canvas.drawRect(
        Rect.fromLTWH(-4, -3, 8, 6),
        woodDark..style = PaintingStyle.stroke..strokeWidth = 1,
      );
      canvas.restore();
    }
  }
}
