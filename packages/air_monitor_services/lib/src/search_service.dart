import 'dart:async';

import 'package:air_monitor_core/air_monitor_core.dart';

/// One offer together with the question it answers.
final class FoundFare {
  const FoundFare(this.query, this.offer);

  final ProviderQuery query;
  final FareOffer offer;
}

/// State of a running or finished search.
final class SearchProgress {
  const SearchProgress({required this.completed, required this.total, required this.fares, required this.errors});

  final int completed;
  final int total;

  /// Cheapest first.
  final List<FoundFare> fares;

  /// Distinct problems per provider; results may still be partial.
  final Map<String, ProviderError> errors;

  bool get isDone => completed >= total;
}

/// Expands flexible dates and asks every eligible provider, with bounded
/// parallelism. Used by the search screen and by the monitor.
final class SearchService {
  SearchService(this.registry, {this.parallel = 4, DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final ProviderRegistry registry;
  final int parallel;
  final DateTime Function() _clock;
  static int _sequence = 0;

  Stream<SearchProgress> search(SearchCriteria criteria, List<DateCombination> dates) {
    final jobs = [
      for (final provider in registry.eligibleFor(criteria))
        for (final combination in dates) (provider, combination),
    ];
    final fares = <FoundFare>[];
    final errors = <String, ProviderError>{};
    var completed = 0;
    var next = 0;
    var cancelled = false;
    late final StreamController<SearchProgress> controller;

    void emit() {
      if (cancelled) return;
      fares.sort(_byPrice);
      controller.add(
        SearchProgress(
          completed: completed,
          total: jobs.length,
          fares: List.unmodifiable(fares),
          errors: Map.unmodifiable(errors),
        ),
      );
    }

    Future<void> worker() async {
      while (next < jobs.length && !cancelled) {
        final (provider, combination) = jobs[next++];
        final query = ProviderQuery(criteria: criteria, dates: combination, requestId: 's${++_sequence}');
        final outcome = await registry.search(provider, query, now: _clock());
        completed++;
        switch (outcome) {
          case SearchSuccess(:final batch):
            fares.addAll(batch.offers.map((o) => FoundFare(query, o)));
            // Everything refused, e.g. because the device clock is slow, is
            // not the same as "nothing found".
            if (batch.offers.isEmpty && batch.rejectedOfferCount > 0) {
              errors[batch.providerId] = const ProviderError(ProviderErrorCode.responseRejected);
            }
          case SearchFailure(:final providerId, :final error):
            errors[providerId] = error;
        }
        emit();
      }
    }

    controller = StreamController<SearchProgress>(
      onListen: () async {
        emit();
        await Future.wait([for (var i = 0; i < parallel; i++) worker()]);
        if (!cancelled) await controller.close();
      },
      onCancel: () => cancelled = true,
    );
    return controller.stream;
  }

  /// Offers of one search share the quote currency per provider; across
  /// currencies the order falls back to the provider name for stability.
  static int _byPrice(FoundFare a, FoundFare b) {
    final x = a.offer.price.total;
    final y = b.offer.price.total;
    if (x.currency != y.currency) return x.currency.code.compareTo(y.currency.code);
    return x.compareTo(y);
  }
}
