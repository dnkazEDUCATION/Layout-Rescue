import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Celebrating cheering mascot for correct answers and quiz completion rewards.
/// Loads 'assets/images/trophy.png' with a vector fallback.
class TrophyWidget extends StatelessWidget {
  final double size;

  const TrophyWidget({super.key, this.size = 115});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/trophy.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * 0.9,
                height: size * 0.9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryGold.withValues(alpha: 0.2),
                ),
              ),
              Positioned(
                bottom: size * 0.1,
                child: Icon(
                  Icons.emoji_events_rounded,
                  size: size * 0.65,
                  color: AppColors.primaryGold,
                ),
              ),
              Positioned(
                top: size * 0.08,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded, size: size * 0.22, color: AppColors.accentOrange),
                    const SizedBox(width: 2),
                    Icon(Icons.star_rounded, size: size * 0.32, color: AppColors.primaryGold),
                    const SizedBox(width: 2),
                    Icon(Icons.star_rounded, size: size * 0.22, color: AppColors.accentOrange),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Crying sad mascot for wrong answers ("Coba Lagi Yuk!") and low scores.
/// Loads 'assets/images/sad_star.png' with a vector fallback.
class SadStarWidget extends StatelessWidget {
  final double size;

  const SadStarWidget({super.key, this.size = 110});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/sad_star.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.star_rounded,
                size: size * 0.9,
                color: AppColors.primaryGold,
              ),
              Positioned(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.sentiment_dissatisfied_rounded,
                    size: size * 0.38,
                    color: AppColors.exitRed,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Sparkling thumbs-up mascot for success badges.
/// Loads 'assets/images/mascot_thumbs_up.png' with a vector fallback.
class SuccessBadgeWidget extends StatelessWidget {
  final double size;

  const SuccessBadgeWidget({super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/mascot_thumbs_up.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.successGreen,
            boxShadow: [
              BoxShadow(
                color: AppColors.successGreen.withValues(alpha: 0.35),
                blurRadius: 18,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.check_circle_rounded,
              size: size * 0.65,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }
}
