import 'package:flutter/material.dart';

class BookItem {
  final String title;
  final String author;
  final String category;
  final int stock;
  final String priceText;
  final IconData icon;
  final Color badgeColor;

  BookItem({
    required this.title,
    required this.author,
    required this.category,
    required this.stock,
    required this.priceText,
    required this.icon,
    required this.badgeColor,
  });
}

class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Novels',
    'Literature',
    'History',
    'Science',
    'Philosophy',
    'Biography',
    'Psychology',
    'Technology',
  ];

  String _selectedCategory = 'All';

  final List<BookItem> _allBooks = [
    BookItem(
      title: 'The Granada Trilogy',
      author: 'Radwa Ashour',
      category: 'Novels',
      stock: 4,
      priceText: '15,0\nSYP',
      icon: Icons.account_balance,
      badgeColor: const Color(0xFFEBD7D5),
    ),
    BookItem(
      title: "Sophie's World",
      author: 'Jostein Gaarder',
      category: 'Novels',
      stock: 2,
      priceText: '18,0\nSYP',
      icon: Icons.track_changes,
      badgeColor: const Color(0xFFD4E7EA),
    ),
    BookItem(
      title: 'The Days',
      author: 'Taha Hussein',
      category: 'Novels',
      stock: 6,
      priceText: '9,0\nSYP',
      icon: Icons.wb_sunny_outlined,
      badgeColor: const Color(0xFF4F5456),
    ),
    BookItem(
      title: 'The Muqaddimah',
      author: 'Ibn Khaldun',
      category: 'History',
      stock: 3,
      priceText: '22,0\nSYP',
      icon: Icons.castle_outlined,
      badgeColor: const Color(0xFFEBD7D5),
    ),
    BookItem(
      title: 'Arabic Poetry Notes',
      author: 'Adunis',
      category: 'Literature',
      stock: 5,
      priceText: '12,0\nSYP',
      icon: Icons.menu_book,
      badgeColor: const Color(0xFFD4E7EA),
    ),
    BookItem(
      title: 'A Brief History of Time',
      author: 'Stephen Hawking',
      category: 'Science',
      stock: 7,
      priceText: '20,0\nSYP',
      icon: Icons.science_outlined,
      badgeColor: const Color(0xFFD4E7EA),
    ),
    // كتاب إضافي بمخزون 0 لاختبار حالة Out of stock وزر Borrow المعطّل
    BookItem(
      title: 'Clean Code',
      author: 'Robert C. Martin',
      category: 'Technology',
      stock: 0,
      priceText: '19,0\nSYP',
      icon: Icons.code_rounded,
      badgeColor: const Color(0xFFEBD7D5),
    ),
  ];

  List<BookItem> get _filteredBooks {
    final query = _searchController.text.trim().toLowerCase();

    return _allBooks.where((book) {
      final matchesCategory =
          _selectedCategory == 'All' || book.category == _selectedCategory;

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
              Color(0xFFCDE5E8),
              Color(0xFFF6F7F8),
              Color(0xFFF7E7EA),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. صف العنوان وزر الرجوع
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

                // 2. حقل البحث مع زر مسح (X) يظهر فقط عند وجود نص
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD6DCE0)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search books, authors...',
                      hintStyle: const TextStyle(color: Color(0xFF8B929A)),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF5D646C),
                      ),
                      suffixIcon: hasSearchText
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(
                                Icons.close,
                                size: 20,
                                color: Color(0xFF5D646C),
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

                // 3. شريط الفئات بالتمرير الأفقي باللمس/السحب بدون أزرار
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
                                    ? const Color(0xFF5F6568)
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

                // 4. عدد الكتب في الفئة المختارة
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

                // 5. قائمة الكتب
                Expanded(
                  child: books.isEmpty
                      ? const Center(
                          child: Text(
                            'No matching books found',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF5D646C),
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
  final BookItem book;

  const _BookResultCard({required this.book});

  @override
  Widget build(BuildContext context) {
    final isDarkBadge = book.badgeColor.computeLuminance() < 0.25;
    final isAvailable = book.stock > 0;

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
            decoration: BoxDecoration(
              color: book.badgeColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              book.icon,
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
                    color: Color(0xFF6B727A),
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
                            ? const Color(0xFFF6D9DC)
                            : const Color(0xFFECE4E6),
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
                              : const Color(0xFF7A686D),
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
              backgroundColor: const Color(0xFF5F6568),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFE3E6E8),
              disabledForegroundColor: const Color(0xFF98A0A8),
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