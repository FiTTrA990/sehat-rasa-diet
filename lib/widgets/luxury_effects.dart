import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/tracking_models.dart';
import '../theme/app_theme.dart';

/// Latar belakang mewah bernuansa Orange & Putih dengan gradasi hangat,
/// siluet gelombang sutra organik, dan cincin geometris halus.
class LuxuryBackground extends StatelessWidget {
  final Widget child;

  const LuxuryBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFCF9),
                  Color(0xFFFFF4EA),
                  Color(0xFFFFFAF5),
                  Color(0xFFFFEDE0),
                ],
                stops: [0.0, 0.35, 0.72, 1.0],
              ),
            ),
            child: CustomPaint(
              painter: _LuxurySilkBackdropPainter(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _LuxurySilkBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Lingkaran cahaya aprikot hangat di kanan atas
    final topRightGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFF9A52).withValues(alpha: 0.22),
          const Color(0xFFFF9A52).withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.92, size.height * 0.08),
          radius: size.width * 0.68,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.08),
      size.width * 0.68,
      topRightGlow,
    );

    // 2. Lingkaran cahaya lembut di kiri bawah
    final bottomLeftGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFEA580C).withValues(alpha: 0.14),
          const Color(0xFFEA580C).withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.06, size.height * 0.85),
          radius: size.width * 0.65,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.06, size.height * 0.85),
      size.width * 0.65,
      bottomLeftGlow,
    );

    // 3. Pita gelombang sutra putih transparan di area tengah-atas
    final silkPath = Path()
      ..moveTo(0, size.height * 0.18)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.10,
        size.width * 0.64,
        size.height * 0.28,
        size.width,
        size.height * 0.16,
      )
      ..lineTo(size.width, size.height * 0.42)
      ..cubicTo(
        size.width * 0.68,
        size.height * 0.52,
        size.width * 0.30,
        size.height * 0.34,
        0,
        size.height * 0.44,
      )
      ..close();

    final silkPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.78),
          Colors.white.withValues(alpha: 0.30),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(silkPath, silkPaint);

    // 4. Garis lengkung aksen oranye tipis (editorial luxury)
    final accentLinePaint = Paint()
      ..color = AppTheme.primaryOrange.withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final upperArc = Path()
      ..moveTo(-20, size.height * 0.14)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.04,
        size.width + 20,
        size.height * 0.22,
      );
    canvas.drawPath(upperArc, accentLinePaint);

    final lowerArc = Path()
      ..moveTo(-20, size.height * 0.76)
      ..quadraticBezierTo(
        size.width * 0.52,
        size.height * 0.88,
        size.width + 20,
        size.height * 0.68,
      );
    canvas.drawPath(lowerArc, accentLinePaint);

    // 5. Cincin tipis konsentris di sudut kanan atas
    final ringPaint = Paint()
      ..color = AppTheme.vibrantOrange.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final ringCenter = Offset(size.width * 0.94, size.height * 0.10);
    canvas.drawCircle(ringCenter, 72, ringPaint);
    canvas.drawCircle(ringCenter, 108, ringPaint);
    canvas.drawCircle(ringCenter, 148, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Kartu interaktif dengan efek tekan halus (scale & glow bayangan oranye hangat).
class LuxuryTapCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Border? border;
  final double borderRadius;

  const LuxuryTapCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.color,
    this.border,
    this.borderRadius = 20,
  });

  @override
  State<LuxuryTapCard> createState() => _LuxuryTapCardState();
}

