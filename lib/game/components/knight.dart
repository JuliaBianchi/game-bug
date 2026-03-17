import 'dart:ui' show Canvas, Rect;

import 'package:flame/components.dart';
import 'package:flame/sprite.dart';

import '../my_game.dart';
import 'coin.dart';
import 'ground.dart';
import 'platform.dart';
import 'spike.dart';

enum KnightState { idle, run, roll, hit, death }

class Knight extends SpriteAnimationGroupComponent<KnightState> with HasGameReference<MyGame> {
  static const double _frameSize = 32.0;
  static const double _displayScale = 2.0;
  static const double _walkSpeed = 160.0;
  static const double _jumpVelocity = -480.0;
  static const double _gravity = 900.0;
  static const double _footOffset = 10.0;
  static const double _invincibleDuration = 1.5;

  // ── Vidas em meias-vidas (6 = 3 corações cheios) ───────────────
  // Espinho = -1 meia-vida mas já tirava 1 vida inteira, mantemos.
  // Joaninha = -1 meia-vida.
  // Total de meias vidas = 6.
  static const int maxHalfLives = 6;
  int halfLives = maxHalfLives; // 6 = ❤️❤️❤️ | 5 = ❤️❤️🩶 | ...

  final Vector2 _velocity = Vector2.zero();
  bool _onGround = false;
  double moveDirection = 0;
  int score = 0;
  double _invincibleTimer = 0;
  double _blinkTimer = 0;
  bool _show = true;

  Knight({required Vector2 position})
    : super(
        size: Vector2.all(_frameSize),
        scale: Vector2.all(_displayScale),
        anchor: Anchor.bottomCenter,
        position: position,
      );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final sheet = SpriteSheet(image: await game.images.load('knight.png'), srcSize: Vector2.all(_frameSize));
    animations = {
      KnightState.idle: sheet.createAnimation(row: 0, stepTime: 0.15, from: 0, to: 4),
      KnightState.run: sheet.createAnimation(row: 2, stepTime: 0.08, from: 0, to: 8),
      KnightState.roll: sheet.createAnimation(row: 3, stepTime: 0.08, from: 0, to: 5),
      KnightState.hit: sheet.createAnimation(row: 5, stepTime: 0.12, from: 0, to: 3, loop: false),
      KnightState.death: sheet.createAnimation(row: 7, stepTime: 0.15, from: 0, to: 4, loop: false),
    };
    current = KnightState.idle;
  }

  Rect get knightRect {
    final renderedSize = _frameSize * _displayScale;
    return Rect.fromLTWH(
      position.x - renderedSize * 0.3,
      position.y - renderedSize * 0.9,
      renderedSize * 0.6,
      renderedSize * 0.85,
    );
  }

  @override
  void update(double dt) {
    if (!game.gameStarted) return;
    super.update(dt);

    if (current == KnightState.death) {
      _show = true;
      _velocity.x = 0;
      return;
    }

    // ── Invencibilidade e piscar ─────────────────────────────────
    if (_invincibleTimer > 0) {
      _invincibleTimer -= dt;
      _blinkTimer -= dt;
      if (_blinkTimer <= 0) {
        _show = !_show;
        _blinkTimer = 0.1;
      }
    } else {
      _show = true;
    }

    if (!_onGround) _velocity.y += _gravity * dt;
    _velocity.x = moveDirection * _walkSpeed;

    // Vira o personagem sem mudar a posição X
    if (moveDirection != 0) {
      scale.x = (moveDirection < 0) ? -_displayScale : _displayScale;
    }

    final prevBottom = position.y;
    position += _velocity * dt;
    final newBottom = position.y;

    final renderedSize = _frameSize * _displayScale;
    final halfWidth = renderedSize / 2;

    // ── Colisão com chão ─────────────────────────────────────────
    final groundTop = game.size.y - Ground.groundHeight + _footOffset;
    bool landed = false;
    if (newBottom >= groundTop && _velocity.y >= 0) {
      position.y = groundTop;
      _velocity.y = 0;
      landed = true;
    }

    // ── Iteração única: plataformas + moedas + espinhos + joaninhas
    final kLeft = position.x - halfWidth * 0.5;
    final kRight = position.x + halfWidth * 0.5;
    final rect = knightRect;
    final checkPlatform = !landed && _velocity.y >= 0;

    for (final c in game.children) {
      if (checkPlatform && c is Platform) {
        if (c.checkLanding(prevBottom: prevBottom, newBottom: newBottom, objLeft: kLeft, objRight: kRight)) {
          position.y = c.position.y + _footOffset;
          _velocity.y = 0;
          landed = true;
        }
      } else if (c is Coin) {
        if (c.tryCollect(rect)) {
          score++;
          game.onCoinCollected(score);
        }
      } else if (c is Spike && _invincibleTimer <= 0) {
        if (c.checkContact(rect)) {
          _takeSpikeHit();
        }
      }
    }
    _onGround = landed;

    // ── Limites do mundo ─────────────────────────────────────────
    position.x = position.x.clamp(halfWidth, game.effectiveWorldWidth - halfWidth);

    _updateAnimation();
  }

  @override
  void renderTree(Canvas canvas) {
    if (_show) super.renderTree(canvas);
  }

  // ─── Espinho: perde 2 meias-vidas (= 1 vida inteira, comportamento original) ──
  void _takeSpikeHit() {
    halfLives -= 2;
    if (halfLives < 0) halfLives = 0;
    _invincibleTimer = _invincibleDuration;
    _blinkTimer = 0.1;
    game.onHalfLivesChanged(halfLives);
    if (halfLives <= 0) {
      die();
    } else {
      current = KnightState.hit;
      _velocity.y = -200;
    }
  }

  void _updateAnimation() {
    if (current == KnightState.death) return;
    if (current == KnightState.hit && animationTicker?.isLastFrame == false) return;
    current = (_velocity.x.abs() > 1) ? KnightState.run : KnightState.idle;
  }

  void jump() {
    if (_onGround) {
      _velocity.y = _jumpVelocity;
      _onGround = false;
    }
  }

  void roll() {
    if (_onGround) current = KnightState.roll;
  }

  void takeHit() => _takeSpikeHit();
  void die() => current = KnightState.death;

  void reset(Vector2 initialPosition) {
    halfLives = maxHalfLives;
    score = 0;
    position = initialPosition;
    _velocity.setZero();
    current = KnightState.idle;
    _invincibleTimer = 0;
    _blinkTimer = 0;
    _show = true;

    animationTicker?.reset();
    for (final anim in animations!.values) {
      anim.createTicker().reset();
    }
  }
}
