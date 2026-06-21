import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class CheckoutSuccessPage extends StatefulWidget {
  final String? orderId;
  final String? expectedDeliveryDate;

  const CheckoutSuccessPage({
    super.key,
    this.orderId,
    this.expectedDeliveryDate,
  });

  @override
  State<CheckoutSuccessPage> createState() => _CheckoutSuccessPageState();
}

class _CheckoutSuccessPageState extends State<CheckoutSuccessPage>
    with TickerProviderStateMixin {
  late AnimationController _checkController;
  late Animation<double> _checkScaleAnimation;

  late AnimationController _contentController;
  late Animation<double> _contentFadeAnimation;
  late Animation<Offset> _cardSlideAnimation;

  late String _orderId;
  late String _expectedDeliveryDate;

  @override
  void initState() {
    super.initState();

    _orderId = widget.orderId ?? 'LS-2026-${(Random().nextInt(90000) + 10000)}';
    _expectedDeliveryDate = widget.expectedDeliveryDate ?? '3-5 Business Days';

    // Bouncy check scale animation
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _checkScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _checkController,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    // Content fade & card slide transitions
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _contentFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
      ),
    );
    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // Run animations sequentially
    _checkController.forward().then((_) {
      _contentController.forward();
    });
  }

  @override
  void dispose() {
    _checkController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF9F9FF);

    final surfaceColor = isDark
        ? const Color(0xFF1E293B)
        : Colors.white;

    final textPrimary = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF141B2B);

    final textSecondary = isDark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF464555);

    final outlineColor = isDark
        ? const Color(0xFF475569).withValues(alpha: 0.3)
        : const Color(0xFFC7C4D8).withValues(alpha: 0.2);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            children: [
              const Spacer(),

              // 1. Animated Bouncy Success Check Mark
              Center(
                child: ScaleTransition(
                  scale: _checkScaleAnimation,
                  child: Container(
                    width: 110.r,
                    height: 110.r,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.2),
                        width: 2.r,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 84.r,
                      height: 84.r,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 48.r,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 32.h),

              // 2. Fade in Header & Description
              FadeTransition(
                opacity: _contentFadeAnimation,
                child: Column(
                  children: [
                    Text(
                      'Order Confirmed!',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: textPrimary,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Your order has been placed successfully. Thank you for shopping with us!',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: textSecondary,
                        fontSize: 14.sp,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 36.h),

              // 3. Slide in Details Card
              SlideTransition(
                position: _cardSlideAnimation,
                child: FadeTransition(
                  opacity: _contentFadeAnimation,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.r),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: outlineColor, width: 1.r),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withValues(alpha: 0.2)
                              : const Color(0xFF3525CD).withValues(alpha: 0.03),
                          blurRadius: 20.r,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          label: 'Order ID',
                          value: _orderId,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          isBold: true,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          child: Divider(
                            height: 1.h,
                            thickness: 1.h,
                            color: outlineColor,
                          ),
                        ),
                        _buildInfoRow(
                          label: 'Estimated Delivery',
                          value: _expectedDeliveryDate,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          child: Divider(
                            height: 1.h,
                            thickness: 1.h,
                            color: outlineColor,
                          ),
                        ),
                        _buildInfoRow(
                          label: 'Delivery Method',
                          value: 'Standard Home Delivery',
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 2),

              // 4. Action Button
              FadeTransition(
                opacity: _contentFadeAnimation,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.home,
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 56.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Continue Shopping',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    required Color textPrimary,
    required Color textSecondary,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: textSecondary,
              fontSize: 14.sp,
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.bodyLarge.copyWith(
              color: textPrimary,
              fontSize: 14.sp,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
