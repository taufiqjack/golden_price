import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:golden_price/core/components/asset_path.dart';
import 'package:golden_price/core/components/toast.dart';
import 'package:golden_price/core/constants/color_customs.dart';
import 'package:golden_price/widgets/common_text.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

const _appName = 'Emas Saham Hari Ini';
const _playStoreUrl =
    'https://play.google.com/store/apps/details?id=com.rencanggunung.golden_price';

/// Appended to every share caption so the story links back to the app.
const storyShareSignature = 'via $_appName\n$_playStoreUrl';

/// Story sized (9:16) preview that can be shared to WhatsApp / Instagram
/// story or saved to the gallery. [story] is usually a [StoryFrame].
Future<void> showStoryShareSheet(
  BuildContext context, {
  required String title,
  required String filePrefix,
  required String shareText,
  required Widget story,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: CorePalette.of(context).card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _StoryShareSheet(
      title: title,
      filePrefix: filePrefix,
      shareText: shareText,
      story: story,
    ),
  );
}

class _StoryShareSheet extends StatefulWidget {
  final String title;
  final String filePrefix;
  final String shareText;
  final Widget story;

  const _StoryShareSheet({
    required this.title,
    required this.filePrefix,
    required this.shareText,
    required this.story,
  });

  @override
  State<_StoryShareSheet> createState() => _StoryShareSheetState();
}

class _StoryShareSheetState extends State<_StoryShareSheet> {
  // Logical size of the story card; captured at 3x => 1080 x 1920 px.
  static const _storySize = Size(360, 640);

  final _storyKey = GlobalKey();
  bool _busy = false;

