import 'package:golden_price/core/models/gold_model/gold_history_model.dart';

class GoldHistoryState {
  final GoldRange range;
  final bool loading;
  final GoldHistoryModel? data;
  final String? error;

  const GoldHistoryState({
    this.range = GoldRange.week,
    this.loading = true,
    this.data,
    this.error,
  });

  GoldHistoryState copyWith({GoldRange? range}) => GoldHistoryState(
        range: range ?? this.range,
        loading: loading,
        data: data,
        error: error,
      );
}
