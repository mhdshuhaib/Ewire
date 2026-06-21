import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

enum AppSnackBarType { success, warning, error }

class AppSnackBar {
  AppSnackBar._();

  static OverlayEntry? _entry;
  static Timer? _timer;
  static bool _isListeningForInteraction = false;
  static bool _isPointerRouteAttached = false;
  static int _listenerGeneration = 0;

  static void hide(BuildContext context) {
    _dismiss();
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  }

  static void show(
    BuildContext context, {
    required String title,
    String? message,
    AppSnackBarType type = AppSnackBarType.success,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 2),
    double bottomMargin = 96,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _dismiss();

    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = _accentColor(type);
    final topOffset = mediaQuery.padding.top + 12.h;

    _entry = OverlayEntry(
      builder: (overlayContext) {
        return Positioned(
          top: topOffset,
          left: 16.w,
          right: 16.w,
          child: SafeArea(
            bottom: false,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: -12, end: 0),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              builder: (context, offset, child) {
                return Transform.translate(
                  offset: Offset(0, offset.h),
                  child: Opacity(
                    opacity: (1 - (offset.abs() / 12)).clamp(0.0, 1.0),
                    child: child,
                  ),
                );
              },
              child: Material(
                color: Colors.transparent,
                child: _ToastCard(
                  title: title,
                  message: message,
                  type: type,
                  accentColor: accentColor,
                  isDark: isDark,
                  onClose: _dismiss,
                  actionLabel: actionLabel,
                  onAction: onAction == null
                      ? null
                      : () {
                          _dismiss();
                          onAction();
                        },
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(_entry!);
    _startInteractionListener();
    _timer = Timer(duration, _dismiss);
  }

  static void _startInteractionListener() {
    if (_isListeningForInteraction) return;
    _isListeningForInteraction = true;
    _listenerGeneration += 1;
    final generation = _listenerGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (generation != _listenerGeneration) return;
      if (_entry == null) {
        _stopInteractionListener();
        return;
      }
      GestureBinding.instance.pointerRouter.addGlobalRoute(_handlePointerEvent);
      _isPointerRouteAttached = true;
    });
  }

  static void _stopInteractionListener() {
    if (!_isListeningForInteraction) return;
    if (_isPointerRouteAttached) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(
        _handlePointerEvent,
      );
      _isPointerRouteAttached = false;
    }
    _isListeningForInteraction = false;
    _listenerGeneration += 1;
  }

  static void _handlePointerEvent(PointerEvent event) {
    if (event is! PointerDownEvent || _entry == null) return;
    _timer?.cancel();
    _timer = null;
    // Only schedule a dismiss if the entry is still live.
    if (_entry != null) {
      _timer = Timer(const Duration(milliseconds: 120), _dismiss);
    }
  }

  static void _dismiss() {
    _timer?.cancel();
    _timer = null;
    final entry = _entry;
    _entry = null;
    _stopInteractionListener();
    try {
      entry?.remove();
    } catch (_) {
      // OverlayEntry may have already been removed if the overlay
      // was disposed between scheduling this dismiss and its execution.
    }
  }

  static Color _accentColor(AppSnackBarType type) {
    switch (type) {
      case AppSnackBarType.success:
        return AppColors.success;
      case AppSnackBarType.warning:
        return AppColors.warning;
      case AppSnackBarType.error:
        return AppColors.error;
    }
  }

  static IconData _icon(AppSnackBarType type) {
    switch (type) {
      case AppSnackBarType.success:
        return Icons.check_rounded;
      case AppSnackBarType.warning:
        return Icons.warning_amber_rounded;
      case AppSnackBarType.error:
        return Icons.close_rounded;
    }
  }
}

class _ToastCard extends StatelessWidget {
  final String title;
  final String? message;
  final AppSnackBarType type;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onClose;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _ToastCard({
    required this.title,
    required this.message,
    required this.type,
    required this.accentColor,
    required this.isDark,
    required this.onClose,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final background = isDark ? const Color(0xFF111827) : Colors.white;
    final border = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final mutedColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.14),
            blurRadius: 24.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              AppSnackBar._icon(type),
              color: accentColor,
              size: 22.r,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (message != null && message!.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    message!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(color: mutedColor),
                  ),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(width: 8.w),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: accentColor,
                visualDensity: VisualDensity.compact,
              ),
              child: Text(actionLabel!),
            ),
          ] else ...[
            SizedBox(width: 8.w),
            IconButton(
              onPressed: onClose,
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.close_rounded, color: mutedColor, size: 20.r),
            ),
          ],
        ],
      ),
    );
  }
}
