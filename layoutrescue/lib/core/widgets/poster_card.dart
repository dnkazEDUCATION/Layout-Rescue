import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../../models/quiz_question_model.dart';

/// Renders real visual posters from assets/images/posters/ for educational slides
/// and quiz simulations, with graceful vector fallbacks.
class PosterCard extends StatelessWidget {
  final String type;
  final double width;
  final double height;

  const PosterCard({
    super.key,
    required this.type,
    this.width = 240,
    this.height = 300,
  });

  String? _resolveAssetPath() {
    switch (type) {
      case 'dimsum':
        return 'assets/images/posters/materi_dimsum.jpg';
      case 'diskon':
        return 'assets/images/posters/typo_fungsi_2_b.jpg';
      case 'pizza':
      case 'hierarchy_demo':
        return 'assets/images/posters/materi_pizza.jpg';
      case 'alignment_demo':
        return 'assets/images/posters/materi_alignment.jpg';
      case 'white_space_demo':
        return 'assets/images/posters/layout_whitespace_2_b.jpg';
      case 'focal_demo':
        return 'assets/images/posters/komp_focal_2_b.jpg';
      case 'simetris_demo':
        return 'assets/images/posters/materi_simetris.jpg';
      case 'asimetris_demo':
        return 'assets/images/posters/materi_asimetris.jpg';
      case 'irama_demo':
        return 'assets/images/posters/komp_irama_2_b.jpg';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final assetPath = _resolveAssetPath();
    if (assetPath != null) {
      return GestureDetector(
        onTap: () => _showFullPosterPreview(context, assetPath, type),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: width,
            maxHeight: height,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => _buildPromoBesarPoster(),
            ),
          ),
        ),
      );
    }

    return _buildPromoBesarPoster();
  }

  Widget _buildPromoBesarPoster() {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'PROMO BESAR!',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.exitRed,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Container(
            height: 2,
            width: 80,
            color: AppColors.primaryGold,
          ),
          const SizedBox(height: 12),
          Text(
            'Semua Menu Diskon Up To 70%',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryNavy,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Berlaku sampai 30 September',
            style: GoogleFonts.poppins(
              fontSize: 9,
              color: AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

void _showFullPosterPreview(BuildContext context, String assetPath, String title) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title.isNotEmpty) ...[
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Flexible(
                  child: InteractiveViewer(
                    maxScale: 3.0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        assetPath,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: InkWell(
              onTap: () => Navigator.of(ctx).pop(),
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: AppColors.primaryNavy,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Side-by-side (or stacked on narrow mobile) poster comparison widget used in
/// Soal 2 (Analisis) and Soal 3 (Simulasi).
class PosterComparisonWidget extends StatelessWidget {
  final PosterPreviewModel posterA;
  final PosterPreviewModel posterB;
  final int? selectedIndex; // 0 for A, 1 for B
  final ValueChanged<int>? onSelect;

  const PosterComparisonWidget({
    super.key,
    required this.posterA,
    required this.posterB,
    this.selectedIndex,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildComparisonItem(
                context: context,
                poster: posterA,
                index: 0,
                isSelected: selectedIndex == 0,
                isNarrow: true,
              ),
              const SizedBox(height: 12),
              _buildComparisonItem(
                context: context,
                poster: posterB,
                index: 1,
                isSelected: selectedIndex == 1,
                isNarrow: true,
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildComparisonItem(
                context: context,
                poster: posterA,
                index: 0,
                isSelected: selectedIndex == 0,
                isNarrow: false,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildComparisonItem(
                context: context,
                poster: posterB,
                index: 1,
                isSelected: selectedIndex == 1,
                isNarrow: false,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildComparisonItem({
    required BuildContext context,
    required PosterPreviewModel poster,
    required int index,
    required bool isSelected,
    required bool isNarrow,
  }) {
    final hasImage = poster.imageAsset != null && poster.imageAsset!.isNotEmpty;

    return GestureDetector(
      onTap: onSelect != null ? () => onSelect!(index) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryGold
                : AppColors.cardBorder.withValues(alpha: 0.6),
            width: isSelected ? 3 : 1.5,
          ),
          boxShadow: isSelected
              ? AppColors.glowGold
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Poster Label Tag + Zoom button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 26),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryGold : AppColors.cardLavender,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      poster.label,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryNavy,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (hasImage)
                  InkWell(
                    onTap: () => _showFullPosterPreview(
                      context,
                      poster.imageAsset!,
                      poster.label,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: AppColors.cardLavender.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.zoom_in_rounded,
                        size: 16,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 26),
              ],
            ),
            const SizedBox(height: 8),

            // Real Poster Image Preview (or fallback card)
            if (hasImage)
              Container(
                constraints: BoxConstraints(
                  maxHeight: isNarrow ? 260 : 220,
                  minHeight: 110,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.cardBorder.withValues(alpha: 0.4),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.asset(
                    poster.imageAsset!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => _buildFallbackPreview(poster),
                  ),
                ),
              )
            else
              _buildFallbackPreview(poster),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackPreview(PosterPreviewModel poster) {
    return Container(
      constraints: const BoxConstraints(minHeight: 130),
      width: double.infinity,
      decoration: BoxDecoration(
        color: poster.hasGoodHierarchy
            ? const Color(0xFF1E293B)
            : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: poster.hasGoodHierarchy
              ? const Color(0xFF334155)
              : const Color(0xFFE2E8F0),
        ),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            poster.title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: poster.hasGoodHierarchy
                  ? AppColors.primaryGold
                  : Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            poster.subtitle,
            style: GoogleFonts.poppins(
              fontSize: 9,
              color: poster.hasGoodHierarchy ? Colors.white70 : Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
