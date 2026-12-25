import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/books/data/book_repository.dart';
import 'package:mobile/features/books/data/book_response.dart';
import 'package:mobile/models/category.dart';

import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final BooksRepository _booksRepository;

  SearchBloc(this._booksRepository) : super(SearchInitial()) {
    on<SearchFetchRequested>(_onFetchRequested);
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchCategorySelected>(_onCategorySelected);
  }

  Future<void> _onFetchRequested(
    SearchFetchRequested event,
    Emitter<SearchState> emit,
  ) async {
    emit(SearchLoading());
    try {
      final results = await Future.wait([
        _booksRepository.getBooks(),
        _booksRepository.getCategories(),
      ]);
      final booksResponse = results[0] as BooksResponse;
      final categories = results[1] as List<CategoryModel>;
      emit(SearchSuccess(booksResponse.books, categories: categories));
    } on ApiException catch (e) {
      emit(SearchFailure(e.message));
    } catch (_) {
      emit(const SearchFailure('Unexpected error occurred. Please try again.'));
    }
  }

  void _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) {
    final current = state;
    if (current is SearchSuccess) {
      emit(
        SearchSuccess(
          current.allBooks,
          categories: current.categories,
          query: event.query,
          selectedCategory: current.selectedCategory,
        ),
      );
    }
  }

  void _onCategorySelected(
    SearchCategorySelected event,
    Emitter<SearchState> emit,
  ) {
    final current = state;
    if (current is SearchSuccess) {
      emit(
        SearchSuccess(
          current.allBooks,
          categories: current.categories,
          query: current.query,
          selectedCategory: event.category,
        ),
      );
    }
  }
}