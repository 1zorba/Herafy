import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/jobs_data.dart';

class CreateJobCategoryScreen extends StatefulWidget {
  const CreateJobCategoryScreen({super.key});

  @override
  State<CreateJobCategoryScreen> createState() =>
      _CreateJobCategoryScreenState();
}

class _CreateJobCategoryScreenState extends State<CreateJobCategoryScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _queryController = TextEditingController();

  String _selectedRole = 'worker';
  File? _selectedImage;
  bool _isLoading = false;

  // ==========================================================
  // اختيار الصورة
  // ==========================================================

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null) return;

    setState(() {
      _selectedImage = File(image.path);
    });
  }

  // ==========================================================
  // إنشاء المهنة
  // ==========================================================

  Future<void> _createCategory() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedImage == null) {
      _showMessage('يرجى اختيار صورة للمهنة', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await createJobCategory(
        name: _nameController.text.trim(),
        query: _queryController.text.trim(),
        role: _selectedRole,
        imagePath: _selectedImage!.path,
      );

      if (!mounted) return;

      _showMessage('تم إنشاء المهنة بنجاح', isError: false);

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage('حدث خطأ: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Iconsax.warning_2 : Iconsax.tick_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError
            ? const Color(0xFFF43F5E)
            : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  // ==========================================================
  // UI
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF080C14),
        body: Stack(
          children: [
            _ambientBackgroundGradients(),
            SafeArea(
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  _buildGlassAppBar(),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHeroBanner(),
                            const SizedBox(height: 20),
                            _buildImagePickerBox(),
                            const SizedBox(height: 20),
                            _buildFormCard(),
                            const SizedBox(height: 24),
                            _buildSubmitButton(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // Glass AppBar
  // ==========================================================

  Widget _buildGlassAppBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _glassIconButton(
              icon: Iconsax.arrow_right_3,
              onTap: () {
                if (Navigator.canPop(context)) Navigator.pop(context);
              },
            ),
            const Column(
              children: [
                Text(
                  'إضافة فئة مهنية',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'تعريف مهنة رئيسية في النظام',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                ),
              ],
            ),
            const SizedBox(width: 44), // للحفاظ على التوازن البصري للمنتصف
          ],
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
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // Hero Banner
  // ==========================================================

  Widget _buildHeroBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF38BDF8).withOpacity(0.14),
                Colors.white.withOpacity(0.02),
              ],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFF38BDF8).withOpacity(0.28),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF38BDF8).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF38BDF8).withOpacity(0.3),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.folder_add,
                            color: Color(0xFF38BDF8),
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'إعداد الفئات',
                            style: TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'إنشاء تصنيف مهني',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'أضف بيانات المهنة وصورتها المعبرة لتظهر لكافة المستخدمين.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF94A3B8),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF38BDF8).withOpacity(0.35),
                  ),
                ),
                child: const Icon(
                  Iconsax.category_2,
                  color: Color(0xFF38BDF8),
                  size: 26,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // صندوق اختيار الصورة الزجاجي
  // ==========================================================

  Widget _buildImagePickerBox() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _pickImage,
            borderRadius: BorderRadius.circular(22),
            splashColor: const Color(0xFF38BDF8).withOpacity(0.12),
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: _selectedImage != null
                      ? const Color(0xFF38BDF8).withOpacity(0.4)
                      : Colors.white.withOpacity(0.1),
                  width: 1.2,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: _selectedImage == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: const Color(0xFF38BDF8).withOpacity(0.12),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF38BDF8).withOpacity(0.25),
                            ),
                          ),
                          child: const Icon(
                            Iconsax.gallery_add,
                            color: Color(0xFF38BDF8),
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'اختيار صورة الأيقونة / المهنة',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'اضغط لتحديد ملف (PNG, JPG, WEBP)',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(_selectedImage!, fit: BoxFit.cover),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.5),
                                Colors.transparent,
                                Colors.black.withOpacity(0.6),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          right: 14,
                          top: 14,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.4),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Iconsax.edit,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'تغيير الصورة',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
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
      ),
    );
  }

  // ==========================================================
  // بطاقة النموذج وحقول الإدخال
  // ==========================================================

  Widget _buildFormCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInputLabel('اسم المهنة', Iconsax.text),
              const SizedBox(height: 8),
              _buildGlassTextFormField(
                controller: _nameController,
                hint: 'مثال: مهندس برمجيات',
                icon: Iconsax.briefcase,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'أدخل اسم المهنة';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              _buildInputLabel('كلمة البحث (Query)', Iconsax.search_normal),
              const SizedBox(height: 8),
              _buildGlassTextFormField(
                controller: _queryController,
                hint: 'مثال: software_engineer',
                icon: Iconsax.code,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'أدخل query للمهنة';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              _buildInputLabel('نوع المهنة (Role)', Iconsax.user_tag),
              const SizedBox(height: 8),
              _buildRoleDropdown(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 15, color: const Color(0xFF38BDF8)),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildGlassTextFormField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 13.5),
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5),
          prefixIcon: Icon(icon, color: const Color(0xFF38BDF8), size: 19),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          errorStyle: const TextStyle(color: Color(0xFFF43F5E), fontSize: 11),
        ),
      ),
    );
  }

  Widget _buildRoleDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedRole,
          isExpanded: true,
          dropdownColor: const Color(0xFF0B111E),
          icon: const Icon(
            Iconsax.arrow_down_1,
            color: Color(0xFF94A3B8),
            size: 18,
          ),
          items: const [
            DropdownMenuItem(
              value: 'worker',
              child: Row(
                children: [
                  Icon(Iconsax.user_edit, color: Color(0xFF38BDF8), size: 18),
                  SizedBox(width: 10),
                  Text(
                    'عامل',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            DropdownMenuItem(
              value: 'teacher',
              child: Row(
                children: [
                  Icon(Iconsax.teacher, color: Color(0xFF38BDF8), size: 18),
                  SizedBox(width: 10),
                  Text(
                    'معلم',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedRole = value;
              });
            }
          },
        ),
      ),
    );
  }

  // ==========================================================
  // زر الإنشاء والتأكيد
  // ==========================================================

  Widget _buildSubmitButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isLoading ? null : _createCategory,
            borderRadius: BorderRadius.circular(18),
            splashColor: Colors.white.withOpacity(0.12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isLoading
                      ? [
                          const Color(0xFF38BDF8).withOpacity(0.25),
                          const Color(0xFF0284C7).withOpacity(0.25),
                        ]
                      : [const Color(0xFF38BDF8), const Color(0xFF0284C7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: _isLoading
                    ? []
                    : [
                        BoxShadow(
                          color: const Color(0xFF38BDF8).withOpacity(0.28),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
              ),
              child: Center(
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Color(0xFF080C14),
                          strokeWidth: 2.4,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Iconsax.add_circle,
                            size: 20,
                            color: Color(0xFF080C14),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'إنشاء المهنة',
                            style: TextStyle(
                              color: Color(0xFF080C14),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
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

  // ==========================================================
  // خلفية التوهج المحيطية البلورية
  // ==========================================================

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
                  color: const Color(0xFF38BDF8).withOpacity(0.12),
                ),
              ),
            ),
            Positioned(
              top: 300,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFA855F7).withOpacity(0.08),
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
                  color: const Color(0xFF34D399).withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
