import 'package:golden_price/core/models/gold_model/datum.dart';

/// Selectable ranges for the gold chart, as a number of days back.
enum GoldRange {
  week('1W', 7),
  month('1M', 30),
  threeMonths('3M', 90),
  sixMonths('6M', 180),
  all('Semua', null);

  const GoldRange(this.label, this.days);

  final String label;
  final int? days;
}

class GoldPoint {
  final DateTime date;
  final double sell;
  final double buyback;

  const GoldPoint(this.date, this.sell, this.buyback);
}

/// Daily price history, one series per product (material type).
class GoldHistoryModel {
  final Map<String, List<GoldPoint>> _series;

  const GoldHistoryModel._(this._series);

  factory GoldHistoryModel.fromJson(Map<String, dynamic> json) {
    final series = <String, List<GoldPoint>>{};
    for (final raw in (json['data'] as List?) ?? const []) {
      final item = Datum.fromJson(raw as Map<String, dynamic>);
      if (item.recordedDate == null || item.sellPrice == null) continue;
      series.putIfAbsent(_key(item.materialType), () => []).add(GoldPoint(
            item.recordedDate!,
            item.sellPrice!.toDouble(),
            (item.buybackPrice ?? 0).toDouble(),
          ));
    }
    for (final points in series.values) {
      points.sort((a, b) => a.date.compareTo(b.date));
    }
    return GoldHistoryModel._(series);
  }

  /// The API's product names carry stray encoding bytes (e.g. `Â `), so
  /// series are matched on letters and digits only.
  static String _key(String? materialType) =>
      (materialType ?? '').toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  /// Points of [materialType] within [range]; falls back to the longest
  /// series when that product has no history.
  List<GoldPoint> pointsFor(String? materialType, GoldRange range) {
    if (_series.isEmpty) return const [];
    final points = _series[_key(materialType)] ??
        _series.values.reduce((a, b) => a.length >= b.length ? a : b);
    if (range.days == null || points.isEmpty) return points;
    final from = points.last.date.subtract(Duration(days: range.days!));
    return points.where((p) => !p.date.isBefore(from)).toList();
  }
}
