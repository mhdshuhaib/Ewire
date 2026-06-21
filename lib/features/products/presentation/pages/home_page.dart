import 'dart:async';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/product_card.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import 'wishlist_page.dart';

/// Redesigned Home screen aligned with the premium Stitch design.
/// Features a custom header, search bar, categories, promo banners,
/// dynamic grid/list switching, orientation support, and custom bottom navigation.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  static const int _promoCardCount = 3;
  static const int _searchMaxLength = 60;

  final _searchController = TextEditingController();
  final _promoPageController = PageController(viewportFraction: 0.90);
  final SpeechToText _speech = SpeechToText();
  late final AnimationController _micPulseController;
  bool _isGridView = true;
  bool _isVoiceListening = false;
  bool _isVoicePreparing = false;
  bool _speechReady = false;
  bool _voiceLimitToastShown = false;
  int _voiceRequestId = 0;
  int _activeTab = 0;
  int _promoIndex = 0;
  Timer? _promoAutoScrollTimer;

  @override
  void initState() {
    super.initState();
    _micPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0,
      upperBound: 1,
    );
    _startPromoAutoScroll();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductProvider>();
      if (provider.allProducts.isEmpty && !provider.isLoadingProducts) {
        provider.fetchProducts();
      }
    });
  }

  @override
  void dispose() {
    _promoAutoScrollTimer?.cancel();
    _speech.stop();
    _micPulseController.dispose();
    _promoPageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _startPromoAutoScroll() {
    _promoAutoScrollTimer?.cancel();
    _promoAutoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted ||
          !_promoPageController.hasClients ||
          _activeTab != 0 ||
          _searchController.text.isNotEmpty) {
        return;
      }

      final nextIndex = (_promoIndex + 1) % _promoCardCount;
      _promoPageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Stitch backgrounds: dark is #0F172A, light is #F9F9FF
    final backgroundColor = isDark
        ? const Color(0xFF0F172A)
        : const Color(0xFFF9F9FF);

    final isSearching = _searchController.text.isNotEmpty;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _dismissCartSnackBar(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        extendBody: true, // Allows content to scroll behind blurred bottom nav
        appBar: (_activeTab == 0 && !isSearching)
            ? _HomeAppBar(
                isDark: isDark,
                onNotificationsTap: () {
                  _stopVoiceListeningForNavigation();
                  Navigator.pushNamed(context, AppRoutes.notifications);
                },
              )
            : null,
        body: SafeArea(
          bottom: false,
          child: _buildActiveTabBody(context, isDark, backgroundColor),
        ),
        bottomNavigationBar: _buildBottomNavBar(context, isDark),
      ),
    );
  }

  Widget _buildActiveTabBody(
    BuildContext context,
    bool isDark,
    Color backgroundColor,
  ) {
    if (_activeTab == 1) {
      return WishlistPage(isGridView: _isGridView, embeddedInShell: true);
    }

    if (_activeTab == 2) {
      return CartPage(
        embeddedInShell: true,
        onBack: () => setState(() => _activeTab = 0),
      );
    }

    if (_activeTab == 3) {
      return const ProfilePage();
    }

    final isSearching = _searchController.text.isNotEmpty;
    final headerHeight = isSearching ? 114.h : 142.h;

    return Consumer<ProductProvider>(
      builder: (context, productProvider, _) {
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification ||
                notification is ScrollUpdateNotification ||
                notification is UserScrollNotification) {
              _dismissCartSnackBar();
            }
            return false;
          },
          child: RefreshIndicator(
            onRefresh: productProvider.fetchProducts,
            color: isDark ? AppColors.primaryLight : AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // 1. Search Bar & Categories (Sticky)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyHeaderDelegate(
                    height: headerHeight,
                    child: Container(
                      color: backgroundColor,
                      padding: EdgeInsets.fromLTRB(
                        20.w,
                        isSearching ? 14.h : 12.h,
                        20.w,
                        isSearching ? 8.h : 4.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSearchBar(context, productProvider, isDark),
                          SizedBox(height: isSearching ? 12.h : 10.h),
                          _buildCategories(
                            context,
                            productProvider,
                            isDark,
                            isSearching,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 2. Promotional Banners (Edge-to-Edge horizontal scrolling)
                if (!isSearching)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 8.h, bottom: 16.h),
                      child: _buildPromoCarousel(context, isDark),
                    ),
                  ),

                // 3. Section Header (Popular Now & View Switcher)
                if (!isSearching)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: _buildPopularSectionHeader(context, isDark),
                    ),
                  ),

                // 4. Products Grid/List Content
                if (productProvider.isLoadingProducts)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 120.h),
                    sliver: _buildShimmerLoading(context, isDark, _isGridView),
                  )
                else if (productProvider.productsError != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40.h, bottom: 120.h),
                      child: _ProductsErrorState(
                        message: productProvider.productsError!,
                        onRetry: productProvider.fetchProducts,
                      ),
                    ),
                  )
                else if (productProvider.products.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _ProductsEmptyState(),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 120.h),
                    sliver: _buildProductList(context, productProvider),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Shimmer Loading State ──────────────────────────────────────────────────
  Widget _buildShimmerLoading(BuildContext context, bool isDark, bool isGrid) {
    final shimmerBase = isDark ? const Color(0xFF1E293B) : Colors.grey[300]!;
    final shimmerHighlight = isDark ? const Color(0xFF334155) : Colors.grey[100]!;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    if (isGrid) {
      return SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.of(context).orientation == Orientation.landscape ? 4 : 2,
          crossAxisSpacing: 16.w,
          mainAxisSpacing: 16.h,
          childAspectRatio: 0.55,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: shimmerBase,
            highlightColor: shimmerHighlight,
            child: Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
          );
        },
      );
    } else {
      return SliverList.builder(
        itemCount: 4,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Shimmer.fromColors(
              baseColor: shimmerBase,
              highlightColor: shimmerHighlight,
              child: Container(
                height: 140.h,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
            ),
          );
        },
      );
    }
  }

  // ── Animated Voice Search Sheet ─────────────────────────────────────────────────────────

  void _dismissCartSnackBar() {
    AppSnackBar.hide(context);
  }

  void _showCartSnackBar(BuildContext context, String productTitle) {
    AppSnackBar.show(
      context,
      title: 'Added to cart',
      message: productTitle,
      type: AppSnackBarType.success,
      actionLabel: 'View',
      onAction: () {
        _stopVoiceListeningForNavigation();
        Navigator.pushNamed(context, AppRoutes.cart);
      },
      bottomMargin: 96,
    );
  }

  void _stopVoiceListeningForNavigation() {
    _voiceRequestId += 1;
    if (!_isVoiceListening && !_isVoicePreparing) return;
    _micPulseController.stop();
    _micPulseController.reset();
    setState(() {
      _isVoiceListening = false;
      _isVoicePreparing = false;
    });
    unawaited(_speech.stop());
  }

  Future<void> _toggleVoiceSearch(ProductProvider provider) async {
    if (_isVoiceListening) {
      await _stopVoiceListening();
      return;
    }

    if (_isVoicePreparing) return;

    FocusScope.of(context).unfocus();
    _voiceLimitToastShown = false;
    final requestId = ++_voiceRequestId;

    final permissionGranted = await _ensureMicrophonePermission();
    if (!mounted ||
        !permissionGranted ||
        requestId != _voiceRequestId ||
        _activeTab != 0) {
      return;
    }

    if (!_speechReady) {
      setState(() => _isVoicePreparing = true);
      final ready = await _speech.initialize(
        onStatus: _handleSpeechStatus,
        onError: _handleSpeechError,
      );
      if (!mounted || requestId != _voiceRequestId || _activeTab != 0) {
        return;
      }
      setState(() {
        _speechReady = ready;
        _isVoicePreparing = false;
      });

      if (!ready) {
        AppSnackBar.show(
          context,
          title: 'Voice search unavailable',
          message: 'Speech recognition is not available on this device.',
          type: AppSnackBarType.warning,
        );
        return;
      }
    }

    await _startVoiceListening(provider);
  }

  Future<bool> _ensureMicrophonePermission() async {
    var status = await Permission.microphone.status;
    if (status.isGranted) return true;

    status = await Permission.microphone.request();
    if (status.isGranted) return true;

    if (!mounted) return false;

    if (status.isPermanentlyDenied || status.isRestricted) {
      AppSnackBar.show(
        context,
        title: 'Microphone blocked',
        message:
            'Enable microphone permission in Settings to use voice search.',
        type: AppSnackBarType.warning,
        actionLabel: 'Settings',
        onAction: openAppSettings,
        duration: const Duration(seconds: 5),
      );
    } else {
      AppSnackBar.show(
        context,
        title: 'Permission needed',
        message: 'Please allow microphone access to use voice search.',
        type: AppSnackBarType.warning,
      );
    }

    return false;
  }

  Future<void> _startVoiceListening(ProductProvider provider) async {
    if (_isVoiceListening || _activeTab != 0) return;

    setState(() => _isVoiceListening = true);
    _micPulseController.repeat(reverse: true);

    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: 'en_US',
        listenMode: ListenMode.search,
        partialResults: true,
      ),
      onResult: (result) {
        final heardText = result.recognizedWords.trim();
        if (heardText.isEmpty || !mounted) return;
        if (_activeTab != 0) {
          _stopVoiceListeningForNavigation();
          return;
        }

        final limitedText = _limitVoiceSearchText(heardText);
        _searchController.text = limitedText;
        _searchController.selection = TextSelection.collapsed(
          offset: limitedText.length,
        );
        provider.search(limitedText);
        setState(() {});
      },
    );
  }

  Future<void> _stopVoiceListening() async {
    _voiceRequestId += 1;
    await _speech.stop();
    if (!mounted) return;
    _micPulseController.stop();
    _micPulseController.reset();
    setState(() {
      _isVoiceListening = false;
      _isVoicePreparing = false;
    });
  }

  String _limitVoiceSearchText(String text) {
    if (text.length <= _searchMaxLength) return text;

    if (!_voiceLimitToastShown) {
      _voiceLimitToastShown = true;
      AppSnackBar.show(
        context,
        title: 'Search limit reached',
        message: 'Voice search can use up to $_searchMaxLength characters.',
        type: AppSnackBarType.warning,
      );
    }

    _stopVoiceListening();
    return text.substring(0, _searchMaxLength);
  }

  void _handleSpeechStatus(String status) {
    if (!mounted) return;
    if (status == 'done' || status == 'notListening') {
      _micPulseController.stop();
      _micPulseController.reset();
      setState(() => _isVoiceListening = false);
    }
  }

  void _handleSpeechError(SpeechRecognitionError error) {
    if (!mounted) return;
    _micPulseController.stop();
    _micPulseController.reset();
    setState(() => _isVoiceListening = false);
  }

  Widget _buildSearchBar(
    BuildContext context,
    ProductProvider provider,
    bool isDark,
  ) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isDark
              ? const Color(0xFF334155)
              : const Color(0xFFC7C4D8).withValues(alpha: 0.2),
          width: 1.r,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.25)
                : const Color(0xFF3525CD).withValues(alpha: 0.05),
            blurRadius: 16.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF777587),
            size: 20.r,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: _searchController,
              maxLength: _searchMaxLength,
              inputFormatters: [
                LengthLimitingTextInputFormatter(_searchMaxLength),
              ],
              onChanged: (val) {
                provider.search(val);
                setState(() {}); // Rebuild to adjust header heights
              },
              textInputAction: TextInputAction.search,
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFF8FAFC)
                    : const Color(0xFF141B2B),
                fontSize: 14.sp,
              ),
              decoration: InputDecoration(
                hintText: 'Search premium products...',
                hintStyle: TextStyle(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF777587),
                  fontSize: 14.sp,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                counterText: '',
                contentPadding: EdgeInsets.symmetric(vertical: 10.h),
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear_rounded, size: 18.r),
              onPressed: () {
                _searchController.clear();
                provider.search('');
                setState(() {});
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          SizedBox(width: 8.w),
          _VoiceMicButton(
            isListening: _isVoiceListening,
            isPreparing: _isVoicePreparing,
            isDark: isDark,
            animation: _micPulseController,
            onTap: () => _toggleVoiceSearch(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(
    BuildContext context,
    ProductProvider provider,
    bool isDark,
    bool isSearching,
  ) {
    if (isSearching) {
      // Search-active state: simple horizontal text tabs
      return SizedBox(
        height: 32.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: provider.categories.length,
          separatorBuilder: (context, index) => SizedBox(width: 20.w),
          itemBuilder: (context, index) {
            final category = provider.categories[index];
            final isSelected = provider.selectedCategory == category;
            return GestureDetector(
              onTap: () => provider.filterByCategory(category),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatCategoryName(category),
                    style: TextStyle(
                      color: isSelected
                          ? (isDark ? Colors.white : AppColors.primary)
                          : (isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF777587)),
                      fontSize: 14.sp,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  if (isSelected) ...[
                    SizedBox(height: 4.h),
                    Container(
                      width: 20.w,
                      height: 2.h,
                      color: isDark ? Colors.white : AppColors.primary,
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      );
    } else {
      // Search-inactive state: vertical icon + text layout (Flipkart style)
      return SizedBox(
        height: 68.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics:
              const NeverScrollableScrollPhysics(), // Fits perfectly, no scroll needed
          itemCount: provider.categories.length,
          separatorBuilder: (context, index) => SizedBox(width: 10.w),
          itemBuilder: (context, index) {
            final category = provider.categories[index];
            final isSelected = provider.selectedCategory == category;
            final iconData = _getCategoryIcon(category);

            return GestureDetector(
              onTap: () => provider.filterByCategory(category),
              child: SizedBox(
                width: 60.w,
                child: Column(
                  children: [
                    // Icon Container
                    Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark
                                  ? AppColors.primaryLight
                                  : AppColors.primary)
                            : (isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(
                                      0xFFE9EDFF,
                                    ).withValues(alpha: 0.5)),
                        shape: BoxShape.circle,
                        border: !isSelected && isDark
                            ? Border.all(
                                color: const Color(0xFF334155),
                                width: 1.r,
                              )
                            : null,
                      ),
                      child: Center(
                        child: Icon(
                          iconData,
                          size: 20.r,
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                    ? const Color(0xFF94A3B8)
                                    : const Color(0xFF464555)),
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    // Label
                    Text(
                      _formatCategoryName(category),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected
                            ? (isDark
                                  ? AppColors.primaryLight
                                  : AppColors.primary)
                            : (isDark
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF464555)),
                        fontSize: 10.sp,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'all':
        return Icons.grid_view_rounded;
      case 'electronics':
        return Icons.devices_other_rounded;
      case 'jewelery':
        return Icons.diamond_outlined;
      case 'men\'s clothing':
        return Icons.checkroom_rounded;
      case 'women\'s clothing':
        return Icons.woman_rounded;
      default:
        return Icons.category_outlined;
    }
  }

  String _formatCategoryName(String category) {
    if (category == 'all') return 'All';
    if (category == 'jewelery') return 'Jewelry';
    if (category == 'men\'s clothing') return 'Men';
    if (category == 'women\'s clothing') return 'Women';
    return category
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  Widget _buildPromoCarousel(BuildContext context, bool isDark) {
    final List<Widget> promoCards = [
      _buildPromoCard(
        context: context,
        badgeText: 'Limited Offer',
        badgeBg: const Color(0xFFACEDFF),
        badgeTextCol: const Color(0xFF001F26),
        titleText: 'Summer Sale\n50% Off',
        subText: 'Upgrade your lifestyle today.',
        gradient: const LinearGradient(
          colors: [Color(0xFF3525CD), Color(0xFF4F46E5), Color(0xFF06B6D4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      _buildPromoCard(
        context: context,
        badgeText: 'New Arrival',
        badgeBg: const Color(0xFFFFB95F),
        badgeTextCol: const Color(0xFF2A1700),
        titleText: 'Smart Living\nEssentials',
        subText: 'Starting from \$49.99',
        gradient: const LinearGradient(
          colors: [Color(0xFF684000), Color(0xFF885500), Color(0xFFFFA000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      _buildPromoCard(
        context: context,
        badgeText: 'Staff Pick',
        badgeBg: const Color(0xFFE9EDFF),
        badgeTextCol: const Color(0xFF0F0069),
        titleText: 'Premium Sound\nExperience',
        subText: 'Up to 30% off top audio brands.',
        gradient: const LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFFBA1A1A), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ];

    return SizedBox(
      height: 176.h,
      child: PageView.builder(
        controller: _promoPageController,
        padEnds: true,
        onPageChanged: (index) => _promoIndex = index,
        itemCount: promoCards.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: promoCards[index],
          );
        },
      ),
    );
  }

  Widget _buildPromoCard({
    required BuildContext context,
    required String badgeText,
    required Color badgeBg,
    required Color badgeTextCol,
    required String titleText,
    required String subText,
    required Gradient gradient,
  }) {
    return Container(
      width: double.infinity,
      height: 176.h,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -20.w,
            bottom: -20.h,
            child: Opacity(
              opacity: 0.1,
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 140.r,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            right: 20.w,
            top: 20.h,
            child: Opacity(
              opacity: 0.15,
              child: Container(
                width: 80.r,
                height: 80.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 8.r),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    badgeText.toUpperCase(),
                    style: TextStyle(
                      color: badgeTextCol,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  titleText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  subText,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularSectionHeader(BuildContext context, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Popular Now',
          style: AppTextStyles.headlineMedium.copyWith(
            color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF141B2B),
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(
                Icons.grid_view_rounded,
                color: _isGridView
                    ? (isDark ? AppColors.primaryLight : AppColors.primary)
                    : (isDark
                          ? const Color(0xFF475569)
                          : const Color(0xFFC7C4D8)),
                size: 22.r,
              ),
              onPressed: () {
                setState(() {
                  _isGridView = true;
                });
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            SizedBox(width: 8.w),
            IconButton(
              icon: Icon(
                Icons.view_stream_rounded,
                color: !_isGridView
                    ? (isDark ? AppColors.primaryLight : AppColors.primary)
                    : (isDark
                          ? const Color(0xFF475569)
                          : const Color(0xFFC7C4D8)),
                size: 22.r,
              ),
              onPressed: () {
                setState(() {
                  _isGridView = false;
                });
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProductList(
    BuildContext context,
    ProductProvider productProvider,
  ) {
    final products = productProvider.products;
    final wishlistProvider = context.watch<WishlistProvider>();

    if (_isGridView) {
      final orientation = MediaQuery.of(context).orientation;
      final crossAxisCount =
          (orientation == Orientation.landscape ||
              MediaQuery.sizeOf(context).width >= 700)
          ? 4
          : 2;

      return SliverGrid(
        delegate: SliverChildBuilderDelegate((context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            isFavorite: wishlistProvider.isFavorited(product.id),
            onFavoritePressed: () => wishlistProvider.toggleWishlist(product),
            onTap: () {
              _stopVoiceListeningForNavigation();
              Navigator.pushNamed(
                context,
                AppRoutes.productDetail,
                arguments: product.id,
              );
            },
            onAddToCart: () {
              context.read<CartProvider>().addProduct(product);
              _showCartSnackBar(context, product.title);
            },
          );
        }, childCount: products.length),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 16.h,
          crossAxisSpacing: 16.w,
          childAspectRatio: 0.55,
        ),
      );
    } else {
      return SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final product = products[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: ProductCard(
              product: product,
              isFavorite: wishlistProvider.isFavorited(product.id),
              onFavoritePressed: () => wishlistProvider.toggleWishlist(product),
              isHorizontal: true,
              onTap: () {
                _stopVoiceListeningForNavigation();
                Navigator.pushNamed(
                  context,
                  AppRoutes.productDetail,
                  arguments: product.id,
                );
              },
              onAddToCart: () {
                context.read<CartProvider>().addProduct(product);
                _showCartSnackBar(context, product.title);
              },
            ),
          );
        }, childCount: products.length),
      );
    }
  }

  Widget _buildBottomNavBar(BuildContext context, bool isDark) {
    final cartProvider = context.watch<CartProvider>();
    final activeColor = isDark ? AppColors.primaryLight : AppColors.primary;
    final inactiveColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF464555);
    final navBg = isDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.85);

    return Container(
      margin: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 24.h),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 72.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: navBg,
              borderRadius: BorderRadius.circular(28.r),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF334155).withValues(alpha: 0.3)
                    : const Color(0xFFC7C4D8).withValues(alpha: 0.3),
                width: 1.5.r,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.4)
                      : const Color(0xFF3525CD).withValues(alpha: 0.08),
                  blurRadius: 24.r,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              bottom: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Home',
                    isActive: _activeTab == 0,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                    onTap: () {
                      _stopVoiceListeningForNavigation();
                      setState(() => _activeTab = 0);
                      context.read<ProductProvider>().filterByCategory('all');
                      _searchController.clear();
                    },
                  ),
                  _buildNavItem(
                    icon: Icons.favorite_border_rounded,
                    activeIcon: Icons.favorite_rounded,
                    label: 'Wishlist',
                    isActive: _activeTab == 1,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                    onTap: () {
                      _stopVoiceListeningForNavigation();
                      setState(() => _activeTab = 1);
                    },
                  ),
                  _buildNavItem(
                    icon: Icons.shopping_cart_outlined,
                    activeIcon: Icons.shopping_cart_rounded,
                    label: 'Cart',
                    isActive: _activeTab == 2,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                    badgeCount: cartProvider.itemCount,
                    onTap: () {
                      _stopVoiceListeningForNavigation();
                      setState(() => _activeTab = 2);
                    },
                  ),
                  _buildNavItem(
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: 'Profile',
                    isActive: _activeTab == 3,
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                    onTap: () {
                      _stopVoiceListeningForNavigation();
                      setState(() => _activeTab = 3);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isActive,
    required Color activeColor,
    required Color inactiveColor,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  color: isActive ? activeColor : inactiveColor,
                  size: 22.r,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4.r,
                    right: -8.r,
                    child: Container(
                      padding: EdgeInsets.all(2.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFFBA1A1A),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.r),
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16.r,
                        minHeight: 16.r,
                      ),
                      child: Center(
                        child: Text(
                          badgeCount > 99 ? '99+' : badgeCount.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (isActive) ...[
              SizedBox(width: 6.w),
              Text(
                label,
                style: TextStyle(
                  color: activeColor,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VoiceMicButton extends StatelessWidget {
  final bool isListening;
  final bool isPreparing;
  final bool isDark;
  final Animation<double> animation;
  final VoidCallback onTap;

  const _VoiceMicButton({
    required this.isListening,
    required this.isPreparing,
    required this.isDark,
    required this.animation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final idleColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF777587);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final pulse = isListening ? animation.value : 0.0;
        final red = AppColors.error;

        return InkWell(
          onTap: isPreparing ? null : onTap,
          borderRadius: BorderRadius.circular(18.r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: isListening
                  ? red.withValues(alpha: 0.12 + (pulse * 0.10))
                  : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isListening
                    ? red.withValues(alpha: 0.35 + (pulse * 0.30))
                    : Colors.transparent,
              ),
              boxShadow: [
                if (isListening)
                  BoxShadow(
                    color: red.withValues(alpha: 0.12 + (pulse * 0.12)),
                    blurRadius: 10.r + (pulse * 8.r),
                    spreadRadius: pulse * 2.r,
                  ),
              ],
            ),
            child: Center(
              child: isPreparing
                  ? SizedBox(
                      width: 16.r,
                      height: 16.r,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: idleColor,
                      ),
                    )
                  : Icon(
                      isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: isListening ? red : idleColor,
                      size: isListening ? 22.r : 20.r,
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// Custom top sticky app bar matching Stitch spec
class _HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isDark;
  final VoidCallback onNotificationsTap;

  const _HomeAppBar({required this.isDark, required this.onNotificationsTap});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;

        return AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: isDark
              ? const Color(0xFF0F172A)
              : const Color(0xFFF9F9FF),
          elevation: 0,
          scrolledUnderElevation: 0,
          titleSpacing: 20.w,
          title: Row(
            children: [
              _UserAvatar(user: user, isDark: isDark),
              SizedBox(width: 12.w),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Hello,',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF464555),
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _displayNameFor(user),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: isDark
                            ? const Color(0xFFF8FAFC)
                            : AppColors.primary,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 20.w),
              child: InkWell(
                onTap: onNotificationsTap,
                borderRadius: BorderRadius.circular(20.r),
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 26.r,
                  color: isDark ? const Color(0xFFF8FAFC) : AppColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _displayNameFor(User? user) {
    final displayName = user?.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName.split(RegExp(r'\s+')).first;
    }

    final email = user?.email?.trim();
    if (email != null && email.isNotEmpty) {
      return email.split('@').first;
    }

    return 'Guest';
  }

  @override
  Size get preferredSize => Size.fromHeight(56.h);
}

class _UserAvatar extends StatelessWidget {
  final User? user;
  final bool isDark;

  const _UserAvatar({required this.user, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final photoUrl = user?.photoURL;
    final borderColor = isDark
        ? const Color(0xFF4F46E5).withValues(alpha: 0.3)
        : const Color(0xFFE2DFFF);

    return Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: borderColor, width: 2.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: photoUrl != null && photoUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: photoUrl,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) =>
                  _InitialAvatar(user: user, isDark: isDark),
            )
          : _InitialAvatar(user: user, isDark: isDark),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  final User? user;
  final bool isDark;

  const _InitialAvatar({required this.user, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppColors.primaryDark : AppColors.primaryLight,
      alignment: Alignment.center,
      child: AppText.titleLarge(
        _initialFor(user),
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  String _initialFor(User? user) {
    final displayName = user?.displayName?.trim();
    final email = user?.email?.trim();
    final source = displayName != null && displayName.isNotEmpty
        ? displayName
        : email;

    if (source == null || source.isEmpty) {
      return 'G';
    }

    return source.characters.first.toUpperCase();
  }
}

// ── Fallback States ──────────────────────────────────────────────────────────

class _ProductsErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ProductsErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120.r,
            height: 120.r,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1E293B)
                  : AppColors.primary.withValues(alpha: 0.05),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.15)
                      : const Color(0xFF3525CD).withValues(alpha: 0.02),
                  blurRadius: 30.r,
                  spreadRadius: 5.r,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.wifi_off_rounded,
                size: 52.r,
                color: isDark
                    ? const Color(0xFF475569)
                    : const Color(0xFFC7C4D8),
              ),
            ),
          ),
          SizedBox(height: 32.h),
          AppText.headlineLarge(
            'Connection Error',
            textAlign: TextAlign.center,
            color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF141B2B),
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
          ),
          SizedBox(height: 12.h),
          AppText.bodyMedium(
            message,
            textAlign: TextAlign.center,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF464555),
            fontSize: 14.sp,
            height: 1.4,
          ),
          SizedBox(height: 32.h),
          FilledButton.icon(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: const Icon(Icons.refresh),
            label: Text(
              'Retry',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductsEmptyState extends StatelessWidget {
  const _ProductsEmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inventory_2_outlined, size: 42),
          SizedBox(height: 12.h),
          Text('No products found', style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}

/// Custom persistent header delegate for pinning the search & categories section
class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyHeaderDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}
