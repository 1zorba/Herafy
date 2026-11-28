import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chatApp/market/Logic/cubit/notifications/notification_cubit.dart';
import 'package:chatApp/market/Logic/cubit/notifications/notification_state.dart';
import 'package:chatApp/market/data/models/notifications/notification_model.dart';
import 'package:chatApp/market/data/repositories/notifications/notification_repository.dart';
import 'package:chatApp/market/data/web/notifications/notification_web_service.dart';
import 'package:chatApp/market/presentation/clients/customer_requests/customer_request_details_screen.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final repository = NotificationRepository(
          webService: NotificationWebService(),
        );

        return NotificationCubit(repository: repository)..loadNotifications();
      },
      child: const _NotificationView(),
    );
  }
}

class _NotificationView extends StatelessWidget {
  const _NotificationView();

  static const Color bgDark = Color(0xFF080C14);
  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color purpleAccent = Color(0xFFA855F7);
  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color errorAccent = Color(0xFFF43F5E);
  static const Color textMuted = Color(0xFF94A3B8);

  void _handleNotificationTap(
    BuildContext context,
    NotificationModel notification,
  ) {
    HapticFeedback.lightImpact();

    if (!notification.isRead) {
      context.read<NotificationCubit>().markNotificationAsRead(notification.id);
    }

    if (notification.type == 'customer_request' &&
        notification.referenceId != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CustomerRequestDetailsScreen(
            requestId: notification.referenceId!,
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Iconsax.tick_circle, color: emeraldAccent, size: 18),
              const SizedBox(width: 8),
              Text(
                'تم تحديد الإشعار كمقروء',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: cyanAccent.withOpacity(0.3)),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgDark,
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            SafeArea(
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  _buildGlassAppBar(context),
                  BlocBuilder<NotificationCubit, NotificationState>(
                    builder: (context, state) {
                      if (state is NotificationLoading) {
                        return const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: cyanAccent,
                            ),
                          ),
                        );
                      }

                      if (state is NotificationError) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: _ErrorView(
                            message: state.message,
                            onRetry: () => context
                                .read<NotificationCubit>()
                                .loadNotifications(),
                          ),
                        );
                      }

