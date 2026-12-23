import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:golden_price/core/repositories/golden_repo/goldern_repo.dart';

import 'gold_price_state.dart';

class GoldPriceCubit extends Cubit<GoldPriceState> {
  final _repo = GoldenPriceRepository();

  GoldPriceCubit() : super(GoldPriceState.initial());

  Future<void> getGoldPrice(BuildContext context) async {
    try {
      emit(const GoldPriceState.initial());
      final price = await _repo.getGoldPrice(context);
      emit(GoldPriceState.success(price));
    } on DioException catch (e) {
      if (kDebugMode) {
        print(e);
      }
      emit(GoldPriceState.error(e.toString()));
    } catch (e) {
      debugPrint('getGoldPrice failed: $e');
      emit(GoldPriceState.error(e.toString()));
    }
  }
}
