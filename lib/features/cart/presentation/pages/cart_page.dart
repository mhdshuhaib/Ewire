import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../profile/presentation/providers/address_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item_tile.dart';

class CartPage extends StatelessWidget {
  final bool embeddedInShell;
  final VoidCallback? onBack;

  const CartPage({super.key, this.embeddedInShell = false, this.onBack});

  static const double _taxRate = 0.05;

  // Bottom nav visual height: 72.h pill + 24.h bottom margin = 96.h
  // We add the device safe-area bottom so the footer clears the nav on all devices.
  static double _navClearance(BuildContext context) {
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    return 96.h + safeBottom;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final colors = _CartColors.from(isDark);
        final subtotal = cartProvider.totalPrice;
        final tax = subtotal * _taxRate;
        final total = subtotal + tax;
        final checkoutFooter = cartProvider.isEmpty
            ? null
            : _CheckoutFooter(
                colors: colors,
                total: total,
                isEmbedded: embeddedInShell,
                onCheckout: () {
                  final addressProvider = context.read<AddressProvider>();
                  if (addressProvider.isEmpty) {
                    // Show warning toast first, then navigate to address page
                    AppSnackBar.show(
                      context,
                      title: 'No Delivery Address',
                      message: 'Please add a delivery address to continue.',
                      type: AppSnackBarType.warning,
                      duration: const Duration(seconds: 3),
                    );
                    Navigator.pushNamed(context, AppRoutes.savedAddresses);
                  } else {
                    Navigator.pushNamed(context, AppRoutes.checkoutProcessing);
                  }
                },
              );
        final content = SafeArea(
          bottom: !embeddedInShell,
          child: Column(
            children: [
              _CartHeader(
                colors: colors,
                count: cartProvider.itemCount,
                onBack: onBack,
                embeddedInShell: embeddedInShell,
              ),
              Expanded(
                child: RefreshIndicator(
                  color: colors.primary,
                  backgroundColor: colors.surface,
                  onRefresh: cartProvider.loadCart,
                  child: _CartBody(
                    cartProvider: cartProvider,
                    colors: colors,
                    tax: tax,
                    total: total,
                    // Reserve space so the last card isn't hidden behind the checkout footer
                    bottomPadding: embeddedInShell && checkoutFooter != null
                        ? _navClearance(context) + 80.h
                        : 0,
                  ),
                ),
              ),
            ],
          ),
        );

        if (embeddedInShell) {
          return ColoredBox(
            color: colors.background,
            child: Stack(
              children: [
                Positioned.fill(child: content),
                if (checkoutFooter != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: _navClearance(context),
                    child: checkoutFooter,
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: colors.background,
          body: content,
          bottomNavigationBar: checkoutFooter,
        );
      },
    );
  }
}

class _CartHeader extends StatelessWidget {
  final _CartColors colors;
  final int count;
  final VoidCallback? onBack;
  final bool embeddedInShell;

  const _CartHeader({
    required this.colors,
    required this.count,
    required this.onBack,
    required this.embeddedInShell,
  });

  @override
  Widget build(BuildContext context) {
    if (embeddedInShell) {
      return Container(
        width: double.infinity,
        height: 56.h,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        alignment: Alignment.centerLeft,
        color: colors.background,
        child: Text(
          'My Cart',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.headlineMedium.copyWith(
            color: colors.text,
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 12.h),
      decoration: BoxDecoration(
        color: colors.header,
        border: Border(
          bottom: BorderSide(color: colors.outline.withValues(alpha: 0.35)),
        ),
      ),
      child: Row(
        children: [
          _HeaderButton(
            colors: colors,
            onTap: onBack ?? () => Navigator.maybePop(context),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              'Cart',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.headlineLarge.copyWith(
                color: colors.text,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
                height: 1,
              ),
            ),
          ),
          _CartCountBadge(count: count, colors: colors),
        ],
      ),
    );
  }
}

class _CartCountBadge extends StatelessWidget {
  final int count;
  final _CartColors colors;

  const _CartCountBadge({required this.count, required this.colors});

  @override
  Widget build(BuildContext context) {
    final itemWord = count == 1 ? 'item' : 'items';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.primary.withValues(alpha: 0.18)),
      ),
      child: Text(
        '$count $itemWord',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.labelMedium.copyWith(
          color: colors.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _CartBody extends StatelessWidget {
  final CartProvider cartProvider;
  final _CartColors colors;
  final double tax;
  final double total;
  final double bottomPadding;

  const _CartBody({
    required this.cartProvider,
    required this.colors,
    required this.tax,
    required this.total,
    required this.bottomPadding,
  });

  @override
  Widget build(BuildContext context) {
    if (cartProvider.isLoading && cartProvider.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 260.h),
          Center(child: CircularProgressIndicator(color: colors.primary)),
        ],
      );
    }

    if (cartProvider.error != null && cartProvider.items.isEmpty) {
      return _ErrorState(
        colors: colors,
        message: cartProvider.error!,
        onRetry: cartProvider.loadCart,
      );
    }

    if (cartProvider.isEmpty) {
      return _EmptyState(colors: colors);
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 24.h + bottomPadding),
      itemCount: cartProvider.items.length + 1,
      separatorBuilder: (_, index) => SizedBox(height: 14.h),
      itemBuilder: (context, index) {
        if (index == cartProvider.items.length) {
          return _OrderSummary(
            colors: colors,
            subtotal: cartProvider.totalPrice,
            tax: tax,
            total: total,
          );
        }

        final item = cartProvider.items[index];
        return CartItemTile(
          item: item,
          onIncrement: () => cartProvider.increment(item.product.id),
          onDecrement: () => cartProvider.decrement(item.product.id),
          onRemove: () async {
            AppSnackBar.hide(context);
            await cartProvider.removeProduct(item.product.id);
            if (!context.mounted) return;
            AppSnackBar.show(
              context,
              title: 'Removed from cart',
              message: item.product.title,
              type: AppSnackBarType.success,
              bottomMargin: 112,
            );
          },
        );
      },
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final _CartColors colors;
  final double subtotal;
  final double tax;
  final double total;

  const _OrderSummary({
    required this.colors,
    required this.subtotal,
    required this.tax,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 6.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: colors.outline.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: colors.isDark ? 0.18 : 0.04),
            blurRadius: 18.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: AppTextStyles.headlineSmall.copyWith(
              color: colors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 18.h),
          _SummaryRow(colors: colors, label: 'Subtotal', amount: subtotal),
          SizedBox(height: 12.h),
          _SummaryRow(colors: colors, label: 'Tax (5%)', amount: tax),
          SizedBox(height: 12.h),
          _SummaryRow(
            colors: colors,
            label: 'Shipping Fee',
            value: 'Free',
            valueColor: colors.primary,
            isStrong: true,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 18.h),
            child: Divider(
              height: 1,
              thickness: 1,
              color: colors.outline.withValues(alpha: 0.35),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Total Price',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 170.w),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: _AnimatedMoneyText(
                      amount: total,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.displayMedium.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final _CartColors colors;
  final String label;
  final String? value;
  final double? amount;
  final Color? valueColor;
  final bool isStrong;

  const _SummaryRow({
    required this.colors,
    required this.label,
    this.value,
    this.amount,
    this.valueColor,
    this.isStrong = false,
  }) : assert(value != null || amount != null);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyLarge.copyWith(color: colors.mutedText),
          ),
        ),
        if (amount != null)
          _AnimatedMoneyText(
            amount: amount!,
            style: AppTextStyles.bodyLarge.copyWith(
              color: valueColor ?? colors.text,
              fontWeight: isStrong ? FontWeight.w800 : FontWeight.w500,
            ),
          )
        else
          Text(
            value!,
            style: AppTextStyles.bodyLarge.copyWith(
              color: valueColor ?? colors.text,
              fontWeight: isStrong ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
      ],
    );
  }
}

class _AnimatedMoneyText extends StatelessWidget {
  final double amount;
  final TextStyle style;
  final TextAlign textAlign;

  const _AnimatedMoneyText({
    required this.amount,
    required this.style,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: amount),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Text(
          '\$${value.toStringAsFixed(2)}',
          textAlign: textAlign,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );
      },
    );
  }
}

