import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:golden_price/core/models/gold_model/gold_history_model.dart';
import 'package:golden_price/core/repositories/golden_repo/gold_history_repo.dart';

import 'gold_history_state.dart';

class GoldHistoryCubit extends Cubit<GoldHistoryState> {
  final _repo = GoldHistoryRepo();

  GoldHistoryCubit() : super(const GoldHistoryState());

  Future<void> getHistory() async {
    // Keep the previous chart visible while reloading.
    emit(GoldHistoryState(range: state.range, data: state.data));
    try {
      final data = await _repo.getHistory();
      if (isClosed) return;
      emit(GoldHistoryState(range: state.range, loading: false, data: data));
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      if (isClosed) return;
      emit(GoldHistoryState(
        range: state.range,
        loading: false,
        data: state.data,
        error: state.data == null ? e.toString() : null,
      ));
    }
  }

  /// The whole history is loaded once, so switching range is local.
  void setRange(GoldRange range) => emit(state.copyWith(range: range));
}
