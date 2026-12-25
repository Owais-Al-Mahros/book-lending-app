import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/models/book.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartItem {
  final BookModel book;
  final int days;
  final int quantity;

  const CartItem({required this.book, this.days = 7, this.quantity = 1});

  CartItem copyWith({int? days, int? quantity}) => CartItem(
    book: book,
    days: days ?? this.days,
    quantity: quantity ?? this.quantity,
  );

  // الحساب بالسنت حتى ما يصير خطأ بالكسور
  int get _dayCents => ((double.tryParse(book.price) ?? 0) * 100).round();
  int get totalCents => _dayCents * days * quantity;
}

class CartCubit extends Cubit<List<CartItem>> {
  CartCubit() : super(const []);

  int? _userId; // صاحب السلة الحالية

  // كل مستخدم إله سلة محفوظة لحاله على الجهاز
  static String _key(int userId) => 'cart_items_$userId';

  /// بتنادى بعد تسجيل الدخول، وبترجّع سلة هالمستخدم.
  Future<void> loadForUser(int userId) async {
    if (_userId == userId) return;

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key(userId));
    List<CartItem> items = const [];
    if (saved != null) {
      try {
        items = [
          for (final item in jsonDecode(saved) as List)
            CartItem(
              book: BookModel.fromMap(item['book']),
              days: item['days'],
              quantity: item['quantity'],
            ),
        ];
      } catch (_) {
        // البيانات المحفوظة خربانة، منبلّش بسلة فاضية
      }
    }

    if (isClosed) return;
    _userId = userId;
    emit(items);
  }

  // بيشتغل لحاله مع كل تغيير بالسلة، وبيحفظها على الجهاز
  @override
  void onChange(Change<List<CartItem>> change) {
    super.onChange(change);
    final userId = _userId;
    if (userId != null) _save(userId, change.nextState);
  }

  Future<void> _save(int userId, List<CartItem> items) async {
    final data = jsonEncode([
      for (final item in items)
        {
          'book': item.book.toMap(),
          'days': item.days,
          'quantity': item.quantity,
        },
    ]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(userId), data);
  }

  // نفس حدود الباك إند
  static const maxDays = 14;

  int get count => state.fold(0, (sum, item) => sum + item.quantity);
  int get totalCents => state.fold(0, (sum, item) => sum + item.totalCents);

  /// بترجع رسالة الخطأ، أو null إذا انضاف الكتاب.
  String? add(BookModel book) {
    final index = state.indexWhere((item) => item.book.id == book.id);
    final inCart = index == -1 ? 0 : state[index].quantity;

    if (inCart >= book.availableQuantity) return 'No more copies available';

    if (index == -1) {
      emit([...state, CartItem(book: book)]);
    } else {
      changeQuantity(book.id, inCart + 1);
    }
    return null;
  }

  void changeDays(int bookId, int days) {
    if (days < 1 || days > maxDays) return;
    _update(bookId, (item) => item.copyWith(days: days));
  }

  void changeQuantity(int bookId, int quantity) {
    _update(bookId, (item) {
      final newCount = count - item.quantity + quantity;
      if (quantity < 1 || quantity > item.book.availableQuantity) {
        return item;
      }
      return item.copyWith(quantity: quantity);
    });
  }

  void remove(int bookId) =>
      emit(state.where((item) => item.book.id != bookId).toList());

  void clear() => emit(const []);

  void _update(int bookId, CartItem Function(CartItem) change) {
    emit([
      for (final item in state) item.book.id == bookId ? change(item) : item,
    ]);
  }
}
