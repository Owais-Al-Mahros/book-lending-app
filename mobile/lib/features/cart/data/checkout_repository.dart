import 'package:dio/dio.dart';
import 'package:flutter_stripe/flutter_stripe.dart'
    show
        FailureCode,
        PaymentSheetAppearance,
        PaymentSheetAppearanceColors,
        SetupPaymentSheetParameters,
        Stripe,
        StripeException;
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_exception.dart';
import 'package:mobile/features/cart/bloc/cart_cubit.dart';
import 'package:mobile/features/pages/colors.dart';

// المفتاح العام من حساب Stripe (بيبلش بـ pk_test_)، مو السري sk_
const stripePublishableKey =
    "pk_test_51UmB3RGpe3ChPnmg0l9ZrmKJqEVh16TADs93bNYznWabO0BtXc19QTO4Z3T2HnASSpyUKgx3dlXog8FToGyQ34A900zNh7Euco";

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

  /// بيفتح شاشة Stripe. بترجع true إذا خلص الدفع، و false إذا سكّر الشاشة.
  Future<bool> payOrder(int orderId) async {
    try {
      // منبعت رقم الطلب بس، والباك إند بيتحقق منه وبيحسب المبلغ
      final response = await _client.dio.post(
        '/payments/intent',
        data: {'orderId': orderId},
      );

      Stripe.publishableKey = stripePublishableKey;
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: response.data['data']['client_secret'],
          merchantDisplayName: 'Book Lending',
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(primary: MyColors.basicColor),
          ),
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return true;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) return false;
      throw ApiException(e.error.localizedMessage ?? 'Payment failed.');
    }
  }

  /// بيسأل الباك إند إذا الطلب صار مدفوع، كل ثانية ولحد 10 مرات،
  /// لأن خبر Stripe ممكن يتأخر كم ثانية.
  Future<bool> waitUntilPaid(int orderId) async {
    try {
      for (int i = 0; i < 10; i++) {
        final response = await _client.dio.get('/orders/$orderId');
        if (response.data['data']['payment_status'] == 'paid') return true;
        await Future.delayed(const Duration(seconds: 1));
      }
      return false;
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
