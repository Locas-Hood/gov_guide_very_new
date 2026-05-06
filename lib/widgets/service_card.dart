import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import 'service_detail_popup.dart';

class ServiceCard extends StatelessWidget {
  final Map<String, dynamic> service;
  final int index;
  final bool isDark;
  final String lang;

  const ServiceCard({
    super.key,
    required this.service,
    required this.index,
    required this.isDark,
    required this.lang,
  }) : super();

  String _getTitle() {
    return lang == 'ar'
        ? service['name_ar'] as String
        : service['name_en'] as String;
  }

  String _getDescription() {
    return lang == 'ar'
        ? service['description_ar'] as String
        : service['description_en'] as String;
  }

  List<String> _getRequirements() {
    return (lang == 'ar'
            ? service['requirements_ar'] as List<dynamic>
            : service['requirements_en'] as List<dynamic>)
        .cast<String>();
  }

  @override
  Widget build(BuildContext context) {
    final title = _getTitle();
    final description = _getDescription();
    final requirements = _getRequirements();

    return GestureDetector(
      onTap: () => _showServiceDetailsDialog(context),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? AppColors.darkCardBorder
                : AppColors.lightCardBorder,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service Title Row with Number Badge
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: isDark
                          ? AppColors.goldenWheat.withValues(alpha: 0.15)
                          : AppColors.forest.withValues(alpha: 0.1),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: GoogleFonts.cairo(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.goldenWheat
                              : AppColors.forest,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.tajawal(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    lang == 'ar'
                        ? Icons.arrow_back_ios
                        : Icons.arrow_forward_ios,
                    size: 16,
                    color: isDark
                        ? AppColors.goldenWheat
                        : AppColors.forest,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Description Preview
              Text(
                description,
                style: GoogleFonts.tajawal(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              // Requirements Count
              Row(
                children: [
                  Icon(
                    Icons.checklist_rounded,
                    size: 16,
                    color: isDark ? AppColors.goldenWheat : AppColors.forest,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${requirements.length} ${AppStrings.get('requirements', lang)}',
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.goldenWheat
                          : AppColors.forest,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showServiceDetailsDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ServiceDetailPopup(
          service: service,
          lang: lang,
          isDark: isDark,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );
        final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeInCubic),
        );

        return FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: child,
          ),
        );
      },
    );
  }
}
