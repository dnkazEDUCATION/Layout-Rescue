import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/game_background.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/hero_illustration.dart';
import '../../core/widgets/institution_logos_bar.dart';
import '../auth/profile_screen.dart';
import 'cara_bermain_screen.dart';
import '../lobby/lobby_screen.dart';
import '../materi/materi_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          AppStrings.exit,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.exitRed,
          ),
        ),
        content: Text(
          AppStrings.konfirmasiKeluar,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textBody,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              AppStrings.batal,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColors.primaryNavy,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.exitRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              SystemNavigator.pop();
            },
            child: Text(
              AppStrings.yaKeluar,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    final isMobile = size.width < 600;

    return Scaffold(
      body: GameBackground(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 24,
            vertical: isMobile ? 12 : 16,
          ),
          child: Column(
            children: [
              // Top Institution Logos Bar (UPI Kampus Cibiru & HIMAPEDIA)
              Align(
                alignment: isLandscape ? Alignment.centerLeft : Alignment.center,
                child: InstitutionLogosBar(
                  logoHeight: isMobile ? 26 : 32,
                ),
              ),
              SizedBox(height: isMobile ? 10 : 12),

              // Main Interactive Area
              Expanded(
                child: isLandscape
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Left Section: Logo, Title, Primary Buttons
                          Expanded(
                            flex: 6,
                            child: _buildLeftHeroContent(context),
                          ),
                          // Right Section: Big Hero Mascot Illustration
                          Expanded(
                            flex: 5,
                            child: Center(
                              child: HeroComputerIllustration(
                                width: size.width * 0.44,
                                height: size.height * 0.72,
                              ),
                            ),
                          ),
                        ],
                      )
                    : SingleChildScrollView(
                        child: Column(
                          children: [
                            _buildLeftHeroContent(context),
                            const SizedBox(height: 16),
                            HeroComputerIllustration(
                              width: size.width * 0.92,
                              height: 275,
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
              ),

              // Bottom Control Bar matching Image 1
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // Bottom Left: Exit Button (Red)
                    GameButton(
                      text: AppStrings.exit,
                      style: GameButtonStyle.red,
                      height: 38,
                      fontSize: 12,
                      onPressed: () => _showExitDialog(context),
                    ),

                    // Bottom Right: Akun & Cara Bermain Buttons
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        PillButton(
                          text: AppStrings.akun,
                          icon: Icons.person_outline,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const ProfileScreen()),
                            );
                          },
                        ),
                        PillButton(
                          text: AppStrings.caraBermain,
                          icon: Icons.help_outline,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const CaraBermainScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeftHeroContent(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // App Logo with prominent mascot
        const AppLogo(size: 64),
        const SizedBox(height: 14),

        // Catchy Indonesian Tagline
        Text(
          AppStrings.appTagline,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryNavy,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Tingkatkan pemahaman tata letak, tipografi, dan komposisi dengan seru!',
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 24),

        // Primary Buttons: "Mulai Bermain" & "Belajar Materi"
        GameButton(
          text: AppStrings.mulaiBermain,
          icon: Icons.play_arrow_rounded,
          style: GameButtonStyle.gold,
          width: 240,
          height: 48,
          fontSize: 14,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LobbyScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        GameButton(
          text: AppStrings.belajarMateri,
          icon: Icons.menu_book_rounded,
          style: GameButtonStyle.lightGold,
          width: 240,
          height: 48,
          fontSize: 14,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MateriScreen()),
            );
          },
        ),
      ],
    );
  }
}

