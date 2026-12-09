import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum _MochiEmotion {
  idle,
  focus,
  sing,
  sleep,
  yawn,
  wink,
  curious,
  cheeky,
  daydream,
  surprised,
  dizzy,
  happy,
  starry,
}

class _BuddyParticle {
  final String symbol;
  final Color color;
  double x;
  double y;
  double vx;
  double vy;
  double life = 0;
  final double maxLife;

  _BuddyParticle({
    required this.symbol,
    required this.color,
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.maxLife,
  });
}

class _BuddyAnimDriver extends ChangeNotifier {
  final math.Random _rng = math.Random();
  double time = 0;
  double lookX = 0;
  double lookY = 0;
  double targetLookX = 0;
  double targetLookY = 0;
  bool pointerActive = false;

  double pokeTimer = 0;
  double dizzyTimer = 0;
  double petTimer = 0;
  double starryTimer = 0;
  double petSustain = 0;
  int _rapidTapCount = 0;
  double _lastTapTime = -10;

  double bounceY = 0;
  double bounceVel = 0;
  double squish = 0;

  double blinkTimer = 2.4;
  double blinkPhase = 0;

  _MochiEmotion autoMood = _MochiEmotion.idle;
  double autoPhaseTimer = 12.0;

  double particleAcc = 0;
  final List<_BuddyParticle> particles = [];

  _MochiEmotion resolveEmotion({
    required bool isRunning,
    required bool isComplete,
  }) {
    if (dizzyTimer > 0) return _MochiEmotion.dizzy;
    if (pokeTimer > 0) return _MochiEmotion.surprised;
    if (starryTimer > 0) return _MochiEmotion.starry;
    if (petTimer > 0) return _MochiEmotion.happy;
    if (isRunning) return _MochiEmotion.focus;
    if (isComplete) return _MochiEmotion.starry;
    return autoMood;
  }

