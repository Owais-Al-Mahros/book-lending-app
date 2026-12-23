import 'package:dashboard/features/shell/dashboard_sections.dart';
import 'package:dashboard/features/shell/navigation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: BlocBuilder<NavigationCubit, DashboardSection>(
        builder: (context, current) {
          return Column(
            children: [
              for (final section in DashboardSection.values)
                ListTile(
                  title: Text(section.label),
                  leading: Icon(section.icon),
                  selected: section == current,
                  selectedTileColor: Colors.black12,
                  onTap: () => context.read<NavigationCubit>().select(section),
                ),
              
            ],
          );
        },
      ),
    );
  }
}
