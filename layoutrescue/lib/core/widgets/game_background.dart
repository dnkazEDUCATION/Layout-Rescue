import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Renders the Layout Rescue angular pastel background harmonized with the
/// royal-purple, periwinkle, and warm-gold mascot palette.
class GameBackground extends StatelessWidget {
  final Widget child;
  final bool showStars;

  const GameBackground({
    super.key,
    required this.child,
    this.showStars = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base background color
        Container(
          color: AppColors.backgroundCream,
        ),
        // Geometric vector shapes
        Positioned.fill(
          child: CustomPaint(
            painter: _BackgroundPainter(),
          ),
        ),
        // Star decorations
        if (showStars)
          const Positioned.fill(
            child: IgnorePointer(
              child: _StarOverlay(),
            ),
          ),
        // Child screen content
        SafeArea(
          child: child,
        ),
      ],
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Right/Center Soft Warm Butter-Gold Polygon (matches mascot gold sparks)
    final goldPaint = Paint()
      ..color = AppColors.backgroundWarm.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final goldPath = Path()
      ..moveTo(w * 0.36, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(w * 0.56, h)
      ..close();
    canvas.drawPath(goldPath, goldPaint);

    // 2. Mascot Periwinkle-Lavender Angular Ribbon
    final purplePaint = Paint()
      ..color = AppColors.purpleLightShape.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    final purplePath = Path()
      ..moveTo(w * 0.30, 0)
      ..lineTo(w * 0.39, 0)
      ..lineTo(w * 0.86, h)
      ..lineTo(w * 0.77, h)
      ..close();
    canvas.drawPath(purplePath, purplePaint);

    // 3. Crossing Royal-Lavender Ribbon (matches mascot body)
    final crossPaint = Paint()
      ..color = AppColors.purpleShape.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    final crossPath = Path()
      ..moveTo(w, h * 0.44)
      ..lineTo(w, h * 0.58)
      ..lineTo(w * 0.44, h)
      ..lineTo(w * 0.33, h)
      ..close();
    canvas.drawPath(crossPath, crossPaint);

    // 4. Subtle Top Left Periwinkle-Lavender Corner Accent
    final cornerPaint = Paint()
      ..color = AppColors.lightPurple.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    final cornerPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.18, 0)
      ..lineTo(0, h * 0.32)
      ..close();
    canvas.drawPath(cornerPath, cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StarOverlay extends StatelessWidget {
  const _StarOverlay();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          children: [
            Positioned(
              left: w * 0.08,
              top: h * 0.15,
              child: const _DecorativeStar(size: 16, color: AppColors.softPurple),
            ),
            Positioned(
              right: w * 0.12,
              top: h * 0.10,
              child: const _DecorativeStar(size: 22, color: Color(0xFF7D61C6)),
            ),
            Positioned(
              right: w * 0.28,
              top: h * 0.18,
              child: const _DecorativeStar(size: 14, color: Color(0xFF93A8FA)),
            ),
            Positioned(
              right: w * 0.06,
              bottom: h * 0.22,
              child: const _DecorativeStar(size: 18, color: AppColors.softPurple),
            ),
            Positioned(
              left: w * 0.48,
              bottom: h * 0.12,
              child: const _DecorativeStar(size: 14, color: AppColors.primaryGold),
            ),
            Positioned(
              right: w * 0.38,
              bottom: h * 0.08,
              child: const _DecorativeStar(size: 16, color: Color(0xFF93A8FA)),
            ),
          ],
        );
      },
    );
  }
}

class _DecorativeStar extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorativeStar({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _StarPainter(color: color),
    );
  }
}

class _StarPainter extends CustomPainter {
  final Color color;

  _StarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.42;

    const points = 5;
    final step = math.pi / points;
    var angle = -math.pi / 2;

    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerRadius : innerRadius;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      angle += step;
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
