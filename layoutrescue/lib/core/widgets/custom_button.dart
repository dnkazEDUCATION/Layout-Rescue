import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

enum GameButtonStyle {
  gold,
  lightGold,
  purple,
  navy,
  red,
  outline,
}

class GameButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final GameButtonStyle style;
  final IconData? icon;
  final double? width;
  final double height;
  final double fontSize;
  final bool isLoading;

  const GameButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = GameButtonStyle.gold,
    this.icon,
    this.width,
    this.height = 48,
    this.fontSize = 15,
    this.isLoading = false,
  });

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.reverse();
    }
  }

  void _onTapCancel() {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.reverse();
    }
  }

  Color _getBackgroundColor() {
    switch (widget.style) {
      case GameButtonStyle.gold:
        return AppColors.primaryGold;
      case GameButtonStyle.lightGold:
        return AppColors.goldLight;
      case GameButtonStyle.purple:
        return AppColors.softPurple;
      case GameButtonStyle.navy:
        return AppColors.primaryNavy;
      case GameButtonStyle.red:
        return AppColors.exitRed;
      case GameButtonStyle.outline:
        return Colors.white;
    }
  }

  Color _getTextColor() {
    switch (widget.style) {
      case GameButtonStyle.gold:
      case GameButtonStyle.lightGold:
        return AppColors.primaryNavy;
      case GameButtonStyle.purple:
      case GameButtonStyle.navy:
      case GameButtonStyle.red:
        return Colors.white;
      case GameButtonStyle.outline:
        return AppColors.primaryNavy;
    }
  }

  Border? _getBorder() {
    if (widget.style == GameButtonStyle.outline) {
      return Border.all(color: AppColors.primaryNavy, width: 2);
    }
    if (widget.style == GameButtonStyle.lightGold) {
      return Border.all(color: AppColors.goldBorder.withOpacity(0.4), width: 1.5);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _getBackgroundColor();
    final textColor = _getTextColor();

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: widget.isLoading ? null : widget.onPressed,
        child: Container(
          width: widget.width,
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
            border: _getBorder(),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(textColor),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: widget.fontSize + 3, color: textColor),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          widget.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Compact pill button for quick navigation and small actions
class PillButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final bool showArrow;

  const PillButton({
    super.key,
    required this.text,
    this.onPressed,
    this.backgroundColor = AppColors.primaryGold,
    this.textColor = AppColors.primaryNavy,
    this.icon,
    this.showArrow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: textColor),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  text,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ),
              if (showArrow) ...[
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 14, color: textColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

