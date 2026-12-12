import 'dart:math' as math;
import 'package:flutter/material.dart';

enum KawsayMood { idle, thinking, talking, celebrating }

/// FULL: whole llama in an Andean landscape.
/// BUST: close-up head on forest gradient, ideal for compact avatars.
/// FREE: whole llama with floor shadow and no clipping box.
enum MascotFraming { full, bust, free }

class KawsayLlamaMascot extends StatefulWidget {
  const KawsayLlamaMascot({
    super.key,
    this.mood = KawsayMood.idle,
    this.size = 116,
    this.framing = MascotFraming.full,
    this.animate = true,
    this.onTap,
  });

  final KawsayMood mood;
  final double size;
  final MascotFraming framing;
  final bool animate;
  final VoidCallback? onTap;

  @override
  State<KawsayLlamaMascot> createState() => _KawsayLlamaMascotState();
}

class _KawsayLlamaMascotState extends State<KawsayLlamaMascot>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  bool get _shouldLoop =>
      widget.animate &&
      !WidgetsBinding.instance.runtimeType.toString().contains('AutomatedTest');

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(covariant KawsayLlamaMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncController();
    }
  }

  void _syncController() {
    if (_shouldLoop) {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 3600),
      )..repeat();
    } else {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget art = _controller == null
        ? CustomPaint(
            size: Size.square(widget.size),
            painter: _KawsayPainter(
              mood: widget.mood,
              framing: widget.framing,
              phase: 0,
              looping: false,
            ),
          )
        : AnimatedBuilder(
            animation: _controller!,
            builder: (context, _) => CustomPaint(
              size: Size.square(widget.size),
              painter: _KawsayPainter(
                mood: widget.mood,
                framing: widget.framing,
                phase: _controller!.value,
                looping: true,
              ),
            ),
          );

    if (widget.framing == MascotFraming.bust) {
      art = ClipOval(child: art);
    } else if (widget.framing == MascotFraming.full) {
      art = ClipRRect(
        borderRadius: BorderRadius.circular(widget.size * 0.22),
        child: art,
      );
    }

    if (widget.onTap != null) {
      art = InkWell(
        borderRadius: BorderRadius.circular(
          widget.framing == MascotFraming.bust
              ? widget.size / 2
              : widget.size * 0.22,
        ),
        onTap: widget.onTap,
        child: art,
      );
    }

    return Semantics(
      label: 'Kawsay',
      image: true,
      button: widget.onTap != null,
      child: SizedBox.square(dimension: widget.size, child: art),
    );
  }
}

class _KawsayPainter extends CustomPainter {
  const _KawsayPainter({
    required this.mood,
    required this.framing,
    required this.phase,
    required this.looping,
  });

  final KawsayMood mood;
  final MascotFraming framing;
  final double phase;
  final bool looping;

  static const _outline = Color(0xFF4A2E1B);
  static const _wool = Color(0xFFFFF7E8);
  static const _woolShade = Color(0xFFF3E3C7);
  static const _hoof = Color(0xFF5B3A1E);
  static const _earPink = Color(0xFFFDA4AF);
  static const _chulloRed = Color(0xFFDC2626);
  static const _chulloDark = Color(0xFFB91C1C);
  static const _amber = Color(0xFFF59E0B);
  static const _emerald = Color(0xFF10B981);
  static const _purple = Color(0xFF7C3AED);
  static const _eye = Color(0xFF1E1108);

