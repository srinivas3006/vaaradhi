import 'package:flutter_bloc/flutter_bloc.dart';

class PreferencesCubit extends Cubit<List<String>> {
  PreferencesCubit() : super([]);

  void toggleCategory(String category) {
    if (state.contains(category)) {
      emit(state.where((c) => c != category).toList());
    } else {
      emit([...state, category]);
    }
  }

  void setCategories(List<String> categories) {
    emit(categories);
  }
}
