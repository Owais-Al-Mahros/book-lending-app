import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/search/bloc/search_bloc.dart';
import 'package:mobile/features/search/bloc/search_event.dart';
import 'package:mobile/features/search/bloc/search_state.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/models/category.dart';

const Map<String, Map<String, String>> _searchTranslations = {
  'en': {
    'search': 'Search',
    'search_hint': 'Search books, authors...',
    'clear_search': 'Clear search',
    'all': 'All',
    'general': 'General',
    'untitled_book': 'Untitled Book',
    'unknown_author': 'Unknown Author',
    'books_available': '{count} books available',
    'books_in_category': '{count} books in "{category}"',
    'load_error': 'Couldn\'t load books. Please check your connection.',
    'no_books': 'No matching books found',
    'start_screen_notice': 'Search is currently set as the starting screen',
    'in_stock': 'In stock: {count}',
    'out_of_stock': 'Out of stock',
    'borrow': 'Borrow',
    'unavailable': 'Unavailable',
    'selected_to_borrow': 'Selected "{title}" to borrow',
    'currency_syp': 'SYP',
    'Fantasy': 'Fantasy',
    'Adventure': 'Adventure',
    'Technology': 'Technology',
    'Biography': 'Biography',
    'Children\'s Books': 'Children\'s Books',
    'Classics': 'Classics',
    'Fiction': 'Fiction',
    'History': 'History',
    'Horror': 'Horror',
    'Mystery': 'Mystery',
    'Philosophy': 'Philosophy',
    'Poetry': 'Poetry',
    'Psychology': 'Psychology',
  },
  'ar': {
    'search': 'بحث',
    'search_hint': 'ابحثي عن كتاب أو مؤلف...',
    'clear_search': 'مسح البحث',
    'all': 'الكل',
    'general': 'عام',
    'untitled_book': 'كتاب بلا عنوان',
    'unknown_author': 'مؤلف غير معروف',
    'books_available': '{count} كتب متاحة',
    'books_in_category': '{count} كتب في "{category}"',
    'load_error': 'تعذّر تحميل الكتب. تحققي من الاتصال.',
    'no_books': 'لا توجد كتب مطابقة',
    'start_screen_notice': 'شاشة البحث معيّنة حالياً كشاشة بداية',
    'in_stock': 'متوفر: {count}',
    'out_of_stock': 'غير متوفر',
    'borrow': 'استعارة',
    'unavailable': 'غير متاح',
    'selected_to_borrow': 'تم اختيار "{title}" للاستعارة',
    'currency_syp': 'ل.س',
    'Fantasy': 'فانتازيا',
    'Adventure': 'مغامرات',
    'Technology': 'تقنية',
    'Biography': 'سيرة ذاتية',
    'Children\'s Books': 'كتب أطفال',
    'Classics': 'كلاسيكيات',
    'Fiction': 'روايات',
    'History': 'تاريخ',
    'Horror': 'رعب',
    'Mystery': 'غموض',
    'Philosophy': 'فلسفة',
    'Poetry': 'شعر',
    'Psychology': 'علم نفس',
  },
};

String tr(
  BuildContext context,
  String key, {
  Map<String, String> params = const {},
}) {
  final lang = Localizations.localeOf(context).languageCode.toLowerCase();
  final table = _searchTranslations[lang] ?? _searchTranslations['en']!;
  var value = table[key] ?? _searchTranslations['en']![key] ?? key;

  params.forEach((k, v) {
    value = value.replaceAll('{$k}', v);
  });
  return value;
}

extension SearchTranslateX on String {
  String tr(BuildContext context, {Map<String, String> params = const {}}) {
    return SearchTranslate.tr(context, this, params: params);
  }
}

class SearchTranslate {
  static String tr(
    BuildContext context,
    String key, {
    Map<String, String> params = const {},
  }) =>
      _searchTranslations[Localizations.localeOf(context)
                  .languageCode
                  .toLowerCase()]?[key]
          ?.entriesReplace(params) ??
      _searchTranslations['en']![key]?.entriesReplace(params) ??
      key;
}

extension _StringReplaceX on String {
  String entriesReplace(Map<String, String> params) {
    var out = this;
    params.forEach((k, v) => out = out.replaceAll('{$k}', v));
    return out;
  }
}

