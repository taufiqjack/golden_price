import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:golden_price/core/extensions/money_extension.dart';
import 'package:golden_price/core/models/currency_model/currency_model.dart';
import 'package:golden_price/core/models/currency_model/usd.dart';
import 'package:golden_price/pages/dashboard/view/story_share_sheet.dart';
import 'package:golden_price/widgets/common_text.dart';

/// Shares the USD/IDR rate plus a few other rates to Rupiah as a story image.
Future<void> showCurrencyShareSheet(
  BuildContext context, {
  required CurrencyModel currency,
}) {
  final rate = (currency.usd?.idr ?? 0).toRupiah();
  final date = _dateLabel(currency.date);
  return showStoryShareSheet(
    context,
    title: 'Bagikan Kurs USD/IDR',
    filePrefix: 'usd_idr',
    shareText: 'Kurs 1 USD = $rate'
        '${date != null ? ' ($date)' : ''}\n'
        '$storyShareSignature',
    story: _CurrencyStory(currency: currency, rate: rate, date: date),
  );
}

String? _dateLabel(String? date) {
  final parsed = date == null ? null : DateTime.tryParse(date);
  return parsed == null
      ? null
      : DateFormat('dd MMMM yyyy', 'id_ID').format(parsed);
}

/// Other currencies shown on the story, with their USD rate getter.
final _otherCurrencies = <(String, String, double? Function(Usd))>[
  ('EUR', 'Euro', (u) => u.eur),
  ('SGD', 'Dolar Singapura', (u) => u.sgd),
  ('SAR', 'Riyal Saudi', (u) => u.sar),
  ('MYR', 'Ringgit Malaysia', (u) => u.myr),
  ('JPY', 'Yen Jepang', (u) => u.jpy),
  ('GBP', 'Pound Inggris', (u) => u.gbp),
  ('AUD', 'Dolar Australia', (u) => u.aud),
  ('CNY', 'Yuan Tiongkok', (u) => u.cny),
];

class _CurrencyStory extends StatelessWidget {
  final CurrencyModel currency;
  final String rate;
  final String? date;

  const _CurrencyStory({
    required this.currency,
    required this.rate,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final usd = currency.usd;
    final idr = usd?.idr;
    final rows = [
      if (usd != null && idr != null)
        for (final (code, name, getRate) in _otherCurrencies)
          if (getRate(usd) case final other? when other > 0)
            StoryRow(
              title: code,
              subtitle: name,
              value: (idr / other).toRupiah(),
              caption: '1 $code',
            ),
    ];

    return StoryFrame(
      leading: const StoryAvatar.icon(Icons.attach_money),
      title: 'USD/IDR',
      subtitle: 'Kurs Dolar AS',
      chip: 'Kurs',
      updatedText: date != null ? 'Kurs per $date' : '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            text: '1 USD',
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 13,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CommonText(
              text: rate,
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: StoryPanel.rows(title: 'Kurs Lainnya ke Rupiah', rows: rows),
          ),
        ],
      ),
    );
  }
}
