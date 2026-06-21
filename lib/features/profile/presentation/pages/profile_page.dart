import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/providers/service_locator.dart';
import '../../../profile/presentation/providers/address_provider.dart';
import '../../../settings/presentation/providers/theme_provider.dart';
import '../../../products/presentation/providers/wishlist_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/order_provider.dart';

/// Premium user profile page matching the Stitch design specifications (light/dark theme).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationSetting();
  }

  Future<void> _loadNotificationSetting() async {
    try {
      if (sl.isRegistered<PreferencesStorage>()) {
        final prefs = sl<PreferencesStorage>();
        final enabled = await prefs.getBool('notifications_enabled') ?? true;
        if (!mounted) return;
        setState(() {
          _notificationsEnabled = enabled;
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleNotifications(bool value) async {
    try {
      if (sl.isRegistered<PreferencesStorage>()) {
        final prefs = sl<PreferencesStorage>();
        await prefs.setBool('notifications_enabled', value);
      }
    } catch (_) {}
    setState(() {
      _notificationsEnabled = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Stitch background colors: dark is #0F172A, light is #F9F9FF
    final backgroundColor = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF9F9FF);

    // Stitch surface/card container colors: dark is #1E293B, light is #FFFFFF
    final surfaceColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    // Stitch primary brand color: dark uses #4F46E5, light uses #3525CD
    final primaryColor = isDark
        ? const Color(0xFF4F46E5)
        : const Color(0xFF3525CD);

    // Text colors
    final textPrimary = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF141B2B);
    final textSecondary = isDark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF464555);

    // Borders & outlines
    final outlineColor = isDark
        ? const Color(0xFF475569).withValues(alpha: 0.3)
        : const Color(0xFFC7C4D8).withValues(alpha: 0.2);

    final errorColor = isDark
        ? const Color(0xFFEF4444)
        : const Color(0xFFBA1A1A);
    final errorContainerColor = isDark
        ? const Color(0xFF450A0A)
        : const Color(0xFFFFDAD6);

    // Dynamic user details from Firebase Auth (or fallbacks)
    User? currentUser;
    try {
      if (Firebase.apps.isNotEmpty) {
        currentUser = FirebaseAuth.instance.currentUser;
      }
    } catch (_) {
      // Firebase core is not initialized in widget test environment
    }
    final userName = currentUser?.displayName ?? 'Alex Smith';
    final userEmail = currentUser?.email ?? 'alex.smith@luxemail.com';

    final photoUrl = currentUser?.photoURL;
    final avatarBorderColor = isDark
        ? const Color(
            0xFF222562,
          ) // Solid opaque color matching opacity mix to prevent background color bleed
        : const Color(0xFFE2DFFF);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. User Identity Section (with extra top padding since top app bar is removed)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 32.h, bottom: 24.h),
                child: Column(
                  children: [
                    Container(
                      width: 96.r,
                      height: 96.r,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32.r),
                        border: Border.all(
                          color: avatarBorderColor,
                          width: 4.r,
                        ),
                        boxShadow: [
                          if (!isDark)
                            BoxShadow(
                              color: const Color(
                                0xFF3525CD,
                              ).withValues(alpha: 0.08),
                              blurRadius: 24.r,
                              offset: const Offset(0, 8),
                            ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: photoUrl != null && photoUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: photoUrl,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) =>
                                  _buildInitialAvatar(currentUser, isDark),
                            )
                          : _buildInitialAvatar(currentUser, isDark),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      userName,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: textPrimary,
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      userEmail,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: textSecondary,
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Menu List Items
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 120.h),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildSectionHeader('Account & Details', isDark),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.shopping_bag_outlined,
                    title: 'My Orders',
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    primaryColor: primaryColor,
                    textPrimary: textPrimary,
                    outlineColor: outlineColor,
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.myOrders);
                    },
                  ),
                  SizedBox(height: 8.h),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.location_on_outlined,
                    title: 'Saved Addresses',
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    primaryColor: primaryColor,
                    textPrimary: textPrimary,
                    outlineColor: outlineColor,
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.savedAddresses);
                    },
                  ),
                  SizedBox(height: 16.h),
                  _buildSectionHeader('Preferences', isDark),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    primaryColor: primaryColor,
                    textPrimary: textPrimary,
                    outlineColor: outlineColor,
                    trailing: Switch.adaptive(
                      value: _notificationsEnabled,
                      activeThumbColor: primaryColor,
                      onChanged: (val) {
                        _toggleNotifications(val);
                      },
                    ),
                    onTap: () {
                      _toggleNotifications(!_notificationsEnabled);
                    },
                  ),
                  SizedBox(height: 8.h),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    primaryColor: primaryColor,
                    textPrimary: textPrimary,
                    outlineColor: outlineColor,
                    trailing: Switch.adaptive(
                      value: isDark,
                      activeThumbColor: primaryColor,
                      onChanged: (_) {
                        themeProvider.setThemeMode(
                          isDark ? ThemeMode.light : ThemeMode.dark,
                        );
                      },
                    ),
                    onTap: () {
                      themeProvider.setThemeMode(
                        isDark ? ThemeMode.light : ThemeMode.dark,
                      );
                    },
                  ),
                  SizedBox(height: 16.h),
                  _buildSectionHeader('Support & Legal', isDark),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.help_outline_rounded,
                    title: 'Help Center',
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    primaryColor: primaryColor,
                    textPrimary: textPrimary,
                    outlineColor: outlineColor,
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.helpCenter);
                    },
                  ),
                  SizedBox(height: 8.h),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    primaryColor: primaryColor,
                    textPrimary: textPrimary,
                    outlineColor: outlineColor,
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.privacyPolicy);
                    },
                  ),
                  SizedBox(height: 8.h),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.info_outline_rounded,
                    title: 'About Luxe Shop',
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    primaryColor: primaryColor,
                    textPrimary: textPrimary,
                    outlineColor: outlineColor,
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.about);
                    },
                  ),
                  SizedBox(height: 24.h),
                  _buildLogoutItem(
                    context: context,
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    errorColor: errorColor,
                    errorContainerColor: errorContainerColor,
                  ),
                  SizedBox(height: 24.h),
                  Center(
                    child: Text(
                      'Luxe Shop v2.4.0',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: isDark
                            ? const Color(0xFF475569)
                            : const Color(0xFFC7C4D8),
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, top: 12.h, bottom: 8.h),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: isDark ? const Color(0xFF64748B) : const Color(0xFF777587),
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isDark,
    required Color surfaceColor,
    required Color primaryColor,
    required Color textPrimary,
    required Color outlineColor,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Container(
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
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: primaryColor, size: 22.r),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: textPrimary,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    color: isDark
                        ? const Color(0xFF475569)
                        : const Color(0xFF777587),
                    size: 20.r,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutItem({
    required BuildContext context,
    required bool isDark,
    required Color surfaceColor,
    required Color errorColor,
    required Color errorContainerColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark
              ? const Color(0xFF450A0A).withValues(alpha: 0.3)
              : const Color(0xFFFFDAD6).withValues(alpha: 0.5),
          width: 1.r,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: GestureDetector(
        onTap: () => _showLogoutDialog(context),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: errorContainerColor.withValues(
                    alpha: isDark ? 0.4 : 0.6,
                  ),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.logout_rounded,
                  color: errorColor,
                  size: 22.r,
                ),
              ),
              SizedBox(width: 16.w),
              Text(
                'Logout',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: errorColor,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'Confirm Logout',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF141B2B),
            ),
          ),
          content: Text(
            'Are you sure you want to log out of Luxe Shop? This will clear your shopping cart, wishlist, and order history.',
            style: TextStyle(
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF464555),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark ? const Color(0xFF94A3B8) : Colors.grey,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context); // Close dialog
                try {
                  if (Firebase.apps.isNotEmpty) {
                    await FirebaseAuth.instance.signOut();
                  }
                } catch (_) {}
                if (context.mounted) {
                  try {
                    context.read<AddressProvider>().clearAddresses();
                  } catch (_) {}
                  try {
                    context.read<WishlistProvider>().clearWishlist();
                  } catch (_) {}
                  try {
                    context.read<CartProvider>().clearCart();
                  } catch (_) {}
                  try {
                    context.read<OrderProvider>().clearOrders();
                  } catch (_) {}
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                }
              },
              child: const Text(
                'Logout',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInitialAvatar(User? user, bool isDark) {
    final displayName = user?.displayName?.trim();
    final email = user?.email?.trim();
    final source = displayName != null && displayName.isNotEmpty
        ? displayName
        : email;

    final initial = (source == null || source.isEmpty)
        ? 'A'
        : source.characters.first.toUpperCase();

    final avatarBgColor = isDark
        ? AppColors.primaryDark
        : AppColors.primaryLight;

    return Container(
      color: avatarBgColor,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: 38.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
