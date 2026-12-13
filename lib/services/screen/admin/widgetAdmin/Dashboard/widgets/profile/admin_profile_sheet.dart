import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';

import 'admin_avatar.dart';
import 'profile_text_field.dart';

class AdminProfileSheet extends StatefulWidget {
  final String adminName;
  final String adminEmail;
  final String? adminImage;

  final Future<void> Function(String name, String email, File? image) onSave;

  const AdminProfileSheet({
    super.key,
    required this.adminName,
    required this.adminEmail,
    this.adminImage,
    required this.onSave,
  });

  @override
  State<AdminProfileSheet> createState() => _AdminProfileSheetState();
}

class _AdminProfileSheetState extends State<AdminProfileSheet> {
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  final ImagePicker _imagePicker = ImagePicker();

  File? _selectedImage;

  bool isSaving = false;
  bool isPickingImage = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.adminName);
    emailController = TextEditingController(text: widget.adminEmail);
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // اختيار صورة من المعرض
  Future<void> _pickImage() async {
    if (isSaving || isPickingImage) return;

    try {
      setState(() => isPickingImage = true);

      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (!mounted) return;

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر اختيار الصورة: $e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isPickingImage = false);
      }
    }
  }

  // حفظ التعديلات
  Future<void> _save() async {
    if (isSaving) return;

    final name = nameController.text.trim();
    final email = emailController.text.trim();

    if (name.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال الاسم والبريد الإلكتروني'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      await widget.onSave(name, email, _selectedImage);

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تم حفظ التعديلات بنجاح'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF10B981),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر حفظ التعديلات: $e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 32),
              decoration: BoxDecoration(
                color: const Color(0xFF0B111E).withOpacity(0.96),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHandle(),

                    const SizedBox(height: 20),

                    _buildTitle(),

                    const SizedBox(height: 24),

                    _buildAvatar(),

                    const SizedBox(height: 24),

                    ProfileTextField(
                      controller: nameController,
                      label: 'الاسم الكامل',
                      icon: Iconsax.user,
                    ),

                    const SizedBox(height: 16),

                    ProfileTextField(
                      controller: emailController,
                      label: 'البريد الإلكتروني',
                      icon: Iconsax.sms,
                    ),

                    const SizedBox(height: 26),

                    _buildSaveButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 44,
        height: 4.5,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.25),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'تعديل ملف المدير',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),

        InkWell(
          onTap: isSaving ? null : () => Navigator.pop(context),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Iconsax.close_circle,
              size: 18,
              color: Colors.white70,
            ),
          ),
        ),
      ],
    );
  }

  // صورة المدير ومعاينة الصورة الجديدة
  Widget _buildAvatar() {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 94,
                height: 94,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF38BDF8), width: 2),
                ),
                child: ClipOval(
                  child: _selectedImage != null
                      ? Image.file(
                          _selectedImage!,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                        )
                      : AdminAvatar(size: 90, imageUrl: widget.adminImage),
                ),
              ),

              Positioned(
                bottom: 0,
                left: 0,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF38BDF8).withOpacity(0.35),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: isPickingImage
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF080C14),
                            ),
                          )
                        : const Icon(
                            Iconsax.camera,
                            size: 16,
                            color: Color(0xFF080C14),
                          ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            _selectedImage == null
                ? 'اضغط على الكاميرا لتغيير الصورة'
                : 'تم اختيار صورة جديدة',
            style: TextStyle(
              color: _selectedImage == null
                  ? Colors.white54
                  : const Color(0xFF38BDF8),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isSaving ? null : _save,
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF38BDF8).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF080C14),
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Iconsax.tick_circle,
                        color: Color(0xFF080C14),
                        size: 19,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'حفظ التغييرات',
                        style: TextStyle(
                          color: Color(0xFF080C14),
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
