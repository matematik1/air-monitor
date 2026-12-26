import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:air_monitor_services/air_monitor_services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';
import '../../ui/widgets.dart';
import '../watches/watch_detail_screen.dart';
import 'results_view.dart';
import 'search_form.dart';

/// Creates a watch and tells the user what happened.
///
/// With [fare] the watch follows exactly that flight on its dates; without,
/// the cheapest one for the whole search.
Future<void> createWatch(BuildContext context, SearchCriteria search, [FoundFare? fare]) async {
  final flight = fare == null ? null : FlightChoice.of(fare.offer);
  final criteria = fare == null || flight == null ? search : _exactly(search, fare);
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final app = AppScope.read(context);
  final services = app.services;
  final result = await services.watches.create(
    profileId: app.profile.id,
    criteria: criteria,
    rule: AlertRule(),
    today: services.today,
    flight: flight,
  );
  switch (result) {
    case WatchCreated(:final watch):
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.watchCreated(Formats(l10n).route(services.airports, criteria)))),
      );
      await navigator.push(
        MaterialPageRoute<void>(builder: (_) => WatchDetailScreen(watchId: watch.id, checkOnOpen: true)),
      );
    case WatchCriteriaInvalid(:final issues):
      messenger.showSnackBar(SnackBar(content: Text(SearchDraft.issueText(l10n, issues.first))));
    case WatchRefused():
      messenger.showSnackBar(SnackBar(content: Text(l10n.watchLimitReached)));
  }
}

/// The same search narrowed to the dates and airports of [fare], so that its
/// flight cannot be confused with one of another day.
SearchCriteria _exactly(SearchCriteria search, FoundFare fare) {
  final leg = fare.offer.itinerary.outbound;
  final back = fare.query.dates.inbound;
  return SearchCriteria(
    origin: PlaceCode.airport(leg.origin),
    destination: PlaceCode.airport(leg.destination),
    tripType: search.tripType,
    outbound: DateWindow(fare.query.dates.outbound),
    inbound: back == null ? null : DateWindow(back),
    passengers: search.passengers,
    cabin: search.cabin,
    market: search.market,
    displayCurrency: search.displayCurrency,
  );
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _draft = SearchDraft();
  SearchCriteria? _criteria;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 860;
        final form = SearchForm(
          draft: _draft,
          onWatch: (c) => createWatch(context, c),
          onSearch: (c) {
            if (wide) {
              setState(() => _criteria = c);
            } else {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    appBar: AppBar(title: Text(l10n.navSearch)),
                    extendBodyBehindAppBar: true,
                    body: SkyBackdrop(
                      child: SafeArea(
                        child: PageBody(
                          children: [ResultsView(criteria: c, onWatch: (c, fare) => createWatch(context, c, fare))],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
          },
        );
        if (!wide) {
          return PageBody(maxWidth: 520, children: [PageTitle(l10n.searchEmptyTitle), form]);
        }
        final criteria = _criteria;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 400,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [PageTitle(l10n.searchEmptyTitle), form],
                ),
              ),
            ),
            VerticalDivider(width: 1, color: context.colors.outlineVariant),
            Expanded(
              child: criteria == null
                  ? EmptyState(icon: Icons.flight_takeoff, title: l10n.welcomeTitle, body: l10n.searchEmptyBody)
                  : PageBody(
                      children: [ResultsView(criteria: criteria, onWatch: (c, fare) => createWatch(context, c, fare))],
                    ),
            ),
          ],
        );
      },
    );
  }
}
