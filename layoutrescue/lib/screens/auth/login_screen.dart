import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/game_background.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/hero_illustration.dart';
import '../../core/widgets/institution_logos_bar.dart';
import '../../services/auth_service.dart';
import '../home/home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Email dan password wajib diisi!', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await AuthService.instance.login(
      email: email,
      password: password,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result.isSuccess) {
      _showSnackBar(result.message, isError: false);
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      _showSnackBar(result.message, isError: true);
    }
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
            fontSize: 13,
          ),
        ),
        backgroundColor: isError ? AppColors.exitRed : AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showEndpointDialog() {
    final ipController = TextEditingController(text: AuthService.apiUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Konfigurasi Server API',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryNavy,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Endpoint URL:',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: ipController,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: InputDecoration(
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '• LAN / WiFi: http://10.219.167.88/layout_rescue_api/auth.php\n• Emulator: http://10.0.2.2/layout_rescue_api/auth.php\n• Desktop/Web: http://localhost/layout_rescue_api/auth.php',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Batal', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGold,
              foregroundColor: AppColors.primaryNavy,
            ),
            onPressed: () {
              AuthService.apiUrl = ipController.text.trim();
              Navigator.of(ctx).pop();
              _showSnackBar(
                'Endpoint diperbarui: ${AuthService.apiUrl}',
                isError: false,
              );
            },
            child: Text(
              'Simpan',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;
    final isMobile = size.width < 600;

    return Scaffold(
      body: GameBackground(
        child: Column(
          children: [
            // Top Bar: Back Button (if any) & Centered Institution Logos (UPI & HIMAPEDIA)
            Padding(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 12 : 20,
                isMobile ? 10 : 14,
                isMobile ? 12 : 20,
                0,
              ),
              child: Row(
                children: [
                  if (Navigator.of(context).canPop()) ...[
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: AppColors.softCardShadow,
                          border: Border.all(
                            color: AppColors.cardBorder.withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Center(
                      child: InstitutionLogosBar(
                        logoHeight: isMobile ? 26 : 32,
                      ),
                    ),
                  ),
                  if (Navigator.of(context).canPop()) const SizedBox(width: 46),
                ],
              ),
            ),

            // Content Center
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: isLandscape
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildLoginForm(isLandscape: true),
                            const SizedBox(width: 44),
                            const HeroComputerIllustration(
                              width: 300,
                              height: 240,
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [_buildLoginForm(isLandscape: false)],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm({required bool isLandscape}) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Large Centerpiece Mascot Logo (long-press opens Server Endpoint Config)
            GestureDetector(
              onLongPress: _showEndpointDialog,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: isLandscape ? 120 : 165,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const AppLogo(size: 72, showText: false),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Layout ',
                          style: GoogleFonts.poppins(
                            fontSize: isLandscape ? 24 : 28,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryNavy,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          'Rescue',
                          style: GoogleFonts.poppins(
                            fontSize: isLandscape ? 24 : 28,
                            fontWeight: FontWeight.w900,
                            color: AppColors.softPurple,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Email or Username Field (no outer white box card)
            CustomTextField(
              controller: _emailController,
              hintText: AppStrings.emailOrUsername,
              prefixIcon: Icons.person_outline,
              keyboardType: TextInputType.emailAddress,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Email wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Password Field
            CustomTextField(
              controller: _passwordController,
              hintText: AppStrings.password,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              validator: (val) {
                if (val == null || val.isEmpty) {
                  return 'Password wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),

            // Login Button
            GameButton(
              text: AppStrings.login,
              width: double.infinity,
              height: 46,
              style: GameButtonStyle.navy,
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _handleLogin,
            ),
            const SizedBox(height: 14),

            // Link to Register Screen
            GestureDetector(
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                );
              },
              child: Text(
                AppStrings.belumPunyaAkun,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepPurple,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
