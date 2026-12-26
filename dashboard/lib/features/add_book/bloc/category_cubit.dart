
import 'package:dashboard/features/add_book/data/add_book_repository.dart';
import 'package:dashboard/features/add_book/data/category_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoriesState {
  final List<CategoryModel> categories;
  final bool isLoading;
  final String? errorMessage;

  const CategoriesState({
    this.categories = const [],
    this.isLoading = false,
    this.errorMessage,
  });
}

class CategoriesCubit extends Cubit<CategoriesState> {
  final AddBookRepository repository;

  CategoriesCubit(this.repository)
    : super(const CategoriesState(isLoading: true));

  Future<void> load() async {
    emit(const CategoriesState(isLoading: true));
    try {
      final categories = await repository.getCategories();
      if (isClosed) return; // المستخدم طلع من الصفحة
      emit(CategoriesState(categories: categories));
    } catch (e) {
      if (isClosed) return;
      emit(CategoriesState(errorMessage: e.toString()));
    }
  }

  Future<CategoryModel> addCategory(String name) async {
    final category = await repository.addCategory(name);
    if (!isClosed) {
      emit(CategoriesState(categories: [...state.categories, category]));
    }
    return category;
  }
}
