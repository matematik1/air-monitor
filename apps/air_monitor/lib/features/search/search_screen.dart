import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:air_monitor_data/air_monitor_data.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';
import '../../ui/widgets.dart';
import '../watches/watch_detail_screen.dart';
import 'results_view.dart';
import 'search_form.dart';

/// Creates a watch and tells the user what happened.
Future<void> createWatch(BuildContext context, SearchCriteria criteria) async {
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
                          children: [ResultsView(criteria: c, onWatch: (criteria) => createWatch(context, criteria))],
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
                      children: [ResultsView(criteria: criteria, onWatch: (c) => createWatch(context, c))],
                    ),
            ),
          ],
        );
      },
    );
  }
}
