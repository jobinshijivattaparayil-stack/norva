
import 'dart:math' as math;
import 'package:flutter/material.dart';

class LiquidRangeRing extends StatefulWidget {
  final double consumed;
  final double minimum;
  final double maximum;
  final String unit;
  final Color color;
  final double size;

  const LiquidRangeRing({
    super.key,
    required this.consumed,
    required this.minimum,
    required this.maximum,
    required this.unit,
    required this.color,
    this.size = 155,
  });

  @override
  State<LiquidRangeRing> createState() => _LiquidRangeRingState();
}

class _LiquidRangeRingState extends State<LiquidRangeRing>
    with TickerProviderStateMixin {
  late final AnimationController _wave;
  late final AnimationController _fill;
  late Animation<double> _fillAnimation;

  double _shownProgress = 0;

  double get _target => widget.maximum <= 0
      ? 0.0
      : (widget.consumed / widget.maximum)
          .clamp(0.0, 1.0)
          .toDouble();

  @override
  void initState() {
    super.initState();

    _shownProgress = _target;

    _wave = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _fill = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fillAnimation = Tween<double>(
      begin: _shownProgress,
      end: _target,
    ).animate(
      CurvedAnimation(
        parent: _fill,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant LiquidRangeRing oldWidget) {
    super.didUpdateWidget(oldWidget);

    _fillAnimation = Tween<double>(
      begin: _shownProgress,
      end: _target,
    ).animate(
      CurvedAnimation(
        parent: _fill,
        curve: Curves.easeInOutCubic,
      ),
    );

    _fill.forward(from: 0).whenComplete(() {
      _shownProgress = _target;
    });
  }

  @override
  void dispose() {
    _wave.dispose();
    _fill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minProgress = widget.maximum <= 0
        ? 0.0
        : (widget.minimum / widget.maximum)
            .clamp(0.0, 1.0)
            .toDouble();

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_wave, _fill]),
        builder: (context, _) {
          final progress =
              _fill.isAnimating ? _fillAnimation.value : _target;

          return CustomPaint(
            painter: _LiquidPainter(
              progress: progress,
              minimumProgress: minProgress,
              waveValue: _wave.value,
              color: widget.color,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    child: Text(
                      widget.consumed.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${widget.unit} consumed',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LiquidPainter extends CustomPainter {
  final double progress;
  final double minimumProgress;
  final double waveValue;
  final Color color;

  _LiquidPainter({
    required this.progress,
    required this.minimumProgress,
    required this.waveValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 5;
    final circle = Rect.fromCircle(center: center, radius: radius);

    final backgroundPaint = Paint()
      ..color = Colors.white.withOpacity(0.07);

    canvas.drawCircle(center, radius, backgroundPaint);

    canvas.save();
    canvas.clipPath(
      Path()..addOval(circle),
    );

    final waterLevel =
        size.height * (1 - progress) + 5;

    final wavePath = Path()
      ..moveTo(0, waterLevel);

    for (double x = 0; x <= size.width; x++) {
      final y = waterLevel +
          math.sin(
                (x / size.width * 2 * math.pi) +
                    (waveValue * 2 * math.pi),
              ) *
              5;

      wavePath.lineTo(x, y);
    }

    wavePath
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final waterPaint = Paint()
      ..color = color.withOpacity(0.75)
      ..style = PaintingStyle.fill;

    canvas.drawPath(wavePath, waterPaint);

    final secondWave = Path()
      ..moveTo(0, waterLevel + 5);

    for (double x = 0; x <= size.width; x++) {
      final y = waterLevel +
          5 +
          math.sin(
                (x / size.width * 2 * math.pi) -
                    (waveValue * 2 * math.pi),
              ) *
              4;

      secondWave.lineTo(x, y);
    }

    secondWave
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      secondWave,
      Paint()..color = color.withOpacity(0.35),
    );

    // White marker showing the minimum target.
    final markerY = size.height * (1 - minimumProgress);

    canvas.drawLine(
      Offset(0, markerY),
      Offset(size.width, markerY),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2,
    );

    canvas.restore();

    // Outer ring.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.minimumProgress != minimumProgress ||
        oldDelegate.waveValue != waveValue ||
        oldDelegate.color != color;
  }
}

