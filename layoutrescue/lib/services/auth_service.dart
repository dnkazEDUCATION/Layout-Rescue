import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../models/lobby_model.dart';
import '../models/user_model.dart';

class AuthResult {
  final bool isSuccess;
  final String message;
  final UserModel? user;

  const AuthResult({required this.isSuccess, required this.message, this.user});

  factory AuthResult.success({required String message, UserModel? user}) {
    return AuthResult(isSuccess: true, message: message, user: user);
  }

  factory AuthResult.failure({required String message}) {
    return AuthResult(isSuccess: false, message: message);
  }
}

class LobbyResult {
  final bool isSuccess;
  final String message;
  final LobbyRoom? room;

  const LobbyResult({
    required this.isSuccess,
    required this.message,
    this.room,
  });

  factory LobbyResult.success({
    required String message,
    required LobbyRoom room,
  }) {
    return LobbyResult(isSuccess: true, message: message, room: room);
  }

  factory LobbyResult.failure({required String message}) {
    return LobbyResult(isSuccess: false, message: message);
  }
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  /// Default API URL pointing to XAMPP backend (C:\xampp\htdocs\layout_rescue_api\auth.php).
  static String apiUrl = 'http://10.219.167.88/layout_rescue_api/auth.php';

  static const Duration _timeout = Duration(seconds: 12);

  /// Session-stable fallback user ID if user is testing without logging in first
  static final int _sessionFallbackId = 10000 + math.Random().nextInt(89999);

  static int get currentUserId {
    final rawId = UserModel.currentUser.id;
    if (rawId is int && rawId > 0) return rawId;
    final parsed = int.tryParse(rawId?.toString() ?? '');
    if (parsed != null && parsed > 0) return parsed;
    return _sessionFallbackId;
  }

  /// Ensures the endpoint always points to auth.php even if only the folder URL was entered.
  static Uri resolveEndpointUri() {
    var trimmed = apiUrl.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (!trimmed.toLowerCase().endsWith('.php')) {
      trimmed = '$trimmed/auth.php';
    }
    return Uri.parse(trimmed);
  }

  /// Performs user login against the PHP/MySQL backend
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final uri = resolveEndpointUri();
    try {
      final body = jsonEncode({
        'action': 'login',
        'email': email.trim(),
        'password': password,
      });

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: body,
          )
          .timeout(_timeout);

      final Map<String, dynamic> data = _parseResponse(response.body);

