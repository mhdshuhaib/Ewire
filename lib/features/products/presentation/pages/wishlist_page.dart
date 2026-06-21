import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/product_card.dart';

/// Premium Wishlist screen showing favorited products.
class WishlistPage extends StatelessWidget {
  final bool isGridView;
  final bool embeddedInShell;

  const WishlistPage({
    super.key,
    required this.isGridView,
    this.embeddedInShell = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF9F9FF);

    final content = Column(
      children: [
        _WishlistHeader(isDark: isDark, backgroundColor: backgroundColor),
        Expanded(
          child: Consumer<WishlistProvider>(
            builder: (context, wishlistProvider, _) {
              if (wishlistProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = wishlistProvider.items;

              if (items.isEmpty) {
                return _buildEmptyState(context, isDark);
              }

              return OrientationBuilder(
                builder: (context, orientation) {
                  final isLandscape = orientation == Orientation.landscape;
                  final crossAxisCount = isLandscape ? 4 : 2;

                  return isGridView
                      ? GridView.builder(
                          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 120.h),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 16.w,
                                mainAxisSpacing: 16.h,
                                childAspectRatio: 0.55,
                              ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final product = items[index];
                            return ProductCard(
                              product: product,
                              isFavorite: true,
                              onFavoritePressed: () =>
                                  wishlistProvider.toggleWishlist(product),
                              onAddToCart: () {
                                context.read<CartProvider>().addProduct(
                                  product,
                                );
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
                                  bottomMargin: 96,
                                );
                              },
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.productDetail,
                                arguments: product.id,
                              ),
                            );
                          },
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 120.h),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final product = items[index];
                            return Padding(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: ProductCard(
                                product: product,
                                isHorizontal: true,
                                isFavorite: true,
                                onFavoritePressed: () =>
                                    wishlistProvider.toggleWishlist(product),
                                onAddToCart: () {
                                  context.read<CartProvider>().addProduct(
                                    product,
                                  );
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
                                    bottomMargin: 96,
                                  );
                                },
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.productDetail,
                                  arguments: product.id,
                                ),
                              ),
                            );
                          },
                        );
                },
              );
            },
          ),
        ),
      ],
    );

    if (embeddedInShell) {
      return ColoredBox(color: backgroundColor, child: content);
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(bottom: false, child: content),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyState(
            icon: Icons.favorite_border_rounded,
            title: 'Your Wishlist is Empty',
            subtitle:
                'Tap the heart icon on any product to save it here for later. You can view and manage all of them in one place.',
            isDark: isDark,
          ),
        ),
      ],
    );
  }
}

class _WishlistHeader extends StatelessWidget {
  final bool isDark;
  final Color backgroundColor;

  const _WishlistHeader({required this.isDark, required this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56.h,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      alignment: Alignment.centerLeft,
      color: backgroundColor,
      child: Text(
        'My Wishlist',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.headlineMedium.copyWith(
          color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF141B2B),
          fontSize: 20.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
