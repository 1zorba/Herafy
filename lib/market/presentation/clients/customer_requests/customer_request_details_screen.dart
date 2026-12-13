import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:chatApp/market/Logic/cubit/customer_request_details_cubit.dart';
import 'package:chatApp/market/Logic/cubit/customer_request_details_state.dart';
import 'package:chatApp/market/data/repositories/customer_request_details_repository.dart';
import 'package:chatApp/market/data/web/customer_request_details_web_service.dart';
import 'package:chatApp/market/constance/Api.dart';

class CustomerRequestDetailsScreen extends StatelessWidget {
  final int requestId;

  const CustomerRequestDetailsScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CustomerRequestDetailsCubit(
        repository: CustomerRequestDetailsRepository(
          webService: CustomerRequestDetailsWebService(),
        ),
      )..loadRequest(requestId),
      child: const _CustomerRequestDetailsView(),
    );
  }
}

class _CustomerRequestDetailsView extends StatelessWidget {
  const _CustomerRequestDetailsView();

  static const Color bgDark = Color(0xFF080C14);
  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color emeraldAccent = Color(0xFF10B981);
  static const Color errorAccent = Color(0xFFF43F5E);
  static const Color amberAccent = Color(0xFFFBBF24);
  static const Color textMuted = Color(0xFF94A3B8);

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
              child:
                  BlocBuilder<
                    CustomerRequestDetailsCubit,
                    CustomerRequestDetailsState
                  >(
                    builder: (context, state) {
                      if (state is CustomerRequestDetailsLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: cyanAccent,
                            strokeWidth: 2.2,
                          ),
                        );
                      }

                      if (state is CustomerRequestDetailsError) {
                        return _buildErrorState(context, state.message);
                      }

                      if (state is CustomerRequestDetailsLoaded) {
                        return _buildMainContent(context, state.request);
                      }

