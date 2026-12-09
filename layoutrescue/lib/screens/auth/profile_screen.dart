import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/game_background.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/quiz_data.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _namaController;
  late TextEditingController _kelasController;
  late TextEditingController _emailController;
  late TextEditingController _sekolahController;

  bool _isEditing = false;
  bool _isSaving = false;
  UserModel _user = UserModel.currentUser;

  @override
  void initState() {
    super.initState();
    _user = UserModel.currentUser;
    _namaController = TextEditingController(text: _user.namaLengkap);
    _kelasController = TextEditingController(text: _user.kelas);
    _emailController = TextEditingController(text: _user.email);
    _sekolahController = TextEditingController(text: _user.sekolah);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kelasController.dispose();
    _emailController.dispose();
    _sekolahController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() {
      _isSaving = true;
    });

    final result = await AuthService.instance.updateProfile(
      userId: AuthService.currentUserId,
      namaLengkap: _namaController.text.trim(),
      kelas: _kelasController.text.trim(),
      email: _emailController.text.trim(),
      sekolah: _sekolahController.text.trim(),
    );

    if (!mounted) return;

    setState(() {
      _isSaving = false;
      _user = UserModel.currentUser;
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.message,
          style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: result.isSuccess ? AppColors.successGreen : AppColors.exitRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      body: GameBackground(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 28,
            vertical: isMobile ? 14 : 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Back button & "Akun" title
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: AppColors.softCardShadow,
                        border: Border.all(color: AppColors.cardBorder.withOpacity(0.5)),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppStrings.akun,
                      style: GoogleFonts.poppins(
                        fontSize: isMobile ? 18 : 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryNavy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PillButton(
                    text: _isSaving
                        ? 'Menyimpan...'
                        : (_isEditing ? 'Simpan' : 'Edit Profil'),
                    icon: _isEditing ? Icons.check_circle_outline : Icons.edit_outlined,
                    backgroundColor: _isEditing ? AppColors.successGreen : AppColors.primaryGold,
                    textColor: _isEditing ? Colors.white : AppColors.primaryNavy,
                    onPressed: _isSaving
                        ? null
                        : () {
                            if (_isEditing) {
                              _saveProfile();
                            } else {
                              setState(() {
                                _isEditing = true;
                              });
                            }
                          },
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Main Account Fields Container matching Image 1 "Halaman Akun"
              Expanded(
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 620),
                    padding: EdgeInsets.all(isMobile ? 18 : 28),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppColors.softCardShadow,
                      border: Border.all(color: AppColors.cardBorder.withOpacity(0.4)),
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        _buildAccountRow(
                          label: AppStrings.namaLengkap,
                          controller: _namaController,
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),
                        _buildAccountRow(
                          label: AppStrings.kelas,
                          controller: _kelasController,
                          icon: Icons.school_outlined,
                        ),
                        const SizedBox(height: 16),
                        _buildAccountRow(
                          label: AppStrings.email,
                          controller: _emailController,
                          icon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 16),
                        _buildAccountRow(
                          label: AppStrings.sekolah,
                          controller: _sekolahController,
                          icon: Icons.location_city_outlined,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GameButton(
                              text: 'Keluar Akun',
                              icon: Icons.logout_rounded,
                              style: GameButtonStyle.outline,
                              height: 40,
                              fontSize: 12,
                              onPressed: () {
                                UserModel.clear();
                                QuizData.resetSessionScores();
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (_) => const LoginScreen()),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountRow({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    final textFieldBox = Container(
      height: 44,
      decoration: BoxDecoration(
        color: _isEditing ? Colors.white : AppColors.backgroundCream.withOpacity(0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _isEditing ? AppColors.softPurple : AppColors.cardBorder.withOpacity(0.7),
          width: 1.2,
        ),
      ),
      child: TextField(
        controller: controller,
        enabled: _isEditing,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryNavy,
        ),
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: AppColors.softPurple),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  Text(
                    ' : ',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              textFieldBox,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 130,
              child: Row(
                children: [
                  Icon(icon, size: 18, color: AppColors.softPurple),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ),
                  Text(
                    ' : ',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: textFieldBox),
          ],
        );
      },
    );
  }
}

