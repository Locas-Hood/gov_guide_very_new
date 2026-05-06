import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class ServiceDetailPopup extends StatefulWidget {
  final Map<String, dynamic> service;
  final String lang;
  final bool isDark;

  const ServiceDetailPopup({
    super.key,
    required this.service,
    required this.lang,
    required this.isDark,
  });

  @override
  State<ServiceDetailPopup> createState() => _ServiceDetailPopupState();
}

class _ServiceDetailPopupState extends State<ServiceDetailPopup> {
  late List<bool> _checkedRequirements;

  @override
  void initState() {
    super.initState();
    final requirements = _getRequirements();
    _checkedRequirements = List<bool>.filled(requirements.length, false);
  }

  String _getTitle() {
    return widget.lang == 'ar'
        ? widget.service['name_ar'] as String
        : widget.service['name_en'] as String;
  }

  String _getDescription() {
    return widget.lang == 'ar'
        ? widget.service['description_ar'] as String
        : widget.service['description_en'] as String;
  }

  List<String> _getRequirements() {
    return (widget.lang == 'ar'
            ? widget.service['requirements_ar'] as List<dynamic>
            : widget.service['requirements_en'] as List<dynamic>)
        .cast<String>();
  }

  String _getOfficialUrl() {
    return widget.service['official_url'] as String? ?? '';
  }

  void _copyToClipboard() {
    final url = _getOfficialUrl();
    if (url.isEmpty) return;
    
    // Copy URL to clipboard
    final clipboard = Uri.dataFromString(url);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.get('copiedToClipboard', widget.lang),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _getTitle();
    final description = _getDescription();
    final requirements = _getRequirements();
    final officialUrl = _getOfficialUrl();

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Directionality(
        textDirection:
            widget.lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: widget.isDark
                ? AppColors.emeraldShadowDark
                : AppColors.ivoryMistLight,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Close Button
              Align(
                alignment: widget.lang == 'ar'
                    ? Alignment.bottomLeft
                    : Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isDark
                            ? AppColors.emeraldShadowLight
                            : AppColors.lightCardBg,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: widget.isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        title,
                        style: GoogleFonts.tajawal(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: widget.isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Description
                      Text(
                        description,
                        style: GoogleFonts.tajawal(
                          fontSize: 14,
                          color: widget.isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Requirements Header
                      Row(
                        children: [
                          Icon(
                            Icons.checklist_rounded,
                            size: 18,
                            color: widget.isDark
                                ? AppColors.goldenWheat
                                : AppColors.forest,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.get('requirements', widget.lang),
                            style: GoogleFonts.tajawal(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: widget.isDark
                                  ? AppColors.goldenWheat
                                  : AppColors.forest,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Requirements List with Checkboxes
                      ...List.generate(requirements.length, (index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _checkedRequirements[index] =
                                  !_checkedRequirements[index];
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: widget.isDark
                                  ? AppColors.darkCardBg
                                  : AppColors.lightCardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: widget.isDark
                                    ? AppColors.darkCardBorder
                                    : AppColors.lightCardBorder,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: _checkedRequirements[index]
                                          ? (widget.isDark
                                              ? AppColors.goldenWheat
                                              : AppColors.forest)
                                          : (widget.isDark
                                              ? AppColors.darkCardBorder
                                              : AppColors.lightCardBorder),
                                      width: 2,
                                    ),
                                    color: _checkedRequirements[index]
                                        ? (widget.isDark
                                            ? AppColors.goldenWheat
                                                .withValues(alpha: 0.2)
                                            : AppColors.forest
                                                .withValues(alpha: 0.1))
                                        : Colors.transparent,
                                  ),
                                  child: _checkedRequirements[index]
                                      ? Icon(
                                          Icons.check_rounded,
                                          size: 14,
                                          color: widget.isDark
                                              ? AppColors.goldenWheat
                                              : AppColors.forest,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    requirements[index],
                                    style: GoogleFonts.tajawal(
                                      fontSize: 13,
                                      color: widget.isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                      decoration:
                                          _checkedRequirements[index]
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 20),
                      // Official Website Button
                      if (officialUrl.isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _copyToClipboard,
                            icon: const Icon(Icons.copy_rounded),
                            label: Text(
                              AppStrings.get('copyWebsite', widget.lang),
                              style: GoogleFonts.tajawal(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.isDark
                                  ? AppColors.goldenWheat
                                  : AppColors.forest,
                              foregroundColor: widget.isDark
                                  ? AppColors.darkCardBg
                                  : Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                    ],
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
