import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class ServiceDetailsPage extends StatefulWidget {
  final Map<String, dynamic> service;
  final String selectedProvince;
  final String directorateNames;
  final String lang;
  final bool isDark;

  const ServiceDetailsPage({
    super.key,
    required this.service,
    required this.selectedProvince,
    required this.directorateNames,
    required this.lang,
    required this.isDark,
  });

  @override
  State<ServiceDetailsPage> createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  late final List<String> _requirements;
  late List<bool> _checked;

  @override
  void initState() {
    super.initState();
    final lang = widget.lang;
    final rawRequirements = lang == 'ar'
        ? (widget.service['req'] as List<dynamic>?)
        : (widget.service['req_en'] as List<dynamic>?) ??
              (widget.service['req'] as List<dynamic>?);
    _requirements = rawRequirements?.cast<String>() ?? [];
    _checked = List<bool>.filled(_requirements.length, false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final lang = widget.lang;
    final title = lang == 'ar'
        ? widget.service['title_ar'] as String
        : (widget.service['title_en'] as String?) ??
              (widget.service['title_ar'] as String);
    final description = lang == 'ar'
        ? 'هذه الخدمة متاحة في ${widget.selectedProvince}.'
        : 'This service is available in ${widget.selectedProvince}.';
    final locationText = widget.directorateNames.isNotEmpty
        ? '${widget.directorateNames} • ${widget.selectedProvince}'
        : widget.selectedProvince;
    final link = widget.service['link'] as String? ?? '';

    return Directionality(
      textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.emeraldShadowDark
            : AppColors.ivoryMistLight,
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.emeraldShadow : AppColors.forest,
          title: Text(AppStrings.get('serviceDetailsTitle', lang)),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.lightTextPrimary
                        : AppColors.forest,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark
                        ? AppColors.lightTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                _buildInfoTile(
                  icon: Icons.location_on_rounded,
                  label: AppStrings.get('location', lang),
                  value: locationText,
                  isDark: isDark,
                ),
                const SizedBox(height: 14),
                _buildInfoTile(
                  icon: Icons.link_rounded,
                  label: AppStrings.get('officialWebsite', lang),
                  value: link.isNotEmpty ? link : '-',
                  isDark: isDark,
                ),
                const SizedBox(height: 20),
                Text(
                  AppStrings.get('requirements', lang),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.lightTextPrimary
                        : AppColors.forest,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _requirements.isEmpty
                      ? Center(
                          child: Text(
                            AppStrings.get('noServicesFound', lang),
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.lightTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _requirements.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            return Container(
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkCardBg
                                    : AppColors.lightCardBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.darkCardBorder
                                      : AppColors.lightCardBorder,
                                ),
                              ),
                              child: CheckboxListTile(
                                value: _checked[index],
                                onChanged: (value) {
                                  setState(() {
                                    _checked[index] = value ?? false;
                                  });
                                },
                                activeColor: isDark
                                    ? AppColors.forest
                                    : AppColors.forest,
                                title: Text(
                                  _requirements[index],
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark
                                        ? AppColors.lightTextPrimary
                                        : AppColors.lightTextPrimary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.emeraldShadow.withValues(alpha: 0.2)
                  : AppColors.forest.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isDark ? AppColors.goldenWheat : AppColors.forest,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.lightTextSecondary
                        : AppColors.lightTextSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.3,
                    color: isDark
                        ? AppColors.lightTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
