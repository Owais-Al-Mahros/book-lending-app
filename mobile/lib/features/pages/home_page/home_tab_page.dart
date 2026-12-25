import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/books/bloc/book_bloc.dart';
import 'package:mobile/features/books/bloc/book_event.dart';
import 'package:mobile/features/books/bloc/book_state.dart';
import 'package:mobile/features/pages/colors.dart';
import 'package:mobile/features/books/ui/book_details_page.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/models/category.dart';
import 'package:mobile/models/user.dart';

class HomeTabPage extends StatefulWidget {
  final User user;
  const HomeTabPage({super.key, required this.user});

  @override
  State<HomeTabPage> createState() => _HomeTabPageState();
}

class _HomeTabPageState extends State<HomeTabPage> {
  int selectedCategories = 0;

  @override
  void initState() {
    super.initState();
    context.read<BooksBloc>().add(const BooksFetchRequested());
  }

  Future<void> _refresh() async {
    final bloc = context.read<BooksBloc>();
    setState(() => selectedCategories = 0);
    bloc.add(const BooksFetchRequested());
    await bloc.stream.firstWhere(
      (state) => state is BooksSuccess || state is BooksFailure,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: MyColors.basicColor,
      onRefresh: _refresh,
      child: ListView(
        physics: AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 5),
          ListTile(
            tileColor: Colors.transparent,
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: MyColors.basicColor,
              radius: 40,
              child: Text(
                widget.user.name.isNotEmpty
                    ? widget.user.name[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontSize: 22, color: MyColors.color3),
              ),
            ),
            title: Text(
              'Hello, ${widget.user.name}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              "What would you like to read today?",
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            trailing: IconButton(
              onPressed: () {},
              icon: Icon(Icons.notifications_none, size: 40),
            ),
          ),
          SizedBox(height: 3),
          BlocBuilder<BooksBloc, BooksState>(
            builder: (context, state) {
              final List<CategoryModel> fetched = state is BooksSuccess
                  ? state.categories
                  : [];
              final categories = ['All', ...fetched.map((c) => c.name)];
              return SizedBox(
                height: 30,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final bool isSelected = selectedCategories == index;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedCategories = index;
                        });
                        context.read<BooksBloc>().add(
                          BooksCategorySelected(
                            index == 0 ? null : fetched[index - 1],
                          ),
                        );
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 15),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? MyColors.basicColor
                              : MyColors.color3,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            categories[index],
                            style: TextStyle(
                              color: isSelected
                                  ? MyColors.color3
                                  : MyColors.basicColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          SizedBox(height: 3),
          Padding(
            padding: EdgeInsetsGeometry.all(16),
            child: Text(
              "Most borrowed",
              style: TextStyle(
                color: MyColors.basicColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 3),
          BlocBuilder<BooksBloc, BooksState>(
            builder: (context, state) {
              if (state is BooksSuccess) {
                final List<BookModel> books = state.books;
                if (books.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 100),
                      child: Text(
                        'No books in this category',
                        style: TextStyle(
                          color: MyColors.basicColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];

                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookDetailsPage(book: book),
                          ),
                        );
                      },
                      child: Card(
                        color: MyColors.color3,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child:
                                    (book.coverUrl != null &&
                                        book.coverUrl!.trim().isNotEmpty)
                                    ? Image.network(
                                        book.coverUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Icon(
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
                              const SizedBox(height: 6),
                              Text(
                                book.title,
                                maxLines: 2,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(book.author),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              } else if (state is BooksFailure) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 160),
                    child: Column(
                      children: [
                        Text(
                          state.message,
                          style: TextStyle(
                            color: MyColors.basicColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.read<BooksBloc>().add(
                            BooksFetchRequested(),
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                // BooksInitial / BooksLoading
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 160),
                    child: SizedBox(
                      height: 30,
                      width: 30,
                      child: CircularProgressIndicator(
                        color: MyColors.basicColor,
                      ),
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
