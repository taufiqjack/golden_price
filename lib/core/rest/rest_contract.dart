import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:golden_price/core/constants/cons.dart';
import 'package:golden_price/core/helpers/cloudflare_fetcher.dart';
import 'package:golden_price/core/rest/rest_config.dart';

class RestContract {
  final GetIt _getIt = GetIt.instance;
  late RestConfig _restConfig;
  late RestConfig2 _restConfig2;
  late RestConfigIDX _restConfigIDX;
  late RestConfigYahoo _restConfigYahoo;
  late Dio _dio;
  late Dio _dio2;
  late Dio _dio3;
  late Dio _dio4;

  RestContract() {
    _restConfig = _getIt.get<RestConfig>();
    _dio = _restConfig.dio();
    _restConfig2 = _getIt.get<RestConfig2>();
    _dio2 = _restConfig2.dio();
    _restConfigIDX = _getIt.get<RestConfigIDX>();
    _dio3 = _restConfigIDX.dio();
    _restConfigYahoo = _getIt.get<RestConfigYahoo>();
    _dio4 = _restConfigYahoo.dio();
  }

  Future<Response> goldenPrice() async {
    return await _dio.get(goldPrice);
  }

  /// Daily price history of one weight; the API pages it, so ask for all.
  Future<Response> goldenPriceHistory(num weight) async {
    return await _dio.get(
      goldHistory,
      queryParameters: {'weight': weight, 'length': 1000},
    );
  }

  Future<Response> getCurrUSID(dynamic date) async {
    return await _dio2.get('$currency$date$usd');
  }

  /// Yahoo Finance v8 chart of [chart] (e.g. [ihsgChart], [usdIdrChart]).
  Future<Response> getYahooChart(
      String chart, String range, String interval) async {
    return await _dio4.get(
      chart,
      queryParameters: {'range': range, 'interval': interval},
    );
  }

  Future<Response> getSahamTop7() async {
    final path = '$top7?resultCount=7';
    final response = await _dio3.get(
      path,
      options: Options(headers: CloudflareSession.headers()),
    );
    if (response.statusCode != 403) return response;

    // Cloudflare challenge (no or expired clearance cookie): let the user
    // solve it in a WebView, which also yields the JSON for this call.
    final dynamic data;
    try {
      data = await CloudflareSession.solve('${_dio3.options.baseUrl}$path');
    } catch (e) {
      debugPrint('Cloudflare challenge failed: $e');
      return response;
    }
    // User closed the page: keep the 403 so callers treat it as "no data".
    if (data == null) return response;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: data,
    );
  }
}
