import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/jobs_data.dart';

class CreateJobCategoryScreen extends StatefulWidget {
  const CreateJobCategoryScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<CreateJobCategoryScreen> createState() =>
      _CreateJobCategoryScreenState();
}

class _CreateJobCategoryScreenState
    extends State<CreateJobCategoryScreen> {

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _queryController =
      TextEditingController();

  String _selectedRole = 'worker';

  File? _selectedImage;

  bool _isLoading = false;

  final Color primaryColor =
      const Color(0xFF6366F1);

  final Color secondaryColor =
      const Color(0xFF4F46E5);

  // ==========================================================
  // اختيار الصورة
  // ==========================================================

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final XFile? image =
        await picker.pickImage(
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى اختيار صورة للمهنة',
          ),
        ),
      );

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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم إنشاء المهنة بنجاح',
          ),
        ),
      );

      Navigator.pop(context, true);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'حدث خطأ: $e',
          ),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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
    return Scaffold(
      backgroundColor:
          const Color(0xFFF8FAFC),

      appBar: AppBar(
        elevation: 0,

        title: const Text(
          'إضافة مهنة جديدة',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryColor,
                secondaryColor,
              ],
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            children: [

              // =================================================
              // العنوان
              // =================================================

              const Text(
                'إنشاء فئة مهنية',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'أضف مهنة جديدة لتظهر لجميع المستخدمين.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 25),

              // =================================================
              // الصورة
              // =================================================

              GestureDetector(
                onTap: _pickImage,

                child: Container(
                  height: 220,

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(22),

                    border: Border.all(
                      color: Colors.grey.shade200,
                    ),
                  ),

                  clipBehavior:
                      Clip.antiAlias,

                  child: _selectedImage == null
                      ? Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [
                            Container(
                              width: 65,
                              height: 65,

                              decoration:
                                  BoxDecoration(
                                color: primaryColor
                                    .withOpacity(0.10),
                                shape: BoxShape.circle,
                              ),

                              child: Icon(
                                Icons
                                    .add_photo_alternate_outlined,
                                color: primaryColor,
                                size: 32,
                              ),
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'اختيار صورة المهنة',
                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              'JPG / PNG / WEBP',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        )
                      : Stack(
                          fit: StackFit.expand,

                          children: [
                            Image.file(
                              _selectedImage!,
                              fit: BoxFit.cover,
                            ),

                            Positioned(
                              right: 12,
                              top: 12,

                              child: Container(
                                decoration:
                                    const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),

                                child: IconButton(
                                  onPressed: _pickImage,
                                  icon: Icon(
                                    Icons.edit,
                                    color: primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 20),

              // =================================================
              // اسم المهنة
              // =================================================

              TextFormField(
                controller: _nameController,

                decoration:
                    InputDecoration(
                  labelText: 'اسم المهنة',
                  hintText:
                      'مثال: مهندس برمجيات',

                  prefixIcon: Icon(
                    Icons.work_outline,
                    color: primaryColor,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                    borderSide:
                        BorderSide.none,
                  ),
                ),

                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'أدخل اسم المهنة';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              // =================================================
              // Query
              // =================================================

              TextFormField(
                controller: _queryController,

                decoration:
                    InputDecoration(
                  labelText: 'Query',
                  hintText:
                      'مثال: مهندس برمجيات',

                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: primaryColor,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                    borderSide:
                        BorderSide.none,
                  ),
                ),

                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'أدخل query للمهنة';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              // =================================================
              // نوع المهنة (Role)
              // =================================================

              DropdownButtonFormField<String>(
                value: _selectedRole,

                decoration: InputDecoration(
                  labelText: 'نوع المهنة',

                  prefixIcon: Icon(
                    Icons.person_outline_rounded,
                    color: primaryColor,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),

                items: const [
                  DropdownMenuItem(
                    value: 'worker',
                    child: Text('عامل'),
                  ),
                  DropdownMenuItem(
                    value: 'teacher',
                    child: Text('معلم'),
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

              const SizedBox(height: 25),

              // =================================================
              // زر الإنشاء
              // =================================================

              SizedBox(
                height: 55,

                child: ElevatedButton(
                  onPressed:
                      _isLoading
                          ? null
                          : _createCategory,

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        primaryColor,

                    foregroundColor:
                        Colors.white,

                    elevation: 0,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                  ),

                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,

                          child:
                              CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [
                            Icon(
                              Icons.add_rounded,
                            ),

                            SizedBox(width: 8),

                            Text(
                              'إنشاء المهنة',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}