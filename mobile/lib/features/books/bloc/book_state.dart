import 'package:equatable/equatable.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/models/category.dart';

abstract class BooksState extends Equatable {
  const BooksState();

  @override
  List<Object> get props => [];
}

class BooksInitial extends BooksState {}

class BooksLoading extends BooksState {}

class BooksSuccess extends BooksState {
  final List<BookModel> allBooks;
  final List<CategoryModel> categories;
  final CategoryModel? selectedCategory; // null = All

  const BooksSuccess(
    this.allBooks, {
    this.categories = const [],
    this.selectedCategory,
  });

  /// Books after applying the selected category (no server request).
  List<BookModel> get books {
    final category = selectedCategory;
    if (category == null) return allBooks;
    return allBooks
        .where((book) => book.categories.any((c) => _matches(c, category)))
        .toList();
  }

  // a book's category can be a map {id, name} or just a name / id
  static bool _matches(dynamic c, CategoryModel category) {
    if (c is Map) return c['id'] == category.id || c['name'] == category.name;
    return c == category.name || c == category.id;
  }

  @override
  List<Object> get props => [
    allBooks,
    categories,
    if (selectedCategory != null) selectedCategory!,
  ];
}

class BooksFailure extends BooksState {
  final String message;
  const BooksFailure(this.message);

  @override
  List<Object> get props => [message];
}
