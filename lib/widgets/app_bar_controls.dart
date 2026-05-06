import 'dart:ui';

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ThemeToggleButton extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggle;

  const ThemeToggleButton({
    super.key,
    required this.isDark,
    required this.onToggle,
  });

  @override
  State<ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<ThemeToggleButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _isPressed = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
        });
      },
      onTapCancel: () {
        setState(() {
          _isPressed = false;
        });
      },
      onTap: widget.onToggle,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        scale: _isPressed ? 0.97 : 1.0,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          width: 56,
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: isDark
                  ? [AppColors.emeraldShadowLight, AppColors.emeraldShadow]
                  : [
                      Colors.white.withValues(alpha: 0.35),
                      Colors.white.withValues(alpha: 0.2),
                    ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? AppColors.goldenWheat.withValues(alpha: 0.35)
                    : Colors.white.withValues(alpha: 0.5),
                blurRadius: _isPressed ? 6 : 10,
                spreadRadius: _isPressed ? 0 : 1,
              ),
            ],
          ),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Icon(
                  Icons.wb_sunny_rounded,
                  size: 14,
                  color: isDark ? AppColors.darkTextSecondary : Colors.white,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Icon(
                  Icons.nightlight_round,
                  size: 14,
                  color: isDark ? AppColors.goldenWheat : Colors.white70,
                ),
              ),
              AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                alignment: isDark
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  scale: isDark ? 1.05 : 1.0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.goldenWheat : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: _isPressed ? 0.08 : 0.15,
                          ),
                          blurRadius: _isPressed ? 3 : 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Icon(
                        isDark
                            ? Icons.nightlight_round
                            : Icons.wb_sunny_rounded,
                        key: ValueKey<bool>(isDark),
                        size: 12,
                        color: isDark
                            ? AppColors.emeraldShadowDark
                            : AppColors.forest,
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
}

class LanguageMenuButton extends StatelessWidget {
  final bool isDark;
  final String lang;
  final VoidCallback onToggleLanguage;

  const LanguageMenuButton({
    super.key,
    required this.isDark,
    required this.lang,
    required this.onToggleLanguage,
  });

  void _showLanguageMenu(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'languageMenu',
      barrierColor: Colors.black.withValues(alpha: 0.15),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: SafeArea(
            child: Align(
              alignment: lang == 'ar' ? Alignment.topLeft : Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 68, left: 16, right: 16),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: 220,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.emeraldShadow
                          : Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildLanguageOption(
                          code: 'EN',
                          label: 'English',
                          isSelected: lang == 'en',
                          onTap: () {
                            if (lang != 'en') {
                              onToggleLanguage();
                            }
                            Navigator.of(context).pop();
                          },
                        ),
                        _buildLanguageOption(
                          code: 'AR',
                          label: 'Arabic',
                          isSelected: lang == 'ar',
                          onTap: () {
                            if (lang != 'ar') {
                              onToggleLanguage();
                            }
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption({
    required String code,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final borderColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.forest.withValues(alpha: 0.4);
    final bgColor = isSelected
        ? (isDark ? AppColors.goldenWheat : AppColors.forest)
        : Colors.transparent;
    final fgColor = isSelected
        ? (isDark ? AppColors.emeraldShadowDark : Colors.white)
        : (isDark ? AppColors.darkTextPrimary : AppColors.forest);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 28,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor),
              ),
              child: Center(
                child: Text(
                  code,
                  style: TextStyle(
                    color: fgColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.forest,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: isDark ? AppColors.goldenWheat : AppColors.forest,
                size: 18,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showLanguageMenu(context),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.goldenWheat
              : Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.translate_rounded,
          size: 18,
          color: isDark ? AppColors.emeraldShadowDark : Colors.white,
        ),
      ),
    );
  }
}
