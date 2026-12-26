enum PaymentStatus {
  unpaid('unpaid', 'Unpaid'),
  paid('paid', 'Paid'),
  refundPending('refund_pending', 'Refund pending'),
  refunded('refunded', 'Refunded'),
  refundFailed('refund_failed', 'Refund failed'),
  unknown('unknown', 'Unknown');

  const PaymentStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static PaymentStatus fromApi(String? value) {
    return PaymentStatus.values.firstWhere(
      (status) => status.apiValue == value,
      orElse: () => PaymentStatus.unknown,
    );
  }
}
