import 'dart:typed_data';

import 'package:dashboard/core/network/api_exception.dart';
import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/features/add_book/bloc/category_cubit.dart';
import 'package:dashboard/features/add_book/ui/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class AddBookPage extends StatefulWidget {
  const AddBookPage({super.key});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _AddBookPageState extends State<AddBookPage> {
  static const _newCategory = 0; // رقم خيار إضافة تصنيف جديد

  final _formKey = GlobalKey<FormState>();
  final _isbnController = TextEditingController();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _priceController = TextEditingController();
  final _countController = TextEditingController(text: '1');
  final _pagesController = TextEditingController();
  final _descriptionController = TextEditingController();

  int? _selectedCategoryId;
  int _categoryFieldVersion = 0;
  XFile? _cover;
  Uint8List? _coverBytes; // لعرض الصورة بالصفحة
  bool _isSearching = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _isbnController.dispose();
    _titleController.dispose();
    _authorController.dispose();
    _priceController.dispose();
    _countController.dispose();
    _pagesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // بيبحث عن الكتاب بالـ ISBN وبيعبّي الحقول
  Future<void> _searchIsbn() async {
    final isbn = _isbnController.text.trim();
    if (isbn.isEmpty) {
      _showMessage('Enter the ISBN first.');
      return;
    }

    final cubit = context.read<CategoriesCubit>();
    setState(() => _isSearching = true);
    String message;
    try {
      final book = await cubit.repository.lookupBook(isbn);
      if (!mounted) return;
      _titleController.text = book.title ?? '';
      _authorController.text = book.author ?? '';
      _pagesController.text = book.numberOfPages?.toString() ?? '';
      _descriptionController.text = book.description ?? '';
      // منختار التصنيف المقترح إذا موجود بالقائمة
      _selectedCategoryId = cubit.state.categories
          .where((c) => c.id == book.categoryId)
          .firstOrNull
          ?.id;
      _categoryFieldVersion++;
      message = 'Book found. Please complete the empty fields.';
    } catch (e) {
      message = e.toString();
    }
    if (!mounted) return;
    setState(() => _isSearching = false);
    _showMessage(message);
  }

  Future<void> _chooseImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return; // سكّر النافذة بدون ما يختار

    final bytes = await image.readAsBytes();
    if (!mounted) return;

    // نفس شروط الباك إند
    final type = image.name.split('.').last.toLowerCase();
    if (!['jpg', 'jpeg', 'png', 'webp'].contains(type)) {
      _showMessage('The image must be JPG, PNG or WEBP.');
      return;
    }
    if (bytes.length > 2 * 1024 * 1024) {
      _showMessage('The image must be smaller than 2 MB.');
      return;
    }
    setState(() {
      _cover = image;
      _coverBytes = bytes;
    });
  }

  void _removeImage() => setState(() {
    _cover = null;
    _coverBytes = null;
  });

  Future<void> _submit({bool differentEdition = false}) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) return; // التصنيفات لسا ما وصلت

    final isbn = _isbnController.text.trim();
    setState(() => _isSaving = true);
    var isSimilar = false;
    String message;
    try {
      await context.read<CategoriesCubit>().repository.addBook({
        if (isbn.isNotEmpty) 'isbn': isbn,
        'title': _titleController.text.trim(),
        'author': _authorController.text.trim(),
        'category_ids[0]': _selectedCategoryId,
        'price': _priceController.text.trim(),
        'total_quantity': int.parse(_countController.text.trim()),
        'number_of_pages': int.parse(_pagesController.text.trim()),
        'description': _descriptionController.text.trim(),
        if (differentEdition) 'confirm_different_edition': 1,
      }, cover: _cover);
      if (!mounted) return;
      message = 'Book added successfully.';
      _clearForm();
    } on ApiException catch (e) {
      message = e.message;
      isSimilar = e.statusCode == 409 && message.startsWith('Similar books');
    } catch (e) {
      message = 'An unexpected error occurred.';
    }
    if (!mounted) return;
    setState(() => _isSaving = false);

    // في كتاب بنفس العنوان والمؤلف: منسأل قبل ما نضيفه
    if (isSimilar) {
      if (await _confirmDifferentEdition()) _submit(differentEdition: true);
      return;
    }
    _showMessage(message);
  }

  void _clearForm() {
    _isbnController.clear();
    _titleController.clear();
    _authorController.clear();
    _priceController.clear();
    _countController.text = '1';
    _pagesController.clear();
    _descriptionController.clear();
    _selectedCategoryId = null;
    _categoryFieldVersion++;
    _cover = null;
    _coverBytes = null;
  }

  Future<bool> _confirmDifferentEdition() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Similar book found'),
        content: const Text(
          'A book with the same title and author already exists. '
          'Is this a different edition?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.slate),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.slate),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Add anyway'),
          ),
        ],
      ),
    );
    return confirmed == true && mounted;
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? _positiveNumber(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < 1) return 'Enter a number greater than 0';
    return null;
  }

  // الباك إند: أقل سعر 0.50 ورقمين بعد الفاصلة كحد أقصى
  String? _validPrice(String? value) {
    final text = value?.trim() ?? '';
    final price = double.tryParse(text);
    if (price == null || !RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return 'Enter a valid price, e.g. 1.50';
    }
    if (price < 0.5) return 'Price must be at least 0.50';
    return null;
  }

  Future<void> _showNewCategoryDialog() async {
    var typed = '';
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Add new category'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter category name'),
          onChanged: (value) => typed = value,
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.slate),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.slate),
            onPressed: () => Navigator.of(dialogContext).pop(typed),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (!mounted) return;

    final newName = name?.trim() ?? '';
    if (newName.isNotEmpty) await _addCategory(newName);
    // منرسم الحقل من جديد ليبين التصنيف المختار
    if (mounted) setState(() => _categoryFieldVersion++);
  }

  Future<void> _addCategory(String name) async {
    final cubit = context.read<CategoriesCubit>();
    final messenger = ScaffoldMessenger.of(context);

    // إذا موجود من قبل منختاره بس
    final existing = cubit.state.categories
        .where((c) => c.name.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    try {
      final category = existing ?? await cubit.addCategory(name);
      _selectedCategoryId = category.id;
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _isSearching || _isSaving;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Add a New Book',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.aqua, width: 1.2),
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
                      const Row(
                        children: [
                          Icon(
                            Icons.qr_code_2_rounded,
                            size: 18,
                            color: AppColors.slate,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'ISBN',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.mist,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.aqua),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              size: 20,
                              color: AppColors.slate,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: BookField(
                              controller: _isbnController,
                              label: 'ISBN Number (Optional)',
                              hint: 'e.g. 9789770940374',
                              icon: Icons.tag_rounded,
                              suffix: IconButton(
                                tooltip: 'Search by ISBN',
                                onPressed: busy ? null : _searchIsbn,
                                icon: _isSearching
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.slate,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.search,
                                        color: AppColors.slate,
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                BookField(
                  controller: _titleController,
                  label: 'Book Title',
                  hint: 'Enter book title',
                  icon: Icons.menu_book_rounded,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                BookField(
                  controller: _authorController,
                  label: 'Author',
                  hint: 'Enter author name',
                  icon: Icons.person_outline_rounded,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                BlocBuilder<CategoriesCubit, CategoriesState>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.slate,
                        ),
                      );
                    }
                    if (state.errorMessage != null) {
                      return Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Categories: ${state.errorMessage}',
                              style: const TextStyle(color: AppColors.overdue),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.read<CategoriesCubit>().load(),
                            child: const Text('Try again'),
                          ),
                        ],
                      );
                    }
                    return DropdownButtonFormField<int>(
                      // المفتاح بيخلي الحقل يتحدّث لما نضيف تصنيف أو نلغي الإضافة
                      key: ValueKey(_categoryFieldVersion),
                      initialValue: _selectedCategoryId,
                      dropdownColor: Colors.white,
                      decoration: bookDecoration(
                        label: 'Category',
                        hint: 'Select category',
                        icon: Icons.category_outlined,
                      ),
                      validator: (value) => value == null ? 'Required' : null,
                      items: [
                        for (final category in state.categories)
                          DropdownMenuItem(
                            value: category.id,
                            child: Text(category.name),
                          ),
                        const DropdownMenuItem(
                          value: _newCategory,
                          child: Row(
                            children: [
                              Icon(Icons.add, size: 18, color: AppColors.slate),
                              SizedBox(width: 6),
                              Text(
                                'Add new category',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.slate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == _newCategory) {
                          _showNewCategoryDialog();
                        } else {
                          _selectedCategoryId = value;
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: 14),
                BookField(
                  controller: _priceController,
                  label: r'Price per day ($)',
                  hint: 'e.g. 1.50',
                  icon: Icons.payments_outlined,
                  validator: _validPrice,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: BookField(
                        controller: _countController,
                        label: 'Copies Count',
                        hint: '1',
                        icon: Icons.format_list_numbered,
                        validator: _positiveNumber,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: BookField(
                        controller: _pagesController,
                        label: 'Pages',
                        hint: 'e.g. 250',
                        icon: Icons.auto_stories_outlined,
                        validator: _positiveNumber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                BookField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Short summary about the book...',
                  icon: Icons.description_outlined,
                  validator: _required,
                  maxLines: 3,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.aqua),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 60,
                          height: 80,
                          color: AppColors.mist,
                          child: _coverBytes == null
                              ? const Icon(
                                  Icons.image_outlined,
                                  color: AppColors.slate,
                                )
                              : Image.memory(_coverBytes!, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          _cover?.name ?? 'Cover Image (Optional)',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.slate),
                        ),
                      ),
                      if (_cover != null)
                        IconButton(
                          tooltip: 'Remove image',
                          onPressed: busy ? null : _removeImage,
                          icon: const Icon(Icons.close, color: AppColors.slate),
                        ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.slate,
                        ),
                        onPressed: busy ? null : _chooseImage,
                        icon: const Icon(Icons.upload_outlined, size: 18),
                        label: const Text('Choose image'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.slate,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: busy ? null : _submit,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.mist,
                            ),
                          )
                        : const Text(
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
    );
  }
}
