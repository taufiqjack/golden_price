import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:golden_price/core/bloc/cubits/currency_cubit/currency_cubit.dart';
import 'package:golden_price/core/bloc/cubits/currency_cubit/currency_state.dart';
import 'package:golden_price/core/constants/color_customs.dart';
import 'package:golden_price/core/extensions/money_extension.dart';
import 'package:golden_price/widgets/common_text.dart';

/// Converts an amount between USD and IDR at the current rate from
/// [CurrencyCubit]. The swap button flips the direction and carries the
/// result over as the new amount.
class CurrencyConverterCard extends StatefulWidget {
  final EdgeInsetsGeometry margin;

  const CurrencyConverterCard({super.key, this.margin = EdgeInsets.zero});

  @override
  State<CurrencyConverterCard> createState() => _CurrencyConverterCardState();
}

class _CurrencyConverterCardState extends State<CurrencyConverterCard> {
  final _controller = TextEditingController(text: '1');
  bool _usdToIdr = true;
  double _turns = 0;

  int get _inputDecimals => _usdToIdr ? 2 : 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Parses Indonesian-formatted input, e.g. `1.250,5` -> 1250.5.
  double _amount() =>
      double.tryParse(
        _controller.text.replaceAll('.', '').replaceAll(',', '.'),
      ) ??
      0;

  double _convert(double amount, double rate) =>
      _usdToIdr ? amount * rate : amount / rate;

  String _formatUsd(double value) => NumberFormat.currency(
        locale: 'id_ID',
        symbol: r'$ ',
        decimalDigits: 2,
      ).format(value);

  void _swap(double rate) {
    final result = _convert(_amount(), rate);
    setState(() {
      _usdToIdr = !_usdToIdr;
      _turns += 0.5;
      _controller.text = _AmountFormatter.format(
        result,
        decimals: _inputDecimals,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = CorePalette.of(context);
    return BlocBuilder<CurrencyCubit, CurrencyState>(
      builder: (context, state) {
        final rate = state.maybeWhen(
          success: (currency) => currency?.usd?.idr,
          orElse: () => null,
        );
        final isLoading = state.maybeWhen(
          initial: () => true,
          orElse: () => false,
        );
        if (rate == null || rate <= 0) {
          // Nothing to convert with: hide on error, keep the space while
          // loading so the layout does not jump.
          return isLoading
              ? Padding(
                  padding: widget.margin,
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: c.skeleton,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                )
              : const SizedBox.shrink();
        }

        final result = _convert(_amount(), rate);
        final from = _usdToIdr ? 'USD' : 'IDR';
        final to = _usdToIdr ? 'IDR' : 'USD';

        return Container(
          width: double.infinity,
          margin: widget.margin,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(16),
            border: c.isDark ? Border.all(color: c.border) : null,
            boxShadow: [
              BoxShadow(
                color: c.shadow.withValues(alpha: 0.04 * (c.isDark ? 3 : 1)),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: c.primary.withValues(alpha: 0.08),
                    child: Icon(Icons.currency_exchange,
                        color: c.primary, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonText(
                          text: 'Konversi Kurs',
                          color: c.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        CommonText(
                          text: '1 USD = ${rate.toRupiah()}',
                          color: c.gray,
                          fontSize: 11,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _buildField(
                          c,
                          code: from,
                          child: TextField(
                            controller: _controller,
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: _usdToIdr,
                            ),
                            inputFormatters: [
                              _AmountFormatter(decimals: _inputDecimals),
                            ],
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(
                              color: c.text,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            cursorColor: c.primary,
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              hintText: '0',
                              hintStyle: TextStyle(color: c.gray),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildField(
                          c,
                          code: to,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: CommonText(
                                text: _usdToIdr
                                    ? result.toRupiah()
                                    : _formatUsd(result),
                                color: c.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    tooltip: 'Tukar arah',
                    onPressed: () => _swap(rate),
                    style: IconButton.styleFrom(
                      backgroundColor: c.primary,
                    ),
                    icon: AnimatedRotation(
                      turns: _turns,
                      duration: const Duration(milliseconds: 250),
                      child: const Icon(
                        Icons.swap_vert,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildField(
    CorePalette c, {
    required String code,
    required Widget child,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: CommonText(
              text: code,
              color: c.primary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          Container(width: 1, height: 20, color: c.border),
          const SizedBox(width: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Keeps the amount in Indonesian format as it is typed: `.` groups
/// thousands and `,` starts up to [decimals] decimal digits.
class _AmountFormatter extends TextInputFormatter {
  final int decimals;

  const _AmountFormatter({required this.decimals});

  static String format(double value, {required int decimals}) {
    final text = NumberFormat.decimalPatternDigits(
      locale: 'id_ID',
      decimalDigits: decimals,
    ).format(value);
    // Drop a trailing ",00" so the field stays clean.
    return decimals > 0 ? text.replaceFirst(RegExp(r',0+$'), '') : text;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.replaceAll('.', '');
    if (raw.isEmpty) return newValue.copyWith(text: '');

    final pattern = decimals > 0
        ? RegExp('^\\d{0,12}(,\\d{0,$decimals})?\$')
        : RegExp(r'^\d{0,15}$');
    if (!pattern.hasMatch(raw)) return oldValue;

    final parts = raw.split(',');
    final whole = parts.first.isEmpty ? '0' : parts.first;
    final grouped = NumberFormat.decimalPattern('id_ID')
        .format(int.parse(whole));
    final text = parts.length > 1 ? '$grouped,${parts[1]}' : grouped;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
