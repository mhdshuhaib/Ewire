import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../domain/entities/product.dart';

/// Premium product card widget matching Stitch design (light/dark theme).
/// Supports both grid (vertical) and list (horizontal) layout configurations.
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;
  final bool isHorizontal;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
    required this.isFavorite,
    required this.onFavoritePressed,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cartProvider = context.watch<CartProvider>();
    final isInCart = cartProvider.containsProduct(product.id);

    // Stitch surface: light is white, dark is #1E293B
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    // Stitch outline-variant: light outline-variant/10, dark outline-variant/30 (#334155)
    final borderColor = isDark
        ? const Color(0xFF334155).withValues(alpha: 0.3)
        : const Color(0xFFC7C4D8).withValues(alpha: 0.2);

    // Stitch premium-shadow: light is indigo-tinted, dark is black-tinted
    final List<BoxShadow> shadows = [
      BoxShadow(
        color: isDark
            ? Colors.black.withValues(alpha: 0.25)
            : const Color(0xFF3525CD).withValues(alpha: 0.05),
        blurRadius: 20.r,
        offset: const Offset(0, 4),
      ),
    ];

    if (isHorizontal) {
      return _buildHorizontalCard(
        context,
        cardColor,
        borderColor,
        shadows,
        isInCart,
        isDark,
      );
    } else {
      return _buildVerticalCard(
        context,
        cardColor,
        borderColor,
        shadows,
        isInCart,
        isDark,
      );
    }
  }

  Widget _buildVerticalCard(
    BuildContext context,
    Color cardColor,
    Color borderColor,
    List<BoxShadow> shadows,
    bool isInCart,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24.r), // Stitch rounded-3xl
        border: Border.all(color: borderColor, width: 1.r),
        boxShadow: shadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.r),
        child: Padding(
          padding: EdgeInsets.all(10.r), // Stitch p-sm
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image container with favorite overlay
              AspectRatio(
                aspectRatio: 1.0,
                child: Stack(
                  children: [
                    // Image container
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(
                                0xFF334155,
                              ) // Stitch dark bg-[#334155]
                            : const Color(
                                0xFFF7F8FC,
                              ), // Stitch light bg-surface-container-lowest
                        borderRadius: BorderRadius.circular(
                          16.r,
                        ), // Stitch rounded-2xl
                      ),
                      padding: EdgeInsets.all(12.r),
                      child: CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: isDark
                              ? const Color(0xFF334155)
                              : AppColors.shimmerBase,
                          highlightColor: isDark
                              ? const Color(0xFF475569)
                              : AppColors.shimmerHighlight,
                          child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    // Favorite button at top-right
                    Positioned(
                      top: 8.r,
                      right: 8.r,
                      child: _FavoriteButton(
                        isFavorite: isFavorite,
                        onPressed: onFavoritePressed,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              // Category tag
              AppText.labelSmall(
                product.category.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                color: isDark ? AppColors.primaryLight : AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 10.sp,
              ),
              SizedBox(height: 4.h),
              // Title
              AppText.bodyMedium(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                color: isDark
                    ? const Color(0xFFF8FAFC)
                    : const Color(0xFF141B2B), // Stitch text colors
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
              SizedBox(height: 6.h),
              // Rating row
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    size: 16.r,
                    color: const Color(
                      0xFFFFB800,
                    ), // Stitch rating yellow color
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: AppText.labelSmall(
                      '${product.ratingRate.toStringAsFixed(1)} (${product.ratingCount})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF464555),
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Price and Add to Cart Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: AppText.price(
                      '\$${product.price.toStringAsFixed(2)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      color: isDark
                          ? AppColors.primaryLight
                          : AppColors.primary,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  _AddToCartButton(
                    isInCart: isInCart,
                    onPressed: () {
                      if (isInCart) {
                        Navigator.pushNamed(context, AppRoutes.cart);
                      } else {
                        onAddToCart();
                      }
                    },
                    isDark: isDark,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalCard(
    BuildContext context,
    Color cardColor,
    Color borderColor,
    List<BoxShadow> shadows,
    bool isInCart,
    bool isDark,
  ) {
    return Container(
      height: 140.h,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: borderColor, width: 1.r),
        boxShadow: shadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.r),
        child: Padding(
          padding: EdgeInsets.all(10.r),
          child: Row(
            children: [
              // Image Container with Favorite overlay
              SizedBox(
                width: 110.w,
                height: double.infinity,
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFF7F8FC),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      padding: EdgeInsets.all(10.r),
                      child: CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: isDark
                              ? const Color(0xFF334155)
                              : AppColors.shimmerBase,
                          highlightColor: isDark
                              ? const Color(0xFF475569)
                              : AppColors.shimmerHighlight,
                          child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6.r,
                      left: 6.r,
                      child: _FavoriteButton(
                        isFavorite: isFavorite,
                        onPressed: onFavoritePressed,
                        isDark: isDark,
                        size: 28.r,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              // Product details column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Category
                    Text(
                      product.category.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isDark
                            ? AppColors.primaryLight
                            : AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 9.sp,
                        letterSpacing: 1.0,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    // Title
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDark
                            ? const Color(0xFFF8FAFC)
                            : const Color(0xFF141B2B),
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    // Rating
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 14.r,
                          color: const Color(0xFFFFB800),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          '${product.ratingRate.toStringAsFixed(1)} (${product.ratingCount})',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF464555),
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    // Price + Add
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: AppTextStyles.price.copyWith(
                            color: isDark
                                ? AppColors.primaryLight
                                : AppColors.primary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        _AddToCartButton(
                          isInCart: isInCart,
                          onPressed: () {
                            if (isInCart) {
                              Navigator.pushNamed(context, AppRoutes.cart);
                            } else {
                              onAddToCart();
                            }
                          },
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular overlay favorite button with backdrop filter blur
class _FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onPressed;
  final bool isDark;
  final double? size;

  const _FavoriteButton({
    required this.isFavorite,
    required this.onPressed,
    required this.isDark,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final double buttonSize = size ?? 32.r;
    final double iconSize = (buttonSize * 0.55).r;

    // Dark: bg-background/40, Light: bg-surface/80
    final Color buttonBg = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.4)
        : Colors.white.withValues(alpha: 0.8);

    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Material(
          color: buttonBg,
          type: MaterialType.circle,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: buttonSize,
              height: buttonSize,
              child: Center(
                child: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: iconSize,
                  color: isFavorite
                      ? const Color(0xFFBA1A1A)
                      : (isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF777587)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom square/rounded-xl add-to-cart button
class _AddToCartButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isDark;
  final bool isInCart;

  const _AddToCartButton({
    required this.onPressed,
    required this.isDark,
    required this.isInCart,
  });

  @override
  Widget build(BuildContext context) {
    // Stitch: w-8 h-8 rounded-xl bg-primary text-on-primary
    return Material(
      color: isInCart
          ? (isDark ? const Color(0xFF1E293B) : const Color(0xFFE9EDFF))
          : (isDark ? AppColors.primaryLight : AppColors.primary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: isInCart
            ? BorderSide(
                color: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFC7C4D8).withValues(alpha: 0.5),
                width: 1.r,
              )
            : BorderSide.none,
      ),
      elevation: 2.r,
      shadowColor: (isDark ? AppColors.primaryLight : AppColors.primary)
          .withValues(alpha: 0.2),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 34.r,
          height: 34.r,
          child: Icon(
            isInCart ? Icons.shopping_cart_rounded : Icons.add_rounded,
            size: 20.r,
            color: isInCart
                ? (isDark ? const Color(0xFF94A3B8) : AppColors.primary)
                : Colors.white,
          ),
        ),
      ),
    );
  }
}