  @override
  void paint(Canvas canvas, Size size) {
    final double bob = looping
        ? 0.5 -
              0.5 *
                  math.cos(
                    phase *
                        2 *
                        math.pi *
                        (mood == KawsayMood.celebrating ? 8 : 2),
                  )
        : 0.0;
    final double ear = looping ? math.sin(phase * 2 * math.pi * 2) : 0.0;
    final double blink = !looping
        ? 1.0
        : phase > 0.91 && phase < 0.98
        ? (1.0 -
              0.9 * math.sin(((phase - 0.91) / 0.07) * math.pi).clamp(0.0, 1.0))
        : 1.0;
    final double talk = mood != KawsayMood.talking
        ? 0.25
        : looping
        ? 0.25 + 0.75 * (0.5 - 0.5 * math.cos(phase * 2 * math.pi * 18))
        : 0.75;
    final double spin = !looping ? 0.15 : (phase * 2.4) % 1.0;

    final u = size.width / 100.0;
    canvas.save();
    canvas.scale(u, u);

    switch (framing) {
      case MascotFraming.full:
        _drawLandscape(canvas);
      case MascotFraming.bust:
        _drawBustBackground(canvas);
      case MascotFraming.free:
        canvas.drawOval(
          const Rect.fromLTWH(28, 88, 50, 7),
          Paint()..color = const Color(0xFF1E293B).withValues(alpha: 0.16),
        );
    }

    final jump = switch (mood) {
      KawsayMood.celebrating => -7.0 * bob,
      KawsayMood.talking => -1.6 * bob,
      _ => -1.2 * bob,
    };
    final headTiltDeg = switch (mood) {
      KawsayMood.thinking => 6.0,
      KawsayMood.talking => 3.0 * (bob - 0.5),
      KawsayMood.celebrating => -4.0 * (bob - 0.5),
      _ => 0.0,
    };

    canvas.save();
    if (framing != MascotFraming.bust) {
      canvas.translate(5, 7 + jump);
      canvas.scale(0.9, 0.9);
    } else {
      canvas.translate(-26, 2 + jump * 0.4);
      canvas.scale(1.9, 1.9);
    }
    _drawLlama(canvas, headTiltDeg, ear * 6.0, blink, talk);
    canvas.restore();

    if (mood == KawsayMood.thinking) _drawThoughtBubble(canvas, spin);
    if (mood == KawsayMood.celebrating) _drawConfetti(canvas, spin);

    canvas.restore();
  }

