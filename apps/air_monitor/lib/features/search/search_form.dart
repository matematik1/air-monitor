import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/format.dart';
import '../../ui/widgets.dart';
import 'passenger_picker.dart';
import 'place_picker.dart';

/// Editable search state, kept while the user switches tabs.
final class SearchDraft {
  PlaceOption? from;
  PlaceOption? to;
  TripType tripType = TripType.oneWay;
  TravelDate? outbound;
  TravelDate? inbound;
  int outboundFlex = 0;
  int inboundFlex = 0;
  Passengers passengers = Passengers(adults: 1);
  CabinClass cabin = CabinClass.economy;

  bool get isRoundTrip => tripType == TripType.roundTrip;

  /// Problems to show next to the button, or valid criteria.
  (SearchCriteria?, String?) build({
    required AppLocalizations l10n,
    required MarketCode market,
    required DisplayCurrency currency,
    required TravelDate today,
  }) {
    final origin = from;
    final destination = to;
    final out = outbound;
    if (origin == null || destination == null) return (null, l10n.issueChoosePlaces);
    if (out == null) return (null, l10n.issueChooseDate);
    if (isRoundTrip && inbound == null) return (null, l10n.issueReturnMissing);
    final criteria = SearchCriteria(
      origin: origin.place,
      destination: destination.place,
      tripType: tripType,
      outbound: DateWindow(out, flexDays: outboundFlex),
      inbound: isRoundTrip ? DateWindow(inbound!, flexDays: inboundFlex) : null,
      passengers: passengers,
      cabin: cabin,
      market: market,
      displayCurrency: currency,
    );
    final issues = const CriteriaValidator().validate(criteria, today: today);
    if (issues.isEmpty) return (criteria, null);
    return (null, issueText(l10n, issues.first));
  }

  static String issueText(AppLocalizations l10n, CriteriaIssue issue) => switch (issue) {
    CriteriaIssue.sameOriginAndDestination => l10n.issueSamePlace,
    CriteriaIssue.departureInPast => l10n.issuePast,
    CriteriaIssue.departureTooFarAhead || CriteriaIssue.returnTooFarAhead => l10n.issueTooFar,
    CriteriaIssue.returnMissing => l10n.issueReturnMissing,
    CriteriaIssue.noValidDateCombination || CriteriaIssue.returnNotAllowedForOneWay => l10n.issueReturnBefore,
    CriteriaIssue.tooManyDateCombinations ||
    CriteriaIssue.flexWindowTooWide ||
    CriteriaIssue.negativeFlexDays => l10n.issueTooManyDates,
    CriteriaIssue.noAdults ||
    CriteriaIssue.tooManyPassengers ||
    CriteriaIssue.childAgeOutOfRange ||
    CriteriaIssue.moreInfantsThanAdults => l10n.issuePassengers,
  };
}

class SearchForm extends StatefulWidget {
  const SearchForm({super.key, required this.draft, required this.onSearch, required this.onWatch, this.busy = false});

  final SearchDraft draft;
  final ValueChanged<SearchCriteria> onSearch;
  final ValueChanged<SearchCriteria> onWatch;
  final bool busy;

