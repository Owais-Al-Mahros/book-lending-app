import 'package:equatable/equatable.dart';
import 'package:mobile/models/category.dart';

abstract class BooksEvent extends Equatable {
  const BooksEvent();

  @override
  List<Object> get props => [];
}

class BooksFetchRequested extends BooksEvent {
  const BooksFetchRequested();
}
class BooksCategorySelected extends BooksEvent {
  /// null = "All"
  final CategoryModel? category;
  const BooksCategorySelected(this.category);

  @override
  List<Object> get props => [if (category != null) category!];
}