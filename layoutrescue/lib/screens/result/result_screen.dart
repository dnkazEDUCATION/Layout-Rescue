import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/game_background.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/feedback_assets.dart';
import '../../data/quiz_data.dart';
import '../../services/auth_service.dart';
import '../home/home_screen.dart';
import '../materi/materi_screen.dart';
import '../quiz/quiz_screen.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int correctCount;
  final int wrongCount;
  final int totalQuestions;
  final bool isMultiplayer;
  final String playerTeam;
  final String roomCode;
  final String topicTitle;
  final String currentCategory;
  final String currentSubTopic;

  const ResultScreen({
    super.key,
    required this.score,
    required this.correctCount,
    required this.wrongCount,
    required this.totalQuestions,
    this.isMultiplayer = false,
    this.playerTeam = 'red',
    this.roomCode = '',
    this.topicTitle = '',
    this.currentCategory = 'Tipografi',
    this.currentSubTopic = 'Semua Sub-Bab',
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  int? _redTeamScore;
  int? _blackTeamScore;
  bool _showLeaderboard = false;

  @override
  void initState() {
    super.initState();
    // Record score for this Bab so the Leaderboard averages all 3 Babs: (Bab 1 + Bab 2 + Bab 3) / 3
    if (!_isSubTopicMode && widget.currentCategory != 'Semua Topik') {
      QuizData.recordBabScore(widget.currentCategory, widget.score);
    }
    if (widget.roomCode.trim().isNotEmpty) {
      _submitOnlineScore();
    }
  }

  Future<void> _submitOnlineScore() async {
    final scoreToSubmit =
        (!_isSubTopicMode && widget.currentCategory != 'Semua Topik')
            ? QuizData.averageAllBabScore
            : widget.score;
    final result = await AuthService.instance.submitScore(
      roomCode: widget.roomCode,
      score: scoreToSubmit,
    );
    if (!mounted) return;
    if (result.isSuccess && result.room != null) {
      setState(() {
        _redTeamScore = result.room!.redScore;
        _blackTeamScore = result.room!.blackScore;
      });
    }
  }

  bool get _isSubTopicMode =>
      widget.currentSubTopic.isNotEmpty &&
      widget.currentSubTopic != 'Semua Sub-Bab';

  /// Minimum 50 score required to continue to the next Bab / Quiz
  bool get _canContinueNext => widget.score >= QuizData.minPassingScore;

  String? get _nextBabCategory {
    if (_isSubTopicMode) return null;
    if (widget.currentCategory == 'Semua Topik') return null;
    return QuizData.getNextCategory(widget.currentCategory);
  }

  ({String category, String subTopic})? get _nextSubTopicTarget {
    if (!_isSubTopicMode) return null;
    return QuizData.getNextSubTopic(
      widget.currentCategory,
      widget.currentSubTopic,
    );
  }

  void _continueToNextQuiz() {
    if (!_canContinueNext) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Skor kamu harus minimal ${QuizData.minPassingScore} untuk melanjutkan ke Bab berikutnya!',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          backgroundColor: AppColors.exitRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    if (_nextBabCategory != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => QuizScreen(
            isMultiplayer: widget.isMultiplayer,
            playerTeam: widget.playerTeam,
            roomCode: widget.roomCode,
            initialCategory: _nextBabCategory,
            initialSubTopic: 'Semua Sub-Bab',
          ),
        ),
      );
      return;
    }

    final nextSub = _nextSubTopicTarget;
    if (nextSub != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => QuizScreen(
            isMultiplayer: widget.isMultiplayer,
            playerTeam: widget.playerTeam,
            roomCode: widget.roomCode,
            initialCategory: nextSub.category,
            initialSubTopic: nextSub.subTopic,
          ),
        ),
      );
    }
  }

  String? _getNextButtonLabel() {
    final nextBab = _nextBabCategory;
    if (nextBab != null) {
      final nextNum = QuizData.getChapterNumber(nextBab);
      return 'Lanjut Bab $nextNum: $nextBab  →';
    }
    final nextSub = _nextSubTopicTarget;
    if (nextSub != null) {
      return 'Next Quiz: ${nextSub.subTopic}  →';
    }
    return null;
  }

  String _getRankingLabel() {
    final teamLabel = widget.playerTeam == 'red' ? 'Red' : 'Black';
    if (_redTeamScore != null && _blackTeamScore != null) {
      final myTeamTotal = widget.playerTeam == 'red' ? _redTeamScore! : _blackTeamScore!;
      final otherTeamTotal = widget.playerTeam == 'red' ? _blackTeamScore! : _redTeamScore!;
      final rank = myTeamTotal >= otherTeamTotal ? '#1' : '#2';
      return '$rank Tim $teamLabel ($myTeamTotal pts)';
    }
    return '#1 Tim $teamLabel (${QuizData.averageAllBabScore} pts)';
  }

  @override
  Widget build(BuildContext context) {
    final isHighScore = widget.score >= 80;
    final nextQuizLabel = _getNextButtonLabel();
    final isAllChaptersFinished =
        nextQuizLabel == null &&
        widget.currentCategory == QuizData.chapterOrder.last &&
        _canContinueNext;

    return Scaffold(
      body: GameBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Header
              Text(
                isHighScore ? AppStrings.misiBerhasil : AppStrings.hasilQuiz,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accentOrange,
                ),
              ),
              if (widget.topicTitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  widget.topicTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryNavy,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 10),

              // Main Card
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 620),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.96),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: AppColors.softCardShadow,
                        border: Border.all(color: AppColors.cardBorder.withOpacity(0.4)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_showLeaderboard)
                            _buildLeaderboardSection()
                          else ...[
                            // Mascot: Cheering for >= 80, Thumbs-Up for 50..79, Crying Sad for < 50
                            if (isHighScore)
                              const TrophyWidget(size: 120)
                            else if (_canContinueNext)
                              const SuccessBadgeWidget(size: 116)
                            else
                              const SadStarWidget(size: 114),
                            const SizedBox(height: 10),

                            // Score Display
                            Text(
                              AppStrings.skorKamu,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              '${widget.score} / 100',
                              style: GoogleFonts.poppins(
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                color: !_canContinueNext
                                    ? AppColors.exitRed
                                    : (isHighScore ? AppColors.accentOrange : AppColors.primaryNavy),
                                letterSpacing: 1,
                              ),
                            ),
                            if (isAllChaptersFinished) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.successGreen.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '🎉 Semua Bab (Bab 1–3) Selesai! Skor Rata-rata: ${QuizData.averageAllBabScore}/100',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.successGreen,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),

                            // Minimum Score 50 Lock Notice when score < 50
                            if (!_canContinueNext) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.exitRed.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.exitRed.withOpacity(0.35),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.lock_rounded,
                                      size: 18,
                                      color: AppColors.exitRed,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Skor minimal ${QuizData.minPassingScore} diperlukan untuk melanjutkan ke Bab berikutnya. Yuk coba lagi agar skormu ≥ ${QuizData.minPassingScore}!',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.exitRed,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],

                            // Stats Breakdown Wrap (Benar, Salah, Peringkat)
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                _buildStatBadge(
                                  label: 'Jawaban Benar',
                                  value: '${widget.correctCount}',
                                  color: AppColors.successGreen,
                                  icon: Icons.check_circle_outline,
                                ),
                                _buildStatBadge(
                                  label: 'Jawaban Salah',
                                  value: '${widget.wrongCount}',
                                  color: AppColors.exitRed,
                                  icon: Icons.highlight_off_rounded,
                                ),
                                _buildStatBadge(
                                  label: 'Rata-rata Semua Bab',
                                  value: '${QuizData.averageAllBabScore} / 100',
                                  color: AppColors.softPurple,
                                  icon: Icons.military_tech_outlined,
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 20),

                          // Primary CTA: Continue directly to the next Bab / Sub-Bab (requires score >= 50)
                          if (nextQuizLabel != null) ...[
                            if (_canContinueNext)
                              GameButton(
                                text: nextQuizLabel,
                                style: GameButtonStyle.gold,
                                width: double.infinity,
                                height: 46,
                                fontSize: 13,
                                onPressed: _continueToNextQuiz,
                              )
                            else
                              Opacity(
                                opacity: 0.6,
                                child: GameButton(
                                  text: 'Terkunci (Min. Skor ${QuizData.minPassingScore})',
                                  icon: Icons.lock_outline_rounded,
                                  style: GameButtonStyle.outline,
                                  width: double.infinity,
                                  height: 44,
                                  fontSize: 12,
                                  onPressed: _continueToNextQuiz,
                                ),
                              ),
                            const SizedBox(height: 12),
                          ],

                          // Secondary Action Buttons: "Main Lagi", "Leaderboard", "Belajar Materi", "Menu Utama"
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              GameButton(
                                text: AppStrings.mainLagi,
                                icon: Icons.replay_rounded,
                                style: (nextQuizLabel != null && _canContinueNext)
                                    ? GameButtonStyle.lightGold
                                    : GameButtonStyle.gold,
                                height: 40,
                                fontSize: 12,
                                onPressed: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => QuizScreen(
                                        isMultiplayer: widget.isMultiplayer,
                                        playerTeam: widget.playerTeam,
                                        roomCode: widget.roomCode,
                                        initialCategory: widget.currentCategory,
                                        initialSubTopic: widget.currentSubTopic,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              GameButton(
                                text: _showLeaderboard ? 'Skor Kamu' : 'Leaderboard',
                                icon: Icons.emoji_events_outlined,
                                style: GameButtonStyle.purple,
                                height: 40,
                                fontSize: 12,
                                onPressed: () {
                                  setState(() {
                                    _showLeaderboard = !_showLeaderboard;
                                  });
                                },
                              ),
                              GameButton(
                                text: AppStrings.belajarMateri,
                                icon: Icons.menu_book_rounded,
                                style: GameButtonStyle.lightGold,
                                height: 40,
                                fontSize: 12,
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const MateriScreen()),
                                  );
                                },
                              ),
                              GameButton(
                                text: 'Menu Utama',
                                icon: Icons.home_rounded,
                                style: GameButtonStyle.navy,
                                height: 40,
                                fontSize: 12,
                                onPressed: () {
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                                    (route) => false,
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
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

  /// Leaderboard podium using the combined 3-Bab average score: (Bab 1 + Bab 2 + Bab 3) / 3
  Widget _buildLeaderboardSection() {
    final bab1 = QuizData.getBabScore('Tipografi');
    final bab2 = QuizData.getBabScore('Tata Letak');
    final bab3 = QuizData.getBabScore('Komposisi Visual');
    final myAverage = QuizData.averageAllBabScore;

    final redPts = _redTeamScore ?? (widget.playerTeam == 'red' ? myAverage : 90);
    final blackPts = _blackTeamScore ?? (widget.playerTeam == 'black' ? myAverage : 85);

    final standings = [
      (team: 'TIM RED', pts: redPts),
      (team: 'TIM BLACK', pts: blackPts),
      (team: 'TIM YELLOW', pts: 75),
    ]..sort((a, b) => b.pts.compareTo(a.pts));

    final first = standings[0];
    final second = standings[1];
    final third = standings[2];

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryGold,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Leaderboard (Rata-rata 3 Bab)',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.primaryNavy,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // 2nd Place Podium
            Expanded(
              child: _buildPodiumColumn(
                rank: '2.',
                team: second.team,
                pts: '${second.pts}',
                height: 95,
                color: AppColors.softPurple,
              ),
            ),
            const SizedBox(width: 8),
            // 1st Place Podium with Crown
            Expanded(
              child: _buildPodiumColumn(
                rank: '👑 1.',
                team: first.team,
                pts: '${first.pts}',
                height: 125,
                color: AppColors.primaryNavy,
                isWinner: true,
              ),
            ),
            const SizedBox(width: 8),
            // 3rd Place Podium
            Expanded(
              child: _buildPodiumColumn(
                rank: '3.',
                team: third.team,
                pts: '${third.pts}',
                height: 80,
                color: const Color(0xFF3B3B6D),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Breakdown of all 3 Babs summed & divided by 3
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardLavender.withOpacity(0.75),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.softPurple.withOpacity(0.25)),
          ),
          child: Column(
            children: [
              Text(
                'Rincian Skor Semua Bab Kamu (${_getRankingLabel()})',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryNavy,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  _buildBabMiniChip('Bab 1: Tipografi', bab1),
                  _buildBabMiniChip('Bab 2: Tata Letak', bab2),
                  _buildBabMiniChip('Bab 3: Komposisi', bab3),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Skor Akhir = ($bab1 + $bab2 + $bab3) ÷ 3 = $myAverage Pts',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepPurple,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBabMiniChip(String label, int score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
      ),
      child: Text(
        '$label: $score',
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: score >= QuizData.minPassingScore
              ? AppColors.successGreen
              : AppColors.textMuted,
        ),
      ),
    );
  }

  Widget _buildPodiumColumn({
    required String rank,
    required String team,
    required String pts,
    required double height,
    required Color color,
    bool isWinner = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          rank,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: AppColors.accentOrange,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          height: height,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border.all(color: AppColors.primaryGold, width: isWinner ? 2.5 : 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                team,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                pts,
                style: GoogleFonts.poppins(
                  fontSize: isWinner ? 20 : 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryGold,
                ),
              ),
              Text(
                'Pts',
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatBadge({
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
