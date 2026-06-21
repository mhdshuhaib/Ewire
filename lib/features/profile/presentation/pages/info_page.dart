import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Structured section data for the [InfoPage].
class InfoSection {
  final String heading;
  final String body;
  final IconData? icon;

  const InfoSection({required this.heading, required this.body, this.icon});
}

/// A premium, responsive page for displaying informational content like
/// Privacy Policy or About Us, fully supporting dark/light themes.
class InfoPage extends StatelessWidget {
  final String title;
  final List<InfoSection> sections;

  const InfoPage({super.key, required this.title, required this.sections});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Stitch background colors
    final backgroundColor = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF9F9FF);
    final surfaceColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textPrimary = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF141B2B);
    final textSecondary = isDark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF464555);
    final primaryColor = isDark
        ? const Color(0xFF4F46E5)
        : const Color(0xFF3525CD);
    final outlineColor = isDark
        ? const Color(0xFF475569).withValues(alpha: 0.3)
        : const Color(0xFFC7C4D8).withValues(alpha: 0.2);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: textPrimary,
            size: 20.r,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: AppTextStyles.headlineMedium.copyWith(
            color: textPrimary,
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            children: [
              // Top branding banner or icon container
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24.r),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                        : [
                            Colors.white,
                            const Color(0xFFE9EDFF).withValues(alpha: 0.4),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: outlineColor, width: 1.r),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.15)
                          : const Color(0xFF3525CD).withValues(alpha: 0.02),
                      blurRadius: 20.r,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64.r,
                      height: 64.r,
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        title.toLowerCase().contains('privacy')
                            ? Icons.security_rounded
                            : Icons.info_outline_rounded,
                        color: primaryColor,
                        size: 32.r,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      title.toLowerCase().contains('privacy')
                          ? 'Your Security & Trust is Our Priority'
                          : 'Luxe Shop Premium Commerce',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: textPrimary,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      title.toLowerCase().contains('privacy')
                          ? 'Last updated: June 2026'
                          : 'Version 2.4.0',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),
              // List of sections
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sections.length,
                separatorBuilder: (context, index) => SizedBox(height: 16.h),
                itemBuilder: (context, index) {
                  final section = sections[index];
                  return Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: outlineColor, width: 1.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (section.icon != null) ...[
                              Icon(
                                section.icon,
                                color: primaryColor,
                                size: 20.r,
                              ),
                              SizedBox(width: 10.w),
                            ],
                            Expanded(
                              child: Text(
                                section.heading,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: textPrimary,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          section.body,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: textSecondary,
                            fontSize: 13.sp,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}
