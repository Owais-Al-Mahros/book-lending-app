import 'package:flutter/material.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/pages/home_page/book_service.dart';
import 'package:mobile/models/book.dart';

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

  @override
  void initState() {
    super.initState();
    _loadCategoriesFromBackend();
  }

  Future<void> _loadCategoriesFromBackend() async {
    final List<BookModel>? books = await getAllBooks();

    if (!mounted) return;

    final Set<String> mergedCategories = Set<String>.from(_defaultCategories);

    if (books != null && books.isNotEmpty) {
      for (final BookModel book in books) {
        final String category = book.category.trim();
        if (category.isNotEmpty) {
          mergedCategories.add(category);
        }
      }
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

    final String? createdCategory = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: const Text('Add New Category'),
              content: TextField(
                controller: _newCategoryController,
                decoration: InputDecoration(
                  hintText: 'Enter category name',
                  errorText: errorText,
                ),
                onSubmitted: (_) {
                  final String trimmed = _newCategoryController.text.trim();
                  if (trimmed.isEmpty) {
                    setDialogState(() {
                      errorText = 'Please enter a category name';
                    });
                    return;
                  }
                  Navigator.of(dialogContext).pop(trimmed);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final String trimmed = _newCategoryController.text.trim();
                    if (trimmed.isEmpty) {
                      setDialogState(() {
                        errorText = 'Please enter a category name';
                      });
                      return;
                    }
                    Navigator.of(dialogContext).pop(trimmed);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyColors.basicColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Add'),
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

  void _onAddBookPressed() {
    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final String isbn = _isbnController.text.trim();
    final int price = int.tryParse(_priceController.text.trim()) ?? 0;
    final int count = int.tryParse(_countController.text.trim()) ?? 1;
    final int pages = int.tryParse(_pagesController.text.trim()) ?? 0;

    final BookModel book = BookModel(
      bookName: _titleController.text.trim(),
      bookAuther: _authorController.text.trim(),
      bookImage: _imageController.text.trim(),
      category: _selectedCategory!,
      price: price,
      count: count,
      description: _descriptionController.text.trim(),
      pages: pages,
      id: '',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Book "${book.bookName}" (${book.category}) | ISBN: $isbn is ready to add',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required String hint,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: const TextStyle(color: MyColors.hintColor),
      prefixIcon: Icon(prefixIcon, color: MyColors.basicColor),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: MyColors.color4),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: MyColors.color4),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: MyColors.basicColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: MyColors.color2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: MyColors.color2, width: 1.5),
      ),
    );
  }

  Widget _buildIsbnCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MyColors.color4, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.qr_code_2_rounded, size: 18, color: MyColors.basicColor),
              SizedBox(width: 6),
              Text(
                'ISBN',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF22252A),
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
                  color: MyColors.color3.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: MyColors.color4),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 20,
                  color: MyColors.basicColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _isbnController,
                  keyboardType: TextInputType.number,
                  decoration: _buildInputDecoration(
                    label: 'ISBN Number',
                    hint: 'e.g. 9789770940374',
                    prefixIcon: Icons.tag_rounded,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the ISBN number';
                    }
                    return null;
                  },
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
    final List<DropdownMenuItem<String>> dropdownItems = [
      ..._categories.map(
        (category) => DropdownMenuItem<String>(
          value: category,
          child: Text(category),
        ),
      ),
      const DropdownMenuItem<String>(
        value: _addNewCategoryValue,
        child: Row(
          children: [
            Icon(Icons.add, size: 18, color: MyColors.basicColor),
            SizedBox(width: 6),
            Text(
              'Add new category',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: MyColors.basicColor,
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
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [MyColors.color4, MyColors.color3, MyColors.color1],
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
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.chevron_left,
                            color: Color(0xFF22252A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'Add a New Book',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF22252A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  _buildIsbnCard(),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _titleController,
                    decoration: _buildInputDecoration(
                      label: 'Book Title',
                      hint: 'Enter book title',
                      prefixIcon: Icons.menu_book_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the book title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _authorController,
                    decoration: _buildInputDecoration(
                      label: 'Author',
                      hint: 'Enter author name',
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the author name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  _isLoadingCategories
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : DropdownButtonFormField<String>(
                          key: ValueKey(_categories.length),
                          value: _selectedCategory,
                          decoration: _buildInputDecoration(
                            label: 'Category',
                            hint: 'Select category',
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
                              return 'Please select a category';
                            }
                            return null;
                          },
                        ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: _buildInputDecoration(
                      label: 'Price (SYP)',
                      hint: 'e.g. 150',
                      prefixIcon: Icons.payments_outlined,
                    ),
                    validator: (value) {
                      final String text = value?.trim() ?? '';
                      if (text.isEmpty) {
                        return 'Please enter the price';
                      }
                      final int? parsed = int.tryParse(text);
                      if (parsed == null || parsed <= 0) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _countController,
                          keyboardType: TextInputType.number,
                          decoration: _buildInputDecoration(
                            label: 'Copies Count',
                            hint: '1',
                            prefixIcon: Icons.format_list_numbered,
                          ),
                          validator: (value) {
                            final String text = value?.trim() ?? '';
                            if (text.isEmpty) return 'Required';
                            final int? parsed = int.tryParse(text);
                            if (parsed == null || parsed <= 0) {
                              return 'Invalid';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _pagesController,
                          keyboardType: TextInputType.number,
                          decoration: _buildInputDecoration(
                            label: 'Pages',
                            hint: 'e.g. 250',
                            prefixIcon: Icons.auto_stories_outlined,
                          ),
                          validator: (value) {
                            final String text = value?.trim() ?? '';
                            if (text.isEmpty) return 'Required';
                            final int? parsed = int.tryParse(text);
                            if (parsed == null || parsed <= 0) {
                              return 'Invalid';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: _buildInputDecoration(
                      label: 'Description (Optional)',
                      hint: 'Short summary about the book...',
                      prefixIcon: Icons.description_outlined,
                    ),
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _imageController,
                    decoration: _buildInputDecoration(
                      label: 'Cover Image URL (Optional)',
                      hint: 'https://...',
                      prefixIcon: Icons.image_outlined,
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _onAddBookPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MyColors.basicColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Add Book',
                        style: TextStyle(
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