class _CheckoutFooter extends StatelessWidget {
  final _CartColors colors;
  final double total;
  final VoidCallback onCheckout;
  final bool isEmbedded;

  const _CheckoutFooter({
    required this.colors,
    required this.total,
    required this.onCheckout,
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 14.h),
      decoration: BoxDecoration(
        color: colors.footer,
        borderRadius: isEmbedded
            ? BorderRadius.vertical(top: Radius.circular(22.r))
            : BorderRadius.zero,
        border: Border(
          top: BorderSide(color: colors.outline.withValues(alpha: 0.45)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: colors.isDark ? 0.28 : 0.10),
            blurRadius: 28.r,
            offset: Offset(0, -10.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: colors.mutedText,
                    letterSpacing: 0,
                  ),
                ),
                SizedBox(height: 2.h),
                _AnimatedMoneyText(
                  amount: total,
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 52.h,
              child: ElevatedButton.icon(
                onPressed: onCheckout,
                icon: Icon(Icons.arrow_forward_rounded, size: 20.r),
                label: const Text('Proceed to Checkout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  textStyle: AppTextStyles.titleMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (isEmbedded) return container;

    return SafeArea(top: false, child: container);
  }
}

class _EmptyState extends StatelessWidget {
  final _CartColors colors;

  const _EmptyState({required this.colors});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Your Cart is Empty',
            subtitle: "Looks like you haven't added anything to your cart yet.",
            isDark: colors.isDark,
          ),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final _CartColors colors;
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.colors,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(28.w, 120.h, 28.w, 32.h),
      children: [
        Icon(Icons.error_outline_rounded, color: AppColors.error, size: 58.r),
        SizedBox(height: 18.h),
        Text(
          'Unable to load cart',
          textAlign: TextAlign.center,
          style: AppTextStyles.headlineSmall.copyWith(
            color: colors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium.copyWith(color: colors.mutedText),
        ),
        SizedBox(height: 22.h),
        Center(
          child: OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.primary,
              side: BorderSide(color: colors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final _CartColors colors;
  final VoidCallback onTap;

  const _HeaderButton({required this.colors, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back_ios_new, size: 20.r, color: colors.text),
      onPressed: onTap,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
    );
  }
}

class _CartColors {
  final bool isDark;
  final Color background;
  final Color header;
  final Color footer;
  final Color surface;
  final Color primary;
  final Color text;
  final Color mutedText;
  final Color outline;

  const _CartColors({
    required this.isDark,
    required this.background,
    required this.header,
    required this.footer,
    required this.surface,
    required this.primary,
    required this.text,
    required this.mutedText,
    required this.outline,
  });

  factory _CartColors.from(bool isDark) {
    if (isDark) {
      return const _CartColors(
        isDark: true,
        background: Color(0xFF0F172A),
        header: Color(0xCC0F172A),
        footer: Color(0xEE0F172A),
        surface: Color(0xFF1E293B),
        primary: AppColors.primaryLight,
        text: Color(0xFFF8FAFC),
        mutedText: Color(0xFF94A3B8),
        outline: Color(0xFF334155),
      );
    }

    return const _CartColors(
      isDark: false,
      background: Color(0xFFF9F9FF),
      header: Color(0xFFF9F9FF),
      footer: Color(0xEEFFFFFF),
      surface: Colors.white,
      primary: AppColors.primary,
      text: AppColors.textPrimaryLight,
      mutedText: AppColors.textSecondaryLight,
      outline: Color(0xFFC7C4D8),
    );
  }
}
