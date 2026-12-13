import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';

/// Each ring is green below 75 %, amber 75-100 %, red above 100 %.
/// The centre shows the remaining balance (or the overspend).
class CircularBudgetGauge extends StatelessWidget {
  final double totalBudget;
  final double estimated;
  final double actual;
  final double size;

  const CircularBudgetGauge({
    super.key,
    required this.totalBudget,
    required this.estimated,
    required this.actual,
    this.size = 220,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = totalBudget - estimated;
    final over = remaining < 0;

    return Semantics(
      label:
          'Budget gauge. Budget ${CurrencyFormatter.format(totalBudget)}, '
          'estimated ${CurrencyFormatter.format(estimated)}, '
          'actual ${CurrencyFormatter.format(actual)}.',
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _GaugePainter(
                  total: totalBudget,
                  estimated: estimated,
                  actual: actual,
                  progress: t,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    over ? 'Over budget' : 'Remaining',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primaryDark.withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.format(remaining.abs()),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: over ? AppColors.error : AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double total;
  final double estimated;
  final double actual;
  final double progress; // 0..1 intro animation

  _GaugePainter({
    required this.total,
    required this.estimated,
    required this.actual,
    required this.progress,
  });

  static const _stroke = 14.0;

  static Color _colorFor(double ratio) {
    if (ratio > 1) return AppColors.error;
    if (ratio >= 0.75) return AppColors.warning;
    return AppColors.primaryDark;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerR = size.width / 2 - _stroke / 2;
    final innerR = outerR - _stroke - 8;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = AppColors.primaryDark.withValues(alpha: 0.12);

    void ring(double radius, double value) {
      canvas.drawCircle(center, radius, track);
      final ratio = total > 0 ? value / total : 0.0;
      if (ratio <= 0) return;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..strokeCap = StrokeCap.round
        ..color = _colorFor(ratio);
      final sweep = 2 * math.pi * ratio.clamp(0.0, 1.0) * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        paint,
      );
    }

    ring(outerR, estimated);
    ring(innerR, actual);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.total != total ||
      old.estimated != estimated ||
      old.actual != actual ||
      old.progress != progress;
}
