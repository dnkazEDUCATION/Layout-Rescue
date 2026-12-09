import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/game_background.dart';
import '../../data/quiz_data.dart';
import '../../models/lobby_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../quiz/quiz_screen.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  bool _isCreateRoom = true;
  late String _roomCode;
  String _selectedTeam = 'red'; // 'red' or 'black'
  int _hostUserId = 0;
  bool _isReady = true;
  bool _isBusy = false;
  bool _isConnectedOnline = false;
  bool _isNavigatingToGame = false;
  bool _isCountingDown = false;
  int _countdownSeconds = 0;
  DateTime? _targetStartTime;

  Timer? _pollTimer;
  Timer? _syncCountdownTimer;
  final TextEditingController _joinCodeController = TextEditingController();

  List<LobbyPlayer> _redTeam = [];
  List<LobbyPlayer> _blackTeam = [];

  bool get _isHost =>
      !_isConnectedOnline ||
      _hostUserId <= 0 ||
      _hostUserId == AuthService.currentUserId;

  int get _totalPlayers => _redTeam.length + _blackTeam.length;

  int get _readyCount =>
      [..._redTeam, ..._blackTeam].where((p) => p.isReady).length;

  bool get _requiresReadyCheck => _totalPlayers >= 2;

  bool get _allPlayersReady =>
      !_requiresReadyCheck || _readyCount >= _totalPlayers;

  @override
  void initState() {
    super.initState();
    final randNum = 1000 + math.Random().nextInt(9000);
    _roomCode = 'LR-$randNum';
    _setLocalCurrentUserOnly();
    _initCreateOnlineRoom();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _syncCountdownTimer?.cancel();
    _joinCodeController.dispose();
    super.dispose();
  }

  /// Sets the lobby list to only the currently logged-in user (no dummy players)
  void _setLocalCurrentUserOnly() {
    final user = UserModel.currentUser;
    final me = LobbyPlayer(
      id: AuthService.currentUserId.toString(),
      userId: AuthService.currentUserId,
      name: '${user.namaLengkap} (Kamu)',
      role: 'Host / Kapten',
      team: _selectedTeam,
      isHost: true,
      isReady: true,
      avatarColor: _selectedTeam == 'red' ? '0xFFEF4444' : '0xFF1E293B',
    );
    _redTeam = _selectedTeam == 'red' ? [me] : [];
    _blackTeam = _selectedTeam == 'black' ? [me] : [];
  }

  Future<void> _initCreateOnlineRoom({String? oldRoomCode}) async {
    if (!mounted) return;
    setState(() {
      _isBusy = true;
    });

    final result = await AuthService.instance.createRoom(
      oldRoomCode: oldRoomCode,
      team: _selectedTeam,
    );

    if (!mounted) return;

    if (result.isSuccess && result.room != null) {
      _applyRoomState(result.room!, isOnline: true);
      _startPolling();
    } else {
      setState(() {
        _isBusy = false;
        _setLocalCurrentUserOnly();
      });
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!mounted || _isNavigatingToGame || _isCountingDown || _roomCode.isEmpty) {
        return;
      }
      final result = await AuthService.instance.getRoomState(
        roomCode: _roomCode,
      );
      if (!mounted || _isNavigatingToGame || _isCountingDown) return;

      if (result.isSuccess && result.room != null) {
        final room = result.room!;
        _applyRoomState(room, isOnline: true);

        if (room.roomStatus == 'playing' && !_isNavigatingToGame) {
          _beginSynchronizedCountdown(room.countdownMs);
        }
      }
    });
  }

  void _applyRoomState(LobbyRoom room, {required bool isOnline}) {
    // Sync _selectedTeam and _isReady from server state
    final myId = AuthService.currentUserId;
    String detectedTeam = _selectedTeam;
    bool detectedReady = _isReady;

    for (final p in room.allPlayers) {
      if (p.userId == myId) {
        detectedTeam = p.team;
        detectedReady = p.isReady;
        break;
      }
    }

    setState(() {
      _isBusy = false;
      _isConnectedOnline = isOnline;
      _hostUserId = room.hostUserId;
      if (room.roomCode.isNotEmpty) {
        _roomCode = room.roomCode;
      }
      _selectedTeam = detectedTeam;
      _isReady = detectedReady;
      _redTeam = room.redTeam;
      _blackTeam = room.blackTeam;
    });
  }

  Future<void> _generateNewCode() async {
    final oldCode = _roomCode;
    final random = math.Random();
    final newNum = 1000 + random.nextInt(9000);
    setState(() {
      _roomCode = 'LR-$newNum';
    });
    await _initCreateOnlineRoom(oldRoomCode: oldCode);
  }

  Future<void> _handleJoinRoom() async {
    final inputCode = _joinCodeController.text.trim().toUpperCase();
    if (inputCode.isEmpty) {
      _showSnackBar('Masukkan kode room terlebih dahulu!', isError: true);
      return;
    }

    setState(() {
      _isBusy = true;
    });

    final result = await AuthService.instance.joinRoom(
      roomCode: inputCode,
      oldRoomCode: _roomCode,
      team: _selectedTeam,
    );

    if (!mounted) return;

    if (result.isSuccess && result.room != null) {
      _applyRoomState(result.room!, isOnline: true);
      _startPolling();
      _showSnackBar(result.message, isError: false);

      if (result.room!.roomStatus == 'playing') {
        _beginSynchronizedCountdown(result.room!.countdownMs);
      }
    } else {
      setState(() {
        _isBusy = false;
      });
      _showSnackBar(result.message, isError: true);
    }
  }

  Future<void> _handleSwitchTeam(String newTeam) async {
    if (_selectedTeam == newTeam) return;

    setState(() {
      _selectedTeam = newTeam;
      if (!_isConnectedOnline) {
        _setLocalCurrentUserOnly();
      }
    });

    if (_isConnectedOnline) {
      final result = await AuthService.instance.switchTeam(
        roomCode: _roomCode,
        team: newTeam,
      );
      if (!mounted) return;
      if (result.isSuccess && result.room != null) {
        _applyRoomState(result.room!, isOnline: true);
      }
    }
  }

  Future<void> _handleToggleReady() async {
    if (_isBusy || _isCountingDown || !_isConnectedOnline) return;
    final nextReady = !_isReady;

    setState(() {
      _isReady = nextReady;
    });

    final result = await AuthService.instance.setReady(
      roomCode: _roomCode,
      isReady: nextReady,
    );
    if (!mounted) return;
    if (result.isSuccess && result.room != null) {
      _applyRoomState(result.room!, isOnline: true);
    } else {
      setState(() {
        _isReady = !nextReady;
      });
      _showSnackBar(result.message, isError: true);
    }
  }

  Future<void> _startGame() async {
    if (_isNavigatingToGame || _isCountingDown) return;

    if (_requiresReadyCheck && !_allPlayersReady) {
      _showSnackBar(
        'Semua pemain harus menekan Siap terlebih dahulu! ($_readyCount/$_totalPlayers siap)',
        isError: true,
      );
      return;
    }

    if (_isConnectedOnline && _roomCode.isNotEmpty) {
      setState(() {
        _isBusy = true;
      });
      final result = await AuthService.instance.startGame(roomCode: _roomCode);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
      });

      if (result.isSuccess && result.room != null) {
        _applyRoomState(result.room!, isOnline: true);
        _beginSynchronizedCountdown(result.room!.countdownMs);
      } else {
        _showSnackBar(result.message, isError: true);
      }
      return;
    }

    // Offline / solo fallback: short 3-second countdown before starting
    _beginSynchronizedCountdown(3000);
  }

  /// Synchronizes game launch across all devices using the server's remaining countdown_ms
  void _beginSynchronizedCountdown(int countdownMs) {
    if (_isNavigatingToGame || _isCountingDown) return;

    if (countdownMs <= 150) {
      _navigateToQuiz();
      return;
    }

    _pollTimer?.cancel();
    _targetStartTime = DateTime.now().add(Duration(milliseconds: countdownMs));
    final initialSecs = (countdownMs / 1000).ceil().clamp(1, 5);

    setState(() {
      _isBusy = false;
      _isCountingDown = true;
      _countdownSeconds = initialSecs;
    });

    _syncCountdownTimer?.cancel();
    _syncCountdownTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final remainingMs = _targetStartTime!.difference(DateTime.now()).inMilliseconds;
      if (remainingMs <= 0) {
        timer.cancel();
        _navigateToQuiz();
      } else {
        final nextSec = (remainingMs / 1000).ceil().clamp(1, 5);
        if (nextSec != _countdownSeconds) {
          setState(() {
            _countdownSeconds = nextSec;
          });
        }
      }
    });
  }

  void _navigateToQuiz() {
    if (_isNavigatingToGame) return;
    _isNavigatingToGame = true;
    _pollTimer?.cancel();
    _syncCountdownTimer?.cancel();
    QuizData.resetSessionScores();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          isMultiplayer: true,
          playerTeam: _selectedTeam,
          roomCode: _roomCode,
          initialCategory: 'Tipografi',
        ),
      ),
    );
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        backgroundColor: isError ? AppColors.exitRed : AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameBackground(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 700;

                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 24,
                    vertical: isMobile ? 12 : 16,
                  ),
                  child: Column(
                    children: [
                      // Header
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              _pollTimer?.cancel();
                              _syncCountdownTimer?.cancel();
                              if (_isConnectedOnline) {
                                AuthService.instance.leaveRoom(roomCode: _roomCode);
                              }
                              Navigator.of(context).pop();
                            },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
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
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppStrings.multiplayerLobby,
                          style: GoogleFonts.poppins(
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryNavy,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Room Code Pill
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 10 : 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGold,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppColors.buttonShadow,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.vpn_key_rounded,
                              size: 14,
                              color: AppColors.primaryNavy,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _roomCode,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryNavy,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Room Tabs & Team Setup
                  Expanded(
                    child: isMobile
                        ? SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildRoomSettingsCard(isMobile: true),
                                const SizedBox(height: 14),
                                _buildTeamCard(
                                  teamName: AppStrings.timRed,
                                  teamColor: AppColors.exitRed,
                                  players: _redTeam,
                                  badgeText: '${_redTeam.length} Pemain',
                                  isMobile: true,
                                ),
                                const SizedBox(height: 14),
                                _buildTeamCard(
                                  teamName: AppStrings.timBlack,
                                  teamColor: AppColors.primaryNavy,
                                  players: _blackTeam,
                                  badgeText: '${_blackTeam.length} Pemain',
                                  isMobile: true,
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Left Panel: Mode & Room Setting
                              Expanded(
                                flex: 4,
                                child: _buildRoomSettingsCard(isMobile: false),
                              ),
                              const SizedBox(width: 16),

                              // Right Panel: Teams List (Tim Red vs Tim Black)
                              Expanded(
                                flex: 6,
                                child: Row(
                                  children: [
                                    // Tim Red Column
                                    Expanded(
                                      child: _buildTeamCard(
                                        teamName: AppStrings.timRed,
                                        teamColor: AppColors.exitRed,
                                        players: _redTeam,
                                        badgeText: '${_redTeam.length} Pemain',
                                        isMobile: false,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Tim Black Column
                                    Expanded(
                                      child: _buildTeamCard(
                                        teamName: AppStrings.timBlack,
                                        teamColor: AppColors.primaryNavy,
                                        players: _blackTeam,
                                        badgeText: '${_blackTeam.length} Pemain',
                                        isMobile: false,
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
            );
          },
        ),
          ),
          if (_isCountingDown) _buildCountdownOverlay(),
        ],
      ),
    );
  }

  Widget _buildCountdownOverlay() {
    return Positioned.fill(
      child: Container(
        color: AppColors.primaryNavy.withOpacity(0.86),
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 28),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
            constraints: const BoxConstraints(maxWidth: 340),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: AppColors.softCardShadow,
              border: Border.all(color: AppColors.primaryGold, width: 3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 82,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.timer_rounded,
                    size: 56,
                    color: AppColors.primaryGold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'SIAP-SIAP!',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryNavy,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Semua pemain di Room $_roomCode mulai bersamaan...',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    key: ValueKey<int>(_countdownSeconds),
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGold,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.buttonShadow,
                      border: Border.all(
                        color: AppColors.primaryNavy,
                        width: 3,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '$_countdownSeconds',
                        style: GoogleFonts.poppins(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '⏱ 30 detik per soal',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepPurple,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoomSettingsCard({required bool isMobile}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softCardShadow,
        border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: isMobile ? MainAxisSize.min : MainAxisSize.max,
        children: [
          // Tab Selector
          Row(
            children: [
              Expanded(
                child: _buildTabButton(
                  title: AppStrings.buatRoom,
                  isActive: _isCreateRoom,
                  onTap: () => setState(() => _isCreateRoom = true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTabButton(
                  title: AppStrings.gabungRoom,
                  isActive: !_isCreateRoom,
                  onTap: () => setState(() => _isCreateRoom = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_isCreateRoom) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pengaturan Room',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryNavy,
                  ),
                ),
                if (_isConnectedOnline)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '● Online',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.successGreen,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.backgroundLightYellow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.goldBorder.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Kode Room Acak:',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textBody,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, size: 18),
                        color: AppColors.accentOrange,
                        onPressed: _isBusy ? null : _generateNewCode,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _roomCode,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryNavy,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Text(
              AppStrings.gabungRoom,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _joinCodeController,
              hintText: AppStrings.masukkanKodeRoom,
              prefixIcon: Icons.qr_code_rounded,
            ),
            const SizedBox(height: 10),
            GameButton(
              text: 'Cari Room',
              height: 40,
              fontSize: 12,
              style: GameButtonStyle.navy,
              width: double.infinity,
              isLoading: _isBusy,
              onPressed: _isBusy ? null : _handleJoinRoom,
            ),
          ],

          if (isMobile) const SizedBox(height: 16) else const Spacer(),

          // Team selection radio
          Text(
            'Pilih Tim Kamu:',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryNavy,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _handleSwitchTeam('red'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    decoration: BoxDecoration(
                      color: _selectedTeam == 'red'
                          ? AppColors.exitRed
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        AppStrings.timRed,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _selectedTeam == 'red'
                              ? Colors.white
                              : AppColors.primaryNavy,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => _handleSwitchTeam('black'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    decoration: BoxDecoration(
                      color: _selectedTeam == 'black'
                          ? AppColors.primaryNavy
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        AppStrings.timBlack,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _selectedTeam == 'black'
                              ? Colors.white
                              : AppColors.primaryNavy,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Ready Check Progress Pill (active whenever 2+ players are in the room)
          if (_requiresReadyCheck) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: _allPlayersReady
                    ? AppColors.successGreen.withOpacity(0.12)
                    : AppColors.backgroundLightYellow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _allPlayersReady
                      ? AppColors.successGreen.withOpacity(0.5)
                      : AppColors.accentOrange.withOpacity(0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _allPlayersReady
                        ? Icons.check_circle_rounded
                        : Icons.hourglass_top_rounded,
                    size: 16,
                    color: _allPlayersReady
                        ? AppColors.successGreen
                        : AppColors.accentOrange,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _allPlayersReady
                          ? 'Semua Pemain Siap! ($_readyCount/$_totalPlayers)'
                          : 'Ready Check: $_readyCount/$_totalPlayers Pemain Siap',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _allPlayersReady
                            ? AppColors.successGreen
                            : AppColors.primaryNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Start Game Button (Host triggers synchronized countdown once all 2+ players are ready)
          if (_isHost) ...[
            GameButton(
              text: (_requiresReadyCheck && !_allPlayersReady)
                  ? 'Menunggu Siap ($_readyCount/$_totalPlayers)'
                  : AppStrings.mulaiGame,
              icon: (_requiresReadyCheck && !_allPlayersReady)
                  ? Icons.lock_clock_rounded
                  : Icons.play_arrow_rounded,
              height: 46,
              fontSize: 13,
              width: double.infinity,
              style: (_requiresReadyCheck && !_allPlayersReady)
                  ? GameButtonStyle.purple
                  : GameButtonStyle.gold,
              isLoading: _isBusy,
              onPressed: (_isBusy || _isCountingDown) ? null : _startGame,
            ),
            const SizedBox(height: 6),
            Text(
              (_requiresReadyCheck && !_allPlayersReady)
                  ? 'Semua pemain harus klik Siap Bermain sebelum mulai'
                  : 'Hitung mundur serentak • 30 detik/soal',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ] else ...[
            // Non-Host Ready Check Toggle Button
            GameButton(
              text: _isReady ? 'Sudah Siap ✓ (Batalkan)' : 'Siap Bermain ✓',
              icon: _isReady
                  ? Icons.check_circle_rounded
                  : Icons.how_to_reg_rounded,
              height: 46,
              fontSize: 13,
              width: double.infinity,
              style: _isReady ? GameButtonStyle.navy : GameButtonStyle.gold,
              isLoading: _isBusy,
              onPressed: (_isBusy || _isCountingDown) ? null : _handleToggleReady,
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.cardLavender,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.softPurple.withOpacity(0.45),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isReady
                        ? Icons.hourglass_top_rounded
                        : Icons.touch_app_rounded,
                    size: 16,
                    color: AppColors.deepPurple,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _isReady
                          ? 'Menunggu Host memulai serentak...'
                          : 'Tekan "Siap Bermain" agar game bisa dimulai',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryGold : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? AppColors.primaryGold : AppColors.cardBorder,
          ),
        ),
        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTeamCard({
    required String teamName,
    required Color teamColor,
    required List<LobbyPlayer> players,
    required String badgeText,
    required bool isMobile,
  }) {
    Widget buildPlayerTile(LobbyPlayer player) {
      final initial = player.name.trim().isNotEmpty
          ? player.name.trim().substring(0, 1).toUpperCase()
          : 'P';
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.cardLavender.withOpacity(0.6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: teamColor,
              child: Text(
                initial,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.name,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  Text(
                    player.role,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: player.isReady
                    ? AppColors.successGreen.withOpacity(0.14)
                    : AppColors.accentOrange.withOpacity(0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: player.isReady
                      ? AppColors.successGreen.withOpacity(0.45)
                      : AppColors.accentOrange.withOpacity(0.45),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    player.isReady
                        ? Icons.check_circle_rounded
                        : Icons.hourglass_top_rounded,
                    size: 14,
                    color: player.isReady
                        ? AppColors.successGreen
                        : AppColors.accentOrange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    player.isReady ? 'Siap' : 'Belum',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: player.isReady
                          ? AppColors.successGreen
                          : AppColors.accentOrange,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget buildEmptyPlaceholder() {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.cardLavender.withOpacity(0.35),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.cardBorder.withOpacity(0.4),
          ),
        ),
        child: Center(
          child: Text(
            'Belum ada pemain di $teamName',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softCardShadow,
        border: Border.all(color: teamColor.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: isMobile ? MainAxisSize.min : MainAxisSize.max,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: teamColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        teamName,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: teamColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: teamColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeText,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: teamColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Player list
          if (players.isEmpty)
            if (isMobile)
              buildEmptyPlaceholder()
            else
              Expanded(child: Center(child: buildEmptyPlaceholder()))
          else if (isMobile)
            Column(
              children: [
                for (int i = 0; i < players.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  buildPlayerTile(players[i]),
                ],
              ],
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: players.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) => buildPlayerTile(players[index]),
              ),
            ),
        ],
      ),
    );
  }
}
