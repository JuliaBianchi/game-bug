import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'components/bridge.dart';
import 'components/cloud.dart';
import 'components/coin.dart';
import 'components/flag.dart';
import 'components/ground.dart';
import 'components/knight.dart';
import 'components/level_theme.dart';
import 'components/platform.dart';
import 'components/sky_background.dart';
import 'components/spike.dart';

// ─── Helper: Componente de Moldura para Textos ───────────────────────────────
class _TextFrame extends PositionComponent with HasPaint, TapCallbacks {
  final VoidCallback? onTap;
  _TextFrame({required Vector2 size, required Vector2 position, this.onTap})
    : super(size: size, position: position, anchor: Anchor.center);

  @override
  void render(Canvas canvas) {
    final rect = size.toRect();
    // Fundo marrom sólido
    final paint = Paint()..color = const Color(0xFF5D4037);
    // Borda marrom escuro sólida
    final borderPaint = Paint()
      ..color = const Color(0xFF3E2723)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      borderPaint,
    );
  }

  @override
  void onTapDown(TapDownEvent event) => onTap?.call();
}

// ─── Helper: Componente de texto que pisca ────────────────────────────────────
// ─── Helper: TextComponent com HasPaint para efeito fade ─────────────────────
class _FadingText extends TextComponent with HasPaint {}

// ─── Helper: Componente de texto que pisca ────────────────────────────────────
class _BlinkingText extends TextComponent with HasPaint {
  double _timer = 0;
  bool _isVisible = true;

  @override
  void update(double dt) {
    super.update(dt);
    _timer += dt;
    if (_timer >= 0.5) {
      _isVisible = !_isVisible;
      _timer = 0;
    }
  }

  @override
  void renderTree(Canvas canvas) {
    if (_isVisible) super.renderTree(canvas);
  }

  @override
  void setOpacity(double value, {Object? paintId}) {
    opacity = value;
  }
}

enum _ControlDirection { left, right, up }

// ─── Botão de controle (setas) com suporte a pressão contínua e clique ────────
class _ControlButton extends PositionComponent with TapCallbacks {
  final _ControlDirection direction;
  final Color color;
  final VoidCallback? onTap;
  bool isPressed = false;

  static const double _size = 66;

  _ControlButton({required this.direction, required this.color, this.onTap})
    : super(size: Vector2.all(_size), anchor: Anchor.center);

  @override
  void render(Canvas canvas) {
    final rect = size.toRect();

    // Fundo semitransparente com cantos arredondados
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      Paint()..color = color,
    );
    // Borda sutil branca
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      Paint()
        ..color = const Color(0x66FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // ── Seta branca desenhada via Path ────────────────────────────
    final arrowPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.fill;

    final cx = _size / 2;
    final cy = _size / 2;

    // Dimensões da seta (triângulo + cauda)
    const tipW = 11.0;
    const tipD = 13.0;
    const tailH = 7.0;
    const tailW = 10.0;

    final path = Path();
    switch (direction) {
      case _ControlDirection.left:
        path.moveTo(cx - tipD, cy);
        path.lineTo(cx + 1, cy - tipW);
        path.lineTo(cx + 1, cy - tailH / 2);
        path.lineTo(cx + 1 + tailW, cy - tailH / 2);
        path.lineTo(cx + 1 + tailW, cy + tailH / 2);
        path.lineTo(cx + 1, cy + tailH / 2);
        path.lineTo(cx + 1, cy + tipW);
        break;
      case _ControlDirection.right:
        path.moveTo(cx + tipD, cy);
        path.lineTo(cx - 1, cy - tipW);
        path.lineTo(cx - 1, cy - tailH / 2);
        path.lineTo(cx - 1 - tailW, cy - tailH / 2);
        path.lineTo(cx - 1 - tailW, cy + tailH / 2);
        path.lineTo(cx - 1, cy + tailH / 2);
        path.lineTo(cx - 1, cy + tipW);
        break;
      case _ControlDirection.up:
        path.moveTo(cx, cy - tipD);
        path.lineTo(cx - tipW, cy + 1);
        path.lineTo(cx - tailH / 2, cy + 1);
        path.lineTo(cx - tailH / 2, cy + 1 + tailW);
        path.lineTo(cx + tailH / 2, cy + 1 + tailW);
        path.lineTo(cx + tailH / 2, cy + 1);
        path.lineTo(cx + tipW, cy + 1);
        break;
    }
    path.close();
    canvas.drawPath(path, arrowPaint);
  }

