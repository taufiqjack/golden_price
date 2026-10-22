import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:golden_price/core/constants/color_customs.dart';
import 'package:golden_price/core/extensions/money_extension.dart';
import 'package:golden_price/core/models/currency_model/currency_model.dart';
import 'package:golden_price/core/models/currency_model/usd.dart';
import 'package:golden_price/core/models/ihsg_model/ihsg_model.dart';
import 'package:golden_price/pages/dashboard/view/story_share_sheet.dart';
import 'package:golden_price/widgets/common_text.dart';

/// Shares the USD/IDR rate, its [chart] over [range] (when loaded) and a few
/// other rates to Rupiah as a story image.
Future<void> showCurrencyShareSheet(
  BuildContext context, {
  required CurrencyModel currency,
  IhsgModel? chart,
  IhsgRange? range,
}) {
  final rate = (currency.usd?.idr ?? 0).toRupiah();
  final date = _dateLabel(currency.date);
  final hasChart = chart != null && chart.points.length >= 2;
  final change = hasChart
      ? ' ${chart.change >= 0 ? '▲' : '▼'} '
          '${chart.percent.abs().toStringAsFixed(2)}%'
          '${range != null ? ' (${range.label})' : ''}'
      : '';
  return showStoryShareSheet(
    context,
    title: 'Bagikan Kurs USD/IDR',
    filePrefix: 'usd_idr',
    shareText: 'Kurs 1 USD = $rate'
        '${date != null ? ' ($date)' : ''}$change\n'
        '$storyShareSignature',
    story: _CurrencyStory(
      currency: currency,
      rate: rate,
      date: date,
      chart: hasChart ? chart : null,
      range: range,
    ),
  );
}

String? _dateLabel(String? date) {
  final parsed = date == null ? null : DateTime.tryParse(date);
  return parsed == null
      ? null
      : DateFormat('dd MMMM yyyy', 'id_ID').format(parsed);
}

/// Other currencies shown on the story, with their USD rate getter.
final _otherCurrencies = <(String, double? Function(Usd))>[
  ('EUR', (u) => u.eur),
  ('SGD', (u) => u.sgd),
  ('SAR', (u) => u.sar),
  ('MYR', (u) => u.myr),
  ('JPY', (u) => u.jpy),
  ('GBP', (u) => u.gbp),
  ('AUD', (u) => u.aud),
  ('CNY', (u) => u.cny),
];

class _CurrencyStory extends StatelessWidget {
  final CurrencyModel currency;
  final String rate;
  final String? date;
  final IhsgModel? chart;
  final IhsgRange? range;

  const _CurrencyStory({
    required this.currency,
    required this.rate,
    required this.date,
    required this.chart,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
    final usd = currency.usd;
    final idr = usd?.idr;
    final rates = [
      if (usd != null && idr != null)
        for (final (code, getRate) in _otherCurrencies)
          if (getRate(usd) case final other? when other > 0)
            (code, (idr / other).toRupiah()),
    ];

    final chart = this.chart;
    final c = CorePalette.of(context);
    final isPositive = (chart?.change ?? 0) >= 0;
    final color = isPositive ? c.green : c.red;
    final sign = isPositive ? '+' : '-';

    return StoryFrame(
      leading: const StoryAvatar.icon(Icons.attach_money),
      title: 'USD/IDR',
      subtitle: 'Kurs Dolar AS',
      chip: chart != null ? range?.label ?? 'Kurs' : 'Kurs',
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
          if (chart != null) ...[
            const SizedBox(height: 10),
            StoryPill(
              color: color,
              icon: isPositive ? Icons.trending_up : Icons.trending_down,
              text: '$sign${chart.change.abs().toRupiah()} '
                  '($sign${chart.percent.abs().toStringAsFixed(2)}%)',
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 90,
              child: StoryPanel.custom(
                child: StoryChart(
                  values: [for (final p in chart.points) p.close],
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ] else
            const SizedBox(height: 28),
          Expanded(child: _RateGrid(rates: rates)),
        ],
      ),
    );
  }
}

/// Compact two-column grid of other rates to Rupiah, as `(code, value)`.
class _RateGrid extends StatelessWidget {
  final List<(String, String)> rates;

  const _RateGrid({required this.rates});

  @override
  Widget build(BuildContext context) {
    final c = CorePalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            text: 'Kurs Lainnya ke Rupiah',
            color: c.text,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 2.9,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (code, value) in rates)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonText(
                          text: '1 $code',
                          color: c.gray,
                          fontSize: 10,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: CommonText(
                            text: value,
                            color: c.text,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
