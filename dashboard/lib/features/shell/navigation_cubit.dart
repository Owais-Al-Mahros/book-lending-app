import 'package:flutter_bloc/flutter_bloc.dart';

import 'dashboard_sections.dart';

class NavigationCubit extends Cubit<DashboardSection> {
  NavigationCubit() : super(DashboardSection.overview);

  void select(DashboardSection section) {
    emit(section);
  }
}