  void tick(
    double dt, {
    required bool isRunning,
    required bool isComplete,
    required Color mutedColor,
    required Color inkColor,
  }) {
    time += dt;
    if (pokeTimer > 0) pokeTimer = math.max(0, pokeTimer - dt);
    if (dizzyTimer > 0) dizzyTimer = math.max(0, dizzyTimer - dt);
    if (petTimer > 0) {
      petTimer = math.max(0, petTimer - dt);
    } else {
      petSustain = 0;
    }
    if (starryTimer > 0) starryTimer = math.max(0, starryTimer - dt);

    // Autonomous mood cycle when idle: calm idle most of the time (14-24s),
    // with brief occasional expressions in between.
    if (!isRunning && !isComplete) {
      autoPhaseTimer -= dt;
      if (autoPhaseTimer <= 0) {
        if (autoMood == _MochiEmotion.yawn) {
          autoMood = _MochiEmotion.sleep;
          autoPhaseTimer = 9.0 + _rng.nextDouble() * 5.0;
        } else if (autoMood != _MochiEmotion.idle) {
          autoMood = _MochiEmotion.idle;
          autoPhaseTimer = 14.0 + _rng.nextDouble() * 10.0;
        } else {
          const occasional = <_MochiEmotion>[
            _MochiEmotion.wink,
            _MochiEmotion.curious,
            _MochiEmotion.cheeky,
            _MochiEmotion.daydream,
            _MochiEmotion.sing,
            _MochiEmotion.yawn,
          ];
          final next = occasional[_rng.nextInt(occasional.length)];
          autoMood = next;
          autoPhaseTimer = switch (next) {
            _MochiEmotion.wink => 2.0,
            _MochiEmotion.cheeky => 2.6,
            _MochiEmotion.yawn => 2.8,
            _MochiEmotion.curious => 3.2,
            _MochiEmotion.daydream => 3.8,
            _MochiEmotion.sing => 4.5,
            _ => 3.0,
          };
        }
      }
    } else {
      autoMood = _MochiEmotion.idle;
      autoPhaseTimer = 12.0;
    }

    // Natural blinking
    blinkTimer -= dt;
    if (blinkTimer <= 0) {
      blinkPhase += dt * 11.5;
      if (blinkPhase >= 2.0) {
        blinkPhase = 0;
        blinkTimer = 2.2 + _rng.nextDouble() * 2.8;
      }
    }

    // Spring bounce + elastic squish recovery
    bounceVel += (-bounceY * 190 - bounceVel * 14) * dt;
    bounceY += bounceVel * dt;
    squish += (0 - squish) * math.min(1.0, dt * 10.0);

    final emotion = resolveEmotion(
      isRunning: isRunning,
      isComplete: isComplete,
    );

    // Smooth eye tracking (or daydream gaze up-right)
    final double tx;
    final double ty;
    if (pointerActive) {
      tx = targetLookX;
      ty = targetLookY;
    } else if (emotion == _MochiEmotion.daydream) {
      tx = 4.6;
      ty = -3.4;
    } else if (emotion == _MochiEmotion.curious) {
      tx = 3.2;
      ty = -1.2;
    } else {
      tx = math.sin(time * 0.75) * 2.2;
      ty = math.cos(time * 0.55) * 1.1;
    }
    final lerp = math.min(1.0, dt * 10.0);
    lookX += (tx - lookX) * lerp;
    lookY += (ty - lookY) * lerp;

    // Ambient particles for current emotion
    particleAcc += dt;
    if (emotion == _MochiEmotion.sleep && particleAcc > 0.95) {
      particleAcc = 0;
      _spawnParticle(_rng.nextBool() ? 'Z' : 'z', mutedColor);
    } else if (emotion == _MochiEmotion.sing && particleAcc > 0.60) {
      particleAcc = 0;
      _spawnParticle(_rng.nextBool() ? '♪' : '♫', const Color(0xFFD9886B));
    } else if (emotion == _MochiEmotion.happy && particleAcc > 0.62) {
      particleAcc = 0;
      _spawnParticle('♥', const Color(0xFFE57373));
    } else if (emotion == _MochiEmotion.starry && particleAcc > 0.52) {
      particleAcc = 0;
      _spawnParticle(
        _rng.nextBool() ? '✦' : '♥',
        _rng.nextBool() ? const Color(0xFFD9886B) : const Color(0xFFE57373),
      );
    } else if (emotion == _MochiEmotion.curious && particleAcc > 1.1) {
      particleAcc = 0;
      _spawnParticle('?', inkColor.withValues(alpha: 0.75));
    } else if ((emotion == _MochiEmotion.daydream ||
            emotion == _MochiEmotion.dizzy) &&
        particleAcc > 0.75) {
      particleAcc = 0;
      _spawnParticle('✦', mutedColor);
    }

    for (var i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.life += dt;
      p.x += p.vx * dt + math.sin(time * 4.0 + i) * 0.25;
      p.y += p.vy * dt;
      if (p.life >= p.maxLife) {
        particles.removeAt(i);
      }
    }

    notifyListeners();
  }

  void _spawnParticle(String symbol, Color color) {
    particles.add(
      _BuddyParticle(
        symbol: symbol,
        color: color,
        x: (_rng.nextDouble() - 0.5) * 86,
        y: -48 + (_rng.nextDouble() - 0.5) * 14,
        vx: (_rng.nextDouble() - 0.5) * 13,
        vy: -22 - _rng.nextDouble() * 12,
        maxLife: 1.25 + _rng.nextDouble() * 0.4,
      ),
    );
  }

  void wakeIfNeeded() {
    if (autoMood == _MochiEmotion.sleep || autoMood == _MochiEmotion.yawn) {
      autoMood = _MochiEmotion.idle;
      autoPhaseTimer = 6.5;
    }
  }

  void handleTap() {
    wakeIfNeeded();
    if (time - _lastTapTime < 0.75) {
      _rapidTapCount += 1;
    } else {
      _rapidTapCount = 1;
    }
    _lastTapTime = time;

    if (_rapidTapCount >= 3) {
      _rapidTapCount = 0;
      dizzyTimer = 1.65;
      pokeTimer = 0;
      bounceVel = -85;
      squish = 0.09;
      _spawnParticle('✦', const Color(0xFFD9886B));
    } else {
      pokeTimer = 0.72;
      bounceVel = -110;
      squish = -0.11;
    }
  }

