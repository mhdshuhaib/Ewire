import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/product_card.dart';
import '../../domain/entities/product.dart';

/// Product Details page aligned with the premium Stitch design.
/// Supports both light and dark modes natively.
class ProductDetailPage extends StatefulWidget {
  final int productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void didUpdateWidget(covariant ProductDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final productProvider = context.read<ProductProvider>();
    await productProvider.fetchProductDetails(widget.productId);

    if (mounted && productProvider.detailError != null) {
      Navigator.pop(context);
      return;
    }

    // Ensure all products are loaded for recommendations bento grid
    if (mounted &&
        productProvider.allProducts.isEmpty &&
        !productProvider.isLoadingProducts) {
      productProvider.fetchProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cartProvider = context.watch<CartProvider>();
    final isProductInCart = cartProvider.containsProduct(widget.productId);
    final cartQuantity = cartProvider.quantityOf(widget.productId);
    final cartCount = cartProvider.itemCount;

    final backgroundColor = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF9F9FF);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Consumer<ProductProvider>(
          builder: (context, productProvider, _) {
            if (productProvider.isLoadingDetail) {
              return _buildShimmerLoading(context, isDark);
            }

            if (productProvider.detailError != null) {
              return _buildErrorState(productProvider.detailError!, isDark);
            }

            final product = productProvider.selectedProduct;
            if (product == null) {
              return _buildErrorState('Product not found', isDark);
            }

            return Stack(
              children: [
                Column(
                  children: [
                    _buildHeader(context, isDark),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: 160.h),
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildImageHero(context, product, isDark),
                            _buildProductInfo(context, product, isDark),
                            _buildRecommendations(
                              context,
                              productProvider,
                              product,
                              isDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                _buildBottomActionBar(
                  context,
                  product,
                  isProductInCart,
                  cartQuantity,
                  cartCount,
                  isDark,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF9F9FF),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios_new,
              color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF141B2B),
              size: 20.r,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  // ── Image Hero Section ─────────────────────────────────────────────────────
  Widget _buildImageHero(BuildContext context, Product product, bool isDark) {
    final wishlistProvider = context.watch<WishlistProvider>();
    final isFavorite = wishlistProvider.isFavorited(product.id);

    final heroBgColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE9EDFF);
    final favBgColor = isDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.6)
        : Colors.white.withValues(alpha: 0.8);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: AspectRatio(
        aspectRatio: 0.8, // 4:5 aspect ratio
        child: Container(
          decoration: BoxDecoration(
            color: heroBgColor,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.3)
                    : const Color(0xFF3525CD).withValues(alpha: 0.06),
                blurRadius: 24.r,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.all(24.r),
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
                      size: 48,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 16.r,
                right: 16.r,
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: Material(
                      color: favBgColor,
                      type: MaterialType.circle,
                      child: InkWell(
                        onTap: () => wishlistProvider.toggleWishlist(product),
                        child: SizedBox(
                          width: 40.r,
                          height: 40.r,
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 22.r,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Product Info Section ───────────────────────────────────────────────────
  Widget _buildProductInfo(BuildContext context, Product product, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category tag
          AppText.labelSmall(
            product.category.toUpperCase(),
            color: isDark ? AppColors.primaryLight : AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
          SizedBox(height: 8.h),
          // Title
          AppText.headlineLarge(
            product.title,
            color: isDark ? Colors.white : const Color(0xFF141B2B),
            fontWeight: FontWeight.w700,
            fontSize: 22.sp,
            height: 1.25,
          ),
          SizedBox(height: 12.h),
          // Rating Row
          Row(
            children: [
              Icon(
                Icons.star_rounded,
                size: 20.r,
                color: const Color(0xFFFFB800),
              ),
              SizedBox(width: 4.w),
              AppText.labelLarge(
                product.ratingRate.toStringAsFixed(1),
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF141B2B),
              ),
              SizedBox(width: 8.w),
              AppText.labelMedium(
                '|',
                color: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFC7C4D8),
              ),
              SizedBox(width: 8.w),
              AppText.labelMedium(
                '${product.ratingCount} Reviews',
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF777587),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // Price Section
          AppText.price(
            '\$${product.price.toStringAsFixed(2)}',
            fontSize: 28.sp,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.primaryLight : AppColors.primary,
          ),
          SizedBox(height: 16.h),
          AppText.bodyMedium(
            product.description,
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF464555),
            height: 1.6,
          ),
        ],
      ),
    );
  }

  // ── Recommendations Section ────────────────────────────────────────────────
  Widget _buildRecommendations(
    BuildContext context,
    ProductProvider productProvider,
    Product currentProduct,
    bool isDark,
  ) {
    final recommendations = productProvider.allProducts
        .where(
          (p) =>
              p.category == currentProduct.category &&
              p.id != currentProduct.id,
        )
        .take(3)
        .toList();

    if (recommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    final wishlistProvider = context.watch<WishlistProvider>();
    final recommendationCardWidth = 170.w;
    final recommendationRailHeight = recommendationCardWidth / 0.55;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 12.h),
          child: AppText.headlineMedium(
            'You might also like',
            color: isDark ? Colors.white : const Color(0xFF141B2B),
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(
          height: recommendationRailHeight,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            scrollDirection: Axis.horizontal,
            itemCount: recommendations.length,
            separatorBuilder: (context, index) => SizedBox(width: 16.w),
            itemBuilder: (context, index) {
              final product = recommendations[index];
              return SizedBox(
                width: recommendationCardWidth,
                child: ProductCard(
                  product: product,
                  isFavorite: wishlistProvider.isFavorited(product.id),
                  onFavoritePressed: () =>
                      wishlistProvider.toggleWishlist(product),
                  onTap: () {
                    Navigator.pushReplacementNamed(
                      context,
                      AppRoutes.productDetail,
                      arguments: product.id,
                    );
                  },
                  onAddToCart: () {
                    context.read<CartProvider>().addProduct(product);
                    AppSnackBar.show(
                      context,
                      title: 'Added to cart',
                      message: product.title,
                      type: AppSnackBarType.success,
                      actionLabel: 'View',
                      onAction: () =>
                          Navigator.pushNamed(context, AppRoutes.cart),
                      bottomMargin: 118,
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Bottom Action Bar (Fixed) ──────────────────────────────────────────────
  Widget _buildBottomActionBar(
    BuildContext context,
    Product product,
    bool isProductInCart,
    int cartQuantity,
    int cartCount,
    bool isDark,
  ) {
    final cartColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFF1F3FF);
    final cartBorder = isDark
        ? const Color(0xFF334155).withValues(alpha: 0.3)
        : const Color(0xFFC7C4D8).withValues(alpha: 0.2);

    final bgNav = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.9)
        : Colors.white.withValues(alpha: 0.9);
    final borderNav = isDark
        ? const Color(0xFF334155).withValues(alpha: 0.2)
        : const Color(0xFFC7C4D8).withValues(alpha: 0.1);

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
            decoration: BoxDecoration(
              color: bgNav,
              border: Border(
                top: BorderSide(color: borderNav, width: 1.r),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.4)
                      : const Color(0xFF3525CD).withValues(alpha: 0.04),
                  blurRadius: 20.r,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Cart Icon Button
                Material(
                  color: cartColor,
                  borderRadius: BorderRadius.circular(16.r),
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.cart);
                    },
                    borderRadius: BorderRadius.circular(16.r),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 52.r,
                          height: 52.r,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: cartBorder, width: 1.r),
                          ),
                          child: Icon(
                            Icons.shopping_cart_outlined,
                            color: isDark
                                ? AppColors.primaryLight
                                : AppColors.primary,
                            size: 22.r,
                          ),
                        ),
                        if (cartCount > 0)
                          Positioned(
                            top: -6.r,
                            right: -6.r,
                            child: Container(
                              constraints: BoxConstraints(
                                minWidth: 20.r,
                                minHeight: 20.r,
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 5.w),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isDark
                                      ? const Color(0xFF0F172A)
                                      : Colors.white,
                                  width: 2.r,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: AppText.labelSmall(
                                cartCount > 99 ? '99+' : '$cartCount',
                                maxLines: 1,
                                color: Colors.white,
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: isProductInCart
                      ? _DetailCartQuantityControl(
                          quantity: cartQuantity,
                          isDark: isDark,
                          onIncrement: () => context
                              .read<CartProvider>()
                              .increment(product.id),
                          onDecrement: cartQuantity <= 1
                              ? null
                              : () => context.read<CartProvider>().decrement(
                                  product.id,
                                ),
                        )
                      : Material(
                          color: isDark
                              ? AppColors.primaryLight
                              : AppColors.primary,
                          borderRadius: BorderRadius.circular(16.r),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () async {
                              final cartProvider = context.read<CartProvider>();
                              await cartProvider.addProduct(product);

                              if (context.mounted) {
                                AppSnackBar.show(
                                  context,
                                  title: 'Added to cart',
                                  message: product.title,
                                  type: AppSnackBarType.success,
                                  actionLabel: 'View',
                                  onAction: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.cart,
                                  ),
                                  bottomMargin: 118,
                                );
                              }
                            },
                            child: Container(
                              height: 52.h,
                              alignment: Alignment.center,
                              child: AppText.titleMedium(
                                'Add to Cart',
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Loading Shimmer ────────────────────────────────────────────────────────
  Widget _buildShimmerLoading(BuildContext context, bool isDark) {
    final shimmerBase = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE9EDFF);
    final shimmerHighlight = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFF1F3FF);

    return Column(
      children: [
        _buildHeader(context, isDark),
        Expanded(
          child: Shimmer.fromColors(
            baseColor: shimmerBase,
            highlightColor: shimmerHighlight,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 0.8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Container(width: 80.w, height: 14.h, color: Colors.white),
                  SizedBox(height: 12.h),
                  Container(
                    width: double.infinity,
                    height: 28.h,
                    color: Colors.white,
                  ),
                  SizedBox(height: 8.h),
                  Container(width: 200.w, height: 28.h, color: Colors.white),
                  SizedBox(height: 16.h),
                  Container(width: 100.w, height: 32.h, color: Colors.white),
                  SizedBox(height: 16.h),
                  Container(
                    width: double.infinity,
                    height: 16.h,
                    color: Colors.white,
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: double.infinity,
                    height: 16.h,
                    color: Colors.white,
                  ),
                  SizedBox(height: 8.h),
                  Container(width: 150.w, height: 16.h, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Error State ────────────────────────────────────────────────────────────
  Widget _buildErrorState(String message, bool isDark) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: isDark ? AppColors.primaryLight : AppColors.primary,
              size: 64.r,
            ),
            SizedBox(height: 16.h),
            AppText.titleLarge(
              'Oops! Something went wrong',
              color: isDark ? Colors.white : const Color(0xFF141B2B),
              fontWeight: FontWeight.w600,
            ),
            SizedBox(height: 8.h),
            AppText.bodyMedium(
              message,
              color: isDark
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF777587),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailCartQuantityControl extends StatelessWidget {
  final int quantity;
  final bool isDark;
  final VoidCallback? onDecrement;
  final VoidCallback onIncrement;

  const _DetailCartQuantityControl({
    required this.quantity,
    required this.isDark,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    final primary = isDark ? AppColors.primaryLight : AppColors.primary;
    final surface = isDark ? const Color(0xFF1E293B) : const Color(0xFFE9EDFF);
    final border = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFC7C4D8).withValues(alpha: 0.5);
    final disabled = isDark ? const Color(0xFF475569) : const Color(0xFFAAA7B8);

    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border, width: 1.r),
      ),
      child: Row(
        children: [
          _DetailQuantityButton(
            icon: Icons.remove_rounded,
            color: onDecrement == null ? disabled : primary,
            onTap: onDecrement,
          ),
          Expanded(
            child: AppText.headlineSmall(
              '$quantity',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              color: primary,
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          _DetailQuantityButton(
            icon: Icons.add_rounded,
            color: primary,
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _DetailQuantityButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _DetailQuantityButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: SizedBox(
        width: 56.w,
        height: 52.h,
        child: Icon(icon, color: color, size: 24.r),
      ),
    );
  }
}
