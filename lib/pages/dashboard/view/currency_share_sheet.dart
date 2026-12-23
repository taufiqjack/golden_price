import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:golden_price/core/constants/color_customs.dart';
import 'package:golden_price/core/extensions/money_extension.dart';
import 'package:golden_price/core/models/currency_model/currency_model.dart';
import 'package:golden_price/core/models/ihsg_model/ihsg_model.dart';
import 'package:golden_price/pages/dashboard/view/story_share_sheet.dart';
import 'package:golden_price/widgets/common_text.dart';

/// Shares the USD/IDR rate and its [chart] over [range] (when loaded) as a
/// story image.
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

class _CurrencyStory extends StatelessWidget {
  final String rate;
  final String? date;
  final IhsgModel? chart;
  final IhsgRange? range;

  const _CurrencyStory({
    required this.rate,
    required this.date,
    required this.chart,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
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
            const SizedBox(height: 32),
            Expanded(
              child: StoryPanel.custom(
                child: StoryChart(
                  values: [for (final p in chart.points) p.close],
                  color: color,
                ),
              ),
            ),
          ] else
            const Spacer(),
        ],
      ),
    );
  }
}
