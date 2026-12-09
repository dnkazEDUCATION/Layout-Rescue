import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Hero graphic showing the design computer monitor, film strips, gears, and creative elements.
/// Checks 'assets/images/computer_hero.png' and falls back to a clean vector widget.
class HeroComputerIllustration extends StatelessWidget {
  final double width;
  final double height;

  const HeroComputerIllustration({
    super.key,
    this.width = 280,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/computer_hero.png',
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Purple background leaves / decorative glow
              Positioned(
                left: width * 0.05,
                bottom: height * 0.15,
                child: Icon(
                  Icons.spa_rounded,
                  size: width * 0.28,
                  color: AppColors.softPurple.withOpacity(0.35),
                ),
              ),
              Positioned(
                right: width * 0.05,
                bottom: height * 0.15,
                child: Icon(
                  Icons.spa_rounded,
                  size: width * 0.28,
                  color: AppColors.softPurple.withOpacity(0.35),
                ),
              ),

              // Film strips on sides
              Positioned(
                left: width * 0.12,
                top: height * 0.1,
                child: Transform.rotate(
                  angle: -0.15,
                  child: Container(
                    width: 22,
                    height: 55,
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        4,
                        (index) => Container(
                          width: 14,
                          height: 7,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: width * 0.12,
                top: height * 0.1,
                child: Transform.rotate(
                  angle: 0.15,
                  child: Container(
                    width: 22,
                    height: 55,
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        4,
                        (index) => Container(
                          width: 14,
                          height: 7,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Computer Monitor Stand
              Positioned(
                bottom: height * 0.08,
                child: Column(
                  children: [
                    Container(
                      width: 18,
                      height: 24,
                      color: AppColors.primaryNavy,
                    ),
                    Container(
                      width: width * 0.3,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.primaryNavy,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),

              // Computer Screen
              Positioned(
                top: height * 0.08,
                child: Container(
                  width: width * 0.65,
                  height: height * 0.68,
                  decoration: BoxDecoration(
                    color: AppColors.primaryNavy,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Stack(
                      children: [
                        // Top toolbar
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 14,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: const BoxDecoration(
                              color: AppColors.cardLavender,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.exitRed,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryGold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.successGreen,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Layout preview inside screen
                        Positioned(
                          top: 20,
                          left: 10,
                          right: 10,
                          bottom: 8,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Mini poster header
                              Container(
                                width: double.infinity,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.lightPurple,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Center(
                                  child: Text(
                                    'LAYOUT',
                                    style: GoogleFonts.poppins(
                                      fontSize: 8,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.deepPurple,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              // 2 column layout simulation
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.backgroundWarm,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.image_outlined,
                                            size: 16,
                                            color: AppColors.accentOrange,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      flex: 7,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: List.generate(
                                          4,
                                          (i) => Container(
                                            width: double.infinity,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: AppColors.cardBorder,
                                              borderRadius: BorderRadius.circular(2),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Gears on sides
              Positioned(
                left: width * 0.14,
                bottom: height * 0.22,
                child: const Icon(
                  Icons.settings,
                  size: 20,
                  color: AppColors.primaryGold,
                ),
              ),
              Positioned(
                right: width * 0.14,
                top: height * 0.15,
                child: const Icon(
                  Icons.star,
                  size: 18,
                  color: AppColors.primaryGold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

