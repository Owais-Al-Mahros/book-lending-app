import 'package:dio/dio.dart';
import 'package:mobile/models/book.dart';

Future<List<BookModel>?> getAllBooks() async {
  Dio dio = Dio();
  try {
    Response response = await dio.get(
      "https://6b172047130972d84bdba0e5.mockapi.io/books",
    );
    if (response.statusCode == 200) {
      List<BookModel> books = [];
      for (var index = 0; index < response.data.length; index++) {
        BookModel book = BookModel.fromMap(response.data[index]);
        books.add(book);
      }
      return books;
    } else {
      return null;
    }
  } catch (e) {
    print(e);
    return null;
  }
}