  void triggerStarry() {
    wakeIfNeeded();
    starryTimer = 2.4;
    bounceVel = -125;
    squish = -0.12;
    _spawnParticle('✦', const Color(0xFFD9886B));
  }

  void pet(double dtApprox) {
    wakeIfNeeded();
    petTimer = 1.5;
    petSustain += dtApprox;
    squish = 0.08;
    if (petSustain > 1.4) {
      starryTimer = 1.8;
    }
    if (_rng.nextDouble() < 0.24) {
      _spawnParticle('♥', const Color(0xFFE57373));
    }
  }
}

/// Autonomous Soft Mochi Monochrome Editorial Focus Buddy with 13 rich
/// autonomous and touch-triggered emotions.
class FocusFaceBuddy extends StatefulWidget {
  final double progress;
  final bool isRunning;
  final bool isComplete;
  final bool isBangla;
  final double width;
  final double height;

  const FocusFaceBuddy({
    super.key,
    required this.progress,
    required this.isRunning,
    required this.isComplete,
    required this.isBangla,
    this.width = 216,
    this.height = 166,
  });

  @override
  State<FocusFaceBuddy> createState() => _FocusFaceBuddyState();
}

class _FocusFaceBuddyState extends State<FocusFaceBuddy>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _BuddyAnimDriver _driver = _BuddyAnimDriver();
  Duration _lastElapsed = Duration.zero;
  double _dragDistance = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final dt = _lastElapsed == Duration.zero
          ? 0.016
          : (elapsed - _lastElapsed).inMicroseconds / 1e6;
      _lastElapsed = elapsed;
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
      final ink = isDark ? AppColors.darkInk : AppColors.lightInk;
      _driver.tick(
        dt.clamp(0.0, 0.05),
        isRunning: widget.isRunning,
        isComplete: widget.isComplete,
        mutedColor: muted,
        inkColor: ink,
      );
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _driver.dispose();
    super.dispose();
  }

  void _updateLook(Offset localPos) {
    final nx = ((localPos.dx - widget.width / 2) / 80).clamp(-1.0, 1.0);
    final ny = ((localPos.dy - widget.height / 2) / 65).clamp(-1.0, 1.0);
    _driver.targetLookX = nx * 6.0;
    _driver.targetLookY = ny * 4.2;
    _driver.pointerActive = true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ink = isDark ? const Color(0xFFF3F4F6) : const Color(0xFF141413);
    final mochiFill = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.lightImpact();
          _driver.handleTap();
        },
        onLongPress: () {
          HapticFeedback.mediumImpact();
          _driver.triggerStarry();
        },
        onPanStart: (details) {
          _dragDistance = 0;
          _updateLook(details.localPosition);
        },
        onPanUpdate: (details) {
          _dragDistance += details.delta.distance;
          _updateLook(details.localPosition);
          if (_dragDistance > 14) {
            if (_dragDistance % 24 < 6) {
              HapticFeedback.selectionClick();
            }
            _driver.pet(0.03);
          }
        },
        onPanEnd: (_) {
          _driver.pointerActive = false;
        },
        onPanCancel: () {
          _driver.pointerActive = false;
        },
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: CustomPaint(
            painter: _SoftMochiPainter(
              driver: _driver,
              progress: widget.progress.clamp(0.0, 1.0),
              isRunning: widget.isRunning,
              isComplete: widget.isComplete,
              isDark: isDark,
              ink: ink,
              mochiFill: mochiFill,
              border: border,
            ),
          ),
        ),
      ),
    );
  }
}

class _SoftMochiPainter extends CustomPainter {
  final _BuddyAnimDriver driver;
  final double progress;
  final bool isRunning;
  final bool isComplete;
  final bool isDark;
  final Color ink;
  final Color mochiFill;
  final Color border;

