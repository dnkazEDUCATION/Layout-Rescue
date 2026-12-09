import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import 'custom_button.dart';
import 'feedback_assets.dart';

class FeedbackDialog extends StatelessWidget {
  final bool isCorrect;
  final bool isTimeOut;
  final String explanation;
  final VoidCallback onContinue;
  final VoidCallback? onRetry;
  final bool isLastQuestion;

  const FeedbackDialog({
    super.key,
    required this.isCorrect,
    this.isTimeOut = false,
    required this.explanation,
    required this.onContinue,
    this.onRetry,
    this.isLastQuestion = false,
  });

  static Future<void> show({
    required BuildContext context,
    required bool isCorrect,
    bool isTimeOut = false,
    required String explanation,
    required VoidCallback onContinue,
    VoidCallback? onRetry,
    bool isLastQuestion = false,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => FeedbackDialog(
        isCorrect: isCorrect,
        isTimeOut: isTimeOut,
        explanation: explanation,
        isLastQuestion: isLastQuestion,
        onRetry: onRetry != null
            ? () {
                Navigator.of(ctx).pop();
                onRetry();
              }
            : null,
        onContinue: () {
          Navigator.of(ctx).pop();
          onContinue();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nextLabel = isLastQuestion ? 'FINISH  →' : 'Next Quizz  →';

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        padding: const EdgeInsets.all(22),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Feedback Mascot (Cheering for correct, Crying for wrong)
              if (isCorrect)
                const TrophyWidget(size: 112)
              else
                const SadStarWidget(size: 112),
              const SizedBox(height: 12),

              // Title
              Text(
                isTimeOut
                    ? 'Waktu Habis! ⏰'
                    : (isCorrect
                        ? AppStrings.jawabanmuBenar
                        : AppStrings.cobaLagiYuk),
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isTimeOut
                      ? AppColors.exitRed
                      : (isCorrect
                          ? AppColors.primaryNavy
                          : AppColors.accentOrange),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              // Explanation box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isCorrect
                      ? AppColors.backgroundLightYellow
                      : AppColors.backgroundLightYellow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isCorrect
                        ? AppColors.goldBorder.withOpacity(0.5)
                        : AppColors.goldBorder.withOpacity(0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isCorrect ? Icons.lightbulb_outline : Icons.info_outline,
                          size: 16,
                          color: isCorrect ? AppColors.successGreen : AppColors.accentOrange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppStrings.pembahasan,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      explanation,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action buttons matching PDF ("← Coba Lagi" & "Next Quizz →")
              if (!isCorrect && onRetry != null)
                Row(
                  children: [
                    Expanded(
                      child: GameButton(
                        text: '← Coba Lagi',
                        height: 44,
                        fontSize: 12,
                        style: GameButtonStyle.purple,
                        onPressed: onRetry,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GameButton(
                        text: nextLabel,
                        height: 44,
                        fontSize: 12,
                        style: GameButtonStyle.gold,
                        onPressed: onContinue,
                      ),
                    ),
                  ],
                )
              else
                GameButton(
                  text: nextLabel,
                  width: double.infinity,
                  height: 46,
                  fontSize: 13,
                  style: GameButtonStyle.gold,
                  onPressed: onContinue,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
