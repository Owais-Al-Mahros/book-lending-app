import 'package:mobile/models/book.dart';

class BooksResponse {
  final List<BookModel> books;

  const BooksResponse({required this.books});

  factory BooksResponse.fromMap(Map<String, dynamic> map) => BooksResponse(
        books: (map['books'] as List).map((e) => BookModel.fromMap(e)).toList(),
      );
}