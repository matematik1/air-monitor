import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/money_input.dart';
import '../../ui/widgets.dart';

/// Alert settings of one watch, saved as soon as they change.
class RuleEditor extends StatefulWidget {
  const RuleEditor({super.key, required this.watch});

  final StoredWatch watch;

  @override
  State<RuleEditor> createState() => _RuleEditorState();
}

class _RuleEditorState extends State<RuleEditor> {
  late final _max = TextEditingController(
    text: widget.watch.rule.urgentMaxTotal == null ? '' : typedAmount(widget.watch.rule.urgentMaxTotal!),
  );
  final _focus = FocusNode();
  bool _invalid = false;

  Currency get _currency => widget.watch.criteria.displayCurrency.currency;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _saveMax();
    });
  }

  @override
  void dispose() {
    _max.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save({Money? max, bool clearMax = false, int? drop, int? alternative}) {
    final rule = widget.watch.rule;
    return context.services.watches.updateRule(
      profileId: widget.watch.profileId,
      watchId: widget.watch.id,
      rule: AlertRule(
        urgentMaxTotal: clearMax ? null : max ?? rule.urgentMaxTotal,
        dropThresholdBasisPoints: drop ?? rule.dropThresholdBasisPoints,
        alternativeDateDays: alternative ?? rule.alternativeDateDays,
        dropCooldown: rule.dropCooldown,
        maxAlertsPer24h: rule.maxAlertsPer24h,
      ),
    );
  }

  Future<void> _saveMax() async {
    if (!mounted) return;
    final text = _max.text.trim();
    final amount = text.isEmpty ? null : parseTypedAmount(text, _currency);
    setState(() => _invalid = text.isNotEmpty && amount == null);
    if (_invalid || amount == widget.watch.rule.urgentMaxTotal) return;
    await _save(max: amount, clearMax: amount == null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rule = widget.watch.rule;
    final drop = rule.dropThresholdBasisPoints;
    return SectionCard(
      title: l10n.watchSettings,
      children: [
        TextField(
          key: const Key('max-price'),
          controller: _max,
          focusNode: _focus,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onSubmitted: (_) => _saveMax(),
          decoration: InputDecoration(
            labelText: l10n.maxPrice,
            helperText: l10n.maxPriceHint,
            helperMaxLines: 2,
            errorText: _invalid ? l10n.maxPriceInvalid : null,
            suffixText: _currency.code,
          ),
        ),
        const SizedBox(height: 18),
        Text(l10n.dropThreshold, style: context.text.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final bp in {200, 400, 1000, 2000, drop}.toList()..sort())
              ChoiceChip(
                label: Text(l10n.percent('${bp % 100 == 0 ? bp ~/ 100 : bp / 100}')),
                selected: drop == bp,
                onSelected: (_) => _save(drop: bp),
              ),
          ],
        ),
        if (widget.watch.criteria.tripType == TripType.roundTrip && widget.watch.flight == null) ...[
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.alternativeDates),
            subtitle: Text(l10n.alternativeDatesHint),
            value: rule.alternativeDateDays > 0,
            onChanged: (on) => _save(alternative: on ? 1 : 0),
          ),
        ],
      ],
    );
  }
}