                      return const SizedBox.shrink();
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, dynamic request) {
    final listing = request.listing;
    final isPending = request.status == 'pending';

    return Column(
      children: [
        _buildAppBar(context, request.id),
        Expanded(
          child: RefreshIndicator(
            color: cyanAccent,
            backgroundColor: const Color(0xFF0F172A),
            onRefresh: () => context
                .read<CustomerRequestDetailsCubit>()
                .loadRequest(request.id),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 6, 16, isPending ? 90 : 24),
              children: [
                _buildHeroCard(request, listing),
                const SizedBox(height: 12),
                _buildPartiesRow(request),
                const SizedBox(height: 12),
                _buildDeliveryAndPricingGrid(request),
                if (_hasText(request.notes)) ...[
                  const SizedBox(height: 12),
                  _buildNotesCard(request.notes!),
                ],
                const SizedBox(height: 12),
                _buildMetadataCard(request),
              ],
            ),
          ),
        ),
        if (isPending) _buildBottomActionsDock(context, request.id),
      ],
    );
  }

  // ==========================================
  // Header & AppBar
  // ==========================================

  Widget _buildAppBar(BuildContext context, int id) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _glassIconButton(
            icon: Iconsax.arrow_right_3,
            onTap: () => Navigator.pop(context),
          ),
          Column(
            children: [
              Text(
                'تفاصيل طلب الشراء',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'رقم المعاملة: #$id',
                style: GoogleFonts.cairo(
                  color: cyanAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          _glassIconButton(
            icon: Iconsax.refresh_2,
            onTap: () =>
                context.read<CustomerRequestDetailsCubit>().loadRequest(id),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // Compact Hero: Listing & Status & Price
  // ==========================================

  Widget _buildHeroCard(dynamic request, dynamic listing) {
    final imageUrl = _resolveImage(listing?.displayImage);

    return _glassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 76,
                height: 76,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white.withOpacity(0.04),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Iconsax.image,
                          color: cyanAccent,
                          size: 24,
                        ),
                      )
                    : const Icon(
                        Iconsax.shopping_bag,
                        color: cyanAccent,
                        size: 24,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatusBadge(request.status),
                        Text(
                          '${_price(request.totalPrice)} ريال',
                          style: GoogleFonts.cairo(
                            color: cyanAccent,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      listing?.displayTitle ?? 'إعلان بدون عنوان',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'الكمية: ${request.quantity} وحدة × ${_price(request.unitPrice)} ريال',
                      style: GoogleFonts.cairo(
                        color: textMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_hasText(listing?.description)) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                listing.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  color: textMuted,
                  fontSize: 11.5,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // Parties Card: Customer & Seller in 1 row
  // ==========================================

  Widget _buildPartiesRow(dynamic request) {
    return _glassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: _buildPartyTile(
              label: 'العميل المشتري',
              name: request.customer?.name ?? 'عميل',
              phone: request.customer?.phone,
              email: request.customer?.email,
              avatar: _resolveImage(request.customer?.image),
              accentColor: emeraldAccent,
            ),
          ),
          Container(
            width: 1,
            height: 50,
            color: Colors.white.withOpacity(0.08),
          ),
          Expanded(
            child: _buildPartyTile(
              label: 'صاحب الإعلان (البائع)',
              name: request.seller?.name ?? 'البائع',
              phone: request.seller?.phone,
              email: request.seller?.email,
              avatar: _resolveImage(request.seller?.image),
              accentColor: cyanAccent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartyTile({
    required String label,
    required String name,
    required String? phone,
    required String? email,
    required String? avatar,
    required Color accentColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: accentColor.withOpacity(0.12),
                backgroundImage: avatar != null && avatar.isNotEmpty
                    ? NetworkImage(avatar)
                    : null,
                child: avatar == null || avatar.isEmpty
                    ? Icon(Iconsax.user, size: 14, color: accentColor)
                    : null,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    color: textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            phone ?? email ?? 'لا يوجد تواصل',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cairo(
              color: textMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // Delivery & Specs Grid
  // ==========================================

  Widget _buildDeliveryAndPricingGrid(dynamic request) {
    final locationParts = [
      if (_hasText(request.city)) request.city!,
      if (_hasText(request.district)) request.district!,
      if (_hasText(request.address)) request.address!,
    ];

    final locationStr = locationParts.isEmpty
        ? 'الموقع غير محدد'
        : locationParts.join('، ');

    return _glassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.location, color: amberAccent, size: 16),
              const SizedBox(width: 6),
              Text(
                'بيانات التوصيل والتسليم',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            locationStr,
            style: GoogleFonts.cairo(
              color: const Color(0xFFCBD5E1),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          if (request.lat != null && request.lng != null) ...[
            const SizedBox(height: 4),
            Text(
              'الإحداثيات: ${request.lat}, ${request.lng}',
              style: GoogleFonts.cairo(
                color: textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotesCard(String notes) {
    return _glassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.note_text, color: cyanAccent, size: 16),
              const SizedBox(width: 6),
              Text(
                'ملاحظات المشتري',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            notes,
            style: GoogleFonts.cairo(
              color: textMuted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataCard(dynamic request) {
    return _glassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (request.createdAt != null)
            Row(
              children: [
                const Icon(Iconsax.clock, color: textMuted, size: 13),
                const SizedBox(width: 5),
                Text(
                  'أُنشئ: ${_formatDate(request.createdAt!)}',
                  style: GoogleFonts.cairo(
                    color: textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          if (request.updatedAt != null)
            Text(
              'تحديث: ${_formatDate(request.updatedAt!)}',
              style: GoogleFonts.cairo(
                color: textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // Dock: Action Buttons
  // ==========================================

  Widget _buildBottomActionsDock(BuildContext context, int requestId) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          decoration: BoxDecoration(
            color: bgDark.withOpacity(0.85),
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.08)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildDecisionBtn(
                  title: 'قبول الطلب',
                  icon: Iconsax.tick_circle,
                  color: emeraldAccent,
                  onTap: () => _confirmAction(
                    context: context,
                    requestId: requestId,
                    status: 'accepted',
                    title: 'قبول الطلب',
                    message:
                        'هل أنت متأكد من رغبتك في قبول طلب الشراء والبدء بإجراءاته؟',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDecisionBtn(
                  title: 'رفض الطلب',
                  icon: Iconsax.close_circle,
                  color: errorAccent,
                  onTap: () => _confirmAction(
                    context: context,
                    requestId: requestId,
                    status: 'rejected',
                    title: 'رفض الطلب',
                    message:
                        'هل ترغب حقاً في رفض طلب الشراء؟ لا يمكن التراجع عن هذا الإجراء.',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDecisionBtn({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: color.withOpacity(0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              title,
              style: GoogleFonts.cairo(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // Confirmation Dialog
  // ==========================================

  Future<void> _confirmAction({
    required BuildContext context,
    required int requestId,
    required String status,
    required String title,
    required String message,
  }) async {
    final isAccept = status == 'accepted';
    final actionColor = isAccept ? emeraldAccent : errorAccent;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: actionColor.withOpacity(0.3)),
          ),
          title: Text(
            title,
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            message,
            style: GoogleFonts.cairo(
              color: textMuted,
              fontSize: 12.5,
              height: 1.6,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: Text(
                'إلغاء',
                style: GoogleFonts.cairo(
                  color: textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogCtx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: actionColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                isAccept ? 'تأكيد القبول' : 'تأكيد الرفض',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (result == true && context.mounted) {
      final cubit = context.read<CustomerRequestDetailsCubit>();
      final success = await cubit.updateRequestStatus(requestId, status);
      if (context.mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: actionColor,
            content: Text(
              isAccept ? 'تم قبول الطلب بنجاح' : 'تم رفض الطلب',
              style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
            ),
          ),
        );
      }
    }
  }

  // ==========================================
  // Helper Widgets
  // ==========================================

  Widget _buildStatusBadge(String status) {
    late String title;
    late Color color;

    switch (status) {
      case 'accepted':
        title = 'مقبول';
        color = emeraldAccent;
        break;
      case 'rejected':
        title = 'مرفوض';
        color = errorAccent;
        break;
      case 'cancelled':
        title = 'ملغي';
        color = Colors.grey;
        break;
      case 'completed':
        title = 'مكتمل';
        color = cyanAccent;
        break;
      default:
        title = 'قيد الانتظار';
        color = amberAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        title,
        style: GoogleFonts.cairo(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _glassIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: _glassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Iconsax.danger, color: errorAccent, size: 42),
              const SizedBox(height: 12),
              Text(
                'تعذر تحميل بيانات الطلب',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(color: textMuted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  final cubit = context.read<CustomerRequestDetailsCubit>();
                  cubit.loadRequest(cubit.request?.id ?? 0);
                },
                icon: const Icon(Iconsax.refresh, size: 16),
                label: Text(
                  'إعادة المحاولة',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cyanAccent,
                  foregroundColor: bgDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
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
              bottom: 60,
              left: -70,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: emeraldAccent.withOpacity(0.08),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // Formatter Utilities
  // ==========================================

  String? _resolveImage(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final value = path.trim();
    if (value.startsWith('http://') || value.startsWith('https://'))
      return value;
    if (value.startsWith('storage/')) return '${MarketApi.serverUrl}/$value';
    if (value.startsWith('/')) return '${MarketApi.serverUrl}$value';
    return '${MarketApi.serverUrl}/storage/$value';
  }

  String _price(dynamic val) {
    final numVal = double.tryParse(val.toString()) ?? 0.0;
    return numVal
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  }

  bool _hasText(String? val) => val != null && val.trim().isNotEmpty;

  String _formatDate(DateTime date) {
    final d = date.toLocal();
    return '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')} - ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }
}
