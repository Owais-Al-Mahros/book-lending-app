import 'package:dashboard/core/network/api_client.dart';
import 'package:dashboard/core/storage/token_storage.dart';
import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/features/add_book/bloc/category_cubit.dart';
import 'package:dashboard/features/add_book/data/add_book_repository.dart';
import 'package:dashboard/features/add_book/ui/add_book_page.dart';
import 'package:dashboard/features/orders/ui/orders_page.dart';
import 'package:dashboard/features/overview/ui/overview_page.dart';
import 'package:dashboard/features/shell/dashboard_sections.dart';
import 'package:dashboard/features/shell/navigation_cubit.dart';
import 'package:dashboard/features/shell/sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardShell extends StatelessWidget {
  const DashboardShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Sidebar(),
          const VerticalDivider(width: 1),
          Expanded(
            child: BlocBuilder<NavigationCubit, DashboardSection>(
              builder: (context, section) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.pageGradient,
                  ),
                  child: switch (section) {
                    DashboardSection.overview => const OverviewPage(),
                    DashboardSection.orders => const OrdersPage(),
                    DashboardSection.addBook => BlocProvider(
                      create: (_) => CategoriesCubit(
                        AddBookRepository(
                          ApiClient(tokenStorage: TokenStorage()),
                        ),
                      )..load(),
                      child: const AddBookPage(),
                    ),
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
