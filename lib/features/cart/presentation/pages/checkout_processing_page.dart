import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_text_styles.dart';
import 'dart:math';
import '../providers/cart_provider.dart';
import '../../../profile/data/models/order_model.dart';
import '../../../profile/presentation/providers/order_provider.dart';
import 'checkout_success_page.dart';

class CheckoutProcessingPage extends StatefulWidget {
  const CheckoutProcessingPage({super.key});

  @override
  State<CheckoutProcessingPage> createState() => _CheckoutProcessingPageState();
}

class _CheckoutProcessingPageState extends State<CheckoutProcessingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  String _statusText = 'Validating your items...';
  Timer? _statusTimer;
  Timer? _doneTimer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Cycle through status messages
    _statusTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _statusText = 'Authorizing secure transaction...';
        });
      }
    });

    // Complete the checkout
    _doneTimer = Timer(const Duration(milliseconds: 2000), () async {
      if (mounted) {
        final cartProvider = context.read<CartProvider>();
        final itemCount = cartProvider.itemCount;
        final subtotal = cartProvider.totalPrice;
        final totalPrice = subtotal + (subtotal * 0.05); // includes 5% tax

        final random = Random();
        final suffix = random.nextInt(90000) + 10000;
        final orderId = 'LS-2026-$suffix';

        final deliveryDate = DateTime.now().add(const Duration(days: 4));
        final months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        final weekdays = [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ];
        final formattedDate =
            '${weekdays[deliveryDate.weekday - 1]}, ${months[deliveryDate.month - 1]} ${deliveryDate.day}';

        final order = OrderModel(
          orderNumber: orderId,
          itemCount: itemCount,
          totalPrice: totalPrice,
          expectedDeliveryDate: formattedDate,
        );

        // Save order to local storage (Hive)
        await context.read<OrderProvider>().addOrder(order);

        // Clear the cart
        await cartProvider.clearCart();

        if (mounted) {
          // Custom premium fade-out/fade-in route replacement passing order ID
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  CheckoutSuccessPage(
                    orderId: orderId,
                    expectedDeliveryDate: formattedDate,
                  ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
              transitionDuration: const Duration(milliseconds: 600),
            ),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _statusTimer?.cancel();
    _doneTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF9F9FF);

    final textPrimary = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF141B2B);

    final textSecondary = isDark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF464555);

    final primaryColor = isDark
        ? const Color(0xFF4F46E5)
        : const Color(0xFF3525CD);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 40.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _pulseAnimation,
                child: Container(
                  width: 100.r,
                  height: 100.r,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 54.r,
                    height: 54.r,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                      strokeWidth: 4.r,
                      backgroundColor: primaryColor.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 36.h),
              Text(
                'Securing Order',
                style: AppTextStyles.headlineLarge.copyWith(
                  color: textPrimary,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 12.h),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.2),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  _statusText,
                  key: ValueKey<String>(_statusText),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: textSecondary,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
