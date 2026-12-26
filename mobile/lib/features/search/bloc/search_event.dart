import 'package:equatable/equatable.dart';
import 'package:mobile/models/category.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchFetchRequested extends SearchEvent {
  const SearchFetchRequested();
}

class SearchQueryChanged extends SearchEvent {
  final String query;
  const SearchQueryChanged(this.query);

  @override
  List<Object> get props => [query];
}

class SearchCategorySelected extends SearchEvent {
  /// null = "All"
  final CategoryModel? category;
  const SearchCategorySelected(this.category);

  @override
  List<Object?> get props => [category];
}