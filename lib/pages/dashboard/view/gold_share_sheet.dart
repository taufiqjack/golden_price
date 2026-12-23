import 'package:material_ui/material_ui.dart';
import 'package:golden_price/core/components/asset_path.dart';
import 'package:golden_price/core/constants/color_customs.dart';
import 'package:golden_price/core/extensions/date_extension.dart';
import 'package:golden_price/core/extensions/money_extension.dart';
import 'package:golden_price/core/models/gold_model/gold_history_model.dart';
import 'package:golden_price/core/models/gold_model/gold_model.dart';
import 'package:golden_price/pages/dashboard/view/story_share_sheet.dart';
import 'package:golden_price/widgets/common_text.dart';

/// Shares the Antam 1 gram sell & buyback price and its sell price history
/// ([points] over [range], when loaded) as a story image.
Future<void> showGoldShareSheet(
  BuildContext context, {
  required GoldModel gold,
  List<GoldPoint> points = const [],
  GoldRange? range,
}) {
  final antam = gold.getAntam1gr();
  final sell = antam?.sellPrice?.toDouble().toRupiah() ?? 'N/A';
  final buyback = antam?.buybackPrice?.toDouble().toRupiah() ?? 'N/A';
  final hasChart = points.length >= 2 && points.first.sell > 0;
  final percent = hasChart
      ? (points.last.sell - points.first.sell) / points.first.sell * 100
      : 0.0;
  final change = hasChart
      ? ' ${percent >= 0 ? '▲' : '▼'} ${percent.abs().toStringAsFixed(2)}%'
          '${range != null ? ' (${range.label})' : ''}'
      : '';
  return showStoryShareSheet(
    context,
    title: 'Bagikan Harga Emas',
    filePrefix: 'emas_antam',
    shareText: 'Harga Emas Antam 1 gram hari ini\n'
        'Jual $sell$change | Buyback $buyback\n'
        '$storyShareSignature',
    story: _GoldStory(
      gold: gold,
      sell: sell,
      buyback: buyback,
      points: hasChart ? points : const [],
      range: range,
    ),
  );
}

class _GoldStory extends StatelessWidget {
  final GoldModel gold;
  final String sell;
  final String buyback;
  final List<GoldPoint> points;
  final GoldRange? range;

  const _GoldStory({
    required this.gold,
    required this.sell,
    required this.buyback,
    required this.points,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
    final c = CorePalette.of(context);
    final hasChart = points.length >= 2;
    final change = hasChart ? points.last.sell - points.first.sell : 0.0;
    final percent = hasChart ? change / points.first.sell * 100 : 0.0;
    final isPositive = change >= 0;
    final color = isPositive ? c.green : c.red;
    final sign = isPositive ? '+' : '-';

    return StoryFrame(
      leading: StoryAvatar.image(PathAsset.png('antam_logo')),
      title: 'Emas Antam',
      subtitle: 'Harga per 1 gram',
      chip: hasChart ? range?.label ?? 'Hari Ini' : 'Hari Ini',
      updatedText: gold.timestamp != null
          ? 'Update ${gold.timestamp!.toIndonesiaDatetime()}'
          : '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            text: 'Harga Jual',
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 13,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CommonText(
              text: sell,
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (hasChart)
                StoryPill(
                  color: color,
                  icon: isPositive ? Icons.trending_up : Icons.trending_down,
                  text: '$sign${change.abs().toRupiah()} '
                      '($sign${percent.abs().toStringAsFixed(2)}%)',
                ),
              StoryPill(
                color: Colors.white.withValues(alpha: 0.15),
                icon: Icons.sell_outlined,
                text: 'Buyback $buyback',
              ),
            ],
          ),
          if (hasChart) ...[
            const SizedBox(height: 32),
            Expanded(
              child: StoryPanel.custom(
                child: StoryChart(
                  values: [for (final p in points) p.sell],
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
