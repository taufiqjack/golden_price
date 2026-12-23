import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:golden_price/core/constants/color_customs.dart';
import 'package:golden_price/core/extensions/money_extension.dart';
import 'package:golden_price/core/models/ihsg_model/ihsg_model.dart';
import 'package:golden_price/pages/dashboard/view/story_share_sheet.dart';
import 'package:golden_price/widgets/common_text.dart';

/// Shares the IHSG price and chart as a story image.
Future<void> showIhsgShareSheet(
  BuildContext context, {
  required IhsgModel data,
  required IhsgRange range,
}) {
  final arrow = data.change >= 0 ? '▲' : '▼';
  return showStoryShareSheet(
    context,
    title: 'Bagikan IHSG',
    filePrefix: 'ihsg',
    shareText: 'IHSG ${data.price.toIndex()} $arrow '
        '${data.percent.abs().toStringAsFixed(2)}% (${range.label})\n'
        '$storyShareSignature',
    story: _IhsgStory(data: data, range: range),
  );
}

class _IhsgStory extends StatelessWidget {
  final IhsgModel data;
  final IhsgRange range;

  const _IhsgStory({required this.data, required this.range});

  @override
  Widget build(BuildContext context) {
    final c = CorePalette.of(context);
    final isPositive = data.change >= 0;
    final color = isPositive ? c.green : c.red;
    final sign = isPositive ? '+' : '-';
    final updatedAt =
        data.points.isNotEmpty ? data.points.last.time : DateTime.now();

    return StoryFrame(
      leading: const StoryAvatar.icon(Icons.show_chart),
      title: 'IHSG',
      subtitle: 'IDX Composite',
      chip: range.label,
      updatedText:
          'Diperbarui ${DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(updatedAt)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            text: data.price.toIndex(),
            color: Colors.white,
            fontSize: 44,
            fontWeight: FontWeight.w800,
          ),
          const SizedBox(height: 10),
          StoryPill(
            color: color,
            icon: isPositive ? Icons.trending_up : Icons.trending_down,
            text: '$sign${data.change.abs().toIndex()} '
                '($sign${data.percent.abs().toStringAsFixed(2)}%)',
          ),
          const SizedBox(height: 32),
          Expanded(
            child: StoryPanel.custom(
              child: StoryChart(
                values: [for (final p in data.points) p.close],
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
