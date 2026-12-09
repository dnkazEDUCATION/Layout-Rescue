import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/game_background.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/poster_card.dart';
import '../../models/materi_model.dart';
import '../quiz/quiz_screen.dart';

class MateriDetailScreen extends StatefulWidget {
  final ChapterModel chapter;
  final SubTopicModel subTopic;

  const MateriDetailScreen({
    super.key,
    required this.chapter,
    required this.subTopic,
  });

  @override
  State<MateriDetailScreen> createState() => _MateriDetailScreenState();
}

class _MateriDetailScreenState extends State<MateriDetailScreen> {
  int _currentSlideIndex = 0;

  MateriSlide get _currentSlide => widget.subTopic.slides[_currentSlideIndex];

  void _nextSlide() {
    if (_currentSlideIndex < widget.subTopic.slides.length - 1) {
      setState(() {
        _currentSlideIndex++;
      });
    }
  }

  void _prevSlide() {
    if (_currentSlideIndex > 0) {
      setState(() {
        _currentSlideIndex--;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.subTopic.slides;

    return Scaffold(
      body: GameBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Column(
            children: [
              // Top Navigation Row
              Row(
                children: [
                  // Back Arrow
                  InkWell(
                    onTap: _prevSlide,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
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
                  ),
                  const SizedBox(width: 12),

                  // Slide Title
                  Expanded(
                    child: Text(
                      _currentSlide.title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accentOrange,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Slide Counter
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
                    ),
                    child: Text(
                      '${_currentSlideIndex + 1} / ${slides.length}',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ),

                  // Forward Arrow
                  if (_currentSlideIndex < slides.length - 1) ...[
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: _nextSlide,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primaryGold,
                          shape: BoxShape.circle,
                          boxShadow: AppColors.softCardShadow,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              // Main Slide Content Container
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.cardBorder.withOpacity(0.4)),
                    boxShadow: AppColors.softCardShadow,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Subtitle
                        if (_currentSlide.subtitle != null) ...[
                          Text(
                            _currentSlide.subtitle!,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.5,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        // Main Body: checks if comparison cards or poster are present
                        if (_currentSlide.comparisonCards != null)
                          _buildComparisonCards(_currentSlide.comparisonCards!)
                        else if (_currentSlide.posterType != null)
                          _buildPosterSlideLayout(_currentSlide)
                        else
                          _buildStandardContent(_currentSlide),

                        // Callout box if present
                        if (_currentSlide.calloutText != null) ...[
                          const SizedBox(height: 16),
                          _buildCalloutBox(_currentSlide.calloutText!),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              // Bottom Footer Logo & Direct Sub-Topic Quiz Launch
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  const AppLogo(size: 34),
                  if (_currentSlideIndex == slides.length - 1)
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PillButton(
                          text: 'Mulai Quizz →',
                          backgroundColor: AppColors.primaryGold,
                          textColor: AppColors.primaryNavy,
                          onPressed: () {
                            final subTitle = widget.subTopic.title == 'Jenis Font'
                                ? 'Jenis Tipografi'
                                : widget.subTopic.title;
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => QuizScreen(
                                  initialCategory: widget.chapter.title,
                                  initialSubTopic: subTitle,
                                ),
                              ),
                            );
                          },
                        ),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.check_circle, size: 18, color: AppColors.successGreen),
                          label: Text(
                            'Selesai Sub-Bab',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStandardContent(MateriSlide slide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (slide.exampleText != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.backgroundLightYellow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.goldBorder.withOpacity(0.4)),
            ),
            child: Text(
              slide.exampleText!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                height: 1.6,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryNavy,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        ...slide.bulletPoints.map(
          (bullet) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(Icons.lens, size: 8, color: AppColors.softPurple),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    bullet,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      height: 1.5,
                      color: AppColors.textBody,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPosterSlideLayout(MateriSlide slide) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 620;

        final textSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (slide.exampleText != null) ...[
              Text(
                slide.exampleText!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  height: 1.6,
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(height: 12),
            ],
            ...slide.bulletPoints.map(
              (bullet) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.lens, size: 8, color: AppColors.softPurple),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        bullet,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          height: 1.5,
                          color: AppColors.textBody,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

        final posterSection = Center(
          child: PosterCard(
            type: slide.posterType!,
            width: isSmall ? 220 : 200,
            height: isSmall ? 260 : 240,
          ),
        );

        if (isSmall) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              textSection,
              const SizedBox(height: 16),
              posterSection,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: textSection),
            const SizedBox(width: 20),
            Expanded(flex: 4, child: posterSection),
          ],
        );
      },
    );
  }

  Widget _buildComparisonCards(List<ComparisonCardModel> cards) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 600;

        final cardWidgets = cards.map((card) {
          final isSerif = card.title.toLowerCase().contains('serif') &&
              !card.title.toLowerCase().contains('sans');
          final isSans = card.title.toLowerCase().contains('sans');
          final isScript = card.title.toLowerCase().contains('script');

          return Container(
            width: isSmall ? double.infinity : (constraints.maxWidth - 20) / 2,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSans || isScript ? AppColors.goldLight : AppColors.cardLavender,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSans || isScript
                    ? AppColors.primaryGold
                    : AppColors.softPurple.withOpacity(0.3),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    card.title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  card.description,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    height: 1.4,
                    color: AppColors.textBody,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kesan: ${card.kesan}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Contoh: ${card.contoh}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                // Visual specimen preview
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(
                        isSerif
                            ? 'Georgia'
                            : isSans
                                ? 'Arial aaaa'
                                : isScript
                                    ? 'Coca-Cola'
                                    : 'Harry Potter',
                        style: isSerif
                            ? const TextStyle(
                                fontFamily: 'serif',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryNavy,
                              )
                            : GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryNavy,
                              ),
                      ),
                      Text(
                        'Aa Bb 123',
                        style: TextStyle(
                          fontFamily: isSerif ? 'serif' : 'sans-serif',
                          fontSize: 12,
                          color: AppColors.softPurple,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList();

        if (isSmall) {
          return Column(
            children: cardWidgets
                .map((w) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: w,
                    ))
                .toList(),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            cardWidgets[0],
            const SizedBox(width: 16),
            cardWidgets[1],
          ],
        );
      },
    );
  }

  Widget _buildCalloutBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.goldLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.lightbulb, size: 20, color: AppColors.accentOrange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryNavy,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

