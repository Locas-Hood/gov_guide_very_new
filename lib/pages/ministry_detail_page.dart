import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import 'service_details_page.dart';

class MinistryDetailPage extends StatefulWidget {
  final Map<String, dynamic> ministry;
  final List<String> provinces;
  final String lang;
  final bool isDark;

  const MinistryDetailPage({
    super.key,
    required this.ministry,
    required this.provinces,
    required this.lang,
    required this.isDark,
  });

  @override
  State<MinistryDetailPage> createState() => _MinistryDetailPageState();
}

class _MinistryDetailPageState extends State<MinistryDetailPage> {
  late String _selectedProvince;
  late List<Map<String, dynamic>> _directorates;

  @override
  void initState() {
    super.initState();
    _selectedProvince = widget.provinces.isNotEmpty
        ? widget.provinces.first
        : '';
    _updateDirectorates();
  }

  void _updateDirectorates() {
    final rawDirectorates = widget.ministry['directorates'] as List<dynamic>;
    _directorates = rawDirectorates
        .cast<Map<String, dynamic>>()
        .where(
          (directorate) =>
              _matchesProvince(directorate['provinces'], _selectedProvince),
        )
        .toList();
  }

  bool _matchesProvince(dynamic provincesData, String province) {
    if (provincesData is String) {
      return provincesData == 'جميع المحافظات';
    }
    if (provincesData is List) {
      return provincesData.cast<String>().contains(province);
    }
    return false;
  }

  String _getDirectorateName(Map<String, dynamic> directorate, String lang) {
    if (lang == 'ar') {
      return directorate['name_ar'] as String;
    }
    return (directorate['name_en'] as String?) ??
        (directorate['name_ar'] as String);
  }

  void _onProvinceSelected(String province) {
    setState(() {
      _selectedProvince = province;
      _updateDirectorates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final lang = widget.lang;
    final ministryName = lang == 'ar'
        ? widget.ministry['name_ar'] as String
        : widget.ministry['name_en'] as String;
    final services = (widget.ministry['services'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final selectedLocation = _directorates
        .map((directorate) => _getDirectorateName(directorate, lang))
        .join(' • ');

    return Directionality(
      textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.emeraldShadowDark
            : AppColors.ivoryMistLight,
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.emeraldShadow : AppColors.forest,
          title: Text(ministryName),
          elevation: 0,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.get('selectProvince', lang),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.lightTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.provinces.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final province = widget.provinces[index];
                      final selected = province == _selectedProvince;
                      return ChoiceChip(
                        label: Text(province),
                        selected: selected,
                        selectedColor: isDark
                            ? AppColors.forest
                            : AppColors.forestDark,
                        disabledColor: isDark
                            ? AppColors.emeraldShadow
                            : AppColors.lightCardBg,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.forest,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => _onProvinceSelected(province),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  AppStrings.get('directorates', lang),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.lightTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (_directorates.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.emeraldShadow
                          : AppColors.lightCardBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      AppStrings.get('noDirectoratesFound', lang),
                      style: TextStyle(
                        color: isDark
                            ? AppColors.lightTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  )
                else
                  Column(
                    children: _directorates.map((directorate) {
                      final dirName = _getDirectorateName(directorate, lang);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkCardBg
                              : AppColors.lightCardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkCardBorder
                                : AppColors.lightCardBorder,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dirName,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.lightTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${AppStrings.get('availableIn', lang)} $_selectedProvince',
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? AppColors.lightTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 24),
                Text(
                  AppStrings.get('services', lang),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.lightTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (services.isEmpty)
                  Text(
                    AppStrings.get('noServicesFound', lang),
                    style: TextStyle(
                      color: isDark
                          ? AppColors.lightTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  )
                else
                  Column(
                    children: services.map((service) {
                      final title = lang == 'ar'
                          ? (service['title_en'] as String?) ??
                                (service['title_ar'] as String)
                          : service['title_en'] as String;
                      final location = selectedLocation.isNotEmpty
                          ? '$selectedLocation • $_selectedProvince'
                          : _selectedProvince;
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => ServiceDetailsPage(
                                service: service,
                                selectedProvince: _selectedProvince,
                                directorateNames: selectedLocation,
                                lang: lang,
                                isDark: isDark,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkCardBg
                                : AppColors.lightCardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkCardBorder
                                  : AppColors.lightCardBorder,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.lightTextPrimary
                                            : AppColors.lightTextPrimary,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 18,
                                    color: isDark
                                        ? AppColors.lightTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                AppStrings.get('availableIn', lang),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? AppColors.lightTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                location,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? AppColors.lightTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
