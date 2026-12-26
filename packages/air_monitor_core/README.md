# air_monitor_core

Чистий Dart-пакет доменного ядра Air Monitor (PLAN 3.1). Без Flutter, мережі, БД і секретів; від нього залежатимуть Flutter UI, SQLite repositories, Supabase sync і конкретні provider adapters.

| Модуль | Що містить |
|---|---|
| `src/money` | `Currency` (явна таблиця ISO 4217 + exponent), `DisplayCurrency` (UAH/EUR/USD), `Money` у minor units без `double` |
| `src/search` | `PlaceCode` (IATA airport/city), `MarketCode`, `TravelDate`, `Passengers` (лише вік дітей), `SearchCriteria`, `DateWindow`, `CriteriaValidator` + `SearchLimits` |
| `src/money` (курси) | `Rational`, `ExchangeRateSnapshot`, `NbuRatesParser` |
| `src/alerts` | `AlertRule`, `AlertEvaluator` (падіння, urgent, альтернативна дата, cooldown, денний ліміт) |
| `src/history` | `RetentionPolicy` (15 днів, ≤3 pin) |
| `demo.dart` | `FakeProvider` — лише dev/demo, окремий import |
| `src/provider` | `FlightSearchProvider`, `ProviderDescriptor` + `AccessVerification`, `FareOffer`/`Itinerary`/`FarePrice`, `SellerLink` (HTTPS + allowlist), `FreshnessPolicy`, `ProviderError`, `ProviderRegistry`, `ComparabilityKey` |

Тести лежать у `test/`; запускати командою `dart test` у цій папці, коли власник попросить перевірку.
