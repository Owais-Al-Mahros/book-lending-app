// معلومات الكتاب اللي بترجع من البحث بالـ ISBN (ممكن يكون في ناقص)
class LookupBookModel {
  final String? title;
  final String? author;
  final int? numberOfPages;
  final String? description;
  final int? categoryId;

  const LookupBookModel({
    this.title,
    this.author,
    this.numberOfPages,
    this.description,
    this.categoryId,
  });

  factory LookupBookModel.fromJson(Map<String, dynamic> json) {
    final categories = json['suggested_categories'] as List;
    return LookupBookModel(
      title: json['title'] as String?,
      author: json['author'] as String?,
      numberOfPages: json['number_of_pages'] as int?,
      description: json['description'] as String?,
      categoryId: categories.isEmpty ? null : categories.first['id'] as int,
    );
  }
}
