import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:golden_price/core/helpers/dio_exception.dart';
import 'package:golden_price/core/models/gold_model/gold_history_model.dart';
import 'package:golden_price/core/rest/rest_contract.dart';

class GoldHistoryRepo {
  final RestContract _rest = GetIt.instance.get<RestContract>();

  Future<GoldHistoryModel> getHistory() async {
    try {
      final response = await _rest.goldenPriceHistory(1);
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return GoldHistoryModel.fromJson(response.data as Map<String, dynamic>);
      }
      throw 'Gagal memuat grafik emas (${response.statusCode})';
    } on DioException catch (e) {
      throw DioExceptions.fromDioError(e).toString();
    }
  }
}
