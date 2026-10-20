import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:golden_price/core/constants/cons.dart';
import 'package:golden_price/core/models/ihsg_model/ihsg_model.dart';
import 'package:golden_price/core/repositories/idx_repo/ihsg_repo.dart';

import 'ihsg_state.dart';

class IhsgCubit extends Cubit<IhsgState> {
  final _repo = IhsgRepo();

  /// Yahoo chart path this cubit loads; subclasses reuse it for other symbols.
  final String chart;

  IhsgCubit({this.chart = ihsgChart, IhsgRange range = IhsgRange.day})
      : super(IhsgState(range: range));

  /// [silent] is used by the periodic auto reload: the chart is not dimmed
  /// while loading and a failed request keeps the last known data.
  Future<void> getIhsg([IhsgRange? range, bool silent = false]) async {
    final selected = range ?? state.range;
    final previous = state.data;
    // Keep the previous chart visible while the new range loads.
    if (!silent) emit(IhsgState(range: selected, data: previous));
    try {
      final data = await _repo.getIhsg(selected, chart: chart);
      // Ignore a stale response if the user already picked another range.
      if (isClosed || selected != state.range) return;
      emit(IhsgState(range: selected, loading: false, data: data));
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      if (isClosed || selected != state.range) return;
      if (silent && previous != null) return;
      emit(IhsgState(range: selected, loading: false, error: e.toString()));
    }
  }
}
