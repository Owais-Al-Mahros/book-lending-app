import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_constants.dart';
import 'package:mobile/features/books/data/book_response.dart';
import 'package:mobile/models/category.dart';

class BooksRepository {
  final ApiClient _client;

  BooksRepository(this._client);

  Future<BooksResponse> getBooks() async {
    final response = await _client.dio.get(ApiConstants.books);
    final data = response.data['data'] as Map<String, dynamic>;
    return BooksResponse.fromMap(data);
  }

  Future<List<CategoryModel>> getCategories() async {
    final response = await _client.dio.get(ApiConstants.categories);
    final data = response.data['data'];
    // supports both: "data": [...]  and  "data": {"categories": [...]}
    final List list = data is List ? data : data['categories'] as List;
    return list.map((e) => CategoryModel.fromMap(e)).toList();
  }
}