class _LuxuryTapCardState extends State<LuxuryTapCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.onTap != null ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: widget.onTap != null ? () => setState(() => _pressed = false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.color ?? AppTheme.surface.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: widget.border ??
                Border.all(
                  color: _pressed
                      ? AppTheme.primaryOrange.withValues(alpha: 0.55)
                      : AppTheme.borderHairline,
                  width: 1,
                ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryOrange.withValues(alpha: _pressed ? 0.14 : 0.07),
                blurRadius: _pressed ? 20 : 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Animasi masuk bertahap (fade + slide lembut) untuk elemen utama.
class RevealAnimation extends StatelessWidget {
  final Widget child;
  final int delayMs;
  final double offsetY;

  const RevealAnimation({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 16,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 380 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * offsetY),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Badge kaca buram (frosted glass) khusus sebagai aksen pada hero image.
class GlassBadge extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassBadge({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Gauge melingkar animasi untuk menampilkan IMT / status berat badan ideal.
class AnimatedBmiGauge extends StatelessWidget {
  final double bmi;
  final Color activeColor;

  const AnimatedBmiGauge({
    super.key,
    required this.bmi,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final targetRatio = ((bmi - 14.0) / 22.0).clamp(0.08, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: targetRatio),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, ratio, _) {
        return SizedBox(
          width: 78,
          height: 78,
          child: CustomPaint(
            painter: _BmiArcPainter(
              progress: ratio,
              activeColor: activeColor,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    bmi.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: activeColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Text(
                    'IMT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BmiArcPainter extends CustomPainter {
  final double progress;
  final Color activeColor;

  _BmiArcPainter({required this.progress, required this.activeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 6;
    const startAngle = -math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;

    final trackPaint = Paint()
      ..color = AppTheme.softPeach
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, startAngle, sweepTotal, false, trackPaint);
    canvas.drawArc(rect, startAngle, sweepTotal * progress, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _BmiArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.activeColor != activeColor;
}

/// Bar progres animasi untuk detail nutrisi.
class AnimatedMacroBar extends StatelessWidget {
  final double ratio;
  final Color color;

  const AnimatedMacroBar({
    super.key,
    required this.ratio,
    this.color = AppTheme.primaryOrange,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = ratio.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: clamped),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Container(
          height: 6,
          decoration: BoxDecoration(
            color: AppTheme.softPeach,
            borderRadius: BorderRadius.circular(6),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Grafik garis progres berat badan bernuansa Orange & Putih.
class WeightTrendChart extends StatelessWidget {
  final List<WeightLogEntry> logs;

  const WeightTrendChart({super.key, required this.logs});

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return const SizedBox(
        height: 110,
        child: Center(
          child: Text(
            'Belum ada catatan berat badan.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ),
      );
    }

    final recent = logs.length > 10 ? logs.sublist(logs.length - 10) : logs;
    return SizedBox(
      height: 130,
      width: double.infinity,
      child: CustomPaint(
        painter: _WeightChartPainter(recent),
      ),
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  final List<WeightLogEntry> logs;

  _WeightChartPainter(this.logs);

  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 14.0;
    const padRight = 14.0;
    const padTop = 22.0;
    const padBottom = 24.0;

    final chartW = size.width - padLeft - padRight;
    final chartH = size.height - padTop - padBottom;

    double minW = logs.map((e) => e.weightKg).reduce(math.min);
    double maxW = logs.map((e) => e.weightKg).reduce(math.max);
    if ((maxW - minW).abs() < 1.0) {
      minW -= 2;
      maxW += 2;
    } else {
      minW -= 1;
      maxW += 1;
    }

    final points = <Offset>[];
    for (int i = 0; i < logs.length; i++) {
      final x = logs.length == 1
          ? padLeft + chartW / 2
          : padLeft + (chartW * i / (logs.length - 1));
      final norm = (logs[i].weightKg - minW) / (maxW - minW);
      final y = padTop + chartH * (1 - norm);
      points.add(Offset(x, y));
    }

    // Garis bantu horizontal tipis
    final gridPaint = Paint()
      ..color = AppTheme.borderHairline
      ..strokeWidth = 1;
    canvas.drawLine(
      const Offset(padLeft, padTop),
      Offset(size.width - padRight, padTop),
      gridPaint,
    );
    canvas.drawLine(
      Offset(padLeft, padTop + chartH),
      Offset(size.width - padRight, padTop + chartH),
      gridPaint,
    );

    if (points.length >= 2) {
      final fillPath = Path()..moveTo(points.first.dx, padTop + chartH);
      for (final p in points) {
        fillPath.lineTo(p.dx, p.dy);
      }
      fillPath.lineTo(points.last.dx, padTop + chartH);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.primaryOrange.withValues(alpha: 0.22),
            AppTheme.primaryOrange.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, padTop, size.width, chartH));
      canvas.drawPath(fillPath, fillPaint);

      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        linePath.lineTo(points[i].dx, points[i].dy);
      }
      final linePaint = Paint()
        ..color = AppTheme.primaryOrange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(linePath, linePaint);
    }

    final dotFill = Paint()..color = AppTheme.primaryOrange;
    final dotStroke = Paint()..color = Colors.white;
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, 5.5, dotStroke);
      canvas.drawCircle(p, 4, dotFill);

      final tp = TextPainter(
        text: TextSpan(
          text: logs[i].weightKg.toStringAsFixed(1),
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(p.dx - tp.width / 2, p.dy - 18));
    }
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter oldDelegate) =>
      oldDelegate.logs != logs;
}
