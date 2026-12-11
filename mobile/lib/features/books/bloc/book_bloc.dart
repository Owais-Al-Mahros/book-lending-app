import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/books/bloc/book_event.dart';
import 'package:mobile/features/books/bloc/book_state.dart';
import 'package:mobile/features/books/data/book_repository.dart';
import 'package:mobile/features/books/data/book_response.dart';
import 'package:mobile/models/category.dart';


class BooksBloc extends Bloc<BooksEvent, BooksState> {
final BooksRepository _booksRepository;

BooksBloc(this._booksRepository) : super(BooksInitial()) {
on<BooksFetchRequested>(_onFetchRequested);
on<BooksCategorySelected>(_onCategorySelected);
}

// books + categories are fetched once, then filtered locally
Future<void> _onFetchRequested(
BooksFetchRequested event,
Emitter<BooksState> emit,
) async {
emit(BooksLoading());
try {
final results = await Future.wait([
_booksRepository.getBooks(),
_booksRepository.getCategories(),
]);
final booksResponse = results[0] as BooksResponse;
final categories = results[1] as List<CategoryModel>;
emit(BooksSuccess(booksResponse.books, categories: categories));
} on ApiException catch (e) {
emit(BooksFailure(e.message));
} catch (e) {
emit(const BooksFailure('Unexpected error occurred. Please try again.'));
}
}

// local filter only, no server request
void _onCategorySelected(
BooksCategorySelected event,
Emitter<BooksState> emit,
) {
final current = state;
if (current is BooksSuccess) {
emit(
BooksSuccess(
current.allBooks,
categories: current.categories,
selectedCategory: event.category,
),
);
}
}
}