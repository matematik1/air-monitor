import 'search_criteria.dart';
import 'travel_date.dart';

/// Configurable MVP limits (ARCHITECTURE_BF_v1.md §8, PLAN 0.6).
final class SearchLimits {
  const SearchLimits({
    this.maxPassengers = 5,
    this.maxWindowDays = 14,
    this.maxDateCombinations = 31,
    this.maxDaysAhead = 365,
    this.defaultFlexDays = 3,
    this.roundTripAlternativeDays = 1,
  });

  final int maxPassengers;

  /// Longest flexible window, in calendar days, for one direction.
  final int maxWindowDays;

  /// Most date pairs one search/watch may expand into.
  final int maxDateCombinations;

  /// Furthest departure accepted, counted from today.
  final int maxDaysAhead;

  /// Working assumption for a flexible search (±3 days).
  final int defaultFlexDays;

  /// Working assumption for round-trip "cheaper nearby date" hints (±1 day).
  final int roundTripAlternativeDays;

  int get maxFlexDays => (maxWindowDays - 1) ~/ 2;
}

/// Machine-readable validation problem; UI maps each code to a localized,
/// screen-reader-friendly message.
enum CriteriaIssue {
  sameOriginAndDestination,
  departureInPast,
  departureTooFarAhead,
  returnMissing,
  returnNotAllowedForOneWay,
  returnTooFarAhead,
  noValidDateCombination,
  negativeFlexDays,
  flexWindowTooWide,
  tooManyDateCombinations,
  noAdults,
  tooManyPassengers,
  childAgeOutOfRange,
  moreInfantsThanAdults,
}

final class CriteriaValidator {
  const CriteriaValidator([this.limits = const SearchLimits()]);

  final SearchLimits limits;

  /// Returns every problem found; an empty list means the criteria are valid.
  ///
  /// [today] is the user's current calendar date, passed in for determinism.
  List<CriteriaIssue> validate(SearchCriteria criteria, {required TravelDate today}) {
    final issues = <CriteriaIssue>[];

    if (criteria.origin == criteria.destination) {
      issues.add(CriteriaIssue.sameOriginAndDestination);
    }

    _checkPassengers(criteria, issues);

    final outbound = criteria.outbound;
    if (outbound.date.isBefore(today)) {
      issues.add(CriteriaIssue.departureInPast);
    }
    if (today.daysUntil(outbound.date) > limits.maxDaysAhead) {
      issues.add(CriteriaIssue.departureTooFarAhead);
    }
    _checkWindow(outbound, issues);

    final inbound = criteria.inbound;
    switch (criteria.tripType) {
      case TripType.oneWay:
        if (inbound != null) issues.add(CriteriaIssue.returnNotAllowedForOneWay);
      case TripType.roundTrip:
        if (inbound == null) {
          issues.add(CriteriaIssue.returnMissing);
        } else {
          _checkWindow(inbound, issues);
          if (today.daysUntil(inbound.date) > limits.maxDaysAhead) {
            issues.add(CriteriaIssue.returnTooFarAhead);
          }
        }
    }

    // Only expand dates when windows are sane, to keep the work bounded.
    const blocking = {
      CriteriaIssue.negativeFlexDays,
      CriteriaIssue.flexWindowTooWide,
      CriteriaIssue.returnMissing,
      CriteriaIssue.returnNotAllowedForOneWay,
      CriteriaIssue.departureTooFarAhead,
      CriteriaIssue.returnTooFarAhead,
    };
    final windowsSane = !issues.any(blocking.contains);
    if (windowsSane) {
      final combos = criteria.dateCombinations(today: today).length;
      if (combos == 0) {
        issues.add(CriteriaIssue.noValidDateCombination);
      } else if (combos > limits.maxDateCombinations) {
        issues.add(CriteriaIssue.tooManyDateCombinations);
      }
    }

    return issues;
  }

  /// Whether the size of [criteria] is within the limits, whatever the dates
  /// are. For records written elsewhere, which may have been tampered with.
  bool isBounded(SearchCriteria criteria) {
    final issues = <CriteriaIssue>[];
    _checkPassengers(criteria, issues);
    _checkWindow(criteria.outbound, issues);
    final inbound = criteria.inbound;
    if (inbound != null) _checkWindow(inbound, issues);
    return issues.isEmpty && (inbound != null) == (criteria.tripType == TripType.roundTrip);
  }

  void _checkWindow(DateWindow window, List<CriteriaIssue> issues) {
    if (window.flexDays < 0) {
      if (!issues.contains(CriteriaIssue.negativeFlexDays)) {
        issues.add(CriteriaIssue.negativeFlexDays);
      }
    } else if (window.flexDays > limits.maxFlexDays) {
      if (!issues.contains(CriteriaIssue.flexWindowTooWide)) {
        issues.add(CriteriaIssue.flexWindowTooWide);
      }
    }
  }

  void _checkPassengers(SearchCriteria criteria, List<CriteriaIssue> issues) {
    final passengers = criteria.passengers;
    if (passengers.adults < 1) issues.add(CriteriaIssue.noAdults);
    if (passengers.total > limits.maxPassengers) {
      issues.add(CriteriaIssue.tooManyPassengers);
    }
    if (passengers.childAges.any((age) => age < 0 || age > 17)) {
      issues.add(CriteriaIssue.childAgeOutOfRange);
    }
    if (passengers.adults >= 1 && passengers.infants > passengers.adults) {
      issues.add(CriteriaIssue.moreInfantsThanAdults);
    }
  }
}
