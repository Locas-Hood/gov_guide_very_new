import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../widgets/service_card.dart';

class ServicesPage extends StatefulWidget {
  final String lang;
  final bool isDark;

  const ServicesPage({super.key, required this.lang, required this.isDark});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _allCategories = [];
  List<Map<String, dynamic>> _filteredCategories = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _loadServices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    try {
      final jsonString = await rootBundle.loadString('lib/json/services.json');
      final data = json.decode(jsonString) as Map<String, dynamic>;
      final categories = data['digital_services_syria'] as List<dynamic>;
      setState(() {
        _allCategories = categories.cast<Map<String, dynamic>>();
        _filteredCategories = List.from(_allCategories);
        _isLoading = false;
      });
      _fadeController.forward();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterServices(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredCategories = List.from(_allCategories);
      });
      return;
    }

    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredCategories = _allCategories
          .map((category) {
            final categoryNameAr = (category['category_ar'] as String)
                .toLowerCase();
            final categoryNameEn = (category['category_en'] as String)
                .toLowerCase();
            final filteredServices = (category['services'] as List<dynamic>)
                .where((service) {
                  final serviceMap = service as Map<String, dynamic>;
                  final nameAr = (serviceMap['name_ar'] as String)
                      .toLowerCase();
                  final nameEn = (serviceMap['name_en'] as String)
                      .toLowerCase();
                  final descAr = (serviceMap['description_ar'] as String)
                      .toLowerCase();
                  final descEn = (serviceMap['description_en'] as String)
                      .toLowerCase();
                  return nameAr.contains(lowerQuery) ||
                      nameEn.contains(lowerQuery) ||
                      descAr.contains(lowerQuery) ||
                      descEn.contains(lowerQuery);
                })
                .toList();
            if (filteredServices.isEmpty &&
                !categoryNameAr.contains(lowerQuery) &&
                !categoryNameEn.contains(lowerQuery)) {
              return null;
            }
            return {
              'category_ar': category['category_ar'],
              'category_en': category['category_en'],
              'services': filteredServices,
            };
          })
          .whereType<Map<String, dynamic>>()
          .toList();
    });
  }

  IconData _categoryIcon(String categoryName) {
    if (categoryName.contains('سجل') || categoryName.contains('Civil')) {
      return Icons.badge;
    }
    if (categoryName.contains('جواز') || categoryName.contains('Passport')) {
      return Icons.travel_explore;
    }
    if (categoryName.contains('عقاري') ||
        categoryName.contains('Real Estate')) {
      return Icons.apartment;
    }
    if (categoryName.contains('تعليم') || categoryName.contains('Education')) {
      return Icons.school;
    }
    if (categoryName.contains('اتصالات') || categoryName.contains('Telecom')) {
      return Icons.phonelink;
    }
    return Icons.article;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final lang = widget.lang;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Directionality(
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Text(
                AppStrings.get('servicesPageTitle', lang),
                style: GoogleFonts.tajawal(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ),
            // Search Bar
            _buildSearchBar(isDark, lang),
            // Content
            _isLoading
                ? _buildLoadingState(isDark)
                : _filteredCategories.isEmpty
                    ? _buildEmptyState(isDark, lang)
                    : FadeTransition(
                        opacity: _fadeAnimation,
                        child: _buildExpandableList(isDark, lang),
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, String lang) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.emeraldShadowLight.withValues(alpha: 0.8)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
          width: 1.5,
        ),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterServices,
        style: GoogleFonts.tajawal(
          color: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: AppStrings.get('searchServices', lang),
          hintStyle: GoogleFonts.tajawal(
            color: isDark
                ? AppColors.darkTextSecondary.withValues(alpha: 0.7)
                : AppColors.lightTextSecondary.withValues(alpha: 0.7),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isDark ? AppColors.goldenWheat : AppColors.forest,
            size: 22,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    _filterServices('');
                  },
                  child: Icon(
                    Icons.close_rounded,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildExpandableList(bool isDark, String lang) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _filteredCategories.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final category = _filteredCategories[index];
          final services = category['services'] as List<dynamic>;
          final categoryName = lang == 'ar'
              ? category['category_ar'] as String
              : category['category_en'] as String;

          return _buildCategoryExpansionTile(
            category,
            services,
            categoryName,
            isDark,
            lang,
          );
        },
      ),
    );
  }

  Widget _buildCategoryExpansionTile(
    Map<String, dynamic> category,
    List<dynamic> services,
    String categoryName,
    bool isDark,
    String lang,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBg : AppColors.lightCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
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
      child: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          collapsedBackgroundColor: Colors.transparent,
          backgroundColor: Colors.transparent,
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [AppColors.emeraldShadowLight, AppColors.emeraldShadow]
                    : [AppColors.forest, AppColors.forestDark],
              ),
            ),
            child: Icon(
              _categoryIcon(categoryName),
              color: isDark ? AppColors.goldenWheat : Colors.white,
              size: 22,
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                categoryName,
                style: GoogleFonts.tajawal(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '${services.length} ${AppStrings.get('servicesCount', lang)}',
                style: GoogleFonts.tajawal(
                  fontSize: 12,
                  color: isDark ? AppColors.goldenWheat : AppColors.forest,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          trailing: Icon(
            Icons.expand_more_rounded,
            color: isDark ? AppColors.goldenWheat : AppColors.forest,
            size: 24,
          ),
          children: [
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: services
                  .asMap()
                  .entries
                  .map((entry) {
                    final serviceIndex = entry.key;
                    final service = entry.value as Map<String, dynamic>;
                    return ServiceCard(
                      service: service,
                      lang: lang,
                      isDark: isDark,
                      index: serviceIndex,
                    );
                  })
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildEmptyState(bool isDark, String lang) {
    return SizedBox(
      height: 400,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                size: 50,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.get('noResults', lang),
                style: GoogleFonts.tajawal(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.lightTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.get('tryDifferentSearch', lang),
                textAlign: TextAlign.center,
                style: GoogleFonts.tajawal(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return SizedBox(
      height: 400,
      child: Center(
        child: CircularProgressIndicator(
          color: isDark ? AppColors.forestLight : AppColors.forest,
        ),
      ),
    );
  }
}
