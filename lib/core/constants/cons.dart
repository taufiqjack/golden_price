// ignore_for_file: non_constant_identifier_names, constant_identifier_names

import 'package:shared_preferences/shared_preferences.dart';

String ENV_PATH = '.env';

const baseURL = 'DOMAIN';
const baseURLCurr = 'DOMAIN_CURR';
const baseURLIDX = 'DOMAIN_IDX';
const baseURLYahoo = 'DOMAIN_YAHOO';
// const goldPrice = "/prices/hargaemas-com";
const goldPrice = "/api/prices/anekalogam";
const goldHistory = "/api/prices/anekalogam/history";
const currency = "/npm/@fawazahmed0/currency-api@";
const usd = "/v1/currencies/usd.json";
const top7 = "/primary/Home/GetTopValue";
const ihsgChart = "/v8/finance/chart/%5EJKSE";
const usdIdrChart = "/v8/finance/chart/IDR=X";

String stockLogoUrl(String code) =>
    'https://assets.stockbit.com/logos/companies/${code.toUpperCase()}.png';

const String IS_LOGIN = 'is_login';
const String SPLASH = 'is_splash';
const String TENANT_ID = 'tenant';
const String MESSAGE = 'message';
const String STATUSCODE = 'status_code';
const String ISCHECK = 'is_check';
const String THEME_MODE = 'theme_mode';

late SharedPreferences log;
