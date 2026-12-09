import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/game_background.dart';

class CaraBermainScreen extends StatefulWidget {
  const CaraBermainScreen({super.key});

  @override
  State<CaraBermainScreen> createState() => _CaraBermainScreenState();
}

class _CaraBermainScreenState extends State<CaraBermainScreen> {
  int _currentPage = 0; // 0 for Mulai Belajar, 1 for Materi Pembelajaran

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Header navigation row
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: AppColors.softCardShadow,
                            border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.caraBermain,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Page switch buttons (< and >)
                  if (_currentPage > 0)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
                      color: AppColors.primaryNavy,
                      onPressed: () {
                        setState(() {
                          _currentPage = 0;
                        });
                      },
                    ),
                  if (_currentPage < 1)
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
                      color: AppColors.primaryNavy,
                      onPressed: () {
                        setState(() {
                          _currentPage = 1;
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Title Header
              Text(
                _currentPage == 0 ? AppStrings.mulaiBelajar : AppStrings.materiPembelajaran,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accentOrange,
                ),
              ),
              const SizedBox(height: 20),

              // Content based on page with Thinking Mascot
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/mascot_thinking.png',
                          height: 130,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                        const SizedBox(height: 12),
                        _currentPage == 0
                            ? _buildPage1MulaiBelajar()
                            : _buildPage2MateriPembelajaran(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Page 1: 3 Step Cards matching Image 2 "Cara Bermain"
  Widget _buildPage1MulaiBelajar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 600;
        final children = [
          _buildStepCard(
            number: '1.',
            title: AppStrings.step1Title,
            desc: AppStrings.step1Desc,
            isHighlight: false,
            color: AppColors.cardLightBlue,
          ),
          SizedBox(width: isSmall ? 0 : 16, height: isSmall ? 16 : 0),
          _buildStepCard(
            number: '2.',
            title: AppStrings.step2Title,
            desc: AppStrings.step2Desc,
            isHighlight: true,
            color: AppColors.primaryGold,
          ),
          SizedBox(width: isSmall ? 0 : 16, height: isSmall ? 16 : 0),
          _buildStepCard(
            number: '3.',
            title: AppStrings.step3Title,
            desc: AppStrings.step3Desc,
            isHighlight: false,
            color: AppColors.cardLightBlue,
          ),
        ];

        return isSmall
            ? Column(mainAxisSize: MainAxisSize.min, children: children)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: children,
              );
      },
    );
  }

  Widget _buildStepCard({
    required String number,
    required String title,
    required String desc,
    required bool isHighlight,
    required Color color,
  }) {
    return Container(
      width: 200,
      height: 220,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isHighlight ? AppColors.goldLight : AppColors.cardLavender,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isHighlight ? AppColors.primaryGold : AppColors.softPurple.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Number badge
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isHighlight ? AppColors.accentOrange : AppColors.softPurple,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryNavy,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: GoogleFonts.poppins(
              fontSize: 11,
              height: 1.4,
              color: AppColors.textBody,
            ),
          ),
        ],
      ),
    );
  }

  // Page 2: 3 Curriculum Topic Cards matching Image 2 "Cara Bermain 2"
  Widget _buildPage2MateriPembelajaran() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 600;
        final children = [
          _buildTopicCard(
            title: AppStrings.tipografi,
            items: const ['1.  Fungsi Tipografi', '2.  Jenis Font', '3.  Headline'],
            isHighlight: false,
            color: AppColors.cardLavender,
          ),
          SizedBox(width: isSmall ? 0 : 16, height: isSmall ? 16 : 0),
          _buildTopicCard(
            title: AppStrings.tataLetak,
            items: const ['1.  Alignment', '2.  Hierarchy', '3.  White Space'],
            isHighlight: true,
            color: AppColors.goldLight,
          ),
          SizedBox(width: isSmall ? 0 : 16, height: isSmall ? 16 : 0),
          _buildTopicCard(
            title: AppStrings.komposisiVisual,
            items: const ['1.  Keseimbangan', '2.  Focal Point', '3.  Irama'],
            isHighlight: false,
            color: AppColors.cardLavender,
          ),
        ];

        return isSmall
            ? Column(mainAxisSize: MainAxisSize.min, children: children)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: children,
              );
      },
    );
  }

  Widget _buildTopicCard({
    required String title,
    required List<String> items,
    required bool isHighlight,
    required Color color,
  }) {
    return Container(
      width: 210,
      height: 220,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isHighlight ? AppColors.goldLight : AppColors.cardLavender,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isHighlight ? AppColors.primaryGold : AppColors.softPurple.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryNavy,
              ),
            ),
          ),
          const SizedBox(height: 18),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                item,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryNavy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

