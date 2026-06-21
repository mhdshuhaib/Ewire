import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/app_text.dart';

/// Premium empty-state widget used throughout the app.
///
/// Shows a circular backdrop with a single [icon], an optional rotated
/// red diagonal bar (when [showCross] is true), a [title] and a [subtitle].
/// Matches the exact design used in cart, wishlist, notifications, etc.
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showCross;
  final bool isDark;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.showCross = true,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Icon circle ──────────────────────────────────────────────
            Container(
              width: 120.r,
              height: 120.r,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B)
                    : AppColors.primary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.15)
                        : const Color(0xFF3525CD).withValues(alpha: 0.02),
                    blurRadius: 30.r,
                    spreadRadius: 5.r,
                  ),
                ],
              ),
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 52.r,
                      color: isDark
                          ? const Color(0xFF475569)
                          : const Color(0xFFC7C4D8),
                    ),
                    if (showCross)
                      Transform.rotate(
                        angle: -0.5,
                        child: Container(
                          width: 60.w,
                          height: 3.h,
                          color: isDark
                              ? const Color(0xFFEF4444).withValues(alpha: 0.5)
                              : AppColors.error.withValues(alpha: 0.5),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 32.h),

            // ── Title ─────────────────────────────────────────────────────
            AppText.headlineLarge(
              title,
              textAlign: TextAlign.center,
              color: isDark
                  ? const Color(0xFFF8FAFC)
                  : const Color(0xFF141B2B),
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
            ),
            SizedBox(height: 12.h),

            // ── Subtitle ──────────────────────────────────────────────────
            AppText.bodyMedium(
              subtitle,
              textAlign: TextAlign.center,
              color: isDark
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF464555),
              fontSize: 14.sp,
              height: 1.4,
            ),
          ],
        ),
      ),
    );
  }
}
