import 'package:flutter/material.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/features/books/data/book_repository.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/models/book.dart';

class SearchBookItem {
  final String title;
  final String author;
  final String category;
  final int stock;
  final String priceText;
  final String? imageUrl;
  final IconData fallbackIcon;
  final Color badgeColor;

  SearchBookItem({
    required this.title,
    required this.author,
    required this.category,
    required this.stock,
    required this.priceText,
    this.imageUrl,
    required this.fallbackIcon,
    required this.badgeColor,
  });

  factory SearchBookItem.fromBookModel(BookModel model, int index) {
    final badgeColors = [
      MyColors.color1,
      MyColors.color4,
      MyColors.basicColor,
    ];

    final icons = [
      Icons.menu_book_rounded,
      Icons.auto_stories_outlined,
      Icons.account_balance,
      Icons.science_outlined,
      Icons.code_rounded,
    ];

    final String primaryCategory = model.categories.isNotEmpty
        ? model.categories.first.toString().trim()
        : 'General';

    final int parsedPrice =
        int.tryParse(model.price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

    final String? cover = model.coverUrl?.toString();

    return SearchBookItem(
      title: model.title.isNotEmpty ? model.title : 'Untitled Book',
      author: model.author.isNotEmpty ? model.author : 'Unknown Author',
      category: primaryCategory.isNotEmpty ? primaryCategory : 'General',
      stock: model.availableQuantity,
      priceText: '${_formatPrice(parsedPrice)}\nSYP',
      imageUrl: cover,
      fallbackIcon: icons[index % icons.length],
      badgeColor: badgeColors[index % badgeColors.length],
    );
  }

  static String _formatPrice(int price) {
    final str = price.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final reverseIndex = str.length - i;
      buffer.write(str[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }
}

class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  final TextEditingController _searchController = TextEditingController();
  final BooksRepository _booksRepository = BooksRepository(ApiClient());

  List<String> _categories = ['All'];
  String _selectedCategory = 'All';
  List<SearchBookItem> _allBooks = [];
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final response = await _booksRepository.getBooks();
      final List<BookModel> apiBooks = response.books;

      if (!mounted) return;

      final mappedBooks = <SearchBookItem>[
        for (int i = 0; i < apiBooks.length; i++)
          SearchBookItem.fromBookModel(apiBooks[i], i),
      ];

      final dynamicCategories = <String>{'All'};
      for (final book in apiBooks) {
        for (final cat in book.categories) {
          final name = cat?.toString().trim() ?? '';
          if (name.isNotEmpty) {
            dynamicCategories.add(name);
          }
        }
      }

      // اختياري: إذا بدك تدمجي تصنيفات الـ API الخاصة بالتصنيفات كمان
      try {
        final remoteCategories = await _booksRepository.getCategories();
        for (final cat in remoteCategories) {
          final name = cat.toString().trim();
          if (name.isNotEmpty && !name.startsWith('Instance of')) {
            dynamicCategories.add(name);
          }
        }
      } catch (_) {}

      if (!mounted) return;

      setState(() {
        _allBooks = mappedBooks;
        _categories = dynamicCategories.toList();
        if (!_categories.contains(_selectedCategory)) {
          _selectedCategory = 'All';
        }
        _hasError = false;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _allBooks = [];
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  List<SearchBookItem> get _filteredBooks {
    final query = _searchController.text.trim().toLowerCase();

    return _allBooks.where((book) {
      final matchesCategory = _selectedCategory == 'All' ||
          book.category.toLowerCase() == _selectedCategory.toLowerCase();

      final matchesQuery = query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.toLowerCase().contains(query);

      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _handleBackButton(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Search is currently set as the starting screen'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final books = _filteredBooks;
    final hasSearchText = _searchController.text.isNotEmpty;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              MyColors.color4,
              MyColors.color3,
              MyColors.color1,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: InkWell(
                        onTap: () => _handleBackButton(context),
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
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      'Search',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF22252A),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: MyColors.color4),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search books, authors...',
                      hintStyle: const TextStyle(color: MyColors.hintColor),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: MyColors.basicColor,
                      ),
                      suffixIcon: hasSearchText
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(
                                Icons.close,
                                size: 20,
                                color: MyColors.basicColor,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: _categories.map((category) {
                      final isSelected = category == _selectedCategory;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedCategory = category;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? MyColors.basicColor
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Text(
                                category,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF2B2F34),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  _selectedCategory == 'All'
                      ? '${books.length} books available'
                      : '${books.length} books in "$_selectedCategory"',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF22252A),
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: MyColors.basicColor,
                          ),
                        )
                      : _hasError
                          ? const Center(
                              child: Text(
                                'Couldn\'t load books. Please check your connection.',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: MyColors.hintColor,
                                ),
                              ),
                            )
                          : books.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No matching books found',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: MyColors.hintColor,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: books.length,
                                  itemBuilder: (context, index) {
                                    return _BookResultCard(book: books[index]);
                                  },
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

class _BookResultCard extends StatelessWidget {
  final SearchBookItem book;

  const _BookResultCard({required this.book});

  @override
  Widget build(BuildContext context) {
    final isDarkBadge = book.badgeColor.computeLuminance() < 0.25;
    final isAvailable = book.stock > 0;
    final hasValidImage = book.imageUrl != null &&
        book.imageUrl!.trim().isNotEmpty &&
        (book.imageUrl!.startsWith('http://') ||
            book.imageUrl!.startsWith('https://'));

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 68,
            height: 82,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: book.badgeColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: hasValidImage
                ? Image.network(
                    book.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      book.fallbackIcon,
                      size: 32,
                      color:
                          isDarkBadge ? Colors.white : const Color(0xFF3F454B),
                    ),
                  )
                : Icon(
                    book.fallbackIcon,
                    size: 32,
                    color: isDarkBadge ? Colors.white : const Color(0xFF3F454B),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF22252A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  book.author,
                  style: const TextStyle(
                    fontSize: 13,
                    color: MyColors.hintColor,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? MyColors.color1.withValues(alpha: 0.35)
                            : MyColors.color4,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isAvailable
                            ? 'In stock:\n${book.stock}'
                            : 'Out of\nstock',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isAvailable
                              ? const Color(0xFF2A2D32)
                              : MyColors.hintColor,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      book.priceText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF22252A),
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: isAvailable
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Selected "${book.title}" to borrow'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: MyColors.basicColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor: MyColors.color4,
              disabledForegroundColor: MyColors.hintColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              isAvailable ? 'Borrow' : 'Unavailable',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}