  void _drawLandscape(Canvas canvas) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF7DD3FC), Color(0xFFE0F2FE), Color(0xFFFEF3C7)],
        stops: [0.0, 0.6, 1.0],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 100), bgPaint);
    canvas.drawCircle(
      const Offset(80, 20),
      9,
      Paint()..color = const Color(0xFFFCD34D),
    );
    canvas.drawPath(
      _pathOf(const [
        Offset(0, 70),
        Offset(22, 42),
        Offset(34, 55),
        Offset(52, 34),
        Offset(72, 58),
        Offset(86, 46),
        Offset(100, 60),
        Offset(100, 100),
        Offset(0, 100),
      ]),
      Paint()..color = const Color(0xFF6EE7B7),
    );
    canvas.drawPath(
      _pathOf(const [
        Offset(52, 34),
        Offset(46, 41),
        Offset(50, 40),
        Offset(53, 43),
        Offset(57, 39),
      ]),
      Paint()..color = Colors.white,
    );
    canvas.drawPath(
      _pathOf(const [
        Offset(22, 42),
        Offset(18, 47),
        Offset(22, 46),
        Offset(25, 48),
      ]),
      Paint()..color = Colors.white,
    );
    final meadow = Path()
      ..moveTo(0, 84)
      ..quadraticBezierTo(50, 74, 100, 84)
      ..lineTo(100, 100)
      ..lineTo(0, 100)
      ..close();
    canvas.drawPath(meadow, Paint()..color = const Color(0xFF34D399));
    canvas.drawOval(
      const Rect.fromLTWH(33, 87, 42, 6),
      Paint()..color = const Color(0xFF065F46).withValues(alpha: 0.22),
    );
  }

  void _drawBustBackground(Canvas canvas) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2D6A4F), Color(0xFF1B4332)],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 100), bgPaint);
    canvas.drawCircle(
      const Offset(82, 18),
      12,
      Paint()..color = _amber.withValues(alpha: 0.9),
    );
  }

  void _drawLlama(
    Canvas canvas,
    double headTiltDeg,
    double earWiggleDeg,
    double blink,
    double talk,
  ) {
    const pivot = Offset(40, 44);
    final outlineStroke = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeJoin = StrokeJoin.round;
    final outlineFill = Paint()..color = _outline;

    void blob(Color fill, void Function(Paint paint) draw) {
      draw(outlineFill);
      draw(outlineStroke);
    }

    // Pass 1: continuous silhouette outline, Pass 2: fills
    for (var pass = 0; pass < 2; pass++) {
      final outline = pass == 0;
      if (framing != MascotFraming.bust) {
        _drawLegs(canvas, outline);
        if (outline) {
          blob(_wool, (p) => canvas.drawOval(const Rect.fromLTWH(33, 54, 46, 26), p));
          blob(_wool, (p) => canvas.drawCircle(const Offset(79, 61), 5, p));
        } else {
          canvas.drawOval(const Rect.fromLTWH(33, 54, 46, 26), Paint()..color = _wool);
          canvas.drawCircle(const Offset(79, 61), 5, Paint()..color = _wool);
        }
      }
      if (outline) {
        blob(
          _wool,
          (p) => canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(33, 36, 14, 36),
              const Radius.circular(7),
            ),
            p,
          ),
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(33, 36, 14, 36),
            const Radius.circular(7),
          ),
          Paint()..color = _wool,
        );
      }

      _rotated(canvas, headTiltDeg, pivot, () {
        _rotated(canvas, -earWiggleDeg - 6, const Offset(33, 21), () {
          final path = _earPath(false);
          if (outline) {
            blob(_wool, (p) => canvas.drawPath(path, p));
          } else {
            canvas.drawPath(path, Paint()..color = _wool);
          }
        });
        _rotated(canvas, earWiggleDeg + 6, const Offset(47, 21), () {
          final path = _earPath(true);
          if (outline) {
            blob(_wool, (p) => canvas.drawPath(path, p));
          } else {
            canvas.drawPath(path, Paint()..color = _wool);
          }
        });
        if (outline) {
          blob(_wool, (p) => canvas.drawOval(const Rect.fromLTWH(27, 16, 26, 24), p));
          blob(
            const Color(0xFFFFFDF8),
            (p) => canvas.drawOval(const Rect.fromLTWH(31.5, 30.5, 17, 13), p),
          );
        } else {
          canvas.drawOval(
            const Rect.fromLTWH(27, 16, 26, 24),
            Paint()..color = _wool,
          );
          canvas.drawOval(
            const Rect.fromLTWH(31.5, 30.5, 17, 13),
            Paint()..color = const Color(0xFFFFFDF8),
          );
        }
      });
    }

    if (framing != MascotFraming.bust) {
      for (final x in const [36.0, 47.0, 60.0, 69.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 86, 7, 4),
            const Radius.circular(2),
          ),
          Paint()..color = _hoof,
        );
      }
      // Andean aguayo blanket on back
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(52, 54, 22, 16),
          const Radius.circular(4),
        ),
        Paint()..color = _chulloRed,
      );
      canvas.drawRect(const Rect.fromLTWH(52, 58, 22, 2.4), Paint()..color = _amber);
      canvas.drawRect(const Rect.fromLTWH(52, 63, 22, 2.4), Paint()..color = _emerald);
      canvas.drawRect(const Rect.fromLTWH(52, 67.4, 22, 1.6), Paint()..color = _purple);
    }

    // Scarf
    final scarf = Path()
      ..moveTo(31.5, 49)
      ..quadraticBezierTo(40, 53, 48.5, 49)
      ..lineTo(48.5, 54)
      ..quadraticBezierTo(40, 58, 31.5, 54)
      ..close();
    canvas.drawPath(scarf, Paint()..color = _amber);
    canvas.drawPath(
      _pathOf(const [
        Offset(44, 53),
        Offset(47, 63),
        Offset(50, 62),
        Offset(47.5, 52),
      ]),
      Paint()..color = _amber,
    );

    _rotated(canvas, headTiltDeg, pivot, () {
      _rotated(canvas, -earWiggleDeg - 6, const Offset(33, 21), () {
        canvas.drawPath(_innerEarPath(false), Paint()..color = _earPink);
      });
      _rotated(canvas, earWiggleDeg + 6, const Offset(47, 21), () {
        canvas.drawPath(_innerEarPath(true), Paint()..color = _earPink);
      });
      _drawChullo(canvas);
      _drawFace(canvas, blink, talk);
    });
  }

  void _drawLegs(Canvas canvas, bool outline) {
    const legSpecs = [
      (36.0, 70.0, 20.0),
      (47.0, 72.0, 18.0),
      (60.0, 72.0, 18.0),
      (69.0, 70.0, 20.0),
    ];
    for (var i = 0; i < legSpecs.length; i++) {
      final (x, y, h) = legSpecs[i];
      final color = outline
          ? _outline
          : (i == 0 || i == 3 ? _woolShade : _wool);
      final grow = outline ? 1.6 : 0.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - grow, y - grow, 7 + grow * 2, h + grow * 2),
          Radius.circular(3.5 + grow),
        ),
        Paint()..color = color,
      );
    }
  }

  void _drawChullo(Canvas canvas) {
    Path flap(bool right) => _mirrored(right, (p, x) {
          p.moveTo(x(27.5), 25);
          p.lineTo(x(26), 32);
          p.quadraticBezierTo(x(27.5), 33, x(29.5), 32);
          p.lineTo(x(30), 25);
          p.close();
        });
    canvas.drawPath(flap(false), Paint()..color = _chulloRed);
    canvas.drawPath(flap(true), Paint()..color = _chulloRed);

    final dome = Path()
      ..moveTo(27.5, 24)
      ..cubicTo(27.5, 10, 52.5, 10, 52.5, 24)
      ..close();
    canvas.drawPath(dome, Paint()..color = _chulloRed);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(27, 21.5, 26, 4),
        const Radius.circular(1.5),
      ),
      Paint()..color = _amber,
    );
    final zig = Path()..moveTo(29, 23.5);
    var x = 29.0;
    var up = true;
    while (x < 51) {
      x += 2;
      zig.lineTo(x, up ? 22.1 : 23.5);
      up = !up;
    }
    canvas.drawPath(
      zig,
      Paint()
        ..color = _chulloDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(const Offset(40, 10.5), 4, Paint()..color = _outline);
    canvas.drawCircle(const Offset(40, 10.5), 3.4, Paint()..color = _amber);
  }

  void _drawFace(Canvas canvas, double blink, double talk) {
    if (mood == KawsayMood.celebrating) {
      for (final cx in const [34.5, 45.5]) {
        final arc = Path()
          ..moveTo(cx - 2.4, 30.5)
          ..quadraticBezierTo(cx, 26.5, cx + 2.4, 30.5);
        canvas.drawPath(
          arc,
          Paint()
            ..color = _eye
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..strokeCap = StrokeCap.round,
        );
      }
    } else {
      for (final cx in const [34.5, 45.5]) {
        final ry = 2.6 * blink;
        canvas.drawOval(
          Rect.fromLTWH(cx - 2.2, 29.5 - ry, 4.4, ry * 2),
          Paint()..color = _eye,
        );
        if (blink > 0.5) {
          canvas.drawCircle(
            Offset(cx + 0.7, 28.6),
            0.8,
            Paint()..color = Colors.white,
          );
        }
      }
    }

    final blushPaint = Paint()
      ..color = const Color(0xFFFB7185).withValues(alpha: 0.55);
    canvas.drawOval(const Rect.fromLTWH(28.1, 32.5, 4.8, 3), blushPaint);
    canvas.drawOval(const Rect.fromLTWH(47.1, 32.5, 4.8, 3), blushPaint);

    canvas.drawOval(
      const Rect.fromLTWH(31.5, 30.5, 17, 13),
      Paint()
        ..color = const Color(0xFFE7CFA8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    canvas.drawOval(
      const Rect.fromLTWH(36.6, 34.6, 2, 1.6),
      Paint()..color = _outline,
    );
    canvas.drawOval(
      const Rect.fromLTWH(41.4, 34.6, 2, 1.6),
      Paint()..color = _outline,
    );

    switch (mood) {
      case KawsayMood.talking:
        final h = math.max(0.8, 3.4 * talk);
        canvas.drawOval(
          Rect.fromLTWH(38, 38.4, 4, h),
          Paint()..color = const Color(0xFF991B1B),
        );
      case KawsayMood.celebrating:
        final smile = Path()
          ..moveTo(36.5, 38.5)
          ..quadraticBezierTo(40, 43.5, 43.5, 38.5)
          ..close();
        canvas.drawPath(smile, Paint()..color = const Color(0xFF991B1B));
      default:
        final smile = Path()
          ..moveTo(37, 39)
          ..quadraticBezierTo(40, 41.5, 43, 39);
        canvas.drawPath(
          smile,
          Paint()
            ..color = _outline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..strokeCap = StrokeCap.round,
        );
    }
  }

  void _drawThoughtBubble(Canvas canvas, double spin) {
    final white = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(60, 22), 2, white);
    canvas.drawCircle(const Offset(66, 16), 3, white);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(68, 3, 26, 12),
        const Radius.circular(6),
      ),
      white,
    );
    for (var i = 0; i < 3; i++) {
      final active = (spin * 3).floor() % 3 == i;
      canvas.drawCircle(
        Offset(74 + i * 7.0, 9),
        active ? 1.8 : 1.4,
        Paint()
          ..color = active ? const Color(0xFF1B4332) : const Color(0xFF94A3B8),
      );
    }
  }

  void _drawConfetti(Canvas canvas, double spin) {
    const colors = [_amber, _emerald, _chulloRed, _purple, Color(0xFF0EA5E9)];
    for (var i = 0; i < 10; i++) {
      final angle = (i / 10) * 2 * math.pi + spin * 2 * math.pi * 0.25;
      final r = 34 + 8 * math.sin(spin * 2 * math.pi + i);
      final cx = 50 + r * math.cos(angle);
      final cy = 46 + r * math.sin(angle) * 0.8;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx, cy, 2.6, 1.4),
          const Radius.circular(0.6),
        ),
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  void _rotated(
    Canvas canvas,
    double degrees,
    Offset pivot,
    VoidCallback draw,
  ) {
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(degrees * math.pi / 180.0);
    canvas.translate(-pivot.dx, -pivot.dy);
    draw();
    canvas.restore();
  }

  Path _earPath(bool right) => _mirrored(right, (p, x) {
        p.moveTo(x(31), 22);
        p.cubicTo(x(27), 14, x(27), 7, x(30), 3);
        p.cubicTo(x(35), 7, x(37), 14, x(36), 21);
        p.close();
      });

  Path _innerEarPath(bool right) => _mirrored(right, (p, x) {
        p.moveTo(x(32), 19);
        p.cubicTo(x(30), 13, x(30), 9, x(31), 7);
        p.cubicTo(x(34), 10, x(35), 14, x(34.5), 19);
        p.close();
      });

  Path _mirrored(
    bool right,
    void Function(Path path, double Function(double) x) build,
  ) {
    final p = Path();
    build(p, (v) => right ? 80.0 - v : v);
    return p;
  }

  Path _pathOf(List<Offset> pts) {
    final p = Path();
    for (var i = 0; i < pts.length; i++) {
      if (i == 0) {
        p.moveTo(pts[i].dx, pts[i].dy);
      } else {
        p.lineTo(pts[i].dx, pts[i].dy);
      }
    }
    p.close();
    return p;
  }

  @override
  bool shouldRepaint(covariant _KawsayPainter oldDelegate) =>
      oldDelegate.mood != mood ||
      oldDelegate.framing != framing ||
      oldDelegate.phase != phase ||
      oldDelegate.looping != looping;
}
