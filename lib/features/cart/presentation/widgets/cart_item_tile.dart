import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../domain/entities/cart_item.dart';

class CartItemTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const CartItemTile({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF1E293B) : Colors.white;
    final imageSurface = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF1F3FF);
    final outline = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final primary = isDark ? AppColors.primaryLight : AppColors.primary;
    final secondaryText = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.textSecondaryLight;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: outline.withValues(alpha: isDark ? 0.9 : 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.05),
            blurRadius: 20.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 92.w,
            height: 92.w,
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: imageSurface,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: CachedNetworkImage(
              imageUrl: item.product.imageUrl,
              fit: BoxFit.contain,
              placeholder: (context, url) => Center(
                child: SizedBox(
                  width: 22.r,
                  height: 22.r,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primary,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Icon(
                Icons.image_not_supported_outlined,
                color: secondaryText,
                size: 30.r,
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 92.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText.titleLarge(
                              item.product.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                            SizedBox(height: 4.h),
                            AppText.labelMedium(
                              item.product.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              color: secondaryText,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      _IconActionButton(
                        icon: Icons.delete_outline_rounded,
                        color: AppColors.error,
                        backgroundColor: AppColors.error.withValues(
                          alpha: 0.08,
                        ),
                        onTap: onRemove,
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: AppText.headlineSmall(
                          '\$${item.product.price.toStringAsFixed(2)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          color: primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      _QuantityStepper(
                        quantity: item.quantity,
                        onIncrement: onIncrement,
                        onDecrement: onDecrement,
                        primary: primary,
                        surface: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFE9EDFF),
                        buttonSurface: surface,
                        textColor: theme.colorScheme.onSurface,
                        outline: outline,
                      ),
                    ],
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

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final Color primary;
  final Color surface;
  final Color buttonSurface;
  final Color textColor;
  final Color outline;

  const _QuantityStepper({
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.primary,
    required this.surface,
    required this.buttonSurface,
    required this.textColor,
    required this.outline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: outline.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _IconActionButton(
            icon: Icons.remove_rounded,
            color: quantity <= 1 ? textColor.withValues(alpha: 0.35) : primary,
            backgroundColor: buttonSurface,
            onTap: quantity <= 1 ? null : onDecrement,
          ),
          SizedBox(
            width: 34.w,
            child: AppText.titleMedium(
              '$quantity',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          _IconActionButton(
            icon: Icons.add_rounded,
            color: primary,
            backgroundColor: buttonSurface,
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _IconActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final VoidCallback? onTap;

  const _IconActionButton({
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: SizedBox(
          width: 34.r,
          height: 34.r,
          child: Icon(icon, color: color, size: 20.r),
        ),
      ),
    );
  }
}
