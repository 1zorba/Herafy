import 'dart:ui';
import 'package:chatApp/market/Logic/cubit/clients/customer_request_cubit.dart';
import 'package:chatApp/market/Logic/cubit/clients/customer_request_state.dart';
import 'package:chatApp/market/constance/Api.dart';
import 'package:chatApp/market/constance/colors.dart';
import 'package:chatApp/services/screen/Home/constance/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// الحزم الإبداعية المتوافقة مع هوية "حرفي"
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class CreateCustomerRequestScreen extends StatefulWidget {
  final int listingId;
  final String listingTitle;
  final double unitPrice;
  final String? listingImage;

  const CreateCustomerRequestScreen({
    super.key,
    required this.listingId,
    required this.listingTitle,
    required this.unitPrice,
    this.listingImage,
  });

  @override
  State<CreateCustomerRequestScreen> createState() =>
      _CreateCustomerRequestScreenState();
}

class _CreateCustomerRequestScreenState
    extends State<CreateCustomerRequestScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );

  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

 
  int get quantity {
    final value = int.tryParse(_quantityController.text);
    return value != null && value > 0 ? value : 1;
  }

  double get totalPrice {
    return widget.unitPrice * quantity;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _increaseQuantity() {
    setState(() {
      final current = quantity;
      _quantityController.text = (current + 1).toString();
    });
  }

  void _decreaseQuantity() {
    setState(() {
      final current = quantity;
      if (current > 1) {
        _quantityController.text = (current - 1).toString();
      }
    });
  }

  // بناء رابط الصورة الفردية الموحد بدقة
  String? _resolveSingleImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final value = path.trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    if (value.startsWith('storage/')) {
      return '${MarketApi.serverUrl}/$value';
    }
    if (value.startsWith('/')) {
      return '${MarketApi.serverUrl}$value';
    }
    return '${MarketApi.serverUrl}/storage/$value';
  }

  void _submitRequest() {
    if (!_formKey.currentState!.validate()) {
      _showCustomSnackBar('يرجى ملء الحقول المطلوبة للمتابعة', isError: true);
      return;
    }

    final cubit = context.read<CustomerRequestCubit>();

    cubit.createCustomerRequest(
      listingId: widget.listingId,
      quantity: quantity,
      city: _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      district: _districtController.text.trim().isEmpty
          ? null
          : _districtController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      lat: null,
      lng: null,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );
  }

  void _showCustomSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Iconsax.danger : Iconsax.tick_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFEF4444) : primaryColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocListener<CustomerRequestCubit, CustomerRequestState>(
        listener: (context, state) {
          if (state is CustomerRequestCreateSuccess) {
            _showCustomSnackBar('تم إرسال طلب الشراء بنجاح');
            Navigator.pop(context, state.request);
          }

          if (state is CustomerRequestCreateError) {
            _showCustomSnackBar(state.message, isError: true);
          }
        },
        child: Scaffold(
          backgroundColor: MarketColors.dark,
          body: Stack(
            children: [
              // تدرجات ضوئية خلفية فاخرة (Ambient Glows)
              Positioned(
                top: -80,
                right: -50,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primaryColor.withOpacity(0.3),
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                left: -60,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentCyan.withOpacity(0.18),
                  ),
                ),
              ),

              // طبقة بلور زجاجية ناعمة
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 55, sigmaY: 55),
                  child: Container(color: Colors.black.withOpacity(0.15)),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    // شريط علوي زجاجي متناسق مع التطبيق
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.15),
                                ),
                              ),
                              child: const Icon(
                                Iconsax.arrow_right_3,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            'طلب شراء منتج',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 40),
                        ],
                      ),
                    ),

                    Expanded(
                      child: BlocBuilder<CustomerRequestCubit, CustomerRequestState>(
                        builder: (context, state) {
                          final isLoading =
                              state is CustomerRequestCreateLoading;

                          return Form(
                            key: _formKey,
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // كرت المنتج مع الصورة المفردة وفصل الأسطر
                                  _buildListingCard()
                                      .animate()
                                      .fadeIn(duration: 400.ms)
                                      .slideY(begin: 0.08, end: 0),

                                  const SizedBox(height: 24),

                                  _buildSectionTitle(
                                    icon: Iconsax.box,
                                    title: 'تفاصيل الطلب والكمية',
                                  ),
                                  const SizedBox(height: 12),
                                  _buildQuantityCard()
                                      .animate()
                                      .fadeIn(delay: 100.ms)
                                      .slideY(begin: 0.08, end: 0),

                                  const SizedBox(height: 24),

                                  _buildSectionTitle(
                                    icon: Iconsax.location,
                                    title: 'معلومات التوصيل والاستلام',
                                  ),
                                  const SizedBox(height: 12),

                                  _buildTextField(
                                    controller: _cityController,
                                    label: 'المدينة *',
                                    hint: 'مثال: صنعاء',
                                    icon: Iconsax.building,
                                    isRequired: true,
                                  ),
                                  const SizedBox(height: 14),

                                  _buildTextField(
                                    controller: _districtController,
                                    label: 'المديرية / الحي *',
                                    hint: 'مثال: السبعين',
                                    icon: Iconsax.map_1,
                                    isRequired: true,
                                  ),
                                  const SizedBox(height: 14),

                                  _buildTextField(
                                    controller: _addressController,
                                    label: 'العنوان التفصيلي *',
                                    hint: 'اكتب اسم الشارع أو معالم واضحة',
                                    icon: Iconsax.home,
                                    maxLines: 2,
                                    isRequired: true,
                                  ),

                                  const SizedBox(height: 24),

                                  _buildSectionTitle(
                                    icon: Iconsax.edit_2,
                                    title: 'ملاحظات إضافية (اختياري)',
                                  ),
                                  const SizedBox(height: 12),

                                  _buildTextField(
                                    controller: _notesController,
                                    label: 'ملاحظات للتاجر',
                                    hint:
                                        'مثال: يرجى التوصيل في الفترة المسائية',
                                    icon: Iconsax.note_text,
                                    maxLines: 3,
                                    isRequired: false,
                                  ),

                                  const SizedBox(height: 28),

                                  // كرت الإجمالي بعد إنزال السعر ووحدات الطلب في أسطر مستقلة
                                  _buildTotalCard()
                                      .animate()
                                      .fadeIn(delay: 200.ms)
                                      .scale(begin: const Offset(0.95, 0.95)),

                                  const SizedBox(height: 28),

                                  // زر إرسال الطلب المتوهج
                                  Container(
                                    height: 56,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      gradient: LinearGradient(
                                        colors: [primaryColor, accentCyan],
                                        begin: Alignment.centerRight,
                                        end: Alignment.centerLeft,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: primaryColor.withOpacity(0.45),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: isLoading
                                          ? null
                                          : _submitRequest,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                      ),
                                      child: isLoading
                                          ? const SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Iconsax.send_1,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'إرسال طلب الشراء الآن',
                                                  style: GoogleFonts.cairo(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.white,
                                                    letterSpacing: 0.3,
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ).animate().fadeIn(delay: 300.ms),

                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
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

  // كرت المنتج مع جلب صورة واحدة فقط وإنزال السعر والوصف في أسطر مستقلة
  Widget _buildListingCard() {
    final singleImageUrl = _resolveSingleImageUrl(widget.listingImage);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عرض صورة واحدة فقط
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            clipBehavior: Clip.antiAlias,
            child: singleImageUrl != null && singleImageUrl.isNotEmpty
                ? Image.network(
                    singleImageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Iconsax.image, size: 30, color: accentCyan);
                    },
                  )
                : Icon(Iconsax.shopping_bag, size: 30, color: accentCyan),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // عنوان المنتج في سطر
                Text(
                  widget.listingTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),

                // السعر في سطر لوحده
                Text(
                  '${_formatPrice(widget.unitPrice)} ريال',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: accentCyan,
                  ),
                ),
                const SizedBox(height: 3),

                // تصنيف السعر في سطر لوحده
                Text(
                  'سعر الوحدة الواحدة',
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    color: Colors.white.withOpacity(0.55),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الكمية المطلوبة',
                  style: GoogleFonts.cairo(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'حدد عدد الوحدات المراد طلبها',
                  style: GoogleFonts.cairo(
                    fontSize: 11.5,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: _decreaseQuantity,
                  icon: const Icon(Icons.remove, size: 18),
                  color: Colors.white,
                ),
                SizedBox(
                  width: 40,
                  child: TextField(
                    controller: _quantityController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: accentCyan,
                    ),
                    decoration: const InputDecoration(border: InputBorder.none),
                    onChanged: (_) {
                      setState(() {});
                    },
                  ),
                ),
                IconButton(
                  onPressed: _increaseQuantity,
                  icon: const Icon(Icons.add, size: 18),
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, color: accentCyan, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    required bool isRequired,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: GoogleFonts.cairo(
        fontWeight: FontWeight.w700,
        fontSize: 14,
        color: Colors.white,
      ),
      validator: (value) {
        if (isRequired && (value == null || value.trim().isEmpty)) {
          return 'هذا الحقل مطلوب ولا يمكن تركه فارغاً';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: GoogleFonts.cairo(
          fontSize: 13,
          color: Colors.white.withOpacity(0.7),
          fontWeight: FontWeight.w600,
        ),
        hintStyle: GoogleFonts.cairo(
          fontSize: 12.5,
          color: Colors.white.withOpacity(0.35),
        ),
        prefixIcon: Icon(icon, color: accentCyan, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.12),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: accentCyan, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.8),
        ),
        errorStyle: GoogleFonts.cairo(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: const Color(0xFFEF4444),
        ),
      ),
    );
  }

  // كرت الإجمالي بعد إنزال السعر وعدد الوحدات كل منهما في سطر مستقل
  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // السطر الأول: عنوان المبلغ الإجمالي
          Text(
            'المبلغ الإجمالي للطلب',
            style: GoogleFonts.cairo(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),

          // السطر الثاني: السعر الإجمالي في سطر مستقل بخط بارز
          Text(
            '${_formatPrice(totalPrice)} ريال',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),

          // السطر الثالث: عدد الوحدات المحسوبة في سطر مستقل
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Text(
              'الكمية المحسوبة: $quantity وحدة (${_formatPrice(widget.unitPrice)} ريال لكل وحدة)',
              style: GoogleFonts.cairo(
                color: accentCyan,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double value) {
    return value
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
  }
}