  _SoftMochiPainter({
    required this.driver,
    required this.progress,
    required this.isRunning,
    required this.isComplete,
    required this.isDark,
    required this.ink,
    required this.mochiFill,
    required this.border,
  }) : super(repaint: driver);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 4 + driver.bounceY;
    final t = driver.time;

    final emotion = driver.resolveEmotion(
      isRunning: isRunning,
      isComplete: isComplete,
    );

    final double swayAngle;
    switch (emotion) {
      case _MochiEmotion.sing:
        swayAngle = math.sin(t * 5.0) * 0.045;
        break;
      case _MochiEmotion.happy:
      case _MochiEmotion.starry:
        swayAngle = math.sin(t * 8.5) * 0.035;
        break;
      case _MochiEmotion.dizzy:
        swayAngle = math.sin(t * 14.0) * 0.065;
        break;
      case _MochiEmotion.curious:
        swayAngle = 0.085;
        break;
      case _MochiEmotion.daydream:
        swayAngle = -0.04;
        break;
      default:
        swayAngle = 0.0;
    }

    final breath = emotion == _MochiEmotion.sleep
        ? math.sin(t * 1.6) * 0.016
        : (emotion == _MochiEmotion.yawn
            ? -0.025 + math.sin(t * 3.0) * 0.01
            : math.sin(t * 2.1) * 0.01);
    final sx = 1.0 + driver.squish + breath;
    final sy = 1.0 - driver.squish - breath;

