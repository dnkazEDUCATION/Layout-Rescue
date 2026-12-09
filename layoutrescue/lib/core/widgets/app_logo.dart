import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// App logo rendering the open book, glowing lightbulb, and "Layout Rescue" typography.
/// Checks for 'assets/images/logo.png' first, falling back to a clean vector widget.
class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool isHorizontal;

  const AppLogo({
    super.key,
    this.size = 54,
    this.showText = true,
    this.isHorizontal = true,
  });

  @override
  Widget build(BuildContext context) {
    final logoIcon = _LogoGraphic(size: size);

    if (!showText) return logoIcon;

    final logoText = Column(
      crossAxisAlignment:
          isHorizontal ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Layout',
          style: GoogleFonts.poppins(
            fontSize: size * 0.36,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryNavy,
            height: 1.05,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          'Rescue',
          style: GoogleFonts.poppins(
            fontSize: size * 0.36,
            fontWeight: FontWeight.w800,
            color: AppColors.softPurple,
            height: 1.05,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );

    if (isHorizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          logoIcon,
          const SizedBox(width: 10),
          logoText,
        ],
      );
    } else {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          logoIcon,
          const SizedBox(height: 8),
          logoText,
        ],
      );
    }
  }
}

class _LogoGraphic extends StatelessWidget {
  final double size;

  const _LogoGraphic({required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size * 1.15,
      height: size * 1.15,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // High fidelity vector fallback
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Glow circle
              Container(
                width: size * 0.85,
                height: size * 0.85,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryGold.withOpacity(0.2),
                ),
              ),
              // Open Book Base
              Positioned(
                bottom: size * 0.08,
                child: Container(
                  width: size * 0.82,
                  height: size * 0.45,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1),
                    borderRadius: BorderRadius.circular(size * 0.12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(size * 0.08),
                              bottomLeft: Radius.circular(size * 0.08),
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.menu_book,
                              size: size * 0.26,
                              color: AppColors.softPurple,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 2,
                        color: const Color(0xFF4F46E5),
                      ),
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(size * 0.08),
                              bottomRight: Radius.circular(size * 0.08),
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.edit,
                              size: size * 0.22,
                              color: AppColors.accentOrange,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Glowing Lightbulb on top
              Positioned(
                top: size * 0.02,
                child: Container(
                  padding: EdgeInsets.all(size * 0.08),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryGold,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x66FFC72C),
                        blurRadius: 8,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: Icon(
                    Icons.lightbulb,
                    size: size * 0.35,
                    color: Colors.white,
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

