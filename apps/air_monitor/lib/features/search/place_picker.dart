import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';

/// Lets the user find a city or an airport by name, country or code.
Future<PlaceOption?> pickPlace(BuildContext context, {required String title}) => showDialog<PlaceOption>(
  context: context,
  builder: (context) => _PlacePicker(title: title),
);

class _PlacePicker extends StatefulWidget {
  const _PlacePicker({required this.title});

  final String title;

  @override
  State<_PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<_PlacePicker> {
  final _input = TextEditingController();
  List<PlaceOption> _found = const [];

  static final _popular = [
    PlaceCode.airport('KRK'),
    PlaceCode.city('WAW'),
    for (final code in ['RZE', 'KTW', 'RMO', 'BUD', 'PRG', 'VIE', 'BER']) PlaceCode.airport(code),
    PlaceCode.city('LON'),
    PlaceCode.airport('BCN'),
    PlaceCode.city('ROM'),
    PlaceCode.airport('AYT'),
  ];

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _search(String text) => setState(() => _found = context.services.airports.searchPlaces(text, limit: 30));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final directory = context.services.airports;
    final locale = context.app.profile.locale;
    final empty = _input.text.trim().isEmpty;
    final items = empty ? [for (final code in _popular) ?directory.optionFor(code)] : _found;
    final size = MediaQuery.sizeOf(context);

    return Dialog(
      insetPadding: size.width < 600 ? EdgeInsets.zero : null,
      shape: size.width < 600 ? const RoundedRectangleBorder() : null,
      child: SafeArea(
        child: SizedBox(
          width: 520,
          height: size.width < 600 ? size.height : 560,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 8, 8),
                child: Row(
                  children: [
                    Expanded(child: Text(widget.title, style: context.text.titleLarge)),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      tooltip: l10n.close,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  key: const Key('place-input'),
                  controller: _input,
                  autofocus: true,
                  onChanged: _search,
                  onSubmitted: (_) {
                    if (items.isNotEmpty && !empty) Navigator.pop(context, items.first);
                  },
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.searchPlaceHint),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(l10n.noPlacesFound, textAlign: TextAlign.center),
                      )
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final option = items[i];
                          final a = option.airport;
                          return ListTile(
                            leading: SizedBox(
                              width: 46,
                              child: Text(
                                option.code,
                                style: context.text.titleMedium?.copyWith(
                                  color: context.colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text('${a.city(locale)}, ${directory.countryName(a.countryCode, locale)}'),
                            subtitle: Text(switch (option.area) {
                              final area? => l10n.allAirports(area.airports.join(', ')),
                              null => a.countryCode == 'UA' ? l10n.noFlightsUkraine : a.nameEn,
                            }),
                            onTap: () => Navigator.pop(context, option),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
