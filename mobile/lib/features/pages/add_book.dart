import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/books/data/book_repository.dart';
import 'package:mobile/models/category.dart';

class AddBookPage extends StatefulWidget {
  const AddBookPage({super.key});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  static const String _addNewCategoryValue = '__add_new_category__';
  static const List<String> _defaultCategories = [
    'Novels',
    'History',
    'Programming',
    'Science',
    'Self-Development',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _isbnController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _countController = TextEditingController(text: '1');
  final TextEditingController _pagesController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();
  final TextEditingController _newCategoryController = TextEditingController();

  List<String> _categories = List<String>.from(_defaultCategories);
  String? _selectedCategory = _defaultCategories.first;
  bool _isLoadingCategories = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadCategoriesFromBackend();
  }

  String _tr(BuildContext context, {required String en, required String ar}) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    return isRtl ? ar : en;
  }

  String _categoryLabel(BuildContext context, String category) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    if (!isRtl) return category;

    switch (category) {
      case 'Novels':
        return 'روايات';
      case 'History':
        return 'تاريخ';
      case 'Programming':
        return 'برمجة';
      case 'Science':
        return 'علوم';
      case 'Self-Development':
        return 'تطوير الذات';
      default:
        return category;
    }
  }

Future<void> _loadCategoriesFromBackend() async {
  final Set<String> mergedCategories = Set<String>.from(_defaultCategories);

  try {
    final BooksRepository repo = BooksRepository(ApiClient());
    final List<CategoryModel> remoteCategories = await repo.getCategories();

    if (!mounted) return;

    for (final CategoryModel cat in remoteCategories) {
      // إذا كان عندك حقل واضح مثل cat.name أو cat.title بدّليه هون
      final String name = cat.toString().trim();
      if (name.isNotEmpty && !name.startsWith('Instance of')) {
        mergedCategories.add(name);
      }
    }
  } catch (_) {
    if (!mounted) return;
  }

  final List<String> finalList = mergedCategories.toList();

  setState(() {
    _categories = finalList;
    if (_selectedCategory == null || !_categories.contains(_selectedCategory)) {
      _selectedCategory = _categories.isNotEmpty ? _categories.first : null;
    }
    _isLoadingCategories = false;
  });
}

  Future<void> _showAddCategoryDialog() async {
    _newCategoryController.clear();
    String? errorText;

    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color primaryColor =
        isDark ? AppTheme.darkAccent : MyColors.basicColor;
    final Color onPrimaryColor =
        isDark ? AppTheme.darkBackgroundTop : Colors.white;

    final String? createdCategory = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              backgroundColor: theme.colorScheme.surface,
              title: Text(
                _tr(context, en: 'Add New Category', ar: 'إضافة تصنيف جديد'),
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
              content: TextField(
                controller: _newCategoryController,
                style: TextStyle(color: theme.colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: _tr(
                    context,
                    en: 'Enter category name',
                    ar: 'أدخل اسم التصنيف',
                  ),
                  errorText: errorText,
                ),
                onSubmitted: (_) {
                  final String trimmed = _newCategoryController.text.trim();
                  if (trimmed.isEmpty) {
                    setDialogState(() {
                      errorText = _tr(
                        context,
                        en: 'Please enter a category name',
                        ar: 'يرجى إدخال اسم التصنيف',
                      );
                    });
                    return;
                  }
                  Navigator.of(dialogContext).pop(trimmed);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    _tr(context, en: 'Cancel', ar: 'إلغاء'),
                    style: TextStyle(color: primaryColor),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final String trimmed = _newCategoryController.text.trim();
                    if (trimmed.isEmpty) {
                      setDialogState(() {
                        errorText = _tr(
                          context,
                          en: 'Please enter a category name',
                          ar: 'يرجى إدخال اسم التصنيف',
                        );
                      });
                      return;
                    }
                    Navigator.of(dialogContext).pop(trimmed);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: onPrimaryColor,
                  ),
                  child: Text(_tr(context, en: 'Add', ar: 'إضافة')),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || createdCategory == null || createdCategory.isEmpty) {
      return;
    }

    final String existingMatch = _categories.firstWhere(
      (item) => item.toLowerCase() == createdCategory.toLowerCase(),
      orElse: () => '',
    );

    setState(() {
      if (existingMatch.isNotEmpty) {
        _selectedCategory = existingMatch;
      } else {
        _categories.add(createdCategory);
        _selectedCategory = createdCategory;
      }
    });
  }

  @override
  void dispose() {
    _isbnController.dispose();
    _titleController.dispose();
    _authorController.dispose();
    _priceController.dispose();
    _countController.dispose();
    _pagesController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    _newCategoryController.dispose();
    super.dispose();
  }

  Future<void> _onAddBookPressed() async {
    if (_isSubmitting) return;

    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr(context, en: 'Please select a category', ar: 'يرجى اختيار تصنيف'),
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final String isbnText = _isbnController.text.trim();
      final String priceText = _priceController.text.trim();
      final int count = int.tryParse(_countController.text.trim()) ?? 1;
      final int pages = int.tryParse(_pagesController.text.trim()) ?? 0;
      final String coverUrlText = _imageController.text.trim();

      final BookModel book = BookModel(
        id: 0,
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        isbn: isbnText.isEmpty ? null : isbnText,
        categories: <dynamic>[_selectedCategory!],
        price: priceText,
        numberOfPages: pages,
        totalQuantity: count,
        availableQuantity: count,
        description: _descriptionController.text.trim(),
        coverUrl: coverUrlText.isEmpty ? null : coverUrlText,
        createdAt: DateTime.now().toIso8601String(),
      );

      // مكان ربط الـ API (مثلاً await addBook(book))
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      final String categoryPreview = book.categories.join(', ');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr(
              context,
              en: 'Book "${book.title}" ($categoryPreview) | ISBN: ${book.isbn ?? '-'} is ready to add',
              ar: 'الكتاب "${book.title}" ($categoryPreview) | ISBN: ${book.isbn ?? '-'} جاهز للإضافة',
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  InputDecoration _buildInputDecoration({
    required BuildContext context,
    required String label,
    required String hint,
    required IconData prefixIcon,
  }) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Color fillColor =
        isDark ? AppTheme.darkSurfaceElevated : Colors.white;
    final Color borderColor =
        isDark ? AppTheme.darkBorder : MyColors.color4;
    final Color iconColor =
        isDark ? AppTheme.darkAccent : MyColors.basicColor;
    final Color hintColor =
        isDark ? AppTheme.darkTextSecondary : MyColors.hintColor;
    final Color labelColor =
        isDark ? AppTheme.darkTextSecondary : MyColors.basicColor;
    final Color errorColor = theme.colorScheme.error;

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: labelColor),
      hintText: hint,
      hintStyle: TextStyle(color: hintColor),
      prefixIcon: Icon(prefixIcon, color: iconColor),
      filled: true,
      fillColor: fillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: iconColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: errorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: errorColor, width: 1.5),
      ),
    );
  }

  Widget _buildIsbnCard(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Color cardColor = isDark
        ? AppTheme.darkSurface.withValues(alpha: 0.95)
        : Colors.white.withValues(alpha: 0.92);
    final Color borderColor =
        isDark ? AppTheme.darkBorder : MyColors.color4;
    final Color accentColor =
        isDark ? AppTheme.darkAccent : MyColors.basicColor;
    final Color titleColor =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final Color iconBoxBg = isDark
        ? AppTheme.darkSurfaceElevated
        : MyColors.color3.withValues(alpha: 0.45);
    final Color shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.25)
        : Colors.black.withValues(alpha: 0.03);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.qr_code_2_rounded, size: 18, color: accentColor),
              const SizedBox(width: 6),
              Text(
                'ISBN',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBoxBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 20,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextFormField(
                    controller: _isbnController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: titleColor),
                    decoration: _buildInputDecoration(
                      context: context,
                      label: _tr(context, en: 'ISBN Number', ar: 'رقم ISBN'),
                      hint: 'e.g. 9789770940374',
                      prefixIcon: Icons.tag_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return _tr(
                          context,
                          en: 'Please enter the ISBN number',
                          ar: 'يرجى إدخال رقم ISBN',
                        );
                      }
                      return null;
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    final Color accentColor =
        isDark ? AppTheme.darkAccent : MyColors.basicColor;
    final Color primaryTextColor =
        isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final Color surfaceColor =
        isDark ? AppTheme.darkSurface : Colors.white;
    final Color buttonTextColor =
        isDark ? AppTheme.darkBackgroundTop : Colors.white;

    final List<DropdownMenuItem<String>> dropdownItems = [
      ..._categories.map(
        (category) => DropdownMenuItem<String>(
          value: category,
          child: Text(_categoryLabel(context, category)),
        ),
      ),
      DropdownMenuItem<String>(
        value: _addNewCategoryValue,
        child: Row(
          children: [
            Icon(Icons.add, size: 18, color: accentColor),
            const SizedBox(width: 6),
            Text(
              _tr(context, en: 'Add new category', ar: 'إضافة تصنيف جديد'),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    ];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppTheme.pageGradientColors(context),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: surfaceColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isRtl ? Icons.chevron_right : Icons.chevron_left,
                            color: primaryTextColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        _tr(context, en: 'Add a New Book', ar: 'إضافة كتاب جديد'),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: primaryTextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  _buildIsbnCard(context),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _titleController,
                    style: TextStyle(color: primaryTextColor),
                    decoration: _buildInputDecoration(
                      context: context,
                      label: _tr(context, en: 'Book Title', ar: 'عنوان الكتاب'),
                      hint: _tr(
                        context,
                        en: 'Enter book title',
                        ar: 'أدخل عنوان الكتاب',
                      ),
                      prefixIcon: Icons.menu_book_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return _tr(
                          context,
                          en: 'Please enter the book title',
                          ar: 'يرجى إدخال عنوان الكتاب',
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _authorController,
                    style: TextStyle(color: primaryTextColor),
                    decoration: _buildInputDecoration(
                      context: context,
                      label: _tr(context, en: 'Author', ar: 'المؤلف'),
                      hint: _tr(
                        context,
                        en: 'Enter author name',
                        ar: 'أدخل اسم المؤلف',
                      ),
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return _tr(
                          context,
                          en: 'Please enter the author name',
                          ar: 'يرجى إدخال اسم المؤلف',
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  _isLoadingCategories
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: CircularProgressIndicator(color: accentColor),
                          ),
                        )
                      : DropdownButtonFormField<String>(
                          key: ValueKey('${_categories.length}_$_selectedCategory'),
                          initialValue: _selectedCategory,
                          dropdownColor: surfaceColor,
                          style: TextStyle(color: primaryTextColor),
                          decoration: _buildInputDecoration(
                            context: context,
                            label: _tr(context, en: 'Category', ar: 'التصنيف'),
                            hint: _tr(
                              context,
                              en: 'Select category',
                              ar: 'اختر التصنيف',
                            ),
                            prefixIcon: Icons.category_outlined,
                          ),
                          items: dropdownItems,
                          onChanged: (value) {
                            if (value == null) return;
                            if (value == _addNewCategoryValue) {
                              _showAddCategoryDialog();
                              return;
                            }
                            setState(() {
                              _selectedCategory = value;
                            });
                          },
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty ||
                                value == _addNewCategoryValue) {
                              return _tr(
                                context,
                                en: 'Please select a category',
                                ar: 'يرجى اختيار تصنيف',
                              );
                            }
                            return null;
                          },
                        ),
                  const SizedBox(height: 14),

                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: primaryTextColor),
                      decoration: _buildInputDecoration(
                        context: context,
                        label: _tr(context, en: 'Price (SYP)', ar: 'السعر (ل.س)'),
                        hint: 'e.g. 150',
                        prefixIcon: Icons.payments_outlined,
                      ),
                      validator: (value) {
                        final String text = value?.trim() ?? '';
                        if (text.isEmpty) {
                          return _tr(
                            context,
                            en: 'Please enter the price',
                            ar: 'يرجى إدخال السعر',
                          );
                        }
                        final int? parsed = int.tryParse(text);
                        if (parsed == null || parsed <= 0) {
                          return _tr(
                            context,
                            en: 'Price must be greater than 0',
                            ar: 'يجب أن يكون السعر أكبر من 0',
                          );
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: TextFormField(
                            controller: _countController,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: primaryTextColor),
                            decoration: _buildInputDecoration(
                              context: context,
                              label: _tr(
                                context,
                                en: 'Copies Count',
                                ar: 'عدد النسخ',
                              ),
                              hint: '1',
                              prefixIcon: Icons.format_list_numbered,
                            ),
                            validator: (value) {
                              final String text = value?.trim() ?? '';
                              if (text.isEmpty) {
                                return _tr(context, en: 'Required', ar: 'مطلوب');
                              }
                              final int? parsed = int.tryParse(text);
                              if (parsed == null || parsed <= 0) {
                                return _tr(
                                  context,
                                  en: 'Must be > 0',
                                  ar: 'أكبر من 0',
                                );
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: TextFormField(
                            controller: _pagesController,
                            keyboardType: TextInputType.number,
                            style: TextStyle(color: primaryTextColor),
                            decoration: _buildInputDecoration(
                              context: context,
                              label: _tr(context, en: 'Pages', ar: 'الصفحات'),
                              hint: 'e.g. 250',
                              prefixIcon: Icons.auto_stories_outlined,
                            ),
                            validator: (value) {
                              final String text = value?.trim() ?? '';
                              if (text.isEmpty) {
                                return _tr(context, en: 'Required', ar: 'مطلوب');
                              }
                              final int? parsed = int.tryParse(text);
                              if (parsed == null || parsed <= 0) {
                                return _tr(
                                  context,
                                  en: 'Pages must be greater than 0',
                                  ar: 'يجب أن يكون أكبر من 0',
                                );
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    style: TextStyle(color: primaryTextColor),
                    decoration: _buildInputDecoration(
                      context: context,
                      label: _tr(
                        context,
                        en: 'Description (Optional)',
                        ar: 'الوصف (اختياري)',
                      ),
                      hint: _tr(
                        context,
                        en: 'Short summary about the book...',
                        ar: 'ملخص قصير عن الكتاب...',
                      ),
                      prefixIcon: Icons.description_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),

                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextFormField(
                      controller: _imageController,
                      style: TextStyle(color: primaryTextColor),
                      decoration: _buildInputDecoration(
                        context: context,
                        label: _tr(
                          context,
                          en: 'Cover Image URL (Optional)',
                          ar: 'رابط صورة الغلاف (اختياري)',
                        ),
                        hint: 'https://...',
                        prefixIcon: Icons.image_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _onAddBookPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: buttonTextColor,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isSubmitting
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: buttonTextColor,
                              ),
                            )
                          : Text(
                              _tr(context, en: 'Add Book', ar: 'إضافة كتاب'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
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
}