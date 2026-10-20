import 'package:golden_price/core/bloc/cubits/ihsg_cubit/ihsg_cubit.dart';
import 'package:golden_price/core/constants/cons.dart';
import 'package:golden_price/core/models/ihsg_model/ihsg_model.dart';

/// USD/IDR chart: same Yahoo chart response as IHSG, only another symbol.
/// A separate type so both can be provided side by side.
class UsdIdrCubit extends IhsgCubit {
  UsdIdrCubit() : super(chart: usdIdrChart, range: IhsgRange.week);
}
