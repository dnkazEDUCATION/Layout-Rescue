import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/game_background.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/feedback_dialog.dart';
import '../../core/widgets/poster_card.dart';
import '../../data/quiz_data.dart';
import '../../models/quiz_question_model.dart';
import '../result/result_screen.dart';

class QuizScreen extends StatefulWidget {
  static const int questionDurationSeconds = 30;

  final bool isMultiplayer;
  final String playerTeam;
  final String roomCode;
  final String? initialCategory;
  final String? initialSubTopic;
  final int questionTimeLimitSeconds;
  final bool shuffleQuestions;
  final int? randomSeed;

  const QuizScreen({
    super.key,
    this.isMultiplayer = false,
    this.playerTeam = 'red',
    this.roomCode = '',
    this.initialCategory,
    this.initialSubTopic,
    this.questionTimeLimitSeconds = questionDurationSeconds,
    this.shuffleQuestions = true,
    this.randomSeed,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late String _selectedCategory;
  late String _selectedSubTopic;
  late List<QuizQuestionModel> _questions;

  int _currentIndex = 0;
  int? _selectedOptionIndex;
  int? _selectedPosterIndex;

  int _correctCount = 0;
  int _wrongCount = 0;

  Timer? _questionTimer;
  late int _secondsRemaining;
  bool _isAnswerLocked = false;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.questionTimeLimitSeconds;
    // Default to 1 Bab per quiz session starting from Bab 1 (Tipografi)
    _selectedCategory = widget.initialCategory ?? QuizData.chapterOrder.first;
    _selectedSubTopic = widget.initialSubTopic ?? 'Semua Sub-Bab';
    _loadQuestions();
  }

  @override
  void dispose() {
    _questionTimer?.cancel();
    super.dispose();
  }

  void _startQuestionTimer({bool reset = true}) {
    _questionTimer?.cancel();
    if (reset) {
      _secondsRemaining = widget.questionTimeLimitSeconds;
    }
    _isAnswerLocked = false;

    _questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining > 1) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
        });
        _handleTimeOut();
      }
    });
  }

  void _pauseQuestionTimer() {
    _questionTimer?.cancel();
  }

  void _handleTimeOut() {
    if (_isAnswerLocked || !mounted) return;
    _isAnswerLocked = true;
    _wrongCount++;

    FeedbackDialog.show(
      context: context,
      isCorrect: false,
      isTimeOut: true,
      explanation:
          'Waktu ${widget.questionTimeLimitSeconds} detik untuk soal ini sudah habis!\n\n${_currentQuestion.explanation}',
      isLastQuestion: _currentIndex >= _questions.length - 1,
      onContinue: _nextQuestion,
    );
  }

  void _loadQuestions() {
    final rng = widget.randomSeed != null
        ? math.Random(widget.randomSeed)
        : math.Random();
    final filtered = QuizData.getQuestions(
      category: _selectedCategory,
      subTopic: _selectedSubTopic,
      shuffle: widget.shuffleQuestions,
      random: rng,
    );
    if (filtered.isNotEmpty) {
      _questions = filtered;
    } else {
      _questions = List<QuizQuestionModel>.from(QuizData.sampleQuestions);
      if (widget.shuffleQuestions) {
        _questions.shuffle(rng);
      }
    }
    _currentIndex = 0;
    _selectedOptionIndex = null;
    _selectedPosterIndex = null;
    _correctCount = 0;
    _wrongCount = 0;
    _startQuestionTimer(reset: true);
  }

  QuizQuestionModel get _currentQuestion => _questions[_currentIndex];

  String _getQuestionTypeLabel(QuizType type) {
    switch (type) {
      case QuizType.pemahaman:
        return 'Pemahaman';
      case QuizType.analisis:
        return 'Analisis';
      case QuizType.simulasi:
        return 'Simulasi';
    }
  }

  void _showTopicPickerDialog() {
    _pauseQuestionTimer();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              const Icon(Icons.quiz_rounded, color: AppColors.accentOrange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pilih Topik Quizz',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryNavy,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...QuizData.subTopicsByCategory.entries.map((entry) {
                    final cat = entry.key;
                    final subs = entry.value;
                    final babNum = QuizData.getChapterNumber(cat);
                    final isBabSelected =
                        _selectedCategory == cat && _selectedSubTopic == 'Semua Sub-Bab';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.of(ctx).pop();
                              setState(() {
                                _selectedCategory = cat;
                                _selectedSubTopic = 'Semua Sub-Bab';
                                _loadQuestions();
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isBabSelected
                                    ? AppColors.goldLight
                                    : AppColors.backgroundLightYellow.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isBabSelected
                                      ? AppColors.primaryGold
                                      : AppColors.cardBorder.withOpacity(0.4),
                                  width: isBabSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Bab $babNum: $cat (9 Soal)',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryNavy,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.play_circle_fill_rounded,
                                    size: 20,
                                    color: AppColors.accentOrange,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: subs.map((sub) {
                              final active = _selectedSubTopic == sub;
                              return InkWell(
                                onTap: () {
                                  Navigator.of(ctx).pop();
                                  setState(() {
                                    _selectedCategory = cat;
                                    _selectedSubTopic = sub;
                                    _loadQuestions();
                                  });
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.primaryGold
                                        : AppColors.cardLavender,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: active
                                          ? AppColors.goldBorder
                                          : AppColors.cardBorder.withOpacity(0.5),
                                    ),
                                  ),
                                  child: Text(
                                    '$sub (3 Soal)',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryNavy,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }),
                  const Divider(height: 20),
                  _buildTopicOptionTile(
                    ctx: ctx,
                    title: 'Semua Topik (27 Soal Maraton)',
                    subtitle: 'Gabungan Bab 1, Bab 2 & Bab 3 sekaligus',
                    category: 'Semua Topik',
                    subTopic: 'Semua Sub-Bab',
                    isSelected: _selectedCategory == 'Semua Topik',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).then((_) {
      if (mounted && !_isAnswerLocked && (_questionTimer == null || !_questionTimer!.isActive)) {
        _startQuestionTimer(reset: false);
      }
    });
  }

  Widget _buildTopicOptionTile({
    required BuildContext ctx,
    required String title,
    required String subtitle,
    required String category,
    required String subTopic,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () {
        Navigator.of(ctx).pop();
        setState(() {
          _selectedCategory = category;
          _selectedSubTopic = subTopic;
          _loadQuestions();
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.goldLight : AppColors.cardLavender.withOpacity(0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primaryGold : AppColors.cardBorder.withOpacity(0.4),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.layers_rounded, color: AppColors.primaryNavy, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitAnswer() {
    if (_isAnswerLocked) return;

    if (_selectedOptionIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Silakan pilih salah satu jawaban terlebih dahulu!',
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.accentOrange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _pauseQuestionTimer();
    _isAnswerLocked = true;

    final isCorrect = _selectedOptionIndex == _currentQuestion.correctIndex;
    if (isCorrect) {
      _correctCount++;
    } else {
      _wrongCount++;
    }

    final feedbackText = isCorrect
        ? _currentQuestion.explanation
        : (_currentQuestion.wrongExplanation ?? _currentQuestion.explanation);

    FeedbackDialog.show(
      context: context,
      isCorrect: isCorrect,
      explanation: feedbackText,
      isLastQuestion: _currentIndex >= _questions.length - 1,
      onRetry: isCorrect
          ? null
          : () {
              setState(() {
                // Allow retry without advancing index and resume remaining timer
                if (_wrongCount > 0) _wrongCount--;
                _selectedOptionIndex = null;
                _selectedPosterIndex = null;
              });
              _startQuestionTimer(reset: _secondsRemaining <= 0);
            },
      onContinue: _nextQuestion,
    );
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
        _selectedPosterIndex = null;
      });
      _startQuestionTimer(reset: true);
    } else {
      _pauseQuestionTimer();
      final totalScore = ((_correctCount / _questions.length) * 100).round();
      final babNum = QuizData.getChapterNumber(_selectedCategory);
      final topicTitle = _selectedSubTopic != 'Semua Sub-Bab'
          ? 'Bab $babNum: ${_currentQuestion.category} - $_selectedSubTopic'
          : (_selectedCategory != 'Semua Topik' && babNum > 0
              ? 'Bab $babNum - $_selectedCategory'
              : 'Semua Bab (Tipografi, Tata Letak & Komposisi)');

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            score: totalScore,
            correctCount: _correctCount,
            wrongCount: _wrongCount,
            totalQuestions: _questions.length,
            isMultiplayer: widget.isMultiplayer,
            playerTeam: widget.playerTeam,
            roomCode: widget.roomCode,
            topicTitle: topicTitle,
            currentCategory: _selectedCategory,
            currentSubTopic: _selectedSubTopic,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_currentIndex + 1) / _questions.length;
    final timerFraction =
        (_secondsRemaining / widget.questionTimeLimitSeconds).clamp(0.0, 1.0);
    final isUrgent = _secondsRemaining <= 5;
    final isWarning = _secondsRemaining <= 10 && !isUrgent;
    final timerBgColor = isUrgent
        ? AppColors.exitRed
        : (isWarning ? AppColors.accentOrange : AppColors.primaryNavy);
    final timerTextColor = isUrgent || isWarning
        ? Colors.white
        : AppColors.primaryGold;
    final timerBarColor = isUrgent
        ? AppColors.exitRed
        : (isWarning ? AppColors.accentOrange : AppColors.softPurple);
    final hasPosters =
        _currentQuestion.posterA != null && _currentQuestion.posterB != null;

    return Scaffold(
      body: GameBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            children: [
              // Top Progress Header
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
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
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Category & Type Badges + Question Counter wrapped responsively
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGold,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getQuestionTypeLabel(_currentQuestion.type),
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: _showTopicPickerDialog,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.lightPurple,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.softPurple.withOpacity(0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    _currentQuestion.subTopic.isNotEmpty
                                        ? '${_currentQuestion.category}: ${_currentQuestion.subTopic}'
                                        : _currentQuestion.category,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.deepPurple,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.tune_rounded,
                                  size: 12,
                                  color: AppColors.deepPurple,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Soal ${_currentIndex + 1} dari ${_questions.length}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                            const SizedBox(width: 8),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: timerBgColor,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: AppColors.softCardShadow,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.timer_rounded,
                                    size: 14,
                                    color: timerTextColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${_secondsRemaining}s',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: timerTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Question Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.cardLavender,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGold),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 5),

              // 30-Second Countdown Timer Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: timerFraction,
                  backgroundColor: AppColors.cardLavender.withOpacity(0.65),
                  valueColor: AlwaysStoppedAnimation<Color>(timerBarColor),
                  minHeight: 4,
                ),
              ),
              const SizedBox(height: 10),

              // Question and Options Content
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppColors.softCardShadow,
                    border: Border.all(color: AppColors.cardBorder.withOpacity(0.4)),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Scenario Box if present
                        if (_currentQuestion.scenario != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundLightYellow,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.goldBorder.withOpacity(0.4)),
                            ),
                            child: Text(
                              _currentQuestion.scenario!,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],

                        // Main Question Text
                        Text(
                          _currentQuestion.question,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            height: 1.4,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Render reference background image if present (e.g. bakery photo on Soal 3 Fungsi Tipografi)
                        if (_currentQuestion.backgroundImageAsset != null) ...[
                          Center(
                            child: Container(
                              constraints: const BoxConstraints(maxHeight: 160),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.cardBorder.withValues(alpha: 0.5),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(13),
                                child: Image.asset(
                                  _currentQuestion.backgroundImageAsset!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Render Poster Comparison A vs B for both Analisis & Simulasi questions
                        if (hasPosters) ...[
                          PosterComparisonWidget(
                            posterA: _currentQuestion.posterA!,
                            posterB: _currentQuestion.posterB!,
                            selectedIndex: _selectedPosterIndex,
                            onSelect: (index) {
                              setState(() {
                                _selectedPosterIndex = index;
                                _selectedOptionIndex = index;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Options List
                        ...List.generate(_currentQuestion.options.length, (optIdx) {
                          final optionText = _currentQuestion.options[optIdx];
                          final isSelected = _selectedOptionIndex == optIdx;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _selectedOptionIndex = optIdx;
                                  if (hasPosters) {
                                    if (optIdx == 0) _selectedPosterIndex = 0;
                                    if (optIdx == 1) _selectedPosterIndex = 1;
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.goldLight : AppColors.cardLavender,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryGold
                                        : AppColors.cardBorder.withOpacity(0.5),
                                    width: isSelected ? 2 : 1,
                                  ),
                                  boxShadow: isSelected ? AppColors.softCardShadow : [],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: isSelected ? AppColors.primaryGold : Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.goldBorder
                                              : AppColors.cardBorder,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          String.fromCharCode(65 + optIdx), // A, B, C, D
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primaryNavy,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        optionText,
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                          color: AppColors.primaryNavy,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Bottom Submit Button Bar
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    PillButton(
                      text: 'Pilih Topik',
                      icon: Icons.filter_list_rounded,
                      backgroundColor: Colors.white,
                      textColor: AppColors.primaryNavy,
                      onPressed: _showTopicPickerDialog,
                    ),
                    GameButton(
                      text: 'Kirim Jawaban  ✓',
                      style: GameButtonStyle.gold,
                      height: 42,
                      fontSize: 13,
                      onPressed: _submitAnswer,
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
}
