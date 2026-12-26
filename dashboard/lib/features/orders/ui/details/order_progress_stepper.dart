import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/order_status.dart';

enum _StepState { done, current, upcoming }

class OrderProgressStepper extends StatelessWidget {
  const OrderProgressStepper({
    super.key,
    required this.status,
    this.cancellationReason,
  });

  final OrderStatus status;
  final String? cancellationReason;

  static const _steps = [
    (OrderStatus.preparing, 'Preparing'),
    (OrderStatus.sent, 'Sent'),
    (OrderStatus.received, 'Received'),
  ];

  _StepState _stateOf(int i, int currentIndex) {
    if (status == OrderStatus.received || status == OrderStatus.returned) {
      return _StepState.done;
    }
    if (i < currentIndex) return _StepState.done;
    if (i == currentIndex) return _StepState.current;
    return _StepState.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.cancelled) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.sand,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          cancellationReason == null
              ? 'This order was cancelled'
              : 'This order was cancelled: $cancellationReason',
          style: const TextStyle(
            color: AppColors.cancelledText,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final currentIndex = _steps.indexWhere((s) => s.$1 == status);
    final children = <Widget>[];

    for (var i = 0; i < _steps.length; i++) {
      final stepState = _stateOf(i, currentIndex);

      if (i > 0) {
        children.add(
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.only(top: 15),
              color: stepState == _StepState.upcoming
                  ? AppColors.sand
                  : AppColors.slate,
            ),
          ),
        );
      }

      children.add(_Step(label: _steps[i].$2, state: stepState));
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.mist,
        border: Border.all(color: AppColors.sand),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.state});

  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final circle = switch (state) {
      _StepState.done => Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: AppColors.slate,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, size: 18, color: AppColors.mist),
      ),
      _StepState.current => Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.teal,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.slate, width: 2),
        ),
        child: Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: AppColors.slate,
            shape: BoxShape.circle,
          ),
        ),
      ),
      _StepState.upcoming => Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: AppColors.sand,
          shape: BoxShape.circle,
        ),
      ),
    };

    return Column(
      children: [
        circle,
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: state == _StepState.upcoming
                ? AppColors.slate
                : AppColors.ink,
            fontWeight: state == _StepState.current
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
