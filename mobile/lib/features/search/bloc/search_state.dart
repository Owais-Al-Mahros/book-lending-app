import 'package:equatable/equatable.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/models/category.dart';

abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchSuccess extends SearchState {
  final List<BookModel> allBooks;
  final List<CategoryModel> categories;
  final String query;
  final CategoryModel? selectedCategory; // null = All

  const SearchSuccess(
    this.allBooks, {
    this.categories = const [],
    this.query = '',
    this.selectedCategory,
  });

  List<BookModel> get results {
    final normalizedQuery = query.trim().toLowerCase();
    final category = selectedCategory;

    return allBooks.where((book) {
      final matchesCategory =
          category == null ||
          book.categories.any((c) => _matches(c, category));

      if (!matchesCategory) return false;
      if (normalizedQuery.isEmpty) return true;

      return book.title.toLowerCase().contains(normalizedQuery) ||
          book.author.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  static bool _matches(dynamic c, CategoryModel category) {
    if (c is Map) return c['id'] == category.id || c['name'] == category.name;
    return c == category.name || c == category.id;
  }

  @override
  List<Object?> get props => [allBooks, categories, query, selectedCategory];
}

class SearchFailure extends SearchState {
  final String message;
  const SearchFailure(this.message);

  @override
  List<Object> get props => [message];
}