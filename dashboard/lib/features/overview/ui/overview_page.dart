import 'package:dashboard/core/widgets/error_view.dart';
import 'package:dashboard/features/overview/bloc/overview_bloc.dart';
import 'package:dashboard/features/overview/bloc/overview_event.dart';
import 'package:dashboard/features/overview/bloc/overview_state.dart';
import 'package:dashboard/features/overview/data/stats_model.dart';
import 'package:dashboard/features/overview/ui/orders_by_status_card.dart';
import 'package:dashboard/features/overview/ui/stat_card.dart';
import 'package:dashboard/features/overview/ui/top_books_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OverviewBloc, OverviewState>(
      builder: (context, state) {
        return switch (state) {
          OverviewInitial() ||
          OverviewLoading() => const Center(child: CircularProgressIndicator()),

          OverviewFailure failure => ErrorView(
            message: failure.message,
            onRetry: () =>
                context.read<OverviewBloc>().add(const OverviewLoadRequested()),
          ),

          OverviewSuccess success => _content(success.stats),
        };
      },
    );
  }

  Widget _content(StatsModel state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overview',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 24, height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.menu_book_outlined,
                  label: 'Total Books',
                  value: '${state.totalBooks}',
                ),
              ),
              const SizedBox(width: 24, height: 16),
              Expanded(
                child: StatCard(
                  icon: Icons.people_alt_outlined,
                  label: 'Users',
                  value: '${state.totalUsers}',
                ),
              ),
              const SizedBox(width: 24, height: 16),
              Expanded(
                child: StatCard(
                  icon: Icons.swap_horiz_outlined,
                  label: 'Total Borrowed',
                  value: '${state.totalBorrowed}',
                ),
              ),
            ],
          ),
          const SizedBox(width: 24, height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: TopBooksCard(books: state.topBooks)),
              SizedBox(width: 24, height: 16),
              Expanded(
                child: OrdersByStatusCard(orderStatus: state.ordersByStatus),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
