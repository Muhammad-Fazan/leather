import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class GlowRingPainter extends CustomPainter {
  GlowRingPainter({
    required this.progress,
    required this.spin,
  });

  final double progress;
  final double spin;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.58);
    final radius = size.width * (0.28 + progress * 0.08);

    final glow = Paint()
      ..color = AppColors.glow.withValues(alpha: 0.18 + progress * 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    canvas.drawCircle(center, radius * 1.15, glow);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..shader = SweepGradient(
        startAngle: spin,
        endAngle: spin + math.pi * 2,
        colors: [
          AppColors.amber.withValues(alpha: 0.05),
          AppColors.glow,
          AppColors.cognac,
          AppColors.amber.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, ring);

    // Spark points along the ring
    for (var i = 0; i < 6; i++) {
      final angle = spin + (i * math.pi / 3);
      final p = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      canvas.drawCircle(
        p,
        2.2,
        Paint()..color = AppColors.cream.withValues(alpha: 0.85),
      );
    }

    // Floor reflection ring
    final floor = Offset(center.dx, center.dy + radius * 0.55);
    canvas.drawOval(
      Rect.fromCenter(center: floor, width: radius * 1.6, height: radius * 0.28),
      Paint()
        ..color = AppColors.amber.withValues(alpha: 0.12 + progress * 0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  @override
  bool shouldRepaint(covariant GlowRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.spin != spin;
  }
}
