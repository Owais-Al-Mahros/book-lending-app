enum OrderStatus {
  pendingPayment('pending_payment', 'Pending payment'),
  preparing('preparing', 'Preparing'),
  sent('sent', 'Sent'),
  received('received', 'Received'),
  returned('returned', 'Returned'),
  cancelled('cancelled', 'Cancelled'),
  unknown('unknown', 'Unknown');

  const OrderStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static OrderStatus fromApi(String? value) {
    return OrderStatus.values.firstWhere(
      (status) => status.apiValue == value,
      orElse: () => OrderStatus.unknown,
    );
  }
}
