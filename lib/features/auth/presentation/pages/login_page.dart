import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/routes/app_routes.dart';
import '../../data/firebase_auth_service.dart';

/// Redesigned Premium Login Screen.
/// Follows card-based glassmorphic aesthetic centered on screen,
/// inheriting the ambient background glows and minimalist outer border from SplashPage.
/// Uses ScreenUtil for full device responsiveness and leaves no awkward empty spaces.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _hasSubmitted = false;
  String? _authError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    setState(() => _hasSubmitted = true);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    await _runAuthAction(
      () => FirebaseAuthService.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      ),
    );
  }

  Future<void> _handleGoogleSignIn() async {
    await _runAuthAction(FirebaseAuthService.signInWithGoogle);
  }

  Future<void> _openSignUp() async {
    await Navigator.pushNamed(context, AppRoutes.signUp);
    if (!mounted) return;

    _emailController.clear();
    _passwordController.clear();
    setState(() {
      _hasSubmitted = false;
      _authError = null;
    });
  }

  void _clearAuthError() {
    if (_authError == null) return;
    setState(() => _authError = null);
  }

  Future<void> _runAuthAction(Future<void> Function() action) async {
    setState(() {
      _isLoading = true;
      _authError = null;
    });

    try {
      await action();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (error) {
      if (!mounted) return;
      setState(() => _authError = FirebaseAuthService.mapAuthError(error));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    final emailRegex = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    );

    if (email.isEmpty) {
      return 'Please enter your email';
    }
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value?.trim() ?? '';

    if (password.isEmpty) {
      return 'Please enter your password';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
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
    final Color cardBackground = isDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.9)
        : Colors.white.withValues(alpha: 0.95);
    final Color cardBorderColor = isDark
        ? const Color(0xFF334155).withValues(alpha: 0.4)
        : const Color(0xFFE2E8F0);
    final Color textSecondaryColor = isDark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF464555);
    final Color inputFillColor = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF8FAFC);
    final Color outlineVariantColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
    final Color iconColor = isDark
        ? const Color(0xFF64748B)
        : const Color(0xFF94A3B8);

    const String googleLogoSvg = '''
<svg viewBox="0 0 24 24" width="20" height="20">
  <path d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" fill="#4285F4"/>
  <path d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" fill="#34A853"/>
  <path d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l3.66-2.84z" fill="#FBBC05"/>
  <path d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" fill="#EA4335"/>
</svg>
''';

    return Scaffold(
      body: Stack(
        children: [
          // 1. Ambient Background Radial Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [bgGradientStart, bgGradientEnd],
                ),
              ),
            ),
          ),

          // 2. Top-right ambient glow
          Positioned(
            top: -0.1.sh,
            right: -0.1.sw,
            width: 0.6.sw,
            height: 0.6.sw,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryBrandColor.withValues(
                  alpha: isDark ? 0.08 : 0.05,
                ),
              ),
            ),
          ),

          // 3. Bottom-left ambient glow
          Positioned(
            bottom: -0.1.sh,
            left: -0.1.sw,
            width: 0.5.sw,
            height: 0.5.sw,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(
                  alpha: isDark ? 0.1 : 0.08,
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
                  border: Border.all(
                    color: primaryBrandColor.withValues(alpha: 0.05),
                    width: 1.0,
                  ),
                  borderRadius: BorderRadius.circular(32.r),
                ),
              ),
            ),
          ),

          // 5. Scrollable Content Layout
          SafeArea(
            minimum: EdgeInsets.only(bottom: safeInsets.bottom > 0 ? 8.h : 0),
            child: Center(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 32.h,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Elegant Branding Area
                      Column(
                        children: [
                          SizedBox(height: 16.h),
                          Text(
                            'LUXE SHOP',
                            style: AppTextStyles.displayMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: primaryBrandColor,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'CURATED ELEGANCE',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: textSecondaryColor.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w500,
                              letterSpacing: 4.0,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 32.h),

                      // Card-based form container
                      Container(
                        decoration: BoxDecoration(
                          color: cardBackground,
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(
                            color: cardBorderColor,
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.25 : 0.04,
                              ),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.w,
                            vertical: 32.h,
                          ),
                          child: Form(
                            key: _formKey,
                            autovalidateMode: _hasSubmitted
                                ? AutovalidateMode.onUserInteraction
                                : AutovalidateMode.disabled,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Welcome Back',
                                  style: AppTextStyles.headlineMedium.copyWith(
                                    color: theme.colorScheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Login to continue your premium shopping experience.',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: textSecondaryColor,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 28.h),

                                // Email Input
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(
                                        left: 4.w,
                                        bottom: 6.h,
                                      ),
                                      child: Text(
                                        'Email',
                                        style: AppTextStyles.labelMedium
                                            .copyWith(
                                              color: textSecondaryColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                    TextFormField(
                                      controller: _emailController,
                                      enabled: !_isLoading,
                                      onChanged: (_) => _clearAuthError(),
                                      keyboardType: TextInputType.emailAddress,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: theme.colorScheme.onSurface,
                                      ),
                                      decoration: InputDecoration(
                                        errorMaxLines: 2,
                                        hintText: 'Enter your email',
                                        hintStyle: AppTextStyles.bodyMedium
                                            .copyWith(color: iconColor),
                                        prefixIcon: Icon(
                                          Icons.alternate_email,
                                          color: iconColor,
                                          size: 20.r,
                                        ),
                                        filled: true,
                                        fillColor: inputFillColor,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12.r,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12.r,
                                          ),
                                          borderSide: BorderSide(
                                            color: primaryBrandColor,
                                            width: 1.5,
                                          ),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 16.h,
                                        ),
                                      ),
                                      validator: _validateEmail,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20.h),

                                // Password Input
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(
                                        left: 4.w,
                                        bottom: 6.h,
                                      ),
                                      child: Text(
                                        'Password',
                                        style: AppTextStyles.labelMedium
                                            .copyWith(
                                              color: textSecondaryColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                    TextFormField(
                                      controller: _passwordController,
                                      enabled: !_isLoading,
                                      onChanged: (_) => _clearAuthError(),
                                      obscureText: _obscurePassword,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: theme.colorScheme.onSurface,
                                      ),
                                      decoration: InputDecoration(
                                        errorMaxLines: 2,
                                        hintText: '••••••••',
                                        hintStyle: AppTextStyles.bodyMedium
                                            .copyWith(color: iconColor),
                                        prefixIcon: Icon(
                                          Icons.lock_outline,
                                          color: iconColor,
                                          size: 20.r,
                                        ),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                            color: iconColor,
                                            size: 20.r,
                                          ),
                                          onPressed: _isLoading
                                              ? null
                                              : () => setState(() {
                                                  _obscurePassword =
                                                      !_obscurePassword;
                                                }),
                                        ),
                                        filled: true,
                                        fillColor: inputFillColor,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12.r,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12.r,
                                          ),
                                          borderSide: BorderSide(
                                            color: primaryBrandColor,
                                            width: 1.5,
                                          ),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 16.h,
                                        ),
                                      ),
                                      validator: _validatePassword,
                                    ),
                                  ],
                                ),
                                if (_authError != null) ...[
                                  SizedBox(height: 16.h),
                                  Container(
                                    padding: EdgeInsets.all(12.r),
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: AppColors.error.withValues(
                                          alpha: 0.25,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      _authError!,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ],
                                SizedBox(height: 28.h),

                                // Sign In Button
                                ElevatedButton(
                                  onPressed: _isLoading ? null : _handleSignIn,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryBrandColor,
                                    foregroundColor: Colors.white,
                                    minimumSize: Size(double.infinity, 52.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: _isLoading
                                      ? SizedBox(
                                          height: 20.r,
                                          width: 20.r,
                                          child:
                                              const CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Sign In',
                                              style: AppTextStyles.bodyMedium
                                                  .copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                  ),
                                            ),
                                            SizedBox(width: 8.w),
                                            Icon(
                                              Icons.arrow_forward,
                                              size: 20.r,
                                            ),
                                          ],
                                        ),
                                ),
                                SizedBox(height: 24.h),

                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: outlineVariantColor,
                                        thickness: 1.0,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                      ),
                                      child: Text(
                                        'OR CONTINUE WITH',
                                        style: AppTextStyles.labelSmall
                                            .copyWith(
                                              color: iconColor,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 1.5,
                                            ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: outlineVariantColor,
                                        thickness: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 24.h),

                                OutlinedButton(
                                  onPressed: _isLoading
                                      ? null
                                      : _handleGoogleSignIn,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: inputFillColor,
                                    foregroundColor:
                                        theme.colorScheme.onSurface,
                                    side: BorderSide(
                                      color: outlineVariantColor,
                                      width: 1.0,
                                    ),
                                    minimumSize: Size(double.infinity, 52.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SvgPicture.string(
                                        googleLogoSvg,
                                        width: 20.r,
                                        height: 20.r,
                                      ),
                                      SizedBox(width: 12.w),
                                      Flexible(
                                        child: Text(
                                          'Continue with Google',
                                          style: AppTextStyles.bodyMedium
                                              .copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 32.h),

                      // Footer
                      Column(
                        children: [
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4.w,
                            children: [
                              Text(
                                "Don't have an account?",
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: textSecondaryColor,
                                ),
                              ),
                              GestureDetector(
                                onTap: _isLoading ? null : _openSignUp,
                                child: Text(
                                  'Sign Up',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: primaryBrandColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            '© 2026 LuxeCommerce. All rights reserved.',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: textSecondaryColor.withValues(alpha: 0.6),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
