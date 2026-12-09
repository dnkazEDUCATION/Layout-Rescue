import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layoutrescue/main.dart';
import 'package:layoutrescue/core/constants/app_strings.dart';
import 'package:layoutrescue/data/quiz_data.dart';
import 'package:layoutrescue/models/lobby_model.dart';
import 'package:layoutrescue/screens/auth/auth_screen.dart';
import 'package:layoutrescue/screens/auth/login_screen.dart';
import 'package:layoutrescue/screens/auth/register_screen.dart';
import 'package:layoutrescue/screens/auth/profile_screen.dart';
import 'package:layoutrescue/screens/home/cara_bermain_screen.dart';
import 'package:layoutrescue/screens/home/home_screen.dart';
import 'package:layoutrescue/screens/lobby/lobby_screen.dart';
import 'package:layoutrescue/screens/materi/materi_screen.dart';
import 'package:layoutrescue/screens/quiz/quiz_screen.dart';
import 'package:layoutrescue/screens/result/result_screen.dart';

void main() {
  testWidgets('Home screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.mulaiBermain), findsOneWidget);
    expect(find.text(AppStrings.belajarMateri), findsOneWidget);
    expect(find.text(AppStrings.caraBermain), findsOneWidget);
    expect(find.text(AppStrings.akun), findsOneWidget);
  });

  testWidgets('App initial route loads LoginScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const LayoutRescueApp());
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.login), findsOneWidget);
    expect(find.text(AppStrings.belumPunyaAkun), findsOneWidget);
  });

  testWidgets('LoginScreen renders email, password fields and navigation link', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.login), findsOneWidget);
    expect(find.text(AppStrings.emailOrUsername), findsOneWidget);
    expect(find.text(AppStrings.password), findsOneWidget);
    expect(find.text(AppStrings.belumPunyaAkun), findsOneWidget);

    // Tap to switch to register mode
    await tester.tap(find.text(AppStrings.belumPunyaAkun));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.daftarAkun), findsOneWidget);
    expect(find.text(AppStrings.daftar), findsOneWidget);
  });

  testWidgets('RegisterScreen renders all fields matching PHP payload requirements', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.daftarAkun), findsOneWidget);
    expect(find.text(AppStrings.namaLengkap), findsOneWidget);
    expect(find.text(AppStrings.kelas), findsOneWidget);
    expect(find.text(AppStrings.sekolah), findsOneWidget);
    expect(find.text(AppStrings.email), findsOneWidget);
    expect(find.text(AppStrings.password), findsOneWidget);
    expect(find.text(AppStrings.konfirmasiPassword), findsOneWidget);
    expect(find.text(AppStrings.daftar), findsOneWidget);
  });

  testWidgets('AuthScreen wrapper delegates to LoginScreen and RegisterScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.login), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: AuthScreen(initialIsRegister: true)));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.daftarAkun), findsOneWidget);
  });

  testWidgets('Profile screen renders user details', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.akun), findsOneWidget);
    expect(find.text(AppStrings.namaLengkap), findsOneWidget);
    expect(find.text(AppStrings.kelas), findsOneWidget);
    expect(find.text(AppStrings.email), findsOneWidget);
    expect(find.text(AppStrings.sekolah), findsOneWidget);
  });

  testWidgets('Cara bermain screen renders steps and pagination', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: CaraBermainScreen()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.mulaiBelajar), findsOneWidget);
    expect(find.text(AppStrings.step1Title), findsOneWidget);
    expect(find.text(AppStrings.step2Title), findsOneWidget);
    expect(find.text(AppStrings.step3Title), findsOneWidget);
  });

  testWidgets('Materi screen renders chapters and subtopics', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MateriScreen()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.materi), findsOneWidget);
    expect(find.text(AppStrings.tipografi), findsOneWidget);
    expect(find.text(AppStrings.tataLetak), findsOneWidget);
    expect(find.text(AppStrings.komposisiVisual), findsOneWidget);
  });

  testWidgets('Lobby screen renders team lists and room controls', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LobbyScreen()));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.multiplayerLobby), findsOneWidget);
    expect(find.text(AppStrings.buatRoom), findsOneWidget);
    expect(find.text(AppStrings.gabungRoom), findsOneWidget);
    expect(find.text(AppStrings.timRed), findsNWidgets(2)); // Radio & Team header
    expect(find.text(AppStrings.timBlack), findsNWidgets(2)); // Radio & Team header
  });

  testWidgets('Quiz screen renders 1 Bab session (9 questions) and interactive options', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: QuizScreen()));
    await tester.pumpAndSettle();

    final hasTypeBadge =
        find.text('Pemahaman').evaluate().isNotEmpty ||
        find.text('Analisis').evaluate().isNotEmpty ||
        find.text('Simulasi').evaluate().isNotEmpty;
    expect(hasTypeBadge, isTrue);
    expect(find.text('Soal 1 dari 9'), findsOneWidget);
    expect(find.text('30s'), findsOneWidget);
    expect(find.text('Kirim Jawaban  ✓'), findsOneWidget);
  });

  test('QuizData.getQuestions randomizes question order without losing questions', () {
    final ordered = QuizData.getQuestions(category: 'Tipografi', shuffle: false);
    final shuffled = QuizData.getQuestions(
      category: 'Tipografi',
      shuffle: true,
      random: math.Random(42),
    );

    expect(ordered.length, 9);
    expect(shuffled.length, 9);
    expect(shuffled.map((q) => q.id).toSet(), ordered.map((q) => q.id).toSet());
    expect(
      shuffled.map((q) => q.id).toList(),
      isNot(equals(ordered.map((q) => q.id).toList())),
    );
  });

  testWidgets('Quiz screen 30-second timer counts down and triggers Waktu Habis on timeout', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: QuizScreen()));
    await tester.pump();

    expect(find.text('30s'), findsOneWidget);

    // Advance 5 seconds -> should display 25s
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('25s'), findsOneWidget);

    // Advance remaining 25 seconds -> should show Waktu Habis! dialog
    await tester.pump(const Duration(seconds: 25));
    await tester.pumpAndSettle();

    expect(find.text('Waktu Habis! ⏰'), findsOneWidget);
    expect(find.text('Next Quizz  →'), findsOneWidget);
    expect(find.text('← Coba Lagi'), findsNothing);
  });

  test('LobbyRoom parses synchronized start_at and countdown_ms from server JSON', () {
    final room = LobbyRoom.fromJson({
      'room_code': 'LR-4321',
      'room_status': 'playing',
      'host_user_id': 7,
      'start_at': 1765284004000,
      'countdown_ms': 3850,
      'red_score': 80,
      'black_score': 70,
      'players': [],
    });

    expect(room.roomCode, 'LR-4321');
    expect(room.roomStatus, 'playing');
    expect(room.hostUserId, 7);
    expect(room.startAtMs, 1765284004000);
    expect(room.countdownMs, 3850);
  });

  test('LobbyRoom enforces ready check only when 2 or more players are in room', () {
    final soloRoom = LobbyRoom.fromJson({
      'room_code': 'LR-1111',
      'room_status': 'waiting',
      'host_user_id': 1,
      'players': [
        {'id': '1', 'user_id': 1, 'nama_lengkap': 'Host', 'team': 'red', 'is_host': true, 'is_ready': false},
      ],
    });
    expect(soloRoom.totalPlayers, 1);
    expect(soloRoom.requiresReadyCheck, isFalse);
    expect(soloRoom.allPlayersReady, isTrue);

    final twoPlayersNotReady = LobbyRoom.fromJson({
      'room_code': 'LR-2222',
      'room_status': 'waiting',
      'host_user_id': 1,
      'players': [
        {'id': '1', 'user_id': 1, 'nama_lengkap': 'Host', 'team': 'red', 'is_host': true, 'is_ready': true},
        {'id': '2', 'user_id': 2, 'nama_lengkap': 'Guest', 'team': 'black', 'is_host': false, 'is_ready': false},
      ],
    });
    expect(twoPlayersNotReady.totalPlayers, 2);
    expect(twoPlayersNotReady.requiresReadyCheck, isTrue);
    expect(twoPlayersNotReady.readyCount, 1);
    expect(twoPlayersNotReady.allPlayersReady, isFalse);

    final twoPlayersAllReady = LobbyRoom.fromJson({
      'room_code': 'LR-2222',
      'room_status': 'waiting',
      'host_user_id': 1,
      'players': [
        {'id': '1', 'user_id': 1, 'nama_lengkap': 'Host', 'team': 'red', 'is_host': true, 'is_ready': true},
        {'id': '2', 'user_id': 2, 'nama_lengkap': 'Guest', 'team': 'black', 'is_host': false, 'is_ready': true},
      ],
    });
    expect(twoPlayersAllReady.readyCount, 2);
    expect(twoPlayersAllReady.allPlayersReady, isTrue);
  });

  testWidgets('Result screen continues to next Bab after finishing a Bab', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ResultScreen(
          score: 100,
          correctCount: 9,
          wrongCount: 0,
          totalQuestions: 9,
          playerTeam: 'red',
          topicTitle: 'Bab 1 - Tipografi',
          currentCategory: 'Tipografi',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.misiBerhasil), findsOneWidget);
    expect(find.text('100 / 100'), findsOneWidget);
    expect(find.text('Lanjut Bab 2: Tata Letak  →'), findsOneWidget);

    await tester.tap(find.text('Lanjut Bab 2: Tata Letak  →'));
    await tester.pumpAndSettle();

    expect(find.text('Soal 1 dari 9'), findsOneWidget);
    expect(find.textContaining('Tata Letak'), findsOneWidget);
  });

  testWidgets('Result screen locks continuing to next Bab when score < 50', (WidgetTester tester) async {
    QuizData.resetSessionScores();
    await tester.pumpWidget(
      const MaterialApp(
        home: ResultScreen(
          score: 44,
          correctCount: 4,
          wrongCount: 5,
          totalQuestions: 9,
          playerTeam: 'red',
          topicTitle: 'Bab 1 - Tipografi',
          currentCategory: 'Tipografi',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terkunci (Min. Skor 50)'), findsOneWidget);
    expect(find.text('Lanjut Bab 2: Tata Letak  →'), findsNothing);
  });

  testWidgets('Leaderboard averages all 3 Bab scores divided by 3', (WidgetTester tester) async {
    QuizData.resetSessionScores();
    QuizData.recordBabScore('Tipografi', 90);
    QuizData.recordBabScore('Tata Letak', 60);

    await tester.pumpWidget(
      const MaterialApp(
        home: ResultScreen(
          score: 90,
          correctCount: 8,
          wrongCount: 1,
          totalQuestions: 9,
          playerTeam: 'red',
          topicTitle: 'Bab 3 - Komposisi Visual',
          currentCategory: 'Komposisi Visual',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(QuizData.averageAllBabScore, 80); // (90 + 60 + 90) / 3 = 80

    await tester.tap(find.text('Leaderboard'));
    await tester.pumpAndSettle();

    expect(find.text('Leaderboard (Rata-rata 3 Bab)'), findsOneWidget);
    expect(find.text('Skor Akhir = (90 + 60 + 90) ÷ 3 = 80 Pts'), findsOneWidget);
  });

  testWidgets('All Analisis & Simulasi questions have real poster image assets', (WidgetTester tester) async {
    final posterQuestions = QuizData.sampleQuestions.where(
      (q) => q.posterA != null && q.posterB != null,
    );
    expect(posterQuestions.length, 18);
    for (final q in posterQuestions) {
      expect(q.posterA!.imageAsset, isNotNull, reason: 'Missing posterA image for ${q.id}');
      expect(q.posterB!.imageAsset, isNotNull, reason: 'Missing posterB image for ${q.id}');
    }
  });

  testWidgets('All screens render without overflow on a 360x800 portrait mobile phone', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final screens = <Widget>[
      const HomeScreen(),
      const LoginScreen(),
      const RegisterScreen(),
      const ProfileScreen(),
      const CaraBermainScreen(),
      const MateriScreen(),
      const LobbyScreen(),
      const QuizScreen(),
      const ResultScreen(
        score: 100,
        correctCount: 5,
        wrongCount: 0,
        totalQuestions: 5,
        playerTeam: 'red',
      ),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(MaterialApp(home: screen));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Overflow on ${screen.runtimeType}');
    }
  });
}
