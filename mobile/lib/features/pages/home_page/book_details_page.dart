import 'package:flutter/material.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/models/book.dart';

// import '.../book_model.dart';

class BookDetailsPage extends StatefulWidget {
  final BookModel book;

  const BookDetailsPage({super.key, required this.book});

  @override
  State<BookDetailsPage> createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage> {
  bool expanded = false;
  bool favourite = false;

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final available = book.availableQuantity > 0;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.6),
                    ),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: MyColors.basicColor,
                      size: 20,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.6),
                    ),
                    icon: Icon(
                      favourite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: MyColors.basicColor,
                      size: 22,
                    ),
                    onPressed: () {
                      setState(() => favourite = !favourite);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ---------- الغلاف ----------
              Center(
                child: Container(
                  width: 200,
                  height: 270,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: MyColors.color3,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: MyColors.basicColor.withOpacity(0.25),
                        blurRadius: 30,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child:
                      (book.coverUrl != null &&
                          book.coverUrl!.trim().isNotEmpty)
                      ? Image.network(
                          book.coverUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.menu_book_rounded,
                            size: 64,
                            color: MyColors.hintColor,
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.menu_book_rounded,
                            size: 64,
                            color: MyColors.hintColor,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: book.categories.map((c) {
                  final String name = c is Map ? '${c['name']}' : '$c';
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: MyColors.color4,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: MyColors.basicColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                book.title,
                style: const TextStyle(
                  color: MyColors.basicColor,
                  fontSize: 26,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'by ${book.author}',
                style: const TextStyle(color: MyColors.hintColor, fontSize: 15),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: MyColors.basicColor,
                            size: 22,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '4.5',
                            style: const TextStyle(
                              color: MyColors.basicColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Text(
                            'Rating',
                            style: TextStyle(
                              color: MyColors.hintColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: MyColors.basicColor.withOpacity(0.15),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.menu_book_rounded,
                            color: MyColors.basicColor,
                            size: 22,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${book.numberOfPages}',
                            style: const TextStyle(
                              color: MyColors.basicColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Text(
                            'Pages',
                            style: TextStyle(
                              color: MyColors.hintColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: MyColors.basicColor.withOpacity(0.15),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.library_books_rounded,
                            color: MyColors.basicColor,
                            size: 22,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${book.availableQuantity}/${book.totalQuantity}',
                            style: const TextStyle(
                              color: MyColors.basicColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Text(
                            'Available',
                            style: TextStyle(
                              color: MyColors.hintColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'About this book',
                style: TextStyle(
                  color: MyColors.basicColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: Text(
                  book.description,
                  maxLines: expanded ? null : 4,
                  overflow: expanded
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: MyColors.hintColor,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => setState(() => expanded = !expanded),
                child: Text(
                  expanded ? 'Show less' : 'Read more',
                  style: const TextStyle(
                    color: MyColors.basicColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: MyColors.color1,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "\$${book.price}",
                    style: const TextStyle(
                      color: MyColors.basicColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // ---------- زر الاستعارة ----------
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: available
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Borrow request sent: ${book.title}',
                              ),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyColors.basicColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: MyColors.color2,
                    disabledForegroundColor: MyColors.hintColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(available ? 'Borrow this book' : 'Not available'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
