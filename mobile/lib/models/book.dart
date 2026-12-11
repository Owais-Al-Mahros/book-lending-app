import 'dart:convert';

class BookModel {
    final int id;
    final String title;
    final String author;
    final dynamic isbn;
    final List<dynamic> categories;
    final String price;
    final int numberOfPages;
    final int totalQuantity;
    final int availableQuantity;
    final String description;
    final dynamic coverUrl;
    final String createdAt;

    BookModel({
        required this.id,
        required this.title,
        required this.author,
        required this.isbn,
        required this.categories,
        required this.price,
        required this.numberOfPages,
        required this.totalQuantity,
        required this.availableQuantity,
        required this.description,
        required this.coverUrl,
        required this.createdAt,
    });

    BookModel copyWith({
        int? id,
        String? title,
        String? author,
        dynamic isbn,
        List<dynamic>? categories,
        String? price,
        int? numberOfPages,
        int? totalQuantity,
        int? availableQuantity,
        String? description,
        dynamic coverUrl,
        String? createdAt,
    }) => 
        BookModel(
            id: id ?? this.id,
            title: title ?? this.title,
            author: author ?? this.author,
            isbn: isbn ?? this.isbn,
            categories: categories ?? this.categories,
            price: price ?? this.price,
            numberOfPages: numberOfPages ?? this.numberOfPages,
            totalQuantity: totalQuantity ?? this.totalQuantity,
            availableQuantity: availableQuantity ?? this.availableQuantity,
            description: description ?? this.description,
            coverUrl: coverUrl ?? this.coverUrl,
            createdAt: createdAt ?? this.createdAt,
        );

    factory BookModel.fromJson(String str) => BookModel.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory BookModel.fromMap(Map<String, dynamic> json) => BookModel(
        id: json["id"],
        title: json["title"],
        author: json["author"],
        isbn: json["isbn"],
        categories: List<dynamic>.from(json["categories"].map((x) => x)),
        price: json["price"],
        numberOfPages: json["number_of_pages"],
        totalQuantity: json["total_quantity"],
        availableQuantity: json["available_quantity"],
        description: json["description"],
        coverUrl: json["cover_url"],
        createdAt: json["created_at"],
    );

    Map<String, dynamic> toMap() => {
        "id": id,
        "title": title,
        "author": author,
        "isbn": isbn,
        "categories": List<dynamic>.from(categories.map((x) => x)),
        "price": price,
        "number_of_pages": numberOfPages,
        "total_quantity": totalQuantity,
        "available_quantity": availableQuantity,
        "description": description,
        "cover_url": coverUrl,
        "created_at": createdAt,
    };
}
