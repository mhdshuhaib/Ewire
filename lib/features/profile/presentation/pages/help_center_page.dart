import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/app_text_field.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  static const String _whatsappNumber = '919809781704';
  static const String _phoneNumber = '+919809781704';
  static const String _emailAddress = 'support@luxeshop.com';

  static const String _whatsappSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 448 512" fill="currentColor">
  <path d="M380.9 97.1C339 55.1 283.2 32 223.9 32c-122.4 0-222 99.6-222 222 0 39.1 10.2 77.3 29.6 111L0 480l117.7-30.9c32.4 17.7 68.9 27 106.1 27h.1c122.3 0 224.1-99.6 224.1-222 0-59.3-25.2-115-67.1-157zm-157 341.6c-33.2 0-65.7-8.9-94-25.7l-6.7-4-69.8 18.3L72 359.2l-4.4-7c-18.5-29.4-28.2-63.3-28.2-98.2 0-101.7 82.8-184.5 184.6-184.5 49.3 0 95.6 19.2 130.4 54.1 34.8 34.9 56.2 81.2 56.1 130.5 0 101.8-84.9 184.6-186.6 184.6zm101.2-138.2c-5.5-2.8-32.8-16.2-37.9-18-5.1-1.9-8.8-2.8-12.5 2.8-3.7 5.6-14.3 18-17.6 21.8-3.2 3.7-6.5 4.2-12 1.4-32.6-16.3-54-29.1-75.5-66-5.7-9.8 5.7-9.1 16.3-30.3 1.8-3.7.9-6.9-.5-9.7-1.4-2.8-12.5-30.1-17.1-41.2-4.5-10.8-9.1-9.3-12.5-9.5-3.2-.2-6.9-.2-10.6-.2-3.7 0-9.7 1.4-14.8 6.9-5.1 5.6-19.4 19-19.4 46.3 0 27.3 19.9 53.7 22.6 57.4 2.8 3.7 39.1 59.7 94.8 83.8 35.2 15.2 49 16.5 66.6 13.9 10.7-1.6 32.8-13.4 37.4-26.4 4.6-13 4.6-24.1 3.2-26.4-1.3-2.5-5-3.9-10.5-6.6z"/>
</svg>
''';

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _launchAction(
    BuildContext context,
    String urlString,
    String fallbackMessage,
  ) async {
    final Uri uri = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          AppSnackBar.show(
            context,
            title: 'Info',
            message: fallbackMessage,
            type: AppSnackBarType.warning,
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.show(
          context,
          title: 'Info',
          message: fallbackMessage,
          type: AppSnackBarType.warning,
        );
      }
    }
  }

  void _submitMessage() {
    if (_formKey.currentState!.validate()) {
      AppSnackBar.show(
        context,
        title: 'Message Sent',
        message:
            'Your inquiry has been submitted. We will get back to you shortly.',
        type: AppSnackBarType.success,
      );
      _formKey.currentState!.reset();
      _subjectController.clear();
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
          icon: Icon(Icons.arrow_back_ios_new, size: 20.r, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Help Center',
          style: AppTextStyles.headlineMedium.copyWith(
            color: textPrimary,
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How can we help you?',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: textPrimary,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Choose a channel to connect with us instantly or send us a message below.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: textSecondary,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 24.h),

                      // Quick contact options grid/row
                      Row(
                        children: [
                          _buildContactCard(
                            context: context,
                            title: 'Call Us',
                            subtitle: 'Quick support',
                            icon: Icon(
                              Icons.phone_outlined,
                              color: primaryColor,
                              size: 24.r,
                            ),
                            surfaceColor: surfaceColor,
                            primaryColor: primaryColor,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            outlineColor: outlineColor,
                            onTap: () => _launchAction(
                              context,
                              'tel:$_phoneNumber',
                              'Could not open dialer. Support number is $_phoneNumber',
                            ),
                          ),
                          SizedBox(width: 12.w),
                          _buildContactCard(
                            context: context,
                            title: 'WhatsApp',
                            subtitle: 'Direct chat',
                            icon: SvgPicture.string(
                              _whatsappSvg,
                              colorFilter: ColorFilter.mode(
                                primaryColor,
                                BlendMode.srcIn,
                              ),
                              width: 24.r,
                              height: 24.r,
                            ),
                            surfaceColor: surfaceColor,
                            primaryColor: primaryColor,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            outlineColor: outlineColor,
                            onTap: () => _launchAction(
                              context,
                              'https://wa.me/$_whatsappNumber',
                              'Could not open WhatsApp. Send message to +$_whatsappNumber',
                            ),
                          ),
                          SizedBox(width: 12.w),
                          _buildContactCard(
                            context: context,
                            title: 'Email',
                            subtitle: 'Write to us',
                            icon: Icon(
                              Icons.mail_outline_rounded,
                              color: primaryColor,
                              size: 24.r,
                            ),
                            surfaceColor: surfaceColor,
                            primaryColor: primaryColor,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            outlineColor: outlineColor,
                            onTap: () => _launchAction(
                              context,
                              'mailto:$_emailAddress?subject=LuxeShop%20Support%20Request',
                              'Could not open email client. Email us at $_emailAddress',
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 32.h),
                      Text(
                        'Send us a Message',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: textPrimary,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Form Fields
                      _buildTextField(
                        controller: _subjectController,
                        label: 'Subject',
                        hint: 'e.g., Delivery Issue',
                        isDark: isDark,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a subject';
                          }
                          if (value.trim().length > 50) {
                            return 'Subject must be under 50 characters';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20.h),
                      _buildTextField(
                        controller: _messageController,
                        label: 'Message',
                        hint: 'Describe your issue or query here...',
                        isDark: isDark,
                        maxLines: 5,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your message';
                          }
                          if (value.trim().length < 10) {
                            return 'Message must be at least 10 characters';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _buildSubmitButtonArea(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required Widget icon,
    required Color surfaceColor,
    required Color primaryColor,
    required Color textPrimary,
    required Color textSecondary,
    required Color outlineColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: outlineColor, width: 1.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48.r,
                  height: 48.r,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: icon,
                ),
                SizedBox(height: 12.h),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: textSecondary,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool isDark,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return AppTextField(
      controller: controller,
      label: label,
      hint: hint,
      isDark: isDark,
      maxLines: maxLines,
      validator: validator,
    );
  }

  Widget _buildSubmitButtonArea(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF9F9FF),
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            width: 1.r,
          ),
        ),
      ),
      child: ElevatedButton(
        onPressed: _submitMessage,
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
          'Submit Message',
          style: AppTextStyles.labelLarge.copyWith(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
