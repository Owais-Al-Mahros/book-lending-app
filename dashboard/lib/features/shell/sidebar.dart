import 'package:dashboard/core/theme/app_colors.dart';
import 'package:dashboard/core/widgets/logout_button.dart';
import 'package:dashboard/features/auth/bloc/auth_bloc.dart';
import 'package:dashboard/features/auth/bloc/auth_state.dart';
import 'package:dashboard/features/shell/dashboard_sections.dart';
import 'package:dashboard/features/shell/navigation_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.sidebarGradient),
      child: SizedBox(
        width: 240,
        height: double.infinity,
        child: BlocBuilder<NavigationCubit, DashboardSection>(
          builder: (context, current) {
            return Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 12),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.slate,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.local_library_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Library',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ...DashboardSection.values.map((section) {
                    final isSelected = section == current;
                    const radius = 18.0;
                    final shape = RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(radius),
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: isSelected
                            ? Color.alphaBlend(
                                AppColors.slate.withValues(alpha: 0.16),
                                AppColors.teal.withValues(alpha: 0.55),
                              )
                            : Colors.transparent,
                        shape: shape,
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          shape: shape,
                          selected: isSelected,
                          selectedColor: AppColors.ink,
                          textColor: AppColors.ink.withValues(alpha: 0.85),
                          iconColor: AppColors.ink.withValues(alpha: 0.85),
                          leading: Icon(section.icon, size: 22),
                          title: Text(
                            section.label,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                          onTap: () =>
                              context.read<NavigationCubit>().select(section),
                        ),
                      ),
                    );
                  }),
                  const Spacer(),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      if (state is! AuthAuthenticated) {
                        return CircularProgressIndicator();
                      }
                      final user = state.user;
                      return Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.teal,
                            foregroundColor: AppColors.ink,
                            child: Text(user.name[0].toUpperCase()),
                          ),
                          SizedBox(width: 10),
                          Text(user.name),
                        ],
                      );
                    },
                  ),
                  const LogoutButton(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
