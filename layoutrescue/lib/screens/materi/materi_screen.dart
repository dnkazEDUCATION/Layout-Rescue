import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/game_background.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/materi_data.dart';
import '../../models/materi_model.dart';
import 'materi_detail_screen.dart';

class MateriScreen extends StatefulWidget {
  final int initialChapterIndex;

  const MateriScreen({super.key, this.initialChapterIndex = 0});

  @override
  State<MateriScreen> createState() => _MateriScreenState();
}

class _MateriScreenState extends State<MateriScreen> {
  late int _selectedChapterIndex;
  bool _showingSubTopics = false;

  @override
  void initState() {
    super.initState();
    _selectedChapterIndex = widget.initialChapterIndex;
  }

  ChapterModel get _currentChapter => MateriData.chapters[_selectedChapterIndex];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 650;

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 24,
                vertical: isMobile ? 12 : 16,
              ),
              child: Column(
                children: [
                  // Header navigation
                  Row(
                    children: [
                      Flexible(
                        child: InkWell(
                          onTap: () {
                            if (_showingSubTopics) {
                              setState(() {
                                _showingSubTopics = false;
                              });
                            } else {
                              Navigator.of(context).pop();
                            }
                          },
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
                                  border: Border.all(
                                    color: AppColors.cardBorder.withOpacity(0.5),
                                  ),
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
                              Flexible(
                                child: Text(
                                  _showingSubTopics
                                      ? 'Materi ${_currentChapter.title}'
                                      : AppStrings.materi,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryNavy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Main Panel
                  Expanded(
                    child: _showingSubTopics
                        ? _buildSubTopicsGrid()
                        : _buildChapterOverview(isMobile: isMobile),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildChapterTabItem(int index, {required bool isCompact}) {
    final chapter = MateriData.chapters[index];
    final isSelected = _selectedChapterIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedChapterIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 12 : 14,
          vertical: isCompact ? 10 : 12,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.goldLight : Colors.white.withOpacity(0.75),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryGold
                : AppColors.cardBorder.withOpacity(0.4),
            width: 1.5,
          ),
          boxShadow: isSelected ? AppColors.softCardShadow : [],
        ),
        child: Row(
          mainAxisSize: isCompact ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Icon(
              index == 0
                  ? Icons.edit_note_rounded
                  : index == 1
                      ? Icons.dashboard_customize_rounded
                      : Icons.auto_awesome_mosaic_rounded,
              size: 18,
              color: isSelected ? AppColors.accentOrange : AppColors.softPurple,
            ),
            const SizedBox(width: 8),
            if (isCompact)
              Text(
                chapter.title,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: AppColors.primaryNavy,
                ),
              )
            else
              Expanded(
                child: Text(
                  chapter.title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: AppColors.primaryNavy,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCardContent({required bool isMobile}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: BoxDecoration(
        color: AppColors.cardLavender,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.softPurple.withOpacity(0.2)),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Intro text
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentChapter.introText,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.6,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Yellow callout box with lightbulb
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.goldLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primaryGold.withOpacity(0.6)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb,
                          size: 22,
                          color: AppColors.accentOrange,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _currentChapter.calloutText,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryNavy,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Bottom Right "Belajar ->" Pill Button
          Align(
            alignment: Alignment.bottomRight,
            child: PillButton(
              text: '${AppStrings.belajarAction} ${_currentChapter.title}',
              showArrow: true,
              onPressed: () {
                setState(() {
                  _showingSubTopics = true;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  // View 1: Left Tabs & Right Intro Card matching Image 2 "Beranda materi"
  Widget _buildChapterOverview({required bool isMobile}) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Wrapped Chapter Tabs so full width is available on phones
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              MateriData.chapters.length,
              (index) => _buildChapterTabItem(index, isCompact: true),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _buildOverviewCardContent(isMobile: true),
          ),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: AppLogo(size: 32),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left Navigation Menu
        SizedBox(
          width: 180,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              ...List.generate(MateriData.chapters.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildChapterTabItem(index, isCompact: false),
                );
              }),
              const Spacer(),
              // Bottom Left Logo
              const AppLogo(size: 38),
              const SizedBox(height: 8),
            ],
          ),
        ),
        const SizedBox(width: 20),

        // Right Content Overview Card
        Expanded(
          child: _buildOverviewCardContent(isMobile: false),
        ),
      ],
    );
  }

  // View 2: Sub-Topics Cards matching Image 2 "Sub bab tipografi" & Image 5 "Sub bab tata letak"
  Widget _buildSubTopicsGrid() {
    final subTopics = _currentChapter.subTopics;

    return Center(
      child: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmall = constraints.maxWidth < 650;
            final items = List.generate(subTopics.length, (index) {
              final sub = subTopics[index];
              final isMiddle = index == 1;

              return _buildSubTopicCard(
                subTopic: sub,
                isHighlight: isMiddle,
                isFullWidth: isSmall,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MateriDetailScreen(
                        chapter: _currentChapter,
                        subTopic: sub,
                      ),
                    ),
                  );
                },
              );
            });

            if (isSmall) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: items
                    .map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: item,
                        ))
                    .toList(),
              );
            }

            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: items
                  .map((item) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: item,
                      ))
                  .toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSubTopicCard({
    required SubTopicModel subTopic,
    required bool isHighlight,
    required bool isFullWidth,
    required VoidCallback onTap,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : 200,
      constraints: const BoxConstraints(minHeight: 190),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isHighlight ? Icons.star_rounded : Icons.menu_book_rounded,
            size: 36,
            color: isHighlight ? AppColors.accentOrange : AppColors.softPurple,
          ),
          const SizedBox(height: 12),
          Text(
            subTopic.title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryNavy,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subTopic.subtitle,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.textBody,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          GameButton(
            text: '${AppStrings.mulaiBelajarAction}  →',
            height: 38,
            fontSize: 11,
            style: isHighlight ? GameButtonStyle.navy : GameButtonStyle.gold,
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}