  Future<Uint8List> _capture() async {
    final boundary =
        _storyKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  String get _fileName =>
      '${widget.filePrefix}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}';

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) showError(context, 'Gagal memproses gambar');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() => _run(() async {
        final bytes = await _capture();
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$_fileName.png');
        await file.writeAsBytes(bytes);
        if (!mounted) return;
        final box = context.findRenderObject() as RenderBox?;
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: 'image/png')],
            text: widget.shareText,
            sharePositionOrigin:
                box == null ? null : box.localToGlobal(Offset.zero) & box.size,
          ),
        );
      });

  Future<void> _save() => _run(() async {
        if (!await Gal.hasPermission(toAlbum: true) &&
            !await Gal.requestPermission(toAlbum: true)) {
          if (mounted) showWarning(context, 'Izin galeri ditolak');
          return;
        }
        await Gal.putImageBytes(await _capture(),
            album: 'Emas Saham', name: _fileName);
        if (mounted) showSuccess(context, 'Gambar tersimpan di galeri');
      });

  @override
  Widget build(BuildContext context) {
    final c = CorePalette.of(context);
    final maxPreviewHeight = MediaQuery.sizeOf(context).height * 0.55;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: c.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            CommonText(
              text: widget.title,
              color: c.text,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 16),
            // FittedBox only scales the preview; the RepaintBoundary inside
            // keeps its own logical size, so the export is always 1080x1920.
            SizedBox(
              height: maxPreviewHeight,
              child: FittedBox(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: RepaintBoundary(
                    key: _storyKey,
                    child: SizedBox.fromSize(
                      size: _storySize,
                      child: widget.story,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    c: c,
                    icon: Icons.download_rounded,
                    label: 'Simpan Gambar',
                    filled: false,
                    onTap: _busy ? null : _save,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    c: c,
                    icon: Icons.ios_share_rounded,
                    label: 'Bagikan Story',
                    filled: true,
                    onTap: _busy ? null : _share,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CommonText(
              text: 'Pilih WhatsApp (Status) atau Instagram (Stories)',
              color: c.gray,
              fontSize: 11,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final CorePalette c;
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.c,
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : c.primary;
    return Material(
      color: filled ? c.primary : c.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: 20),
              const SizedBox(width: 8),
              CommonText(
                text: label,
                color: fg,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Common layout of an exported story: gradient background, header with
/// [leading] / [title] / [subtitle] / optional [chip], the [child] body and a
/// footer with the app icon, [updatedText] and the Google Play badge.
class StoryFrame extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final String? chip;
  final String updatedText;
  final Widget child;

  const StoryFrame({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    this.chip,
    required this.updatedText,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final c = CorePalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.header, Color.lerp(c.header, Colors.black, 0.45)!],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                leading,
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonText(
                      text: title,
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    CommonText(
                      text: subtitle,
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ],
                ),
                const Spacer(),
                if (chip != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: CommonText(
                      text: chip!,
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 40),
            Expanded(child: child),
            const SizedBox(height: 24),
            Row(
              children: [
                Image.asset(PathAsset.png('rp_gold'), width: 36, height: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CommonText(
                        text: _appName,
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      const SizedBox(height: 2),
                      CommonText(
                        text: updatedText,
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 10,
                      ),
                    ],
                  ),
                ),
                // The badge PNG has built-in transparent padding.
                Image.asset(PathAsset.png('google_play_badge'), height: 48),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Round avatar for the [StoryFrame] header: an icon, or a logo [image].
class StoryAvatar extends StatelessWidget {
  final IconData? icon;
  final String? image;

  const StoryAvatar.icon(IconData this.icon, {super.key}) : image = null;

  const StoryAvatar.image(String this.image, {super.key}) : icon = null;

  @override
  Widget build(BuildContext context) {
    if (image != null) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Image.asset(image!),
        ),
      );
    }
    return CircleAvatar(
      radius: 20,
      backgroundColor: Colors.white.withValues(alpha: 0.15),
      child: Icon(icon, color: Colors.white, size: 22),
    );
  }
}

/// Small rounded label under the headline price (change, buyback, ...).
class StoryPill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;

  const StoryPill({
    super.key,
    required this.text,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
          ],
          CommonText(
            text: text,
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}

/// Card filling the story body; shows as many [rows] as fit under [title].
class StoryPanel extends StatelessWidget {
  final String? title;
  final List<StoryRow> rows;
  final Widget? child;

  const StoryPanel.rows({super.key, required this.title, required this.rows})
      : child = null;

  const StoryPanel.custom({super.key, required Widget this.child})
      : title = null,
        rows = const [];

  static const _rowHeight = 44.0;
  static const _titleHeight = 32.0;

  @override
  Widget build(BuildContext context) {
    final c = CorePalette.of(context);
    return Container(
      width: double.infinity,
      padding: child != null
          ? const EdgeInsets.fromLTRB(12, 20, 12, 12)
          : const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child ??
          LayoutBuilder(
            builder: (context, constraints) {
              final fit = ((constraints.maxHeight - _titleHeight) / _rowHeight)
                  .floor()
                  .clamp(0, rows.length);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: _titleHeight,
                    child: CommonText(
                      text: title!,
                      color: c.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  for (var i = 0; i < fit; i++)
                    SizedBox(
                      height: _rowHeight,
                      child: _buildRow(c, rows[i], showDivider: i != fit - 1),
                    ),
                ],
              );
            },
          ),
    );
  }

  Widget _buildRow(CorePalette c, StoryRow row, {required bool showDivider}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border:
            showDivider ? Border(bottom: BorderSide(color: c.border)) : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  text: row.title,
                  color: c.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  textOverflow: TextOverflow.ellipsis,
                ),
                if (row.subtitle != null)
                  CommonText(text: row.subtitle!, color: c.gray, fontSize: 10),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CommonText(
                text: row.value,
                color: c.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              if (row.caption != null)
                CommonText(text: row.caption!, color: c.gray, fontSize: 10),
            ],
          ),
        ],
      ),
    );
  }
}

class StoryRow {
  final String title;
  final String? subtitle;
  final String value;
  final String? caption;

  const StoryRow({
    required this.title,
    this.subtitle,
    required this.value,
    this.caption,
  });
}

/// Line chart filling a [StoryPanel.custom]; [values] are in time order.
class StoryChart extends StatelessWidget {
  final List<double> values;
  final Color color;

  const StoryChart({super.key, required this.values, required this.color});

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return const SizedBox.shrink();
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < values.length; i++)
                FlSpot(i.toDouble(), values[i]),
            ],
            isCurved: true,
            preventCurveOverShooting: true,
            color: color,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: 0.3),
                  color.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
      ),
      duration: Duration.zero,
    );
  }
}
