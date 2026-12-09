import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Displays the institution logos (UPI Kampus Cibiru & HIMAPEDIA) cleanly
/// at the top of the Landing/Login page and Home page.
class InstitutionLogosBar extends StatelessWidget {
  final double logoHeight;

  const InstitutionLogosBar({
    super.key,
    this.logoHeight = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.cardBorder.withValues(alpha: 0.45),
        ),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Image.asset(
              'assets/images/logo_instansi_1.png',
              height: logoHeight,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            width: 1,
            height: logoHeight * 0.8,
            color: AppColors.cardBorder.withValues(alpha: 0.7),
          ),
          Image.asset(
            'assets/images/logo_instansi_2.png',
            height: logoHeight * 1.15,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
