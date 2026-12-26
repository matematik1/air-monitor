import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';

/// Lets the user find an airport by city, country or code.
Future<Airport?> pickAirport(BuildContext context, {required String title}) => showDialog<Airport>(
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
  List<Airport> _found = const [];

  static const _popular = ['KRK', 'WAW', 'RZE', 'KTW', 'BUD', 'PRG', 'VIE', 'BER', 'LTN', 'BCN', 'FCO', 'AYT'];

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _search(String text) => setState(() => _found = context.services.airports.search(text, limit: 30));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final directory = context.services.airports;
    final locale = context.app.profile.locale;
    final empty = _input.text.trim().isEmpty;
    final items = empty ? [for (final code in _popular) ?directory.byCode(code)] : _found;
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
                          final a = items[i];
                          return ListTile(
                            leading: SizedBox(
                              width: 46,
                              child: Text(
                                a.iata,
                                style: context.text.titleMedium?.copyWith(
                                  color: context.colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text('${a.city(locale)}, ${directory.countryName(a.countryCode, locale)}'),
                            subtitle: Text(a.countryCode == 'UA' ? l10n.noFlightsUkraine : a.nameEn),
                            onTap: () => Navigator.pop(context, a),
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