  @override
  void onTapDown(TapDownEvent event) {
    isPressed = true;
    onTap?.call();
  }

  @override
  void onTapUp(TapUpEvent event) => isPressed = false;

  @override
  void onTapCancel(TapCancelEvent event) => isPressed = false;
}

// ─── Game principal ───────────────────────────────────────────────────────────
class MyGame extends FlameGame with HasCollisionDetection, KeyboardEvents {
  static const double worldWidth = 800.0;

  late Knight _knight;
  late TextComponent _scoreText;
  late TextComponent _livesText;
  late TextComponent _levelText;
  int _score = 0;
  double _keyboardDirection = 0;
  double _restartTimer = 0;
  TextComponent? _restartLabel;
  bool gameStarted = false;

  int currentLevel = 1;
  int totalLevelCoins = 0;
  int collectedLevelCoins = 0;

  _ControlButton? _leftButton;
  _ControlButton? _rightButton;
  _ControlButton? _jumpButton;
  bool _controlsVisible = false; // flag para evitar checagem a cada frame

  @override
  Color backgroundColor() {
    final theme = _themeFor(currentLevel);
    return ThemePalette.palettes[theme]!.topDark;
  }

  double get effectiveWorldWidth => max(size.x, worldWidth);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _addSky();
    _addGround();
    _addClouds();
    await _addKnight(); // Knight criado primeiro
    _buildLevel(); // Cenário construído depois
    _addControls();
    _addHud();
    _showWelcome();
  }

  // ─── Mapeamento fase → tema visual ─────────────────────────────────────
  LevelTheme _themeFor(int level) {
    switch (level) {
      case 1:
        return LevelTheme.grass; // Floresta
      case 2:
        return LevelTheme.beach; // Praia
      case 3:
        return LevelTheme.sand; // Deserto
      case 4:
        return LevelTheme.fire; // Vulcão
      case 5:
        return LevelTheme.water; // Oceano
      case 6:
        return LevelTheme.snow; // Neve
      case 7:
        return LevelTheme.night; // Noite
      case 8:
        return LevelTheme.ruins; // Ruínas
      case 9:
        return LevelTheme.storm; // Tempestade
      case 10:
      default:
        return LevelTheme.death; // Final
    }
  }

  void _addSky([LevelTheme theme = LevelTheme.grass]) {
    final w = effectiveWorldWidth;
    // priority = -10: sempre renderizado abaixo de tudo (knight fica em 0)
    add(
      SkyBackground(gameSize: Vector2(w, size.y), theme: theme)..priority = -10,
    );
  }

  void _addGround([LevelTheme theme = LevelTheme.grass]) {
    final w = effectiveWorldWidth;

    List<Rect>? waterGaps;
    if (currentLevel == 1) {
      // Definir um vão de água central para a ponte
      waterGaps = [Rect.fromLTWH(340, 0, 160, Ground.groundHeight)];
    }

    add(
      Ground(
        screenWidth: w,
        screenHeight: size.y,
        theme: theme,
        waterGaps: waterGaps,
      )..priority = -9,
    );

    if (currentLevel == 1) {
      // Adicionar a ponte sobre o vão central
      add(
        Bridge(
          position: Vector2(
            420,
            size.y - Ground.groundHeight + Ground.surfaceHeight,
          ),
          width: 180,
        ),
      );
    }
  }

  void _addClouds() {
    final rng = Random(42); // seed fixa para layout consistente
    final w = effectiveWorldWidth;
    for (int i = 0; i < 10; i++) {
      add(
        Cloud(
          screenWidth: w,
          position: Vector2(
            rng.nextDouble() * w,
            rng.nextDouble() * size.y * 0.45,
          ),
          scale: 0.5 + rng.nextDouble() * 0.45,
          speed: 12 + rng.nextDouble() * 18,
          opacity: 0.6 + rng.nextDouble() * 0.4,
        ),
      );
    }
  }

  // ─── Level design ──────────────────────────────────────────────────────────
  //
  // Cada entrada = uma "seção" de plataforma:
  //   (xCenter, heightAboveGround, platformWidth, coinCount)
  //
  // A câmera começa na esquerda. O knight parte de x=80.
  // Max jump height ≈ 128px → plataformas nunca excedem 115px acima do nível anterior.

  void _buildLevel() {
    // Limpa componentes antigos da fase (inclui sky e ground para troca de tema)
    children
        .where(
          (c) =>
              c is Platform ||
              c is Coin ||
              c is Spike ||
              c is Bridge ||
              c is Flag ||
              c is SkyBackground ||
              c is Ground,
        )
        .toList()
        .forEach((c) => c.removeFromParent());

    // Recria sky e ground com o tema da fase atual
    final theme = _themeFor(currentLevel);
    _addSky(theme);

    final gt = size.y - Ground.groundHeight;
    collectedLevelCoins = 0;

    // Remove lava: fase 4 volta ao chão normal
    _addGround(theme);

    // Definição dos níveis
    // Formato de plataforma: [xCenter, heightAboveGround, platformWidth, coinCount]
    // Formato de spike:     [xLeft, spikeWidth]
    // flagX: posição X do centro da bandeira (sempre com folga da última plataforma)
    final levels = {
      // ── FASE 1 · Floresta ─────────────────────────────────────────────────────
      // Tutorial: Plataformas largas, poucas, bem espaçadas. Espinhos mínimos.
      1: {
        'platforms': [
          [130, 80, 110, 3], // Inferior esquerda
          [400, 130, 110, 3], // Centro (sobre ponte)
          [670, 180, 110, 3], // Superior direita (3 moedas)
        ],
        'spikes': [
          [75, 32, 80], // Início (esquerda) da Plat 1
          [693, 32, 180], // Final (direita) da Plat 3 (725 - 32 = 693)
        ],
        'flagX': 780.0,
      },
      // ── FASE 2 · Praia ────────────────────────────────────────────────────────
      // Fácil: 4 plataformas largas, espinhos nas passagens.
      2: {
        'platforms': [
          [180, 80, 100, 1],
          [340, 105, 100, 2],
          [500, 80, 100, 2],
          [660, 105, 100, 1],
        ],
        'spikes': [
          [245, 30], // No vão entre plat 1 e 2
          [402, 36], // No vão entre plat 2 e 3
          [562, 36], // No vão entre plat 3 e 4
        ],
        'flagX': 770.0, // >50px da última plat. (660+50=710 → 770-710=60)
      },

      // ── FASE 3 · Deserto ──────────────────────────────────────────────────────
      // Novo: Sem plataformas, moedas e espinhos intercalados
      3: {
        'platforms': [], // Remove plataformas
        'coins': [
          [180, 90],
          [260, 90],
          [340, 90],
          [420, 90],
          [500, 90],
          [580, 90],
          [660, 90],
        ], // Moedas intercaladas
        'spikes': [
          [220, 30],
          [300, 30],
          [380, 30],
          [460, 30],
          [540, 30],
          [620, 30],
          [700, 30],
        ], // Espinhos intercalados
        'flagX': 770.0,
      },

      // ── FASE 4 · Vulcão ───────────────────────────────────────────────────────
      // Lava: Plataformas menores, sem espinhos, rio de lava abaixo
      4: {
        'platforms': [
          [160, 80, 70, 1],
          [290, 110, 70, 2],
          [420, 80, 70, 1],
          [550, 110, 70, 2],
          [670, 80, 70, 1],
        ],
        'spikes': [], // Remove espinhos
        'flagX': 670.0, // Bandeira na última plataforma
      },

      // ── FASE 5 · Oceano ───────────────────────────────────────────────────────
      // Médio: Alternância alta/baixa, plataformas de 65px, gaps ~115px.
      5: {
        'platforms': [
          [145, 70, 65, 2],
          [270, 110, 65, 2],
          [395, 70, 65, 2],
          [520, 110, 65, 2],
          [645, 70, 65, 2],
        ],
        'spikes': [
          [190, 28],
          [210, 34],
          [330, 34],
          [455, 34],
          [580, 34],
        ],
        'flagX': 758.0, // >50px da última plat. (645+32=677 → 758-677=81)
      },

      // ── FASE 6 · Neve ─────────────────────────────────────────────────────────
      // Médio-difícil: Plataformas finas (60px), gaps maiores ~120px.
      6: {
        'platforms': [
          [140, 85, 60, 1],
          [265, 115, 60, 2],
          [390, 85, 60, 1],
          [515, 115, 60, 2],
          [640, 85, 60, 1],
          [740, 115, 60, 2],
        ],
        'spikes': [
          [190, 28],
          [212, 34],
          [328, 34],
          [452, 34],
          [578, 34],
          [698, 28],
        ],
        // Última plataforma: 740+30=770 → flag em 770+60=830 (fora da tela)
        // Reposicionamos para que a bandeira caiba dentro dos 800px:
        'flagX': 790.0, // plat. anterior: 640+30=670 → 790-670=120 de folga
      },

      // ── FASE 7 · Noite ────────────────────────────────────────────────────────
      // Difícil: 6 plataformas de 55px, gaps ~120px, mais espinhos.
      7: {
        'platforms': [
          [130, 90, 55, 1],
          [255, 115, 55, 2],
          [380, 90, 55, 1],
          [505, 115, 55, 2],
          [630, 90, 55, 1],
          [720, 115, 55, 2],
        ],
        'spikes': [
          [190, 28],
          [210, 30],
          [325, 30],
          [450, 34],
          [573, 34],
          [670, 28],
        ],
        'flagX': 790.0, // plat. ant.: 630+27=657 → 790-657=133 de folga
      },

      // ── FASE 8 · Ruínas ───────────────────────────────────────────────────────
      // Difícil: Layout caótico, plataformas de 50px, muitos espinhos.
      8: {
        'platforms': [
          [120, 70, 50, 1],
          [230, 110, 50, 2],
          [340, 85, 50, 1],
          [450, 115, 50, 2],
          [560, 80, 50, 1],
          [670, 110, 50, 2],
        ],
        'spikes': [
          [190, 28],
          [278, 30],
          [393, 30],
          [503, 34],
          [613, 30],
        ],
        'flagX': 768.0, // plat. ant.: 670+25=695 → 768-695=73 de folga
      },

      // ── FASE 9 · Tempestade ───────────────────────────────────────────────────
      // Muito difícil: Plataformas de 45px, gaps ~125px, espinhos em toda parte.
      9: {
        'platforms': [
          [110, 85, 45, 1],
          [230, 115, 45, 2],
          [350, 85, 45, 1],
          [470, 115, 45, 2],
          [590, 85, 45, 1],
          [700, 115, 45, 2],
        ],
        'spikes': [
          [190, 28],
          [277, 30],
          [397, 32],
          [517, 32],
          [637, 30],
        ],
        'flagX': 778.0, // plat. ant.: 590+22=612 → 778-612=166 de folga
      },

      // ── FASE 10 · Morte (Final) ───────────────────────────────────────────────────────────────
      // Extremo: Plataformas mínimas (40px), gaps máximos ~130px, espinhos em todo lugar.
      10: {
        'platforms': [
          [100, 80, 40, 1],
          [220, 115, 40, 2],
          [340, 80, 40, 1],
          [460, 110, 40, 2],
          [580, 80, 40, 1],
          [690, 110, 40, 2],
          [760, 90, 40, 1],
        ],
        'spikes': [
          [190, 28],
          [258, 32],
          [378, 32],
          [498, 32],
          [618, 30],
          [728, 28],
        ],
        'flagX':
            790.0, // plat. ant.: 760+20=780 → 790-780=10 — plataforma final
        // Nota: a plataforma 7 (760) é a última antes da flag em 790
        // Garantimos que a flag não sobreponha: 760+20=780 borda dir., flag em 790 (10px de margem suficiente)
      },
    };

    final data = levels[currentLevel] ?? levels[1]!;
    final platforms = (data['platforms'] as List);
    final spikes = (data['spikes'] as List);
    final flagX = data['flagX'] as double;

    totalLevelCoins = 0;

    // Remove chão parcial/lava: fase 4 igual às demais
    // Adiciona plataformas e moedas
    for (final platData in platforms) {
      final p = platData as List;
      final xCenter = p[0].toDouble();
      final h = p[1].toDouble();
      final w = p[2].toDouble();
      final int coins = (p[3] as num).toInt();
      totalLevelCoins += coins;

      final platX = xCenter - w / 2;
      final platY = gt - h;
      add(Platform(position: Vector2(platX, platY), width: w, theme: theme));

      // Calcula espaçamento das moedas considerando espinhos na Fase 1
      double coinStartX = platX;
      double availableW = w;

      if (currentLevel == 1) {
        // Plat 1: Espinho na esquerda (75 a 107). Borda plat: 75.
        if (xCenter < 200) {
          coinStartX += 40; // Pula o espinho (32px + margem)
          availableW -= 40;
        }
        // Plat 3: Espinho na direita (693 a 725). Borda plat: 725.
        if (xCenter > 600) {
          availableW -= 40; // Deixa folga no final
        }
      }

      final coinSpacing = availableW / (coins + 1);
      for (int c = 1; c <= coins; c++) {
        add(Coin(position: Vector2(coinStartX + coinSpacing * c, platY - 32)));
      }
    }

    // Adiciona moedas soltas na fase 3 (sem plataformas)
    if (currentLevel == 3 && data.containsKey('coins')) {
      final coinsList = data['coins'] as List;
      totalLevelCoins = coinsList.length;
      for (final coinData in coinsList) {
        final c = coinData as List;
        final x = c[0].toDouble();
        final y = c[1].toDouble();
        add(Coin(position: Vector2(x, gt - y)));
      }
    }

    // Adiciona espinhos e aplica ocultação temática
    for (final spikeData in spikes) {
      final s = spikeData as List;
      final x = s[0].toDouble();
      final w = s[1].toDouble();
      // Suporte a altura variável: s[2] se existir, senão gt (chão)
      final y = s.length > 2 ? gt - s[2].toDouble() : gt;

      final spike = Spike(position: Vector2(x, y), width: w);

      // Espinhos ocultos em certos temas
      if (theme == LevelTheme.grass ||
          theme == LevelTheme.beach ||
          theme == LevelTheme.sand) {
        spike.opacity = 0.3; // Semitransparente
      }

      add(spike);
    }

    // Adiciona bandeira na posição da linha azul (centro da plataforma)
    if (currentLevel == 4) {
      // Última plataforma
      final lastPlat = platforms.last as List;
      final platX = lastPlat[0].toDouble();
      final platY = gt - lastPlat[1].toDouble();
      // Bandeira no centro da plataforma, logo acima
      add(Flag(position: Vector2(platX, platY - 10)));
    } else {
      add(Flag(position: Vector2(flagX, gt)));
    }

    if (_knight.parent != null) {
      _knight.position = Vector2(80, gt);
    }
  }

  // ─── Knight ────────────────────────────────────────────────────────────────

  Future<void> _addKnight() async {
    final gt = size.y - Ground.groundHeight;
    _knight = Knight(position: Vector2(80, gt));
    await add(_knight);
    // Para tela única, não seguimos o jogador se o mundo couber na tela
    // Ou seguimos com limites rígidos. Vou remover o follow por enquanto.
    camera.viewfinder.position = Vector2.zero();
    camera.viewfinder.anchor = Anchor.topLeft;
  }

  // ─── Controles ─────────────────────────────────────────────────────────────

  void _addControls() {
    const double btnSize = 66;
    const double margin = 16;
    final double bottomY = camera.viewport.size.y - margin - btnSize / 2;

    // ◀ Esquerda
    _leftButton = _ControlButton(
      direction: _ControlDirection.left,
      color: const Color(0xBB455A64),
    );
    _leftButton!.position = Vector2(margin + btnSize / 2, bottomY);

    // ▶ Direita (ao lado do esquerdo)
    _rightButton = _ControlButton(
      direction: _ControlDirection.right,
      color: const Color(0xBB455A64),
    );
    _rightButton!.position = Vector2(margin + btnSize * 1.5 + 10, bottomY);

    // ⬆ Pulo (canto direito)
    _jumpButton = _ControlButton(
      direction: _ControlDirection.up,
      color: const Color(0xBB4CAF50),
      onTap: () => _knight.jump(),
    );
    _jumpButton!.position = Vector2(
      camera.viewport.size.x - 70,
      camera.viewport.size.y - 70,
    );

    // Não adicionamos aqui, o update() cuidará disso baseado no gameStarted
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Gerencia a presença dos controles apenas na transição de estado
    if (gameStarted && !_controlsVisible) {
      camera.viewport.addAll([_leftButton!, _rightButton!, _jumpButton!]);
      _controlsVisible = true;
    } else if (!gameStarted && _controlsVisible) {
      _leftButton!.removeFromParent();
      _rightButton!.removeFromParent();
      _jumpButton!.removeFromParent();
      _controlsVisible = false;
    }

    if (_restartTimer > 0) {
      _restartTimer -= dt;
      if (_restartLabel != null) {
        _restartLabel!.text =
            'Reiniciando em ${(_restartTimer + 0.9).toInt()}...';
      }
      if (_restartTimer <= 0) {
        _resetGame();
      }
      return;
    }

    // Combina botões de seta com teclado
    double touchDirection = 0;
    if (_leftButton != null && _leftButton!.isPressed) touchDirection -= 1;
    if (_rightButton != null && _rightButton!.isPressed) touchDirection += 1;

    if (touchDirection != 0) {
      _knight.moveDirection = touchDirection;
    } else {
      _knight.moveDirection = _keyboardDirection;
    }

    // Remove lógica de morte instantânea na lava
    // Fase 4 não tem mais lava

    // Check de vitória da fase
    if (collectedLevelCoins >= totalLevelCoins && totalLevelCoins > 0) {
      final flags = children.whereType<Flag>();
      for (final flag in flags) {
        if (flag.checkContact(_knight.knightRect)) {
          _nextLevel();
          break;
        }
      }
    }
  }

  void _nextLevel() {
    if (currentLevel < 10) {
      currentLevel++;
      _levelText.text = 'FASE: $currentLevel';
      _buildLevel();
    } else {
      // Jogo zerado!
      gameStarted = false;
      _showWinScreen();
    }
  }

  void _showWinScreen() {
    final frame = _TextFrame(
      size: Vector2(380, 160),
      position: Vector2(camera.viewport.size.x / 2, camera.viewport.size.y / 2),
    );

    // Título entra deslizando de cima (slideY do Codelab)
    final winTitle = _FadingText()
      ..text = 'VOCÊ VENCEU!'
      ..textRenderer = TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFD600),
          fontSize: 38,
          fontWeight: FontWeight.w900,
          fontFamily: 'monospace',
          shadows: [
            Shadow(offset: Offset(-2, -2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(2, -2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(2, 2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(-2, 2), color: Color(0xFF3E2723)),
          ],
        ),
      )
      ..anchor = Anchor.center
      ..position = Vector2(frame.size.x / 2, 50);

    // Slide de entrada (equiv. slideY do Codelab)
    winTitle.add(
      MoveEffect.by(
        Vector2(0, 4),
        EffectController(duration: 0.6, alternate: true, infinite: true),
      ),
    );

    // Subtítulo pisca (gerenciado pelo _BlinkingText)
    final sub = _BlinkingText()
      ..text = 'Toque para jogar novamente'
      ..textRenderer = TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
          shadows: [
            Shadow(offset: Offset(-1.2, -1.2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(1.2, -1.2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(1.2, 1.2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(-1.2, 1.2), color: Color(0xFF3E2723)),
          ],
        ),
      )
      ..anchor = Anchor.center
      ..position = Vector2(frame.size.x / 2, 110);

    // fadeIn(0.8s) → fadeOut(0.8s) → repeat  (≡ codelab: .fadeIn.then.fadeOut.repeat)
    sub.setOpacity(1); // Garantir opacidade cheia

    frame.addAll([winTitle, sub]);
    camera.viewport.add(frame);

    _restartTimer = 5.0;
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    final isKeyDown = event is KeyDownEvent;

    _keyboardDirection = 0;
    // Movimento Horizontal
    if (keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA)) {
      _keyboardDirection -= 1;
    }
    if (keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD)) {
      _keyboardDirection += 1;
    }

    // Pulo (apenas no primeiro pressionamento)
    if (isKeyDown) {
      if (keysPressed.contains(LogicalKeyboardKey.space) ||
          keysPressed.contains(LogicalKeyboardKey.arrowUp) ||
          keysPressed.contains(LogicalKeyboardKey.keyW)) {
        _knight.jump();
      }
    }

    return KeyEventResult.handled;
  }

  // ─── HUD ───────────────────────────────────────────────────────────────────

  final _textStyle = const TextStyle(
    color: Color(0xFFFFFFFF),
    fontSize: 20,
    fontWeight: FontWeight.w900,
    fontFamily: 'monospace',
    shadows: [
      Shadow(offset: Offset(-1.2, -1.2), color: Color(0xFF3E2723)),
      Shadow(offset: Offset(1.2, -1.2), color: Color(0xFF3E2723)),
      Shadow(offset: Offset(1.2, 1.2), color: Color(0xFF3E2723)),
      Shadow(offset: Offset(-1.2, 1.2), color: Color(0xFF3E2723)),
    ],
  );

  void _addHud() {
    _scoreText = TextComponent(
      text: '🪙 0',
      textRenderer: TextPaint(style: _textStyle),
      anchor: Anchor.topRight,
      position: Vector2(camera.viewport.size.x - 16, 16),
    );
    _livesText = TextComponent(
      text: '❤️❤️❤️',
      textRenderer: TextPaint(style: _textStyle.copyWith(fontSize: 20)),
      anchor: Anchor.topLeft,
      position: Vector2(16, 16),
    );
    _levelText = TextComponent(
      text: 'FASE: $currentLevel',
      textRenderer: TextPaint(style: _textStyle),
      position: Vector2(camera.viewport.size.x / 2, 20),
      anchor: Anchor.topCenter,
    );

    camera.viewport.addAll([_scoreText, _livesText, _levelText]);
  }

  void onCoinCollected(int score) {
    _score = score;
    collectedLevelCoins++;
    _scoreText.text = '🪙 $_score';
  }

  void onHalfLivesChanged(int halfLives) {
    if (halfLives <= 0) {
      _livesText.text = '💀 VOCÊ PERDEU!';
      _restartTimer = 3.0;

      final frame = _TextFrame(
        size: Vector2(380, 150),
        position: Vector2(
          camera.viewport.size.x / 2,
          camera.viewport.size.y / 2,
        ),
      );
      // Título com leve flutuação (slideY equiv.)
      final lostTitle = _FadingText()
        ..text = 'VOCÊ PERDEU!'
        ..textRenderer = TextPaint(
          style: const TextStyle(
            color: Color(0xFFFFD600),
            fontSize: 38,
            fontWeight: FontWeight.w900,
            fontFamily: 'monospace',
            shadows: [
              Shadow(offset: Offset(-2, -2), color: Color(0xFF3E2723)),
              Shadow(offset: Offset(2, -2), color: Color(0xFF3E2723)),
              Shadow(offset: Offset(2, 2), color: Color(0xFF3E2723)),
              Shadow(offset: Offset(-2, 2), color: Color(0xFF3E2723)),
            ],
          ),
        )
        ..anchor = Anchor.center
        ..position = Vector2(frame.size.x / 2, 50);
      lostTitle.add(
        MoveEffect.by(
          Vector2(0, 4),
          EffectController(duration: 0.6, alternate: true, infinite: true),
        ),
      );

      // "Reiniciando" pisca (gerenciado pelo _BlinkingText)
      _restartLabel = _BlinkingText()
        ..text = 'Reiniciando em 3...'
        ..textRenderer = TextPaint(
          style: const TextStyle(
            color: Color(0xFFFFFFFF),
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
            shadows: [
              Shadow(offset: Offset(-1.2, -1.2), color: Color(0xFF3E2723)),
              Shadow(offset: Offset(1.2, -1.2), color: Color(0xFF3E2723)),
              Shadow(offset: Offset(1.2, 1.2), color: Color(0xFF3E2723)),
              Shadow(offset: Offset(-1.2, 1.2), color: Color(0xFF3E2723)),
            ],
          ),
        )
        ..anchor = Anchor.center
        ..position = Vector2(frame.size.x / 2, 105);

      (_restartLabel as _BlinkingText).setOpacity(1);

      frame.addAll([lostTitle, _restartLabel!]);
      camera.viewport.add(frame);
      return;
    }
    // Exibe corações: ❤️ por vida cheia, 🩶 por meia vida
    final fullHearts = halfLives ~/ 2;
    final hasHalf = halfLives % 2 == 1;
    _livesText.text = '❤️' * fullHearts + (hasHalf ? '🩶' : '');
  }

  void _resetGame() {
    // Reset total para a Fase 1
    currentLevel = 1;
    _score = 0;
    _scoreText.text = '🪙 0';
    _livesText.text = '❤️❤️❤️';
    _levelText.text = 'FASE: $currentLevel';
    gameStarted = false;
    _controlsVisible = false;

    // Remove o frame (pai do label) se existir
    final frame = _restartLabel?.parent;
    if (frame != null) {
      frame.removeFromParent();
    }
    _restartLabel = null;
    _restartTimer = 0;

    final gt = size.y - Ground.groundHeight;
    _buildLevel(); // Reconstrói o level 1
    _knight.reset(Vector2(80, gt));

    // Reposiciona a câmera no início e remove o seguimento (opcional)
    // Se quiser que a camera siga mas respeite limites, usamos limites.
    // Mas para tela única, basta fixar a origem.
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2.zero();

    _showWelcome();
  }

  // ─── Tela de boas-vindas ───────────────────────────────────────────────────

  void _showWelcome() {
    late final _TextFrame frame;
    frame = _TextFrame(
      size: Vector2(380, 200),
      position: Vector2(camera.viewport.size.x / 2, camera.viewport.size.y / 2),
      onTap: () {
        if (!gameStarted) {
          gameStarted = true;
          frame.add(
            OpacityEffect.fadeOut(
              LinearEffectController(0.4),
              onComplete: frame.removeFromParent,
            ),
          );
        }
      },
    );

    final title = _FadingText()
      ..text = 'GAME KNIGHT'
      ..textRenderer = TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFD600), // Amarelo vibrante
          fontSize: 44,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          fontFamily: 'monospace',
          shadows: [
            Shadow(offset: Offset(-2, -2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(2, -2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(2, 2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(-2, 2), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(0, 3), color: Color(0xFF3E2723)),
          ],
        ),
      )
      ..anchor = Anchor.center
      ..position = Vector2(frame.size.x / 2, 55);

    final sub = _FadingText()
      ..text = 'Colete moedas. Evite espinhos!'
      ..textRenderer = TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFFFFF), // Branco
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
          shadows: [
            Shadow(offset: Offset(-1.5, -1.5), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(1.5, -1.5), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(1.5, 1.5), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(-1.5, 1.5), color: Color(0xFF3E2723)),
          ],
        ),
      )
      ..anchor = Anchor.center
      ..position = Vector2(frame.size.x / 2, 105);

    final startLabel = _BlinkingText()
      ..text = 'COMEÇAR'
      ..textRenderer = TextPaint(
        style: const TextStyle(
          color: Color(0xFFFFEB3B),
          fontSize: 22,
          fontWeight: FontWeight.w900,
          fontFamily: 'monospace',
          shadows: [
            Shadow(offset: Offset(-1.5, -1.5), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(1.5, -1.5), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(1.5, 1.5), color: Color(0xFF3E2723)),
            Shadow(offset: Offset(-1.5, 1.5), color: Color(0xFF3E2723)),
          ],
        ),
      )
      ..anchor = Anchor.center
      ..position = Vector2(frame.size.x / 2, 160);

    // Efeito de "piscar" (liga/desliga) é gerenciado internamente pelo _BlinkingText

    frame.addAll([title, sub, startLabel]);

    camera.viewport.add(frame);
  }
}
