import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/providers/home_providers.dart';
import 'package:varadhi/features/epaper/models.dart';

import '../../../../core/utils/error_message_ext.dart';

class EpaperListState {
  final bool isLoading;
  final List<Epaper> epapers;
  final String? error;
  final String? selectedDate;
  final String? selectedState;
  final String? selectedDistrict;
  final String? lang;

  EpaperListState({
    this.isLoading = false,
    this.epapers = const [],
    this.error,
    this.selectedDate,
    this.selectedState,
    this.selectedDistrict,
    this.lang,
  });

  EpaperListState copyWith({
    bool? isLoading,
    List<Epaper>? epapers,
    String? error,
    String? selectedDate,
    String? selectedState,
    String? selectedDistrict,
    String? lang,
  }) {
    return EpaperListState(
      isLoading: isLoading ?? this.isLoading,
      epapers: epapers ?? this.epapers,
      error: error ?? this.error,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedState: selectedState ?? this.selectedState,
      selectedDistrict: selectedDistrict ?? this.selectedDistrict,
      lang: lang ?? this.lang,
    );
  }
}

class EpaperNotifier extends Notifier<EpaperListState> {
  @override
  EpaperListState build() {
    return EpaperListState();
  }

  Future<void> fetchFirstPage({String? date, String? stateName, String? districtName, String? lang}) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      selectedDate: date,
      selectedState: stateName,
      selectedDistrict: districtName,
      lang: lang,
    );
    try {
      final repository = ref.read(homeRepositoryProvider);
      final epapers = await repository.getEpapers(
        date: state.selectedDate,
        state: state.selectedState,
        district: state.selectedDistrict,
        lang: state.lang,
      );
      state = state.copyWith(isLoading: false, epapers: epapers);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.errorMessage);
    }
  }
}

final epaperNotifierProvider = NotifierProvider<EpaperNotifier, EpaperListState>(() {
  return EpaperNotifier();
});