  @override
  State<SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<SearchForm> {
  String? _problem;

  SearchDraft get _d => widget.draft;

  void _change(VoidCallback change) => setState(() {
    change();
    _problem = null;
  });

  void _submit(ValueChanged<SearchCriteria> action) {
    final app = context.app;
    final (criteria, problem) = _d.build(
      l10n: context.l10n,
      market: app.profile.market,
      currency: app.profile.displayCurrency,
      today: context.services.today,
    );
    setState(() => _problem = problem);
    if (criteria != null) action(criteria);
  }

  Future<void> _pickPlace({required bool origin}) async {
    final l10n = context.l10n;
    final picked = await pickPlace(context, title: origin ? l10n.from : l10n.to);
    if (picked == null || !mounted) return;
    _change(() => origin ? _d.from = picked : _d.to = picked);
  }

  Future<void> _pickDate({required bool outbound}) async {
    final today = context.services.today;
    DateTime at(TravelDate d) => DateTime(d.year, d.month, d.day);
    final first = outbound ? today : (_d.outbound ?? today);
    final last = today.addDays(365);
    var initial = (outbound ? _d.outbound : _d.inbound) ?? (outbound ? today.addDays(14) : first.addDays(7));
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: at(initial),
      firstDate: at(first),
      lastDate: at(last),
      helpText: outbound ? context.l10n.departDate : context.l10n.returnDate,
    );
    if (picked == null || !mounted) return;
    final date = TravelDate.fromDateTime(picked);
    _change(() {
      if (outbound) {
        _d.outbound = date;
        final back = _d.inbound;
        if (back != null && back.isBefore(date)) _d.inbound = null;
      } else {
        _d.inbound = date;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = Formats(l10n);
    final locale = context.app.profile.locale;
    final flexOptions = _d.isRoundTrip ? const [0, 1, 2] : const [0, 1, 2, 3, 6];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<TripType>(
          segments: [
            ButtonSegment(value: TripType.oneWay, label: Text(l10n.oneWay)),
            ButtonSegment(value: TripType.roundTrip, label: Text(l10n.roundTrip)),
          ],
          selected: {_d.tripType},
          showSelectedIcon: false,
          onSelectionChanged: (s) => _change(() {
            _d.tripType = s.first;
            if (_d.isRoundTrip && _d.outboundFlex > 2) _d.outboundFlex = 2;
          }),
        ),
        const SizedBox(height: 14),
        Stack(
          alignment: Alignment.centerRight,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Field(
                  key: const Key('from'),
                  icon: Icons.flight_takeoff,
                  label: l10n.from,
                  value: _d.from == null ? null : '${_d.from!.airport.city(locale)} (${_d.from!.code})',
                  placeholder: l10n.choosePlace,
                  onTap: () => _pickPlace(origin: true),
                ),
                const SizedBox(height: 8),
                _Field(
                  key: const Key('to'),
                  icon: Icons.flight_land,
                  label: l10n.to,
                  value: _d.to == null ? null : '${_d.to!.airport.city(locale)} (${_d.to!.code})',
                  placeholder: l10n.choosePlace,
                  onTap: () => _pickPlace(origin: false),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: IconButton.filledTonal(
                onPressed: () => _change(() {
                  final previous = _d.from;
                  _d.from = _d.to;
                  _d.to = previous;
                }),
                icon: const Icon(Icons.swap_vert),
                tooltip: l10n.swapPlaces,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _Field(
                key: const Key('depart'),
                icon: Icons.calendar_today_outlined,
                label: l10n.departDate,
                value: _d.outbound == null ? null : formats.weekday(_d.outbound!),
                placeholder: l10n.chooseDate,
                onTap: () => _pickDate(outbound: true),
              ),
            ),
            if (_d.isRoundTrip) ...[
              const SizedBox(width: 8),
              Expanded(
                child: _Field(
                  key: const Key('return'),
                  label: l10n.returnDate,
                  value: _d.inbound == null ? null : formats.weekday(_d.inbound!),
                  placeholder: l10n.chooseDate,
                  onTap: () => _pickDate(outbound: false),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Text(l10n.flexibility, style: context.text.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final days in flexOptions)
              ChoiceChip(
                label: Text(days == 0 ? l10n.flexExact : l10n.flexDays(days)),
                selected: _d.outboundFlex == days,
                onSelected: (_) => _change(() {
                  _d.outboundFlex = days;
                  _d.inboundFlex = _d.isRoundTrip ? days : 0;
                }),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _Field(
                key: const Key('passengers'),
                icon: Icons.group_outlined,
                label: l10n.passengers,
                value: l10n.passengerCount(_d.passengers.total),
                placeholder: '',
                onTap: () async {
                  final picked = await pickPassengers(context, _d.passengers);
                  if (picked != null && mounted) _change(() => _d.passengers = picked);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<CabinClass>(
                initialValue: _d.cabin,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.cabin),
                items: [
                  for (final cabin in CabinClass.values)
                    DropdownMenuItem(
                      value: cabin,
                      child: Text(formats.cabin(cabin), overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (cabin) => _change(() => _d.cabin = cabin ?? _d.cabin),
              ),
            ),
          ],
        ),
        if (_problem case final problem?) ...[const SizedBox(height: 14), Notice(problem, tone: NoticeTone.warning)],
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('search'),
          onPressed: widget.busy ? null : () => _submit(widget.onSearch),
          icon: const Icon(Icons.search),
          label: Text(l10n.searchAction),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('watch'),
          onPressed: () => _submit(widget.onWatch),
          icon: const Icon(Icons.notifications_active_outlined),
          label: Text(l10n.watchAction),
        ),
      ],
    );
  }
}

/// Button that looks like a filled text field.
class _Field extends StatelessWidget {
  const _Field({
    super.key,
    this.icon,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  final IconData? icon;
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: '$label: ${value ?? placeholder}',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: c.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                if (icon != null) ...[Icon(icon, size: 20, color: c.primary), const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: context.text.labelMedium?.copyWith(color: c.onSurfaceVariant)),
                      const SizedBox(height: 2),
                      Text(
                        value ?? placeholder,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium?.copyWith(
                          color: value == null ? c.onSurfaceVariant : c.onSurface,
                          fontWeight: value == null ? FontWeight.w400 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
