import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';

Future<Passengers?> pickPassengers(BuildContext context, Passengers initial) => showDialog<Passengers>(
  context: context,
  builder: (context) => _PassengerPicker(initial: initial),
);

class _PassengerPicker extends StatefulWidget {
  const _PassengerPicker({required this.initial});

  final Passengers initial;

  @override
  State<_PassengerPicker> createState() => _PassengerPickerState();
}

class _PassengerPickerState extends State<_PassengerPicker> {
  late int _adults = widget.initial.adults;
  late final List<int> _ages = [...widget.initial.childAges];
  static const int _max = 5;

  int get _total => _adults + _ages.length;
  bool get _tooManyInfants => _ages.where((a) => a < Passengers.infantAgeLimit).length > _adults;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.passengers),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Counter(
                label: l10n.adults,
                hint: l10n.adultsHint,
                value: _adults,
                onMinus: _adults > 1 ? () => setState(() => _adults--) : null,
                onPlus: _total < _max ? () => setState(() => _adults++) : null,
              ),
              const SizedBox(height: 14),
              _Counter(
                label: l10n.children,
                hint: l10n.childrenHint,
                value: _ages.length,
                onMinus: _ages.isNotEmpty ? () => setState(_ages.removeLast) : null,
                onPlus: _total < _max ? () => setState(() => _ages.add(7)) : null,
              ),
              for (var i = 0; i < _ages.length; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: DropdownButtonFormField<int>(
                    initialValue: _ages[i],
                    decoration: InputDecoration(labelText: l10n.childAge(i + 1)),
                    items: [
                      for (var age = 0; age <= 17; age++) DropdownMenuItem(value: age, child: Text(l10n.ageYears(age))),
                    ],
                    onChanged: (age) => setState(() => _ages[i] = age ?? _ages[i]),
                  ),
                ),
              if (_tooManyInfants)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(l10n.issuePassengers, style: TextStyle(color: context.colors.error)),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: _tooManyInfants
              ? null
              : () => Navigator.pop(context, Passengers(adults: _adults, childAges: _ages)),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.label, required this.hint, required this.value, this.onMinus, this.onPlus});

  final String label;
  final String hint;
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.text.titleMedium),
            Text(hint, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
          ],
        ),
      ),
      IconButton.outlined(onPressed: onMinus, icon: const Icon(Icons.remove), tooltip: '$label −1'),
      SizedBox(
        width: 44,
        child: Text('$value', textAlign: TextAlign.center, style: context.text.titleLarge),
      ),
      IconButton.outlined(onPressed: onPlus, icon: const Icon(Icons.add), tooltip: '$label +1'),
    ],
  );
}