    // Soft ambient ground shadow beneath mochi
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, size.height - 16),
        width: 112 * sx,
        height: 11,
      ),
      Paint()..color = Colors.black.withValues(alpha: isDark ? 0.35 : 0.07),
    );

    // Subtle linear progress bar below ground shadow when active (NO circle!)
    if (progress > 0 || isRunning) {
      const barW = 72.0;
      final barY = size.height - 5.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - barW / 2, barY, barW, 2.2),
          const Radius.circular(2),
        ),
        Paint()..color = border.withValues(alpha: 0.7),
      );
      if (progress > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - barW / 2, barY, barW * progress, 2.2),
            const Radius.circular(2),
          ),
          Paint()..color = ink.withValues(alpha: 0.85),
        );
      }
    }

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(swayAngle);
    canvas.scale(sx, sy);

    // Organic Soft Mochi Silhouette
    final mochiPath = Path()
      ..moveTo(0, -52)
      ..cubicTo(52, -52, 72, -14, 69, 24)
      ..cubicTo(66, 52, 38, 57, 0, 57)
      ..cubicTo(-38, 57, -66, 52, -69, 24)
      ..cubicTo(-72, -14, -52, -52, 0, -52)
      ..close();

    canvas.drawPath(mochiPath, Paint()..color = mochiFill);
    canvas.drawPath(
      mochiPath,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final lx = (emotion == _MochiEmotion.sleep ||
            emotion == _MochiEmotion.yawn ||
            emotion == _MochiEmotion.dizzy)
        ? 0.0
        : driver.lookX;
    final ly = (emotion == _MochiEmotion.sleep ||
            emotion == _MochiEmotion.yawn ||
            emotion == _MochiEmotion.dizzy)
        ? 1.5
        : driver.lookY;

    // Soft rosy blush cheeks
    if (emotion == _MochiEmotion.happy ||
        emotion == _MochiEmotion.starry ||
        emotion == _MochiEmotion.sing ||
        emotion == _MochiEmotion.cheeky ||
        emotion == _MochiEmotion.daydream) {
      final blushPaint = Paint()
        ..color = const Color(0xFFE57373).withValues(alpha: 0.28);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-31 + lx * 0.35, 11 + ly * 0.35),
          width: 16,
          height: 9,
        ),
        blushPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(31 + lx * 0.35, 11 + ly * 0.35),
          width: 16,
          height: 9,
        ),
        blushPaint,
      );
    }

    // Eyes
    const eyeOffsetX = 22.0;
    final eyeY = -6.0 + ly;
    final blinkScale =
        driver.blinkPhase > 0 ? (1.0 - driver.blinkPhase).abs() : 1.0;

    final eyeFill = Paint()..color = ink;
    final eyeStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final side in const [-1.0, 1.0]) {
      final ex = side * eyeOffsetX + lx;
      if (emotion == _MochiEmotion.surprised) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(ex, eyeY), width: 14, height: 18),
          eyeFill,
        );
        canvas.drawCircle(
          Offset(ex - 2.0, eyeY - 3.0),
          2.1,
          Paint()..color = mochiFill,
        );
      } else if (emotion == _MochiEmotion.happy ||
          emotion == _MochiEmotion.cheeky) {
        eyeStroke.strokeWidth = 2.8;
        canvas.drawArc(
          Rect.fromCenter(center: Offset(ex, eyeY + 3.5), width: 15, height: 12),
          math.pi * 1.15,
          math.pi * 0.7,
          false,
          eyeStroke,
        );
      } else if (emotion == _MochiEmotion.wink && side > 0) {
        // Right eye winks (< shape)
        eyeStroke.strokeWidth = 2.6;
        final winkPath = Path()
          ..moveTo(ex + 6, eyeY - 4)
          ..lineTo(ex - 4, eyeY)
          ..lineTo(ex + 6, eyeY + 4);
        canvas.drawPath(winkPath, eyeStroke);
      } else if (emotion == _MochiEmotion.yawn) {
        // Tight squeezed > < eyes while yawning
        eyeStroke.strokeWidth = 2.5;
        final dir = -side;
        final sqPath = Path()
          ..moveTo(ex - 5 * dir, eyeY - 4)
          ..lineTo(ex + 4 * dir, eyeY)
          ..lineTo(ex - 5 * dir, eyeY + 4);
        canvas.drawPath(sqPath, eyeStroke);
      } else if (emotion == _MochiEmotion.dizzy) {
        // X X dizzy eyes
        eyeStroke.strokeWidth = 2.5;
        canvas.drawLine(
          Offset(ex - 5, eyeY - 5),
          Offset(ex + 5, eyeY + 5),
          eyeStroke,
        );
        canvas.drawLine(
          Offset(ex + 5, eyeY - 5),
          Offset(ex - 5, eyeY + 5),
          eyeStroke,
        );
      } else if (emotion == _MochiEmotion.starry) {
        // 4-point sparkling star eyes
        _drawFourPointStar(canvas, Offset(ex, eyeY), 8.5, eyeFill);
      } else if (emotion == _MochiEmotion.sleep) {
        eyeStroke.strokeWidth = 2.6;
        canvas.drawArc(
          Rect.fromCenter(center: Offset(ex, eyeY), width: 14, height: 11),
          math.pi * 0.15,
          math.pi * 0.7,
          false,
          eyeStroke,
        );
      } else {
        final eh = math.max(2.0, 15.0 * blinkScale);
        final ew = emotion == _MochiEmotion.focus ? 10.5 : 11.5;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(ex, eyeY), width: ew, height: eh),
            Radius.circular(ew / 2),
          ),
          eyeFill,
        );
        if (eh > 5.5) {
          canvas.drawCircle(
            Offset(ex - 1.8 + lx * 0.12, eyeY - 2.6 + ly * 0.12),
            2.0,
            Paint()..color = mochiFill,
          );
        }
        if (emotion == _MochiEmotion.focus) {
          eyeStroke.strokeWidth = 2.1;
          canvas.drawLine(
            Offset(ex - 6.5, eyeY - 11.5 - side * 1.3),
            Offset(ex + 6.5, eyeY - 11.5 + side * 2.0),
            eyeStroke,
          );
        } else if (emotion == _MochiEmotion.curious && side > 0) {
          // Raised curious right brow
          eyeStroke.strokeWidth = 2.0;
          canvas.drawArc(
            Rect.fromCenter(center: Offset(ex, eyeY - 11), width: 11, height: 6),
            math.pi * 1.1,
            math.pi * 0.8,
            false,
            eyeStroke,
          );
        }
      }
    }

    // Mouth
    final mx = lx * 0.6;
    final my = 15.0 + ly * 0.6;
    eyeStroke.strokeWidth = 2.4;

    switch (emotion) {
      case _MochiEmotion.surprised:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(mx, my + 1), width: 7.5, height: 9.2),
          eyeStroke,
        );
        break;
      case _MochiEmotion.yawn:
        final yawnH = 11.0 + math.sin(t * 2.5).abs() * 4.0;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(mx, my + 2), width: 10, height: yawnH),
          eyeFill,
        );
        break;
      case _MochiEmotion.dizzy:
        final wavy = Path()
          ..moveTo(mx - 8, my + 1)
          ..quadraticBezierTo(mx - 4, my - 3, mx, my + 1)
          ..quadraticBezierTo(mx + 4, my + 5, mx + 8, my + 1);
        canvas.drawPath(wavy, eyeStroke);
        break;
      case _MochiEmotion.happy:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(mx - 4, my - 1), width: 8, height: 7),
          0.1,
          math.pi - 0.2,
          false,
          eyeStroke,
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(mx + 4, my - 1), width: 8, height: 7),
          0.1,
          math.pi - 0.2,
          false,
          eyeStroke,
        );
        break;
      case _MochiEmotion.cheeky:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(mx, my - 2), width: 14, height: 9),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          eyeStroke,
        );
        // Cute little tongue
        final tongue = Path()
          ..moveTo(mx - 2.5, my + 2)
          ..cubicTo(mx - 3.0, my + 9, mx + 5.5, my + 9, mx + 5.0, my + 1.5);
        canvas.drawPath(tongue, Paint()..color = const Color(0xFFE57373));
        canvas.drawPath(tongue, eyeStroke..strokeWidth = 1.8);
        break;
      case _MochiEmotion.starry:
        final smileD = Path()
          ..moveTo(mx - 8, my - 1)
          ..lineTo(mx + 8, my - 1)
          ..quadraticBezierTo(mx, my + 9, mx - 8, my - 1);
        canvas.drawPath(smileD, eyeStroke);
        break;
      case _MochiEmotion.sleep:
        final r = 2.2 + math.sin(t * 1.6) * 0.8;
        canvas.drawCircle(Offset(mx, my + 1), r, eyeStroke);
        break;
      case _MochiEmotion.sing:
        final openH = 6.0 + math.sin(t * 6.5).abs() * 7.0;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(mx, my + 1), width: 9, height: openH),
          eyeFill,
        );
        break;
      case _MochiEmotion.focus:
        final path = Path()
          ..moveTo(mx - 5.5, my)
          ..quadraticBezierTo(mx, my + 2.0, mx + 5.5, my);
        canvas.drawPath(path, eyeStroke);
        break;
      case _MochiEmotion.curious:
        canvas.drawCircle(Offset(mx + 2, my + 1), 2.5, eyeStroke);
        break;
      case _MochiEmotion.wink:
      case _MochiEmotion.daydream:
      case _MochiEmotion.idle:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(mx, my - 1.5), width: 13, height: 9),
          math.pi * 0.22,
          math.pi * 0.56,
          false,
          eyeStroke,
        );
        break;
    }

    canvas.restore();

    // Floating particles
    for (final p in driver.particles) {
      final alpha = math.sin((p.life / p.maxLife) * math.pi).clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: p.symbol,
          style: TextStyle(
            color: p.color.withValues(alpha: alpha),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(cx + p.x - tp.width / 2, cy + p.y - tp.height / 2),
      );
    }
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final inner = radius * 0.34;
    final p = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + inner, center.dy - inner)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx + inner, center.dy + inner)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - inner, center.dy + inner)
      ..lineTo(center.dx - radius, center.dy)
      ..lineTo(center.dx - inner, center.dy - inner)
      ..close();
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant _SoftMochiPainter old) =>
      old.progress != progress ||
      old.isRunning != isRunning ||
      old.isComplete != isComplete ||
      old.isDark != isDark;
}
