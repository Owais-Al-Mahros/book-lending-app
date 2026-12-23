import 'package:dio/dio.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/cart/bloc/cart_cubit.dart';

class PlacedOrder {
  final int id;
  final String totalPrice;
  const PlacedOrder({required this.id, required this.totalPrice});
}

class CheckoutRepository {
  final ApiClient _client;
  CheckoutRepository(this._client);

  Future<PlacedOrder> createOrder({
    required String deliveryAddress,
    required List<CartItem> items,
  }) async {
    try {
      final response = await _client.dio.post(
        '/orders',
        data: buildBody(deliveryAddress, items),
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return PlacedOrder(
        id: data['id'] as int,
        totalPrice: '${data['total_price']}',
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  static Map<String, dynamic> buildBody(String address, List<CartItem> items) =>
      {
        'delivery_address': address,
        'items': [
          for (final item in items)
            {
              'book_id': item.book.id,
              'quantity': item.quantity,
              'borrowing_days': item.days,
              // سعر النسخة الوحدة لكل الأيام، بدون ضرب بالكمية
              'expected_price': (item.totalCents / item.quantity / 100)
                  .toStringAsFixed(2),
            },
        ],
      };
}
