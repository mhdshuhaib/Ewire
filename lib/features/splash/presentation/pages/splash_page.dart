import 'dart:async';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/routes/app_routes.dart';

/// Premium Splash Screen matching the SwiftShop Flutter UI Kit.
/// Fully supports both Light and Dark mode variations.
/// Uses ScreenUtil for full device responsiveness.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: const Interval(0.0, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _fadeController.forward();
    _navigationTimer = Timer(AppConstants.splashDuration, _navigate);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  /// Checks if user is already logged in and routes accordingly.
  void _navigate() {
    if (!mounted) return;
    final isLoggedIn = FirebaseAuth.instance.currentUser != null;
    Navigator.pushReplacementNamed(
      context,
      isLoggedIn ? AppRoutes.home : AppRoutes.login,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final safeInsets = MediaQuery.of(context).viewPadding;

    final Color primaryBrandColor = AppColors.primaryLight;
    final Color bgGradientStart = isDark
        ? const Color(0xFF1F2937)
        : Colors.white;
    final Color bgGradientEnd = isDark
        ? const Color(0xFF0B0F19)
        : const Color(0xFFF1F3FF);
    final Color logoCardColor = isDark ? const Color(0xFF1F2937) : Colors.white;
    final Color outerBorderColor = primaryBrandColor.withValues(alpha: 0.05);

    // Responsive icon container size — 24% of design width, max 96.
    final double iconContainerSize = 96.w.clamp(0.0, 96.0);

    return Scaffold(
      body: Stack(
        children: [
          // 1. Ambient Background Radial Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [bgGradientStart, bgGradientEnd],
                ),
              ),
            ),
          ),

          // 2. Top-right glow
          Positioned(
            top: -0.1.sh,
            right: -0.1.sw,
            width: 0.6.sw,
            height: 0.6.sw,
            child: Container(
              key: const ValueKey('top-right-glow'),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryBrandColor.withValues(
                  alpha: isDark ? 0.06 : 0.04,
                ),
              ),
            ),
          ),

          // 3. Bottom-left glow
          Positioned(
            bottom: -0.1.sh,
            left: -0.1.sw,
            width: 0.5.sw,
            height: 0.5.sw,
            child: Container(
              key: const ValueKey('bottom-left-glow'),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(
                  alpha: isDark ? 0.08 : 0.06,
                ),
              ),
            ),
          ),

          // 4. Minimalist outer border
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: outerBorderColor, width: 1.0),
                  borderRadius: BorderRadius.circular(32.r),
                ),
              ),
            ),
          ),

          // 5. Central brand identity
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo card
                      Container(
                        width: iconContainerSize,
                        height: iconContainerSize,
                        decoration: BoxDecoration(
                          color: logoCardColor,
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: [
                            BoxShadow(
                              color: primaryBrandColor.withValues(
                                alpha: isDark ? 0.2 : 0.08,
                              ),
                              blurRadius: 32,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Icons.diamond_outlined,
                            size: iconContainerSize * 0.5,
                            color: primaryBrandColor,
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // Brand title
                      Text(
                        'LUXE SHOP',
                        style: AppTextStyles.displayLarge.copyWith(
                          fontFamily: 'Be Vietnam Pro',
                          fontWeight: FontWeight.w700,
                          color: primaryBrandColor,
                          letterSpacing: 2.0,
                        ),
                      ),
                      SizedBox(height: 8.h),

                      // Tagline
                      Text(
                        'CURATED ELEGANCE',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 6.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 6. Footer loading indicator
          Positioned(
            bottom: safeInsets.bottom + 40.h,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  BouncingDotsIndicator(color: primaryBrandColor),
                  SizedBox(height: 16.h),
                  Text(
                    'ESTABLISHED 2026',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 4.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom bouncing three-dots indicator.
class BouncingDotsIndicator extends StatefulWidget {
  final Color color;
  const BouncingDotsIndicator({super.key, required this.color});

  @override
  State<BouncingDotsIndicator> createState() => _BouncingDotsIndicatorState();
}

class _BouncingDotsIndicatorState extends State<BouncingDotsIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double delay = index * 0.15;
            double progress = _controller.value - delay;
            if (progress < 0.0) progress += 1.0;
            double translationY = 0.0;
            if (progress <= 0.5) {
              translationY = -8.h * math.sin(progress * 2.0 * math.pi);
            }
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Transform.translate(
                offset: Offset(0, translationY),
                child: Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
