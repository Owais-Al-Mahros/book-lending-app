class OrderItemModel {
  final int id;
  final String bookTitle;
  final int quantity;
  final int borrowingDays;
  final double price;
  final DateTime? returnDate;
  final int returnedQuantity;

  const OrderItemModel({
    required this.id,
    required this.bookTitle,
    required this.quantity,
    required this.borrowingDays,
    required this.price,
    this.returnDate,
    required this.returnedQuantity,
  });

  double get totalPrice => price * quantity;

  OrderItemModel copyWith({int? returnedQuantity}) {
    return OrderItemModel(
      id: id,
      bookTitle: bookTitle,
      quantity: quantity,
      borrowingDays: borrowingDays,
      price: price,
      returnDate: returnDate,
      returnedQuantity: returnedQuantity ?? this.returnedQuantity,
    );
  }

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    // the book can be missing if the owner deleted it later
    final book = json['book'];
    final title = book is Map ? book['title'] as String? : null;

    return OrderItemModel(
      id: json['id'] as int,
      bookTitle: title ?? 'Deleted book',
      quantity: json['quantity'] as int,
      borrowingDays: json['borrowing_days'] as int,
      price: double.parse(json['price'].toString()),
      returnedQuantity: json['returned_quantity'] as int,
      returnDate: _parseDate(json['return_date']),
    );
  }
  static DateTime? _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  int get remainingQuantity => quantity - returnedQuantity;
}
