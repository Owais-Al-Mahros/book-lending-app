import 'package:dashboard/core/network/api_client.dart';
import 'package:dashboard/core/network/api_constants.dart';
import 'package:dashboard/core/network/api_exception.dart';
import 'package:dashboard/features/add_book/data/category_model.dart';
import 'package:dashboard/features/add_book/data/lookup_book_model.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class AddBookRepository {
  final ApiClient _client;

  AddBookRepository(this._client);

  Future<List<CategoryModel>> getCategories() async {
    try {
      final res = await _client.dio.get('/categories');
      return (res.data['data'] as List)
          .map((json) => CategoryModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // بيحفظ التصنيف الجديد بالباك إند وبيرجّعه مع رقمه
  Future<CategoryModel> addCategory(String name) async {
    try {
      final res = await _client.dio.post('/categories', data: {'name': name});
      return CategoryModel.fromJson(res.data['data']);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // بيجيب معلومات الكتاب من خدمة الـ ISBN عن طريق الباك إند
  Future<LookupBookModel> lookupBook(String isbn) async {
    try {
      final res = await _client.dio.get(
        '${ApiConstants.books}/lookup/${Uri.encodeComponent(isbn)}',
      );
      return LookupBookModel.fromJson(res.data['data']);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // منبعتها FormData لأن فيها ملف صورة، والباك إند بيستقبل كل القيم كنص
  Future<void> addBook(Map<String, dynamic> book, {XFile? cover}) async {
    try {
      final data = FormData.fromMap({
        ...book,
        if (cover != null)
          'cover_image': MultipartFile.fromBytes(
            await cover.readAsBytes(),
            filename: cover.name,
          ),
      });
      await _client.dio.post(ApiConstants.books, data: data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