String? _extractCategoryName(dynamic raw) {
  if (raw == null) return null;

  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.startsWith('Instance of')) return null;

    final nameMatch =
        RegExp(r'name\s*[:=]\s*([^,}\)]+)').firstMatch(trimmed);
    if (nameMatch != null) {
      final extracted = nameMatch
          .group(1)
          ?.trim()
          .replaceAll('"', '')
          .replaceAll("'", '');
      if (extracted != null && extracted.isNotEmpty) return extracted;
    }
    return trimmed;
  }

  if (raw is Map) {
    final name = raw['name'] ?? raw['title'];
    return _extractCategoryName(name);
  }

  try {
    final dynamic name = (raw as dynamic).name;
    return _extractCategoryName(name);
  } catch (_) {
    return _extractCategoryName(raw.toString());
  }
}

class SearchBookItem {
  final String title;
  final String author;
  final String category;
  final int stock;
  final int price;
  final String? imageUrl;
  final IconData fallbackIcon;
  final Color badgeColor;

  SearchBookItem({
    required this.title,
    required this.author,
    required this.category,
    required this.stock,
    required this.price,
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

    String primaryCategory = 'General';
    for (final cat in model.categories) {
      final clean = _extractCategoryName(cat);
      if (clean != null) {
        primaryCategory = clean;
        break;
      }
    }

    final int parsedPrice =
        int.tryParse(model.price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

    final String? cover = model.coverUrl?.toString();

    return SearchBookItem(
      title: model.title.trim(),
      author: model.author.trim(),
      category: primaryCategory,
      stock: model.availableQuantity,
      price: parsedPrice,
      imageUrl: cover,
      fallbackIcon: icons[index % icons.length],
      badgeColor: badgeColors[index % badgeColors.length],
    );
  }

  static String formatPrice(int price) {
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

  @override
  void initState() {
    super.initState();
    context.read<SearchBloc>().add(const SearchFetchRequested());
  }

  String _categoryLabel(BuildContext context, CategoryModel? category) {
    if (category == null) return 'all'.tr(context);
    final name = _extractCategoryName(category) ?? 'General';
    if (name == 'General') return 'general'.tr(context);
    return name.tr(context);
  }

  void _handleBackButton(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('start_screen_notice'.tr(context)),
          duration: const Duration(seconds: 2),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textDirection = Directionality.of(context);

    final gradientColors = isDark
        ? const [
            Color(0xFF14181F),
            Color(0xFF1B222C),
            Color(0xFF232B36),
          ]
        : [
            MyColors.color4,
            MyColors.color3,
            MyColors.color1,
          ];

    final surfaceColor = isDark ? const Color(0xFF1F2630) : Colors.white;
    final primaryTextColor =
        isDark ? const Color(0xFFF1F5F9) : const Color(0xFF22252A);
    final secondaryTextColor =
        isDark ? const Color(0xFF94A3B8) : MyColors.hintColor;
    final borderColor = isDark ? Colors.white12 : MyColors.color4;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientColors,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 18, 12),
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                final categories = state is SearchSuccess
                    ? state.categories
                    : <CategoryModel>[];
                final selectedCategory =
                    state is SearchSuccess ? state.selectedCategory : null;
                final books = state is SearchSuccess
                    ? [
                        for (int i = 0; i < state.results.length; i++)
                          SearchBookItem.fromBookModel(state.results[i], i),
                      ]
                    : <SearchBookItem>[];
                final hasSearchText = _searchController.text.isNotEmpty;

                return Column(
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
                                color: surfaceColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                              ),
                              child: Icon(
                                textDirection == TextDirection.rtl
                                    ? Icons.chevron_right
                                    : Icons.chevron_left,
                                color: primaryTextColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          'search'.tr(context),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: primaryTextColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          context
                              .read<SearchBloc>()
                              .add(SearchQueryChanged(value));
                        },
                        style: TextStyle(color: primaryTextColor),
                        decoration: InputDecoration(
                          hintText: 'search_hint'.tr(context),
                          hintStyle: TextStyle(color: secondaryTextColor),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: MyColors.basicColor,
                          ),
                          suffixIcon: hasSearchText
                              ? IconButton(
                                  tooltip: 'clear_search'.tr(context),
                                  icon: const Icon(
                                    Icons.close,
                                    size: 20,
                                    color: MyColors.basicColor,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    context
                                        .read<SearchBloc>()
                                        .add(const SearchQueryChanged(''));
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _buildCategoryChip(
                            context: context,
                            label: 'all'.tr(context),
                            isSelected: selectedCategory == null,
                            surfaceColor: surfaceColor,
                            primaryTextColor: primaryTextColor,
                            borderColor: borderColor,
                            onTap: () => context
                                .read<SearchBloc>()
                                .add(const SearchCategorySelected(null)),
                          ),
                          ...categories.map((category) {
                            final isSelected = selectedCategory == category;
                            return _buildCategoryChip(
                              context: context,
                              label: _categoryLabel(context, category),
                              isSelected: isSelected,
                              surfaceColor: surfaceColor,
                              primaryTextColor: primaryTextColor,
                              borderColor: borderColor,
                              onTap: () => context
                                  .read<SearchBloc>()
                                  .add(SearchCategorySelected(category)),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      selectedCategory == null
                          ? 'books_available'.tr(
                              context,
                              params: {'count': '${books.length}'},
                            )
                          : 'books_in_category'.tr(
                              context,
                              params: {
                                'count': '${books.length}',
                                'category':
                                    _categoryLabel(context, selectedCategory),
                              },
                            ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _buildBody(state, books, secondaryTextColor),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required Color surfaceColor,
    required Color primaryTextColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? MyColors.basicColor : surfaceColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? MyColors.basicColor : borderColor,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : primaryTextColor,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    SearchState state,
    List<SearchBookItem> books,
    Color secondaryTextColor,
  ) {
    if (state is SearchLoading || state is SearchInitial) {
      return const Center(
        child: CircularProgressIndicator(color: MyColors.basicColor),
      );
    }

    if (state is SearchFailure) {
      return Center(
        child: Text(
          state.message,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: secondaryTextColor),
        ),
      );
    }

    if (books.isEmpty) {
      return Center(
        child: Text(
          'no_books'.tr(context),
          style: TextStyle(fontSize: 16, color: secondaryTextColor),
        ),
      );
    }

    return RefreshIndicator(
      color: MyColors.basicColor,
      onRefresh: () async {
        context.read<SearchBloc>().add(const SearchFetchRequested());
      },
      child: ListView.builder(
        itemCount: books.length,
        itemBuilder: (context, index) {
          return _BookResultCard(book: books[index]);
        },
      ),
    );
  }
}

class _BookResultCard extends StatelessWidget {
  final SearchBookItem book;

  const _BookResultCard({required this.book});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? const Color(0xFF1F2630) : Colors.white;
    final primaryTextColor =
        isDark ? const Color(0xFFF1F5F9) : const Color(0xFF22252A);
    final secondaryTextColor =
        isDark ? const Color(0xFF94A3B8) : MyColors.hintColor;

    final badgeColor = isDark
        ? book.badgeColor.withValues(alpha: 0.28)
        : book.badgeColor;
    final isDarkBadge = badgeColor.computeLuminance() < 0.28;
    final isAvailable = book.stock > 0;
    final hasValidImage = book.imageUrl != null &&
        book.imageUrl!.trim().isNotEmpty &&
        (book.imageUrl!.startsWith('http://') ||
            book.imageUrl!.startsWith('https://'));

    final displayTitle =
        book.title.isNotEmpty ? book.title : 'untitled_book'.tr(context);
    final displayAuthor =
        book.author.isNotEmpty ? book.author : 'unknown_author'.tr(context);
    final priceLabel =
        '${SearchBookItem.formatPrice(book.price)} ${'currency_syp'.tr(context)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.03),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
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
              color: badgeColor,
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
                  displayTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: primaryTextColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  displayAuthor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? MyColors.color1
                                .withValues(alpha: isDark ? 0.22 : 0.35)
                            : (isDark ? Colors.white10 : MyColors.color4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isAvailable
                            ? 'in_stock'.tr(
                                context,
                                params: {'count': '${book.stock}'},
                              )
                            : 'out_of_stock'.tr(context),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color:
                              isAvailable ? primaryTextColor : secondaryTextColor,
                          height: 1.2,
                        ),
                      ),
                    ),
                    Text(
                      priceLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: primaryTextColor,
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
                        content: Text(
                          'selected_to_borrow'.tr(
                            context,
                            params: {'title': displayTitle},
                          ),
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: MyColors.basicColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor:
                  isDark ? Colors.white12 : MyColors.color4,
              disabledForegroundColor: secondaryTextColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              isAvailable ? 'borrow'.tr(context) : 'unavailable'.tr(context),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}