                      if (state is NotificationEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyNotifications(
                            onRefresh: () => context
                                .read<NotificationCubit>()
                                .loadNotifications(),
                          ),
                        );
                      }

                      if (state is NotificationLoaded) {
                        if (state.notifications.isEmpty) {
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: _EmptyNotifications(
                              onRefresh: () => context
                                  .read<NotificationCubit>()
                                  .loadNotifications(),
                            ),
                          );
                        }

                        return SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final notification = state.notifications[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _NotificationCard(
                                  key: ValueKey(notification.id),
                                  notification: notification,
                                  onTap: () => _handleNotificationTap(
                                    context,
                                    notification,
                                  ),
                                  onDelete: () {
                                    HapticFeedback.mediumImpact();
                                    context
                                        .read<NotificationCubit>()
                                        .deleteNotification(notification.id);
                                  },
                                ),
                              );
                            }, childCount: state.notifications.length),
                          ),
                        );
                      }

                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Glass AppBar
  // ============================================================

  Widget _buildGlassAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () => Navigator.maybePop(context),
            ),
            Column(
              children: [
                Text(
                  'مركز الإشعارات',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'متابعة الطلبات والتحديثات الحية',
                  style: GoogleFonts.cairo(
                    color: textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            BlocBuilder<NotificationCubit, NotificationState>(
              buildWhen: (previous, current) {
                final prevCount = previous is NotificationLoaded
                    ? previous.unreadCount
                    : 0;
                final currCount = current is NotificationLoaded
                    ? current.unreadCount
                    : 0;
                return prevCount != currCount;
              },
              builder: (context, state) {
                if (state is NotificationLoaded && state.unreadCount > 0) {
                  return _glassIconButton(
                    icon: Iconsax.tick_circle,
                    accentColor: emeraldAccent,
                    tooltip: 'تحديد الكل كمقروء',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      context
                          .read<NotificationCubit>()
                          .markAllNotificationsAsRead();
                    },
                  );
                }
                return _glassIconButton(
                  icon: Iconsax.refresh_2,
                  onTap: () {
                    context.read<NotificationCubit>().loadNotifications();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassIconButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? accentColor,
    String? tooltip,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: (accentColor ?? Colors.white).withOpacity(0.12),
                ),
              ),
              child: Icon(icon, color: accentColor ?? Colors.white, size: 19),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ambientBackgroundGradients() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cyanAccent.withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 320,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: purpleAccent.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              right: 10,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: emeraldAccent.withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// Notification Card (Glassmorphic Tile)
// =============================================================

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color amberAccent = Color(0xFFFBBF24);
  static const Color textMuted = Color(0xFF94A3B8);

  @override
  Widget build(BuildContext context) {
    final bool unread = !notification.isRead;

    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: const Color(0xFFF43F5E).withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF43F5E).withOpacity(0.4)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Iconsax.trash, color: Color(0xFFF43F5E), size: 22),
              SizedBox(width: 8),
              Text(
                'حذف',
                style: TextStyle(
                  color: Color(0xFFF43F5E),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              splashColor: cyanAccent.withOpacity(0.12),
              highlightColor: cyanAccent.withOpacity(0.05),
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: unread
                      ? cyanAccent.withOpacity(0.06)
                      : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: unread
                        ? cyanAccent.withOpacity(0.35)
                        : Colors.white.withOpacity(0.08),
                    width: unread ? 1.2 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // أيقونة نوع الإشعار الزجاجية
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: unread
                            ? cyanAccent.withOpacity(0.15)
                            : Colors.white.withOpacity(0.05),
                        border: Border.all(
                          color: unread
                              ? cyanAccent.withOpacity(0.4)
                              : Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: Icon(
                        _notificationIcon(notification.type),
                        color: unread ? cyanAccent : textMuted,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),

                    // محتوى الإشعار والتوقيت
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  notification.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.cairo(
                                    fontSize: 14.5,
                                    fontWeight: unread
                                        ? FontWeight.w900
                                        : FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              if (unread) ...[
                                const SizedBox(width: 6),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: cyanAccent,
                                    boxShadow: [
                                      BoxShadow(
                                        color: cyanAccent.withOpacity(0.6),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notification.body,
                            style: GoogleFonts.cairo(
                              fontSize: 12.5,
                              height: 1.5,
                              color: unread
                                  ? const Color(0xFFE2E8F0)
                                  : textMuted,
                              fontWeight: unread
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (notification.createdAt != null)
                                Row(
                                  children: [
                                    const Icon(
                                      Iconsax.clock,
                                      size: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatDate(notification.createdAt!),
                                      style: GoogleFonts.cairo(
                                        fontSize: 11,
                                        color: const Color(0xFF64748B),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              if (notification.type == 'customer_request' &&
                                  notification.referenceId != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cyanAccent.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: cyanAccent.withOpacity(0.25),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'عرض الطلب',
                                        style: GoogleFonts.cairo(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: cyanAccent,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Iconsax.arrow_left_2,
                                        size: 11,
                                        color: cyanAccent,
                                      ),
                                    ],
                                  ),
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
          ),
        ),
      ),
    ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.04, end: 0);
  }

  IconData _notificationIcon(String? type) {
    switch (type) {
      case 'customer_request':
        return Iconsax.shopping_cart;
      case 'order':
        return Iconsax.receipt_item;
      case 'message':
        return Iconsax.message;
      default:
        return Iconsax.notification;
    }
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');
    return '${localDate.day}/${localDate.month}/${localDate.year} - $hour:$minute';
  }
}

// =============================================================
// Empty Notifications (Frosted Glass Panel)
// =============================================================

class _EmptyNotifications extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _EmptyNotifications({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: const Color(0xFF38BDF8),
      backgroundColor: const Color(0xFF0F172A),
      onRefresh: onRefresh,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0xFF38BDF8).withOpacity(0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF38BDF8).withOpacity(0.28),
                        ),
                      ),
                      child: const Icon(
                        Iconsax.notification_bing,
                        color: Color(0xFF38BDF8),
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'لا توجد إشعارات حالياً',
                      style: GoogleFonts.cairo(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'ستظهر إشعارات طلبات الشراء، الرسائل، والتحديثات هنا فور وصولها.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        color: const Color(0xFF94A3B8),
                        fontSize: 12,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================
// Error View
// =============================================================

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFFF43F5E).withOpacity(0.3),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF43F5E).withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFF43F5E).withOpacity(0.28),
                      ),
                    ),
                    child: const Icon(
                      Iconsax.warning_2,
                      color: Color(0xFFF43F5E),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'تعذر تحميل الإشعارات',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF94A3B8),
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Iconsax.refresh, size: 16),
                    label: Text(
                      'إعادة المحاولة',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      foregroundColor: const Color(0xFF080C14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
