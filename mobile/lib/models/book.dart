import 'package:meta/meta.dart';
import 'dart:convert';

class BookModel {
    final String bookName;
    final String bookAuther;
    final String bookImage;
    final String category;
    final int price;
    final int count;
    final String description;
    final int pages;
    final String id;

    BookModel({
        required this.bookName,
        required this.bookAuther,
        required this.bookImage,
        required this.category,
        required this.price,
        required this.count,
        required this.description,
        required this.pages,
        required this.id,
    });

    BookModel copyWith({
        String? bookName,
        String? bookAuther,
        String? bookImage,
        String? category,
        int? price,
        int? count,
        String? description,
        int? pages,
        String? id,
    }) => 
        BookModel(
            bookName: bookName ?? this.bookName,
            bookAuther: bookAuther ?? this.bookAuther,
            bookImage: bookImage ?? this.bookImage,
            category: category ?? this.category,
            price: price ?? this.price,
            count: count ?? this.count,
            description: description ?? this.description,
            pages: pages ?? this.pages,
            id: id ?? this.id,
        );

    factory BookModel.fromJson(String str) => BookModel.fromMap(json.decode(str));

    String toJson() => json.encode(toMap());

    factory BookModel.fromMap(Map<String, dynamic> json) => BookModel(
        bookName: json["book_name"],
        bookAuther: json["book_auther"],
        bookImage: json["book_image"],
        category: json["category"],
        price: json["price"],
        count: json["count"],
        description: json["description"],
        pages: json["pages"],
        id: json["id"],
    );

    Map<String, dynamic> toMap() => {
        "book_name": bookName,
        "book_auther": bookAuther,
        "book_image": bookImage,
        "category": category,
        "price": price,
        "count": count,
        "description": description,
        "pages": pages,
        "id": id,
    };
}
