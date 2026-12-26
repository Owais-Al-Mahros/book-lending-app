class TopBookModel {
  final int id;
  final String title;
  final String author;
  final int borrowCount;

  TopBookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.borrowCount,
  });

  factory TopBookModel.fromJson(Map<String, dynamic> json) {
    return TopBookModel(
      id: json['id'] as int,
      title: json['title'] as String,
      author: json['author'] as String,
      borrowCount: json['borrow_count'] as int,
    );
  }
}
