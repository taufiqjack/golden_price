import 'package:flutter/material.dart';
import 'package:golden_price/core/components/asset_path.dart';
import 'package:golden_price/core/extensions/date_extension.dart';
import 'package:golden_price/core/extensions/money_extension.dart';
import 'package:golden_price/core/models/gold_model/datum.dart';
import 'package:golden_price/core/models/gold_model/gold_model.dart';
import 'package:golden_price/pages/dashboard/view/story_share_sheet.dart';
import 'package:golden_price/widgets/common_text.dart';

/// Shares the Antam 1 gram sell & buyback price plus the gold price list as a
/// story image.
Future<void> showGoldShareSheet(BuildContext context,
    {required GoldModel gold}) {
  final antam = gold.getAntam1gr();
  final sell = antam?.sellPrice?.toDouble().toRupiah() ?? 'N/A';
  final buyback = antam?.buybackPrice?.toDouble().toRupiah() ?? 'N/A';
  return showStoryShareSheet(
    context,
    title: 'Bagikan Harga Emas',
    filePrefix: 'emas_antam',
    shareText: 'Harga Emas Antam 1 gram hari ini\n'
        'Jual $sell | Buyback $buyback\n'
        '$storyShareSignature',
    story: _GoldStory(gold: gold, sell: sell, buyback: buyback),
  );
}

class _GoldStory extends StatelessWidget {
  final GoldModel gold;
  final String sell;
  final String buyback;

  const _GoldStory({
    required this.gold,
    required this.sell,
    required this.buyback,
  });

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final item in gold.data ?? const <Datum>[])
        StoryRow(
          title: item.materialType ?? item.material ?? 'Emas',
          subtitle: item.weight != null
              ? '${item.weight} ${item.weightUnit ?? 'gr'}'
              : item.source,
          value: item.sellPrice?.toDouble().toRupiah() ?? 'N/A',
          caption: 'Buyback ${item.buybackPrice?.toDouble().toRupiah() ?? '-'}',
        ),
    ];

    return StoryFrame(
      leading: StoryAvatar.image(PathAsset.png('antam_logo')),
      title: 'Emas Antam',
      subtitle: 'Harga per 1 gram',
      chip: 'Hari Ini',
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
          StoryPill(
            color: Colors.white.withValues(alpha: 0.15),
            icon: Icons.sell_outlined,
            text: 'Buyback $buyback',
          ),
          const SizedBox(height: 28),
          Expanded(
            child: StoryPanel.rows(title: 'Daftar Harga Emas', rows: rows),
          ),
        ],
      ),
    );
  }
}
