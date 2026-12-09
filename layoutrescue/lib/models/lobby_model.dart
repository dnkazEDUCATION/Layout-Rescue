class LobbyPlayer {
  final String id;
  final int userId;
  final String name;
  final String role;
  final String team;
  final int score;
  final bool isHost;
  final bool isReady;
  final String avatarColor;

  const LobbyPlayer({
    required this.id,
    this.userId = 0,
    required this.name,
    required this.role,
    this.team = 'red',
    this.score = 0,
    this.isHost = false,
    this.isReady = true,
    this.avatarColor = '0xFF8B5CF6',
  });

  factory LobbyPlayer.fromJson(
    Map<String, dynamic> json, {
    int? currentUserId,
  }) {
    final uid = int.tryParse(json['user_id']?.toString() ?? '0') ?? 0;
    final rawName = json['nama_lengkap']?.toString() ?? 'Pemain';
    final isCurrentUser = currentUserId != null && currentUserId > 0 && uid == currentUserId;
    final displayName = isCurrentUser && !rawName.contains('(Kamu)')
        ? '$rawName (Kamu)'
        : rawName;
    final team = (json['team']?.toString().toLowerCase() == 'black') ? 'black' : 'red';
    final isHost = json['is_host'] == true || json['is_host'] == 1;
    final isReady = json['is_ready'] == null ||
        json['is_ready'] == true ||
        json['is_ready'] == 1 ||
        json['is_ready'] == '1';

    return LobbyPlayer(
      id: json['id']?.toString() ?? uid.toString(),
      userId: uid,
      name: displayName,
      role: json['role']?.toString() ?? (isHost ? 'Host / Kapten' : 'Anggota Tim'),
      team: team,
      score: int.tryParse(json['score']?.toString() ?? '0') ?? 0,
      isHost: isHost,
      isReady: isReady,
      avatarColor: team == 'red' ? '0xFFEF4444' : '0xFF1E293B',
    );
  }
}

class LobbyRoom {
  final String roomCode;
  final String roomName;
  final String roomStatus;
  final int hostUserId;
  final int? startAtMs;
  final int countdownMs;
  final int redScore;
  final int blackScore;
  final bool isMultiplayer;
  final List<LobbyPlayer> redTeam;
  final List<LobbyPlayer> blackTeam;

  List<LobbyPlayer> get allPlayers => [...redTeam, ...blackTeam];

  int get totalPlayers => redTeam.length + blackTeam.length;

  int get readyCount => allPlayers.where((p) => p.isReady).length;

  /// Ready check is enforced automatically whenever there are 2 or more players
  bool get requiresReadyCheck => totalPlayers >= 2;

  bool get allPlayersReady => !requiresReadyCheck || readyCount >= totalPlayers;

  const LobbyRoom({
    required this.roomCode,
    this.roomName = 'Multiplayer Room',
    this.roomStatus = 'waiting',
    this.hostUserId = 0,
    this.startAtMs,
    this.countdownMs = 0,
    this.redScore = 0,
    this.blackScore = 0,
    this.isMultiplayer = true,
    required this.redTeam,
    required this.blackTeam,
  });

  factory LobbyRoom.fromJson(
    Map<String, dynamic> json, {
    int? currentUserId,
  }) {
    final rawPlayers = (json['players'] as List<dynamic>?) ?? const [];
    final allPlayers = rawPlayers
        .whereType<Map<String, dynamic>>()
        .map((p) => LobbyPlayer.fromJson(p, currentUserId: currentUserId))
        .toList();

    return LobbyRoom(
      roomCode: json['room_code']?.toString() ?? '',
      roomStatus: json['room_status']?.toString() ?? 'waiting',
      hostUserId: int.tryParse(json['host_user_id']?.toString() ?? '0') ?? 0,
      startAtMs: json['start_at'] != null
          ? int.tryParse(json['start_at'].toString())
          : null,
      countdownMs: int.tryParse(json['countdown_ms']?.toString() ?? '0') ?? 0,
      redScore: int.tryParse(json['red_score']?.toString() ?? '0') ?? 0,
      blackScore: int.tryParse(json['black_score']?.toString() ?? '0') ?? 0,
      redTeam: allPlayers.where((p) => p.team == 'red').toList(),
      blackTeam: allPlayers.where((p) => p.team == 'black').toList(),
    );
  }
}