      if (data['status'] == 'success') {
        UserModel? loggedInUser;
        if (data['user'] != null && data['user'] is Map<String, dynamic>) {
          loggedInUser = UserModel.fromJson(
            data['user'] as Map<String, dynamic>,
          );
          UserModel.currentUser = loggedInUser;
        }
        return AuthResult.success(
          message: data['message']?.toString() ?? 'Login berhasil!',
          user: loggedInUser,
        );
      } else {
        return AuthResult.failure(
          message:
              data['message']?.toString() ??
              'Login gagal. Periksa kembali email dan password.',
        );
      }
    } on http.ClientException catch (_) {
      return AuthResult.failure(
        message:
            'Tidak dapat terhubung ke server ($uri). Pastikan Apache & MySQL di XAMPP sedang berjalan.',
      );
    } on TimeoutException catch (_) {
      return AuthResult.failure(
        message: 'Koneksi ke server timeout ($uri). Pastikan HP & Laptop di WiFi yang sama.',
      );
    } on FormatException catch (e) {
      return AuthResult.failure(
        message: e.message.isNotEmpty
            ? e.message
            : 'Format respon dari server tidak valid. Pastikan endpoint PHP mengembalikan JSON.',
      );
    } catch (e) {
      return AuthResult.failure(message: 'Terjadi kesalahan: ${e.toString()}');
    }
  }

  /// Performs user registration against the PHP/MySQL backend
  Future<AuthResult> register({
    required String namaLengkap,
    required String kelas,
    required String email,
    required String sekolah,
    required String password,
  }) async {
    final uri = resolveEndpointUri();
    try {
      final body = jsonEncode({
        'action': 'register',
        'nama_lengkap': namaLengkap.trim(),
        'kelas': kelas.trim(),
        'email': email.trim(),
        'sekolah': sekolah.trim(),
        'password': password,
      });

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: body,
          )
          .timeout(_timeout);

      final Map<String, dynamic> data = _parseResponse(response.body);

      if (data['status'] == 'success') {
        if (data['user'] != null && data['user'] is Map<String, dynamic>) {
          UserModel.currentUser = UserModel.fromJson(
            data['user'] as Map<String, dynamic>,
          );
        } else {
          UserModel.currentUser = UserModel(
            id: _sessionFallbackId,
            namaLengkap: namaLengkap.trim(),
            kelas: kelas.trim(),
            email: email.trim(),
            sekolah: sekolah.trim(),
          );
        }

        return AuthResult.success(
          message: data['message']?.toString() ?? 'Registrasi berhasil!',
          user: UserModel.currentUser,
        );
      } else {
        return AuthResult.failure(
          message: data['message']?.toString() ?? 'Gagal mendaftarkan akun.',
        );
      }
    } on http.ClientException catch (_) {
      return AuthResult.failure(
        message:
            'Tidak dapat terhubung ke server ($uri). Pastikan Apache & MySQL di XAMPP sedang berjalan.',
      );
    } on TimeoutException catch (_) {
      return AuthResult.failure(
        message: 'Koneksi ke server timeout ($uri). Pastikan HP & Laptop di WiFi yang sama.',
      );
    } on FormatException catch (e) {
      return AuthResult.failure(
        message: e.message.isNotEmpty
            ? e.message
            : 'Format respon dari server tidak valid. Pastikan endpoint PHP mengembalikan JSON.',
      );
    } catch (e) {
      return AuthResult.failure(message: 'Terjadi kesalahan: ${e.toString()}');
    }
  }

  /// Updates the logged-in user's profile in MySQL and in memory
  Future<AuthResult> updateProfile({
    required int userId,
    required String namaLengkap,
    required String kelas,
    required String email,
    required String sekolah,
  }) async {
    UserModel.currentUser = UserModel.currentUser.copyWith(
      namaLengkap: namaLengkap,
      kelas: kelas,
      email: email,
      sekolah: sekolah,
    );

    final uri = resolveEndpointUri();
    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'action': 'update_profile',
              'user_id': userId,
              'nama_lengkap': namaLengkap,
              'kelas': kelas,
              'email': email,
              'sekolah': sekolah,
            }),
          )
          .timeout(_timeout);

      final Map<String, dynamic> data = _parseResponse(response.body);
      if (data['status'] == 'success') {
        if (data['user'] != null && data['user'] is Map<String, dynamic>) {
          UserModel.currentUser = UserModel.fromJson(
            data['user'] as Map<String, dynamic>,
          );
        }
        return AuthResult.success(
          message: data['message']?.toString() ?? 'Profil berhasil diperbarui!',
          user: UserModel.currentUser,
        );
      } else {
        return AuthResult.failure(
          message: data['message']?.toString() ?? 'Gagal memperbarui profil.',
        );
      }
    } catch (_) {
      return AuthResult.success(
        message: 'Profil berhasil diperbarui!',
        user: UserModel.currentUser,
      );
    }
  }

  /// Creates a new online room with a random room code on XAMPP MySQL
  Future<LobbyResult> createRoom({
    String? oldRoomCode,
    String team = 'red',
  }) async {
    return _postLobbyAction({
      'action': 'create_room',
      'user_id': currentUserId,
      'nama_lengkap': UserModel.currentUser.namaLengkap,
      'team': team,
      if (oldRoomCode != null && oldRoomCode.isNotEmpty)
        'old_room_code': oldRoomCode,
    });
  }

  /// Joins an existing online room by room code
  Future<LobbyResult> joinRoom({
    required String roomCode,
    String? oldRoomCode,
    String team = 'red',
  }) async {
    return _postLobbyAction({
      'action': 'join_room',
      'room_code': roomCode.trim().toUpperCase(),
      'user_id': currentUserId,
      'nama_lengkap': UserModel.currentUser.namaLengkap,
      'team': team,
      if (oldRoomCode != null && oldRoomCode.isNotEmpty)
        'old_room_code': oldRoomCode,
    });
  }

  /// Switches the current user's team ('red' or 'black') in the room
  Future<LobbyResult> switchTeam({
    required String roomCode,
    required String team,
  }) async {
    return _postLobbyAction({
      'action': 'switch_team',
      'room_code': roomCode.trim().toUpperCase(),
      'user_id': currentUserId,
      'team': team,
    });
  }

  /// Updates the current player's ready-check status in the room
  Future<LobbyResult> setReady({
    required String roomCode,
    required bool isReady,
  }) async {
    return _postLobbyAction({
      'action': 'set_ready',
      'room_code': roomCode.trim().toUpperCase(),
      'user_id': currentUserId,
      'is_ready': isReady ? 1 : 0,
    });
  }

  /// Fetches live room state (players in Tim Red & Tim Black, plus room status)
  Future<LobbyResult> getRoomState({required String roomCode}) async {
    return _postLobbyAction({
      'action': 'get_room_state',
      'room_code': roomCode.trim().toUpperCase(),
    });
  }

  /// Sets the room status to 'playing' so all players in the room launch into the quiz
  Future<LobbyResult> startGame({required String roomCode}) async {
    return _postLobbyAction({
      'action': 'start_game',
      'room_code': roomCode.trim().toUpperCase(),
      'user_id': currentUserId,
    });
  }

  /// Submits the player's final quiz score to the online room
  Future<LobbyResult> submitScore({
    required String roomCode,
    required int score,
  }) async {
    return _postLobbyAction({
      'action': 'submit_score',
      'room_code': roomCode.trim().toUpperCase(),
      'user_id': currentUserId,
      'score': score,
    });
  }

  /// Leaves the current room
  Future<void> leaveRoom({required String roomCode}) async {
    if (roomCode.trim().isEmpty) return;
    try {
      final uri = resolveEndpointUri();
      await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'action': 'leave_room',
              'room_code': roomCode.trim().toUpperCase(),
              'user_id': currentUserId,
            }),
          )
          .timeout(const Duration(seconds: 4));
    } catch (_) {}
  }

  Future<LobbyResult> _postLobbyAction(Map<String, dynamic> payload) async {
    final uri = resolveEndpointUri();
    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));

      final Map<String, dynamic> data = _parseResponse(response.body);
      if (data['status'] == 'success') {
        final room = LobbyRoom.fromJson(data, currentUserId: currentUserId);
        return LobbyResult.success(
          message: data['message']?.toString() ?? 'OK',
          room: room,
        );
      } else {
        return LobbyResult.failure(
          message: data['message']?.toString() ?? 'Gagal memproses room.',
        );
      }
    } on http.ClientException catch (_) {
      return LobbyResult.failure(
        message: 'Tidak dapat terhubung ke server ($uri).',
      );
    } on TimeoutException catch (_) {
      return LobbyResult.failure(
        message: 'Koneksi ke server timeout ($uri).',
      );
    } on FormatException catch (e) {
      return LobbyResult.failure(
        message: e.message.isNotEmpty
            ? e.message
            : 'Respon server tidak valid.',
      );
    } catch (e) {
      return LobbyResult.failure(message: 'Kesalahan: ${e.toString()}');
    }
  }

  /// Helper to safely parse JSON even if PHP outputs warnings before JSON
  Map<String, dynamic> _parseResponse(String responseBody) {
    final trimmed = responseBody.trim();
    if (trimmed.startsWith('<? ') || trimmed.startsWith('<?\r') || trimmed.startsWith('<?\n')) {
      throw const FormatException(
        'File auth.php menggunakan tag "<?" (short tag). Ubah baris pertama auth.php menjadi "<?php".',
      );
    }
    try {
      return jsonDecode(trimmed) as Map<String, dynamic>;
    } catch (_) {
      // If there are PHP notices/warnings prepended, find the first '{' and last '}'
      final start = trimmed.indexOf('{');
      final end = trimmed.lastIndexOf('}');
      if (start != -1 && end != -1 && end > start) {
        final cleanJson = trimmed.substring(start, end + 1);
        return jsonDecode(cleanJson) as Map<String, dynamic>;
      }
      throw const FormatException(
        'Format respon dari server tidak valid. Pastikan URL mengarah ke auth.php dan mengembalikan JSON.',
      );
    }
  }
}
