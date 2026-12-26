// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProfileKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProfileKind>($ProfilesTable.$converterkind);
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authUserIdMeta = const VerificationMeta(
    'authUserId',
  );
  @override
  late final GeneratedColumn<String> authUserId = GeneratedColumn<String>(
    'auth_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 5,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayCurrencyMeta = const VerificationMeta(
    'displayCurrency',
  );
  @override
  late final GeneratedColumn<String> displayCurrency = GeneratedColumn<String>(
    'display_currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _marketMeta = const VerificationMeta('market');
  @override
  late final GeneratedColumn<String> market = GeneratedColumn<String>(
    'market',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    displayName,
    authUserId,
    locale,
    displayCurrency,
    market,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('auth_user_id')) {
      context.handle(
        _authUserIdMeta,
        authUserId.isAcceptableOrUnknown(
          data['auth_user_id']!,
          _authUserIdMeta,
        ),
      );
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('display_currency')) {
      context.handle(
        _displayCurrencyMeta,
        displayCurrency.isAcceptableOrUnknown(
          data['display_currency']!,
          _displayCurrencyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayCurrencyMeta);
    }
    if (data.containsKey('market')) {
      context.handle(
        _marketMeta,
        market.isAcceptableOrUnknown(data['market']!, _marketMeta),
      );
    } else if (isInserting) {
      context.missing(_marketMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: $ProfilesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      authUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_user_id'],
      ),
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      displayCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_currency'],
      )!,
      market: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}market'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProfileKind, String, String> $converterkind =
      const EnumNameConverter<ProfileKind>(ProfileKind.values);
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final String id;
  final ProfileKind kind;
  final String? displayName;

  /// Supabase Auth user id for account profiles; null for guests.
  final String? authUserId;
  final String locale;
  final String displayCurrency;
  final String market;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ProfileRow({
    required this.id,
    required this.kind,
    this.displayName,
    this.authUserId,
    required this.locale,
    required this.displayCurrency,
    required this.market,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['kind'] = Variable<String>($ProfilesTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || authUserId != null) {
      map['auth_user_id'] = Variable<String>(authUserId);
    }
    map['locale'] = Variable<String>(locale);
    map['display_currency'] = Variable<String>(displayCurrency);
    map['market'] = Variable<String>(market);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      kind: Value(kind),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      authUserId: authUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(authUserId),
      locale: Value(locale),
      displayCurrency: Value(displayCurrency),
      market: Value(market),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<String>(json['id']),
      kind: $ProfilesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      displayName: serializer.fromJson<String?>(json['displayName']),
      authUserId: serializer.fromJson<String?>(json['authUserId']),
      locale: serializer.fromJson<String>(json['locale']),
      displayCurrency: serializer.fromJson<String>(json['displayCurrency']),
      market: serializer.fromJson<String>(json['market']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(
        $ProfilesTable.$converterkind.toJson(kind),
      ),
      'displayName': serializer.toJson<String?>(displayName),
      'authUserId': serializer.toJson<String?>(authUserId),
      'locale': serializer.toJson<String>(locale),
      'displayCurrency': serializer.toJson<String>(displayCurrency),
      'market': serializer.toJson<String>(market),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProfileRow copyWith({
    String? id,
    ProfileKind? kind,
    Value<String?> displayName = const Value.absent(),
    Value<String?> authUserId = const Value.absent(),
    String? locale,
    String? displayCurrency,
    String? market,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ProfileRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    displayName: displayName.present ? displayName.value : this.displayName,
    authUserId: authUserId.present ? authUserId.value : this.authUserId,
    locale: locale ?? this.locale,
    displayCurrency: displayCurrency ?? this.displayCurrency,
    market: market ?? this.market,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      authUserId: data.authUserId.present
          ? data.authUserId.value
          : this.authUserId,
      locale: data.locale.present ? data.locale.value : this.locale,
      displayCurrency: data.displayCurrency.present
          ? data.displayCurrency.value
          : this.displayCurrency,
      market: data.market.present ? data.market.value : this.market,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('displayName: $displayName, ')
          ..write('authUserId: $authUserId, ')
          ..write('locale: $locale, ')
          ..write('displayCurrency: $displayCurrency, ')
          ..write('market: $market, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    displayName,
    authUserId,
    locale,
    displayCurrency,
    market,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.displayName == this.displayName &&
          other.authUserId == this.authUserId &&
          other.locale == this.locale &&
          other.displayCurrency == this.displayCurrency &&
          other.market == this.market &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<String> id;
  final Value<ProfileKind> kind;
  final Value<String?> displayName;
  final Value<String?> authUserId;
  final Value<String> locale;
  final Value<String> displayCurrency;
  final Value<String> market;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.displayName = const Value.absent(),
    this.authUserId = const Value.absent(),
    this.locale = const Value.absent(),
    this.displayCurrency = const Value.absent(),
    this.market = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required ProfileKind kind,
    this.displayName = const Value.absent(),
    this.authUserId = const Value.absent(),
    required String locale,
    required String displayCurrency,
    required String market,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       locale = Value(locale),
       displayCurrency = Value(displayCurrency),
       market = Value(market),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProfileRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? displayName,
    Expression<String>? authUserId,
    Expression<String>? locale,
    Expression<String>? displayCurrency,
    Expression<String>? market,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (displayName != null) 'display_name': displayName,
      if (authUserId != null) 'auth_user_id': authUserId,
      if (locale != null) 'locale': locale,
      if (displayCurrency != null) 'display_currency': displayCurrency,
      if (market != null) 'market': market,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<ProfileKind>? kind,
    Value<String?>? displayName,
    Value<String?>? authUserId,
    Value<String>? locale,
    Value<String>? displayCurrency,
    Value<String>? market,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      displayName: displayName ?? this.displayName,
      authUserId: authUserId ?? this.authUserId,
      locale: locale ?? this.locale,
      displayCurrency: displayCurrency ?? this.displayCurrency,
      market: market ?? this.market,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ProfilesTable.$converterkind.toSql(kind.value),
      );
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (authUserId.present) {
      map['auth_user_id'] = Variable<String>(authUserId.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (displayCurrency.present) {
      map['display_currency'] = Variable<String>(displayCurrency.value);
    }
    if (market.present) {
      map['market'] = Variable<String>(market.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('displayName: $displayName, ')
          ..write('authUserId: $authUserId, ')
          ..write('locale: $locale, ')
          ..write('displayCurrency: $displayCurrency, ')
          ..write('market: $market, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WatchesTable extends Watches with TableInfo<$WatchesTable, WatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<WatchStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WatchStatus>($WatchesTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<PlaceKind, String> originKind =
      GeneratedColumn<String>(
        'origin_kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlaceKind>($WatchesTable.$converteroriginKind);
  static const VerificationMeta _originCodeMeta = const VerificationMeta(
    'originCode',
  );
  @override
  late final GeneratedColumn<String> originCode = GeneratedColumn<String>(
    'origin_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlaceKind, String>
  destinationKind = GeneratedColumn<String>(
    'destination_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<PlaceKind>($WatchesTable.$converterdestinationKind);
  static const VerificationMeta _destinationCodeMeta = const VerificationMeta(
    'destinationCode',
  );
  @override
  late final GeneratedColumn<String> destinationCode = GeneratedColumn<String>(
    'destination_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TripType, String> tripType =
      GeneratedColumn<String>(
        'trip_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TripType>($WatchesTable.$convertertripType);
  static const VerificationMeta _outboundDateMeta = const VerificationMeta(
    'outboundDate',
  );
  @override
  late final GeneratedColumn<String> outboundDate = GeneratedColumn<String>(
    'outbound_date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outboundFlexDaysMeta = const VerificationMeta(
    'outboundFlexDays',
  );
  @override
  late final GeneratedColumn<int> outboundFlexDays = GeneratedColumn<int>(
    'outbound_flex_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inboundDateMeta = const VerificationMeta(
    'inboundDate',
  );
  @override
  late final GeneratedColumn<String> inboundDate = GeneratedColumn<String>(
    'inbound_date',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _inboundFlexDaysMeta = const VerificationMeta(
    'inboundFlexDays',
  );
  @override
  late final GeneratedColumn<int> inboundFlexDays = GeneratedColumn<int>(
    'inbound_flex_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _adultsMeta = const VerificationMeta('adults');
  @override
  late final GeneratedColumn<int> adults = GeneratedColumn<int>(
    'adults',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childAgesMeta = const VerificationMeta(
    'childAges',
  );
  @override
  late final GeneratedColumn<String> childAges = GeneratedColumn<String>(
    'child_ages',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 40),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CabinClass, String> cabin =
      GeneratedColumn<String>(
        'cabin',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CabinClass>($WatchesTable.$convertercabin);
  static const VerificationMeta _marketMeta = const VerificationMeta('market');
  @override
  late final GeneratedColumn<String> market = GeneratedColumn<String>(
    'market',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayCurrencyMeta = const VerificationMeta(
    'displayCurrency',
  );
  @override
  late final GeneratedColumn<String> displayCurrency = GeneratedColumn<String>(
    'display_currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _comparabilitySignatureMeta =
      const VerificationMeta('comparabilitySignature');
  @override
  late final GeneratedColumn<String> comparabilitySignature =
      GeneratedColumn<String>(
        'comparability_signature',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastCheckedAtMeta = const VerificationMeta(
    'lastCheckedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastCheckedAt =
      GeneratedColumn<DateTime>(
        'last_checked_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSuccessAtMeta = const VerificationMeta(
    'lastSuccessAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSuccessAt =
      GeneratedColumn<DateTime>(
        'last_success_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    status,
    originKind,
    originCode,
    destinationKind,
    destinationCode,
    tripType,
    outboundDate,
    outboundFlexDays,
    inboundDate,
    inboundFlexDays,
    adults,
    childAges,
    cabin,
    market,
    displayCurrency,
    comparabilitySignature,
    lastCheckedAt,
    lastSuccessAt,
    lastErrorCode,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watches';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('origin_code')) {
      context.handle(
        _originCodeMeta,
        originCode.isAcceptableOrUnknown(data['origin_code']!, _originCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_originCodeMeta);
    }
    if (data.containsKey('destination_code')) {
      context.handle(
        _destinationCodeMeta,
        destinationCode.isAcceptableOrUnknown(
          data['destination_code']!,
          _destinationCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationCodeMeta);
    }
    if (data.containsKey('outbound_date')) {
      context.handle(
        _outboundDateMeta,
        outboundDate.isAcceptableOrUnknown(
          data['outbound_date']!,
          _outboundDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outboundDateMeta);
    }
    if (data.containsKey('outbound_flex_days')) {
      context.handle(
        _outboundFlexDaysMeta,
        outboundFlexDays.isAcceptableOrUnknown(
          data['outbound_flex_days']!,
          _outboundFlexDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outboundFlexDaysMeta);
    }
    if (data.containsKey('inbound_date')) {
      context.handle(
        _inboundDateMeta,
        inboundDate.isAcceptableOrUnknown(
          data['inbound_date']!,
          _inboundDateMeta,
        ),
      );
    }
    if (data.containsKey('inbound_flex_days')) {
      context.handle(
        _inboundFlexDaysMeta,
        inboundFlexDays.isAcceptableOrUnknown(
          data['inbound_flex_days']!,
          _inboundFlexDaysMeta,
        ),
      );
    }
    if (data.containsKey('adults')) {
      context.handle(
        _adultsMeta,
        adults.isAcceptableOrUnknown(data['adults']!, _adultsMeta),
      );
    } else if (isInserting) {
      context.missing(_adultsMeta);
    }
    if (data.containsKey('child_ages')) {
      context.handle(
        _childAgesMeta,
        childAges.isAcceptableOrUnknown(data['child_ages']!, _childAgesMeta),
      );
    }
    if (data.containsKey('market')) {
      context.handle(
        _marketMeta,
        market.isAcceptableOrUnknown(data['market']!, _marketMeta),
      );
    } else if (isInserting) {
      context.missing(_marketMeta);
    }
    if (data.containsKey('display_currency')) {
      context.handle(
        _displayCurrencyMeta,
        displayCurrency.isAcceptableOrUnknown(
          data['display_currency']!,
          _displayCurrencyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayCurrencyMeta);
    }
    if (data.containsKey('comparability_signature')) {
      context.handle(
        _comparabilitySignatureMeta,
        comparabilitySignature.isAcceptableOrUnknown(
          data['comparability_signature']!,
          _comparabilitySignatureMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_comparabilitySignatureMeta);
    }
    if (data.containsKey('last_checked_at')) {
      context.handle(
        _lastCheckedAtMeta,
        lastCheckedAt.isAcceptableOrUnknown(
          data['last_checked_at']!,
          _lastCheckedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_success_at')) {
      context.handle(
        _lastSuccessAtMeta,
        lastSuccessAt.isAcceptableOrUnknown(
          data['last_success_at']!,
          _lastSuccessAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      status: $WatchesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      originKind: $WatchesTable.$converteroriginKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin_kind'],
        )!,
      ),
      originCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_code'],
      )!,
      destinationKind: $WatchesTable.$converterdestinationKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}destination_kind'],
        )!,
      ),
      destinationCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_code'],
      )!,
      tripType: $WatchesTable.$convertertripType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}trip_type'],
        )!,
      ),
      outboundDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outbound_date'],
      )!,
      outboundFlexDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outbound_flex_days'],
      )!,
      inboundDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inbound_date'],
      ),
      inboundFlexDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}inbound_flex_days'],
      ),
      adults: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}adults'],
      )!,
      childAges: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_ages'],
      )!,
      cabin: $WatchesTable.$convertercabin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cabin'],
        )!,
      ),
      market: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}market'],
      )!,
      displayCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_currency'],
      )!,
      comparabilitySignature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comparability_signature'],
      )!,
      lastCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_checked_at'],
      ),
      lastSuccessAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_success_at'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WatchesTable createAlias(String alias) {
    return $WatchesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<WatchStatus, String, String> $converterstatus =
      const EnumNameConverter<WatchStatus>(WatchStatus.values);
  static JsonTypeConverter2<PlaceKind, String, String> $converteroriginKind =
      const EnumNameConverter<PlaceKind>(PlaceKind.values);
  static JsonTypeConverter2<PlaceKind, String, String>
  $converterdestinationKind = const EnumNameConverter<PlaceKind>(
    PlaceKind.values,
  );
  static JsonTypeConverter2<TripType, String, String> $convertertripType =
      const EnumNameConverter<TripType>(TripType.values);
  static JsonTypeConverter2<CabinClass, String, String> $convertercabin =
      const EnumNameConverter<CabinClass>(CabinClass.values);
}

class WatchRow extends DataClass implements Insertable<WatchRow> {
  final String id;
  final String profileId;
  final WatchStatus status;
  final PlaceKind originKind;
  final String originCode;
  final PlaceKind destinationKind;
  final String destinationCode;
  final TripType tripType;
  final String outboundDate;
  final int outboundFlexDays;
  final String? inboundDate;
  final int? inboundFlexDays;
  final int adults;

  /// Comma-separated child ages on the travel date, e.g. `1,7`; no birth dates.
  final String childAges;
  final CabinClass cabin;
  final String market;
  final String displayCurrency;

  /// `SearchCriteria.comparabilitySignature` at creation time.
  final String comparabilitySignature;
  final DateTime? lastCheckedAt;
  final DateTime? lastSuccessAt;
  final String? lastErrorCode;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WatchRow({
    required this.id,
    required this.profileId,
    required this.status,
    required this.originKind,
    required this.originCode,
    required this.destinationKind,
    required this.destinationCode,
    required this.tripType,
    required this.outboundDate,
    required this.outboundFlexDays,
    this.inboundDate,
    this.inboundFlexDays,
    required this.adults,
    required this.childAges,
    required this.cabin,
    required this.market,
    required this.displayCurrency,
    required this.comparabilitySignature,
    this.lastCheckedAt,
    this.lastSuccessAt,
    this.lastErrorCode,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    {
      map['status'] = Variable<String>(
        $WatchesTable.$converterstatus.toSql(status),
      );
    }
    {
      map['origin_kind'] = Variable<String>(
        $WatchesTable.$converteroriginKind.toSql(originKind),
      );
    }
    map['origin_code'] = Variable<String>(originCode);
    {
      map['destination_kind'] = Variable<String>(
        $WatchesTable.$converterdestinationKind.toSql(destinationKind),
      );
    }
    map['destination_code'] = Variable<String>(destinationCode);
    {
      map['trip_type'] = Variable<String>(
        $WatchesTable.$convertertripType.toSql(tripType),
      );
    }
    map['outbound_date'] = Variable<String>(outboundDate);
    map['outbound_flex_days'] = Variable<int>(outboundFlexDays);
    if (!nullToAbsent || inboundDate != null) {
      map['inbound_date'] = Variable<String>(inboundDate);
    }
    if (!nullToAbsent || inboundFlexDays != null) {
      map['inbound_flex_days'] = Variable<int>(inboundFlexDays);
    }
    map['adults'] = Variable<int>(adults);
    map['child_ages'] = Variable<String>(childAges);
    {
      map['cabin'] = Variable<String>(
        $WatchesTable.$convertercabin.toSql(cabin),
      );
    }
    map['market'] = Variable<String>(market);
    map['display_currency'] = Variable<String>(displayCurrency);
    map['comparability_signature'] = Variable<String>(comparabilitySignature);
    if (!nullToAbsent || lastCheckedAt != null) {
      map['last_checked_at'] = Variable<DateTime>(lastCheckedAt);
    }
    if (!nullToAbsent || lastSuccessAt != null) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WatchesCompanion toCompanion(bool nullToAbsent) {
    return WatchesCompanion(
      id: Value(id),
      profileId: Value(profileId),
      status: Value(status),
      originKind: Value(originKind),
      originCode: Value(originCode),
      destinationKind: Value(destinationKind),
      destinationCode: Value(destinationCode),
      tripType: Value(tripType),
      outboundDate: Value(outboundDate),
      outboundFlexDays: Value(outboundFlexDays),
      inboundDate: inboundDate == null && nullToAbsent
          ? const Value.absent()
          : Value(inboundDate),
      inboundFlexDays: inboundFlexDays == null && nullToAbsent
          ? const Value.absent()
          : Value(inboundFlexDays),
      adults: Value(adults),
      childAges: Value(childAges),
      cabin: Value(cabin),
      market: Value(market),
      displayCurrency: Value(displayCurrency),
      comparabilitySignature: Value(comparabilitySignature),
      lastCheckedAt: lastCheckedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCheckedAt),
      lastSuccessAt: lastSuccessAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessAt),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchRow(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      status: $WatchesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      originKind: $WatchesTable.$converteroriginKind.fromJson(
        serializer.fromJson<String>(json['originKind']),
      ),
      originCode: serializer.fromJson<String>(json['originCode']),
      destinationKind: $WatchesTable.$converterdestinationKind.fromJson(
        serializer.fromJson<String>(json['destinationKind']),
      ),
      destinationCode: serializer.fromJson<String>(json['destinationCode']),
      tripType: $WatchesTable.$convertertripType.fromJson(
        serializer.fromJson<String>(json['tripType']),
      ),
      outboundDate: serializer.fromJson<String>(json['outboundDate']),
      outboundFlexDays: serializer.fromJson<int>(json['outboundFlexDays']),
      inboundDate: serializer.fromJson<String?>(json['inboundDate']),
      inboundFlexDays: serializer.fromJson<int?>(json['inboundFlexDays']),
      adults: serializer.fromJson<int>(json['adults']),
      childAges: serializer.fromJson<String>(json['childAges']),
      cabin: $WatchesTable.$convertercabin.fromJson(
        serializer.fromJson<String>(json['cabin']),
      ),
      market: serializer.fromJson<String>(json['market']),
      displayCurrency: serializer.fromJson<String>(json['displayCurrency']),
      comparabilitySignature: serializer.fromJson<String>(
        json['comparabilitySignature'],
      ),
      lastCheckedAt: serializer.fromJson<DateTime?>(json['lastCheckedAt']),
      lastSuccessAt: serializer.fromJson<DateTime?>(json['lastSuccessAt']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'status': serializer.toJson<String>(
        $WatchesTable.$converterstatus.toJson(status),
      ),
      'originKind': serializer.toJson<String>(
        $WatchesTable.$converteroriginKind.toJson(originKind),
      ),
      'originCode': serializer.toJson<String>(originCode),
      'destinationKind': serializer.toJson<String>(
        $WatchesTable.$converterdestinationKind.toJson(destinationKind),
      ),
      'destinationCode': serializer.toJson<String>(destinationCode),
      'tripType': serializer.toJson<String>(
        $WatchesTable.$convertertripType.toJson(tripType),
      ),
      'outboundDate': serializer.toJson<String>(outboundDate),
      'outboundFlexDays': serializer.toJson<int>(outboundFlexDays),
      'inboundDate': serializer.toJson<String?>(inboundDate),
      'inboundFlexDays': serializer.toJson<int?>(inboundFlexDays),
      'adults': serializer.toJson<int>(adults),
      'childAges': serializer.toJson<String>(childAges),
      'cabin': serializer.toJson<String>(
        $WatchesTable.$convertercabin.toJson(cabin),
      ),
      'market': serializer.toJson<String>(market),
      'displayCurrency': serializer.toJson<String>(displayCurrency),
      'comparabilitySignature': serializer.toJson<String>(
        comparabilitySignature,
      ),
      'lastCheckedAt': serializer.toJson<DateTime?>(lastCheckedAt),
      'lastSuccessAt': serializer.toJson<DateTime?>(lastSuccessAt),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WatchRow copyWith({
    String? id,
    String? profileId,
    WatchStatus? status,
    PlaceKind? originKind,
    String? originCode,
    PlaceKind? destinationKind,
    String? destinationCode,
    TripType? tripType,
    String? outboundDate,
    int? outboundFlexDays,
    Value<String?> inboundDate = const Value.absent(),
    Value<int?> inboundFlexDays = const Value.absent(),
    int? adults,
    String? childAges,
    CabinClass? cabin,
    String? market,
    String? displayCurrency,
    String? comparabilitySignature,
    Value<DateTime?> lastCheckedAt = const Value.absent(),
    Value<DateTime?> lastSuccessAt = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WatchRow(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    status: status ?? this.status,
    originKind: originKind ?? this.originKind,
    originCode: originCode ?? this.originCode,
    destinationKind: destinationKind ?? this.destinationKind,
    destinationCode: destinationCode ?? this.destinationCode,
    tripType: tripType ?? this.tripType,
    outboundDate: outboundDate ?? this.outboundDate,
    outboundFlexDays: outboundFlexDays ?? this.outboundFlexDays,
    inboundDate: inboundDate.present ? inboundDate.value : this.inboundDate,
    inboundFlexDays: inboundFlexDays.present
        ? inboundFlexDays.value
        : this.inboundFlexDays,
    adults: adults ?? this.adults,
    childAges: childAges ?? this.childAges,
    cabin: cabin ?? this.cabin,
    market: market ?? this.market,
    displayCurrency: displayCurrency ?? this.displayCurrency,
    comparabilitySignature:
        comparabilitySignature ?? this.comparabilitySignature,
    lastCheckedAt: lastCheckedAt.present
        ? lastCheckedAt.value
        : this.lastCheckedAt,
    lastSuccessAt: lastSuccessAt.present
        ? lastSuccessAt.value
        : this.lastSuccessAt,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WatchRow copyWithCompanion(WatchesCompanion data) {
    return WatchRow(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      status: data.status.present ? data.status.value : this.status,
      originKind: data.originKind.present
          ? data.originKind.value
          : this.originKind,
      originCode: data.originCode.present
          ? data.originCode.value
          : this.originCode,
      destinationKind: data.destinationKind.present
          ? data.destinationKind.value
          : this.destinationKind,
      destinationCode: data.destinationCode.present
          ? data.destinationCode.value
          : this.destinationCode,
      tripType: data.tripType.present ? data.tripType.value : this.tripType,
      outboundDate: data.outboundDate.present
          ? data.outboundDate.value
          : this.outboundDate,
      outboundFlexDays: data.outboundFlexDays.present
          ? data.outboundFlexDays.value
          : this.outboundFlexDays,
      inboundDate: data.inboundDate.present
          ? data.inboundDate.value
          : this.inboundDate,
      inboundFlexDays: data.inboundFlexDays.present
          ? data.inboundFlexDays.value
          : this.inboundFlexDays,
      adults: data.adults.present ? data.adults.value : this.adults,
      childAges: data.childAges.present ? data.childAges.value : this.childAges,
      cabin: data.cabin.present ? data.cabin.value : this.cabin,
      market: data.market.present ? data.market.value : this.market,
      displayCurrency: data.displayCurrency.present
          ? data.displayCurrency.value
          : this.displayCurrency,
      comparabilitySignature: data.comparabilitySignature.present
          ? data.comparabilitySignature.value
          : this.comparabilitySignature,
      lastCheckedAt: data.lastCheckedAt.present
          ? data.lastCheckedAt.value
          : this.lastCheckedAt,
      lastSuccessAt: data.lastSuccessAt.present
          ? data.lastSuccessAt.value
          : this.lastSuccessAt,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchRow(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('status: $status, ')
          ..write('originKind: $originKind, ')
          ..write('originCode: $originCode, ')
          ..write('destinationKind: $destinationKind, ')
          ..write('destinationCode: $destinationCode, ')
          ..write('tripType: $tripType, ')
          ..write('outboundDate: $outboundDate, ')
          ..write('outboundFlexDays: $outboundFlexDays, ')
          ..write('inboundDate: $inboundDate, ')
          ..write('inboundFlexDays: $inboundFlexDays, ')
          ..write('adults: $adults, ')
          ..write('childAges: $childAges, ')
          ..write('cabin: $cabin, ')
          ..write('market: $market, ')
          ..write('displayCurrency: $displayCurrency, ')
          ..write('comparabilitySignature: $comparabilitySignature, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    profileId,
    status,
    originKind,
    originCode,
    destinationKind,
    destinationCode,
    tripType,
    outboundDate,
    outboundFlexDays,
    inboundDate,
    inboundFlexDays,
    adults,
    childAges,
    cabin,
    market,
    displayCurrency,
    comparabilitySignature,
    lastCheckedAt,
    lastSuccessAt,
    lastErrorCode,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchRow &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.status == this.status &&
          other.originKind == this.originKind &&
          other.originCode == this.originCode &&
          other.destinationKind == this.destinationKind &&
          other.destinationCode == this.destinationCode &&
          other.tripType == this.tripType &&
          other.outboundDate == this.outboundDate &&
          other.outboundFlexDays == this.outboundFlexDays &&
          other.inboundDate == this.inboundDate &&
          other.inboundFlexDays == this.inboundFlexDays &&
          other.adults == this.adults &&
          other.childAges == this.childAges &&
          other.cabin == this.cabin &&
          other.market == this.market &&
          other.displayCurrency == this.displayCurrency &&
          other.comparabilitySignature == this.comparabilitySignature &&
          other.lastCheckedAt == this.lastCheckedAt &&
          other.lastSuccessAt == this.lastSuccessAt &&
          other.lastErrorCode == this.lastErrorCode &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WatchesCompanion extends UpdateCompanion<WatchRow> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<WatchStatus> status;
  final Value<PlaceKind> originKind;
  final Value<String> originCode;
  final Value<PlaceKind> destinationKind;
  final Value<String> destinationCode;
  final Value<TripType> tripType;
  final Value<String> outboundDate;
  final Value<int> outboundFlexDays;
  final Value<String?> inboundDate;
  final Value<int?> inboundFlexDays;
  final Value<int> adults;
  final Value<String> childAges;
  final Value<CabinClass> cabin;
  final Value<String> market;
  final Value<String> displayCurrency;
  final Value<String> comparabilitySignature;
  final Value<DateTime?> lastCheckedAt;
  final Value<DateTime?> lastSuccessAt;
  final Value<String?> lastErrorCode;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WatchesCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.status = const Value.absent(),
    this.originKind = const Value.absent(),
    this.originCode = const Value.absent(),
    this.destinationKind = const Value.absent(),
    this.destinationCode = const Value.absent(),
    this.tripType = const Value.absent(),
    this.outboundDate = const Value.absent(),
    this.outboundFlexDays = const Value.absent(),
    this.inboundDate = const Value.absent(),
    this.inboundFlexDays = const Value.absent(),
    this.adults = const Value.absent(),
    this.childAges = const Value.absent(),
    this.cabin = const Value.absent(),
    this.market = const Value.absent(),
    this.displayCurrency = const Value.absent(),
    this.comparabilitySignature = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.lastSuccessAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchesCompanion.insert({
    required String id,
    required String profileId,
    required WatchStatus status,
    required PlaceKind originKind,
    required String originCode,
    required PlaceKind destinationKind,
    required String destinationCode,
    required TripType tripType,
    required String outboundDate,
    required int outboundFlexDays,
    this.inboundDate = const Value.absent(),
    this.inboundFlexDays = const Value.absent(),
    required int adults,
    this.childAges = const Value.absent(),
    required CabinClass cabin,
    required String market,
    required String displayCurrency,
    required String comparabilitySignature,
    this.lastCheckedAt = const Value.absent(),
    this.lastSuccessAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       status = Value(status),
       originKind = Value(originKind),
       originCode = Value(originCode),
       destinationKind = Value(destinationKind),
       destinationCode = Value(destinationCode),
       tripType = Value(tripType),
       outboundDate = Value(outboundDate),
       outboundFlexDays = Value(outboundFlexDays),
       adults = Value(adults),
       cabin = Value(cabin),
       market = Value(market),
       displayCurrency = Value(displayCurrency),
       comparabilitySignature = Value(comparabilitySignature),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WatchRow> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? status,
    Expression<String>? originKind,
    Expression<String>? originCode,
    Expression<String>? destinationKind,
    Expression<String>? destinationCode,
    Expression<String>? tripType,
    Expression<String>? outboundDate,
    Expression<int>? outboundFlexDays,
    Expression<String>? inboundDate,
    Expression<int>? inboundFlexDays,
    Expression<int>? adults,
    Expression<String>? childAges,
    Expression<String>? cabin,
    Expression<String>? market,
    Expression<String>? displayCurrency,
    Expression<String>? comparabilitySignature,
    Expression<DateTime>? lastCheckedAt,
    Expression<DateTime>? lastSuccessAt,
    Expression<String>? lastErrorCode,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (status != null) 'status': status,
      if (originKind != null) 'origin_kind': originKind,
      if (originCode != null) 'origin_code': originCode,
      if (destinationKind != null) 'destination_kind': destinationKind,
      if (destinationCode != null) 'destination_code': destinationCode,
      if (tripType != null) 'trip_type': tripType,
      if (outboundDate != null) 'outbound_date': outboundDate,
      if (outboundFlexDays != null) 'outbound_flex_days': outboundFlexDays,
      if (inboundDate != null) 'inbound_date': inboundDate,
      if (inboundFlexDays != null) 'inbound_flex_days': inboundFlexDays,
      if (adults != null) 'adults': adults,
      if (childAges != null) 'child_ages': childAges,
      if (cabin != null) 'cabin': cabin,
      if (market != null) 'market': market,
      if (displayCurrency != null) 'display_currency': displayCurrency,
      if (comparabilitySignature != null)
        'comparability_signature': comparabilitySignature,
      if (lastCheckedAt != null) 'last_checked_at': lastCheckedAt,
      if (lastSuccessAt != null) 'last_success_at': lastSuccessAt,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<WatchStatus>? status,
    Value<PlaceKind>? originKind,
    Value<String>? originCode,
    Value<PlaceKind>? destinationKind,
    Value<String>? destinationCode,
    Value<TripType>? tripType,
    Value<String>? outboundDate,
    Value<int>? outboundFlexDays,
    Value<String?>? inboundDate,
    Value<int?>? inboundFlexDays,
    Value<int>? adults,
    Value<String>? childAges,
    Value<CabinClass>? cabin,
    Value<String>? market,
    Value<String>? displayCurrency,
    Value<String>? comparabilitySignature,
    Value<DateTime?>? lastCheckedAt,
    Value<DateTime?>? lastSuccessAt,
    Value<String?>? lastErrorCode,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WatchesCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      status: status ?? this.status,
      originKind: originKind ?? this.originKind,
      originCode: originCode ?? this.originCode,
      destinationKind: destinationKind ?? this.destinationKind,
      destinationCode: destinationCode ?? this.destinationCode,
      tripType: tripType ?? this.tripType,
      outboundDate: outboundDate ?? this.outboundDate,
      outboundFlexDays: outboundFlexDays ?? this.outboundFlexDays,
      inboundDate: inboundDate ?? this.inboundDate,
      inboundFlexDays: inboundFlexDays ?? this.inboundFlexDays,
      adults: adults ?? this.adults,
      childAges: childAges ?? this.childAges,
      cabin: cabin ?? this.cabin,
      market: market ?? this.market,
      displayCurrency: displayCurrency ?? this.displayCurrency,
      comparabilitySignature:
          comparabilitySignature ?? this.comparabilitySignature,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      lastSuccessAt: lastSuccessAt ?? this.lastSuccessAt,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $WatchesTable.$converterstatus.toSql(status.value),
      );
    }
    if (originKind.present) {
      map['origin_kind'] = Variable<String>(
        $WatchesTable.$converteroriginKind.toSql(originKind.value),
      );
    }
    if (originCode.present) {
      map['origin_code'] = Variable<String>(originCode.value);
    }
    if (destinationKind.present) {
      map['destination_kind'] = Variable<String>(
        $WatchesTable.$converterdestinationKind.toSql(destinationKind.value),
      );
    }
    if (destinationCode.present) {
      map['destination_code'] = Variable<String>(destinationCode.value);
    }
    if (tripType.present) {
      map['trip_type'] = Variable<String>(
        $WatchesTable.$convertertripType.toSql(tripType.value),
      );
    }
    if (outboundDate.present) {
      map['outbound_date'] = Variable<String>(outboundDate.value);
    }
    if (outboundFlexDays.present) {
      map['outbound_flex_days'] = Variable<int>(outboundFlexDays.value);
    }
    if (inboundDate.present) {
      map['inbound_date'] = Variable<String>(inboundDate.value);
    }
    if (inboundFlexDays.present) {
      map['inbound_flex_days'] = Variable<int>(inboundFlexDays.value);
    }
    if (adults.present) {
      map['adults'] = Variable<int>(adults.value);
    }
    if (childAges.present) {
      map['child_ages'] = Variable<String>(childAges.value);
    }
    if (cabin.present) {
      map['cabin'] = Variable<String>(
        $WatchesTable.$convertercabin.toSql(cabin.value),
      );
    }
    if (market.present) {
      map['market'] = Variable<String>(market.value);
    }
    if (displayCurrency.present) {
      map['display_currency'] = Variable<String>(displayCurrency.value);
    }
    if (comparabilitySignature.present) {
      map['comparability_signature'] = Variable<String>(
        comparabilitySignature.value,
      );
    }
    if (lastCheckedAt.present) {
      map['last_checked_at'] = Variable<DateTime>(lastCheckedAt.value);
    }
    if (lastSuccessAt.present) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchesCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('status: $status, ')
          ..write('originKind: $originKind, ')
          ..write('originCode: $originCode, ')
          ..write('destinationKind: $destinationKind, ')
          ..write('destinationCode: $destinationCode, ')
          ..write('tripType: $tripType, ')
          ..write('outboundDate: $outboundDate, ')
          ..write('outboundFlexDays: $outboundFlexDays, ')
          ..write('inboundDate: $inboundDate, ')
          ..write('inboundFlexDays: $inboundFlexDays, ')
          ..write('adults: $adults, ')
          ..write('childAges: $childAges, ')
          ..write('cabin: $cabin, ')
          ..write('market: $market, ')
          ..write('displayCurrency: $displayCurrency, ')
          ..write('comparabilitySignature: $comparabilitySignature, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlertRulesTable extends AlertRules
    with TableInfo<$AlertRulesTable, AlertRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _watchIdMeta = const VerificationMeta(
    'watchId',
  );
  @override
  late final GeneratedColumn<String> watchId = GeneratedColumn<String>(
    'watch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES watches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dropThresholdBpMeta = const VerificationMeta(
    'dropThresholdBp',
  );
  @override
  late final GeneratedColumn<int> dropThresholdBp = GeneratedColumn<int>(
    'drop_threshold_bp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(400),
  );
  static const VerificationMeta _urgentMaxMinorMeta = const VerificationMeta(
    'urgentMaxMinor',
  );
  @override
  late final GeneratedColumn<int> urgentMaxMinor = GeneratedColumn<int>(
    'urgent_max_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urgentMaxCurrencyMeta = const VerificationMeta(
    'urgentMaxCurrency',
  );
  @override
  late final GeneratedColumn<String> urgentMaxCurrency =
      GeneratedColumn<String>(
        'urgent_max_currency',
        aliasedName,
        true,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 3,
          maxTextLength: 3,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _alternativeDateDaysMeta =
      const VerificationMeta('alternativeDateDays');
  @override
  late final GeneratedColumn<int> alternativeDateDays = GeneratedColumn<int>(
    'alternative_date_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _dropCooldownMinutesMeta =
      const VerificationMeta('dropCooldownMinutes');
  @override
  late final GeneratedColumn<int> dropCooldownMinutes = GeneratedColumn<int>(
    'drop_cooldown_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(720),
  );
  static const VerificationMeta _maxAlertsPer24hMeta = const VerificationMeta(
    'maxAlertsPer24h',
  );
  @override
  late final GeneratedColumn<int> maxAlertsPer24h = GeneratedColumn<int>(
    'max_alerts_per24h',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    watchId,
    dropThresholdBp,
    urgentMaxMinor,
    urgentMaxCurrency,
    alternativeDateDays,
    dropCooldownMinutes,
    maxAlertsPer24h,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alert_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlertRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('watch_id')) {
      context.handle(
        _watchIdMeta,
        watchId.isAcceptableOrUnknown(data['watch_id']!, _watchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_watchIdMeta);
    }
    if (data.containsKey('drop_threshold_bp')) {
      context.handle(
        _dropThresholdBpMeta,
        dropThresholdBp.isAcceptableOrUnknown(
          data['drop_threshold_bp']!,
          _dropThresholdBpMeta,
        ),
      );
    }
    if (data.containsKey('urgent_max_minor')) {
      context.handle(
        _urgentMaxMinorMeta,
        urgentMaxMinor.isAcceptableOrUnknown(
          data['urgent_max_minor']!,
          _urgentMaxMinorMeta,
        ),
      );
    }
    if (data.containsKey('urgent_max_currency')) {
      context.handle(
        _urgentMaxCurrencyMeta,
        urgentMaxCurrency.isAcceptableOrUnknown(
          data['urgent_max_currency']!,
          _urgentMaxCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('alternative_date_days')) {
      context.handle(
        _alternativeDateDaysMeta,
        alternativeDateDays.isAcceptableOrUnknown(
          data['alternative_date_days']!,
          _alternativeDateDaysMeta,
        ),
      );
    }
    if (data.containsKey('drop_cooldown_minutes')) {
      context.handle(
        _dropCooldownMinutesMeta,
        dropCooldownMinutes.isAcceptableOrUnknown(
          data['drop_cooldown_minutes']!,
          _dropCooldownMinutesMeta,
        ),
      );
    }
    if (data.containsKey('max_alerts_per24h')) {
      context.handle(
        _maxAlertsPer24hMeta,
        maxAlertsPer24h.isAcceptableOrUnknown(
          data['max_alerts_per24h']!,
          _maxAlertsPer24hMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {watchId};
  @override
  AlertRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlertRuleRow(
      watchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watch_id'],
      )!,
      dropThresholdBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drop_threshold_bp'],
      )!,
      urgentMaxMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urgent_max_minor'],
      ),
      urgentMaxCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}urgent_max_currency'],
      ),
      alternativeDateDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alternative_date_days'],
      )!,
      dropCooldownMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}drop_cooldown_minutes'],
      )!,
      maxAlertsPer24h: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_alerts_per24h'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AlertRulesTable createAlias(String alias) {
    return $AlertRulesTable(attachedDatabase, alias);
  }
}

class AlertRuleRow extends DataClass implements Insertable<AlertRuleRow> {
  final String watchId;
  final int dropThresholdBp;
  final int? urgentMaxMinor;
  final String? urgentMaxCurrency;
  final int alternativeDateDays;
  final int dropCooldownMinutes;
  final int maxAlertsPer24h;
  final DateTime updatedAt;
  const AlertRuleRow({
    required this.watchId,
    required this.dropThresholdBp,
    this.urgentMaxMinor,
    this.urgentMaxCurrency,
    required this.alternativeDateDays,
    required this.dropCooldownMinutes,
    required this.maxAlertsPer24h,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['watch_id'] = Variable<String>(watchId);
    map['drop_threshold_bp'] = Variable<int>(dropThresholdBp);
    if (!nullToAbsent || urgentMaxMinor != null) {
      map['urgent_max_minor'] = Variable<int>(urgentMaxMinor);
    }
    if (!nullToAbsent || urgentMaxCurrency != null) {
      map['urgent_max_currency'] = Variable<String>(urgentMaxCurrency);
    }
    map['alternative_date_days'] = Variable<int>(alternativeDateDays);
    map['drop_cooldown_minutes'] = Variable<int>(dropCooldownMinutes);
    map['max_alerts_per24h'] = Variable<int>(maxAlertsPer24h);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AlertRulesCompanion toCompanion(bool nullToAbsent) {
    return AlertRulesCompanion(
      watchId: Value(watchId),
      dropThresholdBp: Value(dropThresholdBp),
      urgentMaxMinor: urgentMaxMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(urgentMaxMinor),
      urgentMaxCurrency: urgentMaxCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(urgentMaxCurrency),
      alternativeDateDays: Value(alternativeDateDays),
      dropCooldownMinutes: Value(dropCooldownMinutes),
      maxAlertsPer24h: Value(maxAlertsPer24h),
      updatedAt: Value(updatedAt),
    );
  }

  factory AlertRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlertRuleRow(
      watchId: serializer.fromJson<String>(json['watchId']),
      dropThresholdBp: serializer.fromJson<int>(json['dropThresholdBp']),
      urgentMaxMinor: serializer.fromJson<int?>(json['urgentMaxMinor']),
      urgentMaxCurrency: serializer.fromJson<String?>(
        json['urgentMaxCurrency'],
      ),
      alternativeDateDays: serializer.fromJson<int>(
        json['alternativeDateDays'],
      ),
      dropCooldownMinutes: serializer.fromJson<int>(
        json['dropCooldownMinutes'],
      ),
      maxAlertsPer24h: serializer.fromJson<int>(json['maxAlertsPer24h']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'watchId': serializer.toJson<String>(watchId),
      'dropThresholdBp': serializer.toJson<int>(dropThresholdBp),
      'urgentMaxMinor': serializer.toJson<int?>(urgentMaxMinor),
      'urgentMaxCurrency': serializer.toJson<String?>(urgentMaxCurrency),
      'alternativeDateDays': serializer.toJson<int>(alternativeDateDays),
      'dropCooldownMinutes': serializer.toJson<int>(dropCooldownMinutes),
      'maxAlertsPer24h': serializer.toJson<int>(maxAlertsPer24h),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AlertRuleRow copyWith({
    String? watchId,
    int? dropThresholdBp,
    Value<int?> urgentMaxMinor = const Value.absent(),
    Value<String?> urgentMaxCurrency = const Value.absent(),
    int? alternativeDateDays,
    int? dropCooldownMinutes,
    int? maxAlertsPer24h,
    DateTime? updatedAt,
  }) => AlertRuleRow(
    watchId: watchId ?? this.watchId,
    dropThresholdBp: dropThresholdBp ?? this.dropThresholdBp,
    urgentMaxMinor: urgentMaxMinor.present
        ? urgentMaxMinor.value
        : this.urgentMaxMinor,
    urgentMaxCurrency: urgentMaxCurrency.present
        ? urgentMaxCurrency.value
        : this.urgentMaxCurrency,
    alternativeDateDays: alternativeDateDays ?? this.alternativeDateDays,
    dropCooldownMinutes: dropCooldownMinutes ?? this.dropCooldownMinutes,
    maxAlertsPer24h: maxAlertsPer24h ?? this.maxAlertsPer24h,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AlertRuleRow copyWithCompanion(AlertRulesCompanion data) {
    return AlertRuleRow(
      watchId: data.watchId.present ? data.watchId.value : this.watchId,
      dropThresholdBp: data.dropThresholdBp.present
          ? data.dropThresholdBp.value
          : this.dropThresholdBp,
      urgentMaxMinor: data.urgentMaxMinor.present
          ? data.urgentMaxMinor.value
          : this.urgentMaxMinor,
      urgentMaxCurrency: data.urgentMaxCurrency.present
          ? data.urgentMaxCurrency.value
          : this.urgentMaxCurrency,
      alternativeDateDays: data.alternativeDateDays.present
          ? data.alternativeDateDays.value
          : this.alternativeDateDays,
      dropCooldownMinutes: data.dropCooldownMinutes.present
          ? data.dropCooldownMinutes.value
          : this.dropCooldownMinutes,
      maxAlertsPer24h: data.maxAlertsPer24h.present
          ? data.maxAlertsPer24h.value
          : this.maxAlertsPer24h,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlertRuleRow(')
          ..write('watchId: $watchId, ')
          ..write('dropThresholdBp: $dropThresholdBp, ')
          ..write('urgentMaxMinor: $urgentMaxMinor, ')
          ..write('urgentMaxCurrency: $urgentMaxCurrency, ')
          ..write('alternativeDateDays: $alternativeDateDays, ')
          ..write('dropCooldownMinutes: $dropCooldownMinutes, ')
          ..write('maxAlertsPer24h: $maxAlertsPer24h, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    watchId,
    dropThresholdBp,
    urgentMaxMinor,
    urgentMaxCurrency,
    alternativeDateDays,
    dropCooldownMinutes,
    maxAlertsPer24h,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlertRuleRow &&
          other.watchId == this.watchId &&
          other.dropThresholdBp == this.dropThresholdBp &&
          other.urgentMaxMinor == this.urgentMaxMinor &&
          other.urgentMaxCurrency == this.urgentMaxCurrency &&
          other.alternativeDateDays == this.alternativeDateDays &&
          other.dropCooldownMinutes == this.dropCooldownMinutes &&
          other.maxAlertsPer24h == this.maxAlertsPer24h &&
          other.updatedAt == this.updatedAt);
}

class AlertRulesCompanion extends UpdateCompanion<AlertRuleRow> {
  final Value<String> watchId;
  final Value<int> dropThresholdBp;
  final Value<int?> urgentMaxMinor;
  final Value<String?> urgentMaxCurrency;
  final Value<int> alternativeDateDays;
  final Value<int> dropCooldownMinutes;
  final Value<int> maxAlertsPer24h;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AlertRulesCompanion({
    this.watchId = const Value.absent(),
    this.dropThresholdBp = const Value.absent(),
    this.urgentMaxMinor = const Value.absent(),
    this.urgentMaxCurrency = const Value.absent(),
    this.alternativeDateDays = const Value.absent(),
    this.dropCooldownMinutes = const Value.absent(),
    this.maxAlertsPer24h = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlertRulesCompanion.insert({
    required String watchId,
    this.dropThresholdBp = const Value.absent(),
    this.urgentMaxMinor = const Value.absent(),
    this.urgentMaxCurrency = const Value.absent(),
    this.alternativeDateDays = const Value.absent(),
    this.dropCooldownMinutes = const Value.absent(),
    this.maxAlertsPer24h = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : watchId = Value(watchId),
       updatedAt = Value(updatedAt);
  static Insertable<AlertRuleRow> custom({
    Expression<String>? watchId,
    Expression<int>? dropThresholdBp,
    Expression<int>? urgentMaxMinor,
    Expression<String>? urgentMaxCurrency,
    Expression<int>? alternativeDateDays,
    Expression<int>? dropCooldownMinutes,
    Expression<int>? maxAlertsPer24h,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (watchId != null) 'watch_id': watchId,
      if (dropThresholdBp != null) 'drop_threshold_bp': dropThresholdBp,
      if (urgentMaxMinor != null) 'urgent_max_minor': urgentMaxMinor,
      if (urgentMaxCurrency != null) 'urgent_max_currency': urgentMaxCurrency,
      if (alternativeDateDays != null)
        'alternative_date_days': alternativeDateDays,
      if (dropCooldownMinutes != null)
        'drop_cooldown_minutes': dropCooldownMinutes,
      if (maxAlertsPer24h != null) 'max_alerts_per24h': maxAlertsPer24h,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlertRulesCompanion copyWith({
    Value<String>? watchId,
    Value<int>? dropThresholdBp,
    Value<int?>? urgentMaxMinor,
    Value<String?>? urgentMaxCurrency,
    Value<int>? alternativeDateDays,
    Value<int>? dropCooldownMinutes,
    Value<int>? maxAlertsPer24h,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AlertRulesCompanion(
      watchId: watchId ?? this.watchId,
      dropThresholdBp: dropThresholdBp ?? this.dropThresholdBp,
      urgentMaxMinor: urgentMaxMinor ?? this.urgentMaxMinor,
      urgentMaxCurrency: urgentMaxCurrency ?? this.urgentMaxCurrency,
      alternativeDateDays: alternativeDateDays ?? this.alternativeDateDays,
      dropCooldownMinutes: dropCooldownMinutes ?? this.dropCooldownMinutes,
      maxAlertsPer24h: maxAlertsPer24h ?? this.maxAlertsPer24h,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (watchId.present) {
      map['watch_id'] = Variable<String>(watchId.value);
    }
    if (dropThresholdBp.present) {
      map['drop_threshold_bp'] = Variable<int>(dropThresholdBp.value);
    }
    if (urgentMaxMinor.present) {
      map['urgent_max_minor'] = Variable<int>(urgentMaxMinor.value);
    }
    if (urgentMaxCurrency.present) {
      map['urgent_max_currency'] = Variable<String>(urgentMaxCurrency.value);
    }
    if (alternativeDateDays.present) {
      map['alternative_date_days'] = Variable<int>(alternativeDateDays.value);
    }
    if (dropCooldownMinutes.present) {
      map['drop_cooldown_minutes'] = Variable<int>(dropCooldownMinutes.value);
    }
    if (maxAlertsPer24h.present) {
      map['max_alerts_per24h'] = Variable<int>(maxAlertsPer24h.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertRulesCompanion(')
          ..write('watchId: $watchId, ')
          ..write('dropThresholdBp: $dropThresholdBp, ')
          ..write('urgentMaxMinor: $urgentMaxMinor, ')
          ..write('urgentMaxCurrency: $urgentMaxCurrency, ')
          ..write('alternativeDateDays: $alternativeDateDays, ')
          ..write('dropCooldownMinutes: $dropCooldownMinutes, ')
          ..write('maxAlertsPer24h: $maxAlertsPer24h, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PriceObservationsTable extends PriceObservations
    with TableInfo<$PriceObservationsTable, ObservationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _watchIdMeta = const VerificationMeta(
    'watchId',
  );
  @override
  late final GeneratedColumn<String> watchId = GeneratedColumn<String>(
    'watch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES watches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProviderDataKind, String>
  dataKind = GeneratedColumn<String>(
    'data_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ProviderDataKind>($PriceObservationsTable.$converterdataKind);
  static const VerificationMeta _comparabilityKeyMeta = const VerificationMeta(
    'comparabilityKey',
  );
  @override
  late final GeneratedColumn<String> comparabilityKey = GeneratedColumn<String>(
    'comparability_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 4000,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outboundDateMeta = const VerificationMeta(
    'outboundDate',
  );
  @override
  late final GeneratedColumn<String> outboundDate = GeneratedColumn<String>(
    'outbound_date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inboundDateMeta = const VerificationMeta(
    'inboundDate',
  );
  @override
  late final GeneratedColumn<String> inboundDate = GeneratedColumn<String>(
    'inbound_date',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMinorMeta = const VerificationMeta(
    'totalMinor',
  );
  @override
  late final GeneratedColumn<int> totalMinor = GeneratedColumn<int>(
    'total_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passengerCountMeta = const VerificationMeta(
    'passengerCount',
  );
  @override
  late final GeneratedColumn<int> passengerCount = GeneratedColumn<int>(
    'passenger_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PriceCompleteness, String>
  completeness =
      GeneratedColumn<String>(
        'completeness',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PriceCompleteness>(
        $PriceObservationsTable.$convertercompleteness,
      );
  static const VerificationMeta _outboundStopsMeta = const VerificationMeta(
    'outboundStops',
  );
  @override
  late final GeneratedColumn<int> outboundStops = GeneratedColumn<int>(
    'outbound_stops',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inboundStopsMeta = const VerificationMeta(
    'inboundStops',
  );
  @override
  late final GeneratedColumn<int> inboundStops = GeneratedColumn<int>(
    'inbound_stops',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _departureAtMeta = const VerificationMeta(
    'departureAt',
  );
  @override
  late final GeneratedColumn<DateTime> departureAt = GeneratedColumn<DateTime>(
    'departure_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carriersMeta = const VerificationMeta(
    'carriers',
  );
  @override
  late final GeneratedColumn<String> carriers = GeneratedColumn<String>(
    'carriers',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sellerNameMeta = const VerificationMeta(
    'sellerName',
  );
  @override
  late final GeneratedColumn<String> sellerName = GeneratedColumn<String>(
    'seller_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sellerUrlMeta = const VerificationMeta(
    'sellerUrl',
  );
  @override
  late final GeneratedColumn<String> sellerUrl = GeneratedColumn<String>(
    'seller_url',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 9,
      maxTextLength: 2048,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observedAtMeta = const VerificationMeta(
    'observedAt',
  );
  @override
  late final GeneratedColumn<DateTime> observedAt = GeneratedColumn<DateTime>(
    'observed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinnedAtMeta = const VerificationMeta(
    'pinnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pinnedAt = GeneratedColumn<DateTime>(
    'pinned_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    watchId,
    profileId,
    providerId,
    dataKind,
    comparabilityKey,
    outboundDate,
    inboundDate,
    totalMinor,
    currency,
    passengerCount,
    completeness,
    outboundStops,
    inboundStops,
    departureAt,
    carriers,
    sellerName,
    sellerUrl,
    observedAt,
    pinnedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObservationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('watch_id')) {
      context.handle(
        _watchIdMeta,
        watchId.isAcceptableOrUnknown(data['watch_id']!, _watchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_watchIdMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    if (data.containsKey('comparability_key')) {
      context.handle(
        _comparabilityKeyMeta,
        comparabilityKey.isAcceptableOrUnknown(
          data['comparability_key']!,
          _comparabilityKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_comparabilityKeyMeta);
    }
    if (data.containsKey('outbound_date')) {
      context.handle(
        _outboundDateMeta,
        outboundDate.isAcceptableOrUnknown(
          data['outbound_date']!,
          _outboundDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outboundDateMeta);
    }
    if (data.containsKey('inbound_date')) {
      context.handle(
        _inboundDateMeta,
        inboundDate.isAcceptableOrUnknown(
          data['inbound_date']!,
          _inboundDateMeta,
        ),
      );
    }
    if (data.containsKey('total_minor')) {
      context.handle(
        _totalMinorMeta,
        totalMinor.isAcceptableOrUnknown(data['total_minor']!, _totalMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('passenger_count')) {
      context.handle(
        _passengerCountMeta,
        passengerCount.isAcceptableOrUnknown(
          data['passenger_count']!,
          _passengerCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passengerCountMeta);
    }
    if (data.containsKey('outbound_stops')) {
      context.handle(
        _outboundStopsMeta,
        outboundStops.isAcceptableOrUnknown(
          data['outbound_stops']!,
          _outboundStopsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outboundStopsMeta);
    }
    if (data.containsKey('inbound_stops')) {
      context.handle(
        _inboundStopsMeta,
        inboundStops.isAcceptableOrUnknown(
          data['inbound_stops']!,
          _inboundStopsMeta,
        ),
      );
    }
    if (data.containsKey('departure_at')) {
      context.handle(
        _departureAtMeta,
        departureAt.isAcceptableOrUnknown(
          data['departure_at']!,
          _departureAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_departureAtMeta);
    }
    if (data.containsKey('carriers')) {
      context.handle(
        _carriersMeta,
        carriers.isAcceptableOrUnknown(data['carriers']!, _carriersMeta),
      );
    } else if (isInserting) {
      context.missing(_carriersMeta);
    }
    if (data.containsKey('seller_name')) {
      context.handle(
        _sellerNameMeta,
        sellerName.isAcceptableOrUnknown(data['seller_name']!, _sellerNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sellerNameMeta);
    }
    if (data.containsKey('seller_url')) {
      context.handle(
        _sellerUrlMeta,
        sellerUrl.isAcceptableOrUnknown(data['seller_url']!, _sellerUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sellerUrlMeta);
    }
    if (data.containsKey('observed_at')) {
      context.handle(
        _observedAtMeta,
        observedAt.isAcceptableOrUnknown(data['observed_at']!, _observedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_observedAtMeta);
    }
    if (data.containsKey('pinned_at')) {
      context.handle(
        _pinnedAtMeta,
        pinnedAt.isAcceptableOrUnknown(data['pinned_at']!, _pinnedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObservationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObservationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      watchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watch_id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      )!,
      dataKind: $PriceObservationsTable.$converterdataKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data_kind'],
        )!,
      ),
      comparabilityKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comparability_key'],
      )!,
      outboundDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outbound_date'],
      )!,
      inboundDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inbound_date'],
      ),
      totalMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      passengerCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}passenger_count'],
      )!,
      completeness: $PriceObservationsTable.$convertercompleteness.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}completeness'],
        )!,
      ),
      outboundStops: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outbound_stops'],
      )!,
      inboundStops: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}inbound_stops'],
      ),
      departureAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}departure_at'],
      )!,
      carriers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}carriers'],
      )!,
      sellerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seller_name'],
      )!,
      sellerUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seller_url'],
      )!,
      observedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}observed_at'],
      )!,
      pinnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}pinned_at'],
      ),
    );
  }

  @override
  $PriceObservationsTable createAlias(String alias) {
    return $PriceObservationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProviderDataKind, String, String>
  $converterdataKind = const EnumNameConverter<ProviderDataKind>(
    ProviderDataKind.values,
  );
  static JsonTypeConverter2<PriceCompleteness, String, String>
  $convertercompleteness = const EnumNameConverter<PriceCompleteness>(
    PriceCompleteness.values,
  );
}

class ObservationRow extends DataClass implements Insertable<ObservationRow> {
  final String id;
  final String watchId;
  final String profileId;
  final String providerId;
  final ProviderDataKind dataKind;
  final String comparabilityKey;
  final String outboundDate;
  final String? inboundDate;
  final int totalMinor;
  final String currency;
  final int passengerCount;
  final PriceCompleteness completeness;
  final int outboundStops;
  final int? inboundStops;
  final DateTime departureAt;

  /// Marketing carriers in order, e.g. `PS,LO`.
  final String carriers;
  final String sellerName;
  final String sellerUrl;
  final DateTime observedAt;
  final DateTime? pinnedAt;
  const ObservationRow({
    required this.id,
    required this.watchId,
    required this.profileId,
    required this.providerId,
    required this.dataKind,
    required this.comparabilityKey,
    required this.outboundDate,
    this.inboundDate,
    required this.totalMinor,
    required this.currency,
    required this.passengerCount,
    required this.completeness,
    required this.outboundStops,
    this.inboundStops,
    required this.departureAt,
    required this.carriers,
    required this.sellerName,
    required this.sellerUrl,
    required this.observedAt,
    this.pinnedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['watch_id'] = Variable<String>(watchId);
    map['profile_id'] = Variable<String>(profileId);
    map['provider_id'] = Variable<String>(providerId);
    {
      map['data_kind'] = Variable<String>(
        $PriceObservationsTable.$converterdataKind.toSql(dataKind),
      );
    }
    map['comparability_key'] = Variable<String>(comparabilityKey);
    map['outbound_date'] = Variable<String>(outboundDate);
    if (!nullToAbsent || inboundDate != null) {
      map['inbound_date'] = Variable<String>(inboundDate);
    }
    map['total_minor'] = Variable<int>(totalMinor);
    map['currency'] = Variable<String>(currency);
    map['passenger_count'] = Variable<int>(passengerCount);
    {
      map['completeness'] = Variable<String>(
        $PriceObservationsTable.$convertercompleteness.toSql(completeness),
      );
    }
    map['outbound_stops'] = Variable<int>(outboundStops);
    if (!nullToAbsent || inboundStops != null) {
      map['inbound_stops'] = Variable<int>(inboundStops);
    }
    map['departure_at'] = Variable<DateTime>(departureAt);
    map['carriers'] = Variable<String>(carriers);
    map['seller_name'] = Variable<String>(sellerName);
    map['seller_url'] = Variable<String>(sellerUrl);
    map['observed_at'] = Variable<DateTime>(observedAt);
    if (!nullToAbsent || pinnedAt != null) {
      map['pinned_at'] = Variable<DateTime>(pinnedAt);
    }
    return map;
  }

  PriceObservationsCompanion toCompanion(bool nullToAbsent) {
    return PriceObservationsCompanion(
      id: Value(id),
      watchId: Value(watchId),
      profileId: Value(profileId),
      providerId: Value(providerId),
      dataKind: Value(dataKind),
      comparabilityKey: Value(comparabilityKey),
      outboundDate: Value(outboundDate),
      inboundDate: inboundDate == null && nullToAbsent
          ? const Value.absent()
          : Value(inboundDate),
      totalMinor: Value(totalMinor),
      currency: Value(currency),
      passengerCount: Value(passengerCount),
      completeness: Value(completeness),
      outboundStops: Value(outboundStops),
      inboundStops: inboundStops == null && nullToAbsent
          ? const Value.absent()
          : Value(inboundStops),
      departureAt: Value(departureAt),
      carriers: Value(carriers),
      sellerName: Value(sellerName),
      sellerUrl: Value(sellerUrl),
      observedAt: Value(observedAt),
      pinnedAt: pinnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pinnedAt),
    );
  }

  factory ObservationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObservationRow(
      id: serializer.fromJson<String>(json['id']),
      watchId: serializer.fromJson<String>(json['watchId']),
      profileId: serializer.fromJson<String>(json['profileId']),
      providerId: serializer.fromJson<String>(json['providerId']),
      dataKind: $PriceObservationsTable.$converterdataKind.fromJson(
        serializer.fromJson<String>(json['dataKind']),
      ),
      comparabilityKey: serializer.fromJson<String>(json['comparabilityKey']),
      outboundDate: serializer.fromJson<String>(json['outboundDate']),
      inboundDate: serializer.fromJson<String?>(json['inboundDate']),
      totalMinor: serializer.fromJson<int>(json['totalMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      passengerCount: serializer.fromJson<int>(json['passengerCount']),
      completeness: $PriceObservationsTable.$convertercompleteness.fromJson(
        serializer.fromJson<String>(json['completeness']),
      ),
      outboundStops: serializer.fromJson<int>(json['outboundStops']),
      inboundStops: serializer.fromJson<int?>(json['inboundStops']),
      departureAt: serializer.fromJson<DateTime>(json['departureAt']),
      carriers: serializer.fromJson<String>(json['carriers']),
      sellerName: serializer.fromJson<String>(json['sellerName']),
      sellerUrl: serializer.fromJson<String>(json['sellerUrl']),
      observedAt: serializer.fromJson<DateTime>(json['observedAt']),
      pinnedAt: serializer.fromJson<DateTime?>(json['pinnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'watchId': serializer.toJson<String>(watchId),
      'profileId': serializer.toJson<String>(profileId),
      'providerId': serializer.toJson<String>(providerId),
      'dataKind': serializer.toJson<String>(
        $PriceObservationsTable.$converterdataKind.toJson(dataKind),
      ),
      'comparabilityKey': serializer.toJson<String>(comparabilityKey),
      'outboundDate': serializer.toJson<String>(outboundDate),
      'inboundDate': serializer.toJson<String?>(inboundDate),
      'totalMinor': serializer.toJson<int>(totalMinor),
      'currency': serializer.toJson<String>(currency),
      'passengerCount': serializer.toJson<int>(passengerCount),
      'completeness': serializer.toJson<String>(
        $PriceObservationsTable.$convertercompleteness.toJson(completeness),
      ),
      'outboundStops': serializer.toJson<int>(outboundStops),
      'inboundStops': serializer.toJson<int?>(inboundStops),
      'departureAt': serializer.toJson<DateTime>(departureAt),
      'carriers': serializer.toJson<String>(carriers),
      'sellerName': serializer.toJson<String>(sellerName),
      'sellerUrl': serializer.toJson<String>(sellerUrl),
      'observedAt': serializer.toJson<DateTime>(observedAt),
      'pinnedAt': serializer.toJson<DateTime?>(pinnedAt),
    };
  }

  ObservationRow copyWith({
    String? id,
    String? watchId,
    String? profileId,
    String? providerId,
    ProviderDataKind? dataKind,
    String? comparabilityKey,
    String? outboundDate,
    Value<String?> inboundDate = const Value.absent(),
    int? totalMinor,
    String? currency,
    int? passengerCount,
    PriceCompleteness? completeness,
    int? outboundStops,
    Value<int?> inboundStops = const Value.absent(),
    DateTime? departureAt,
    String? carriers,
    String? sellerName,
    String? sellerUrl,
    DateTime? observedAt,
    Value<DateTime?> pinnedAt = const Value.absent(),
  }) => ObservationRow(
    id: id ?? this.id,
    watchId: watchId ?? this.watchId,
    profileId: profileId ?? this.profileId,
    providerId: providerId ?? this.providerId,
    dataKind: dataKind ?? this.dataKind,
    comparabilityKey: comparabilityKey ?? this.comparabilityKey,
    outboundDate: outboundDate ?? this.outboundDate,
    inboundDate: inboundDate.present ? inboundDate.value : this.inboundDate,
    totalMinor: totalMinor ?? this.totalMinor,
    currency: currency ?? this.currency,
    passengerCount: passengerCount ?? this.passengerCount,
    completeness: completeness ?? this.completeness,
    outboundStops: outboundStops ?? this.outboundStops,
    inboundStops: inboundStops.present ? inboundStops.value : this.inboundStops,
    departureAt: departureAt ?? this.departureAt,
    carriers: carriers ?? this.carriers,
    sellerName: sellerName ?? this.sellerName,
    sellerUrl: sellerUrl ?? this.sellerUrl,
    observedAt: observedAt ?? this.observedAt,
    pinnedAt: pinnedAt.present ? pinnedAt.value : this.pinnedAt,
  );
  ObservationRow copyWithCompanion(PriceObservationsCompanion data) {
    return ObservationRow(
      id: data.id.present ? data.id.value : this.id,
      watchId: data.watchId.present ? data.watchId.value : this.watchId,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      dataKind: data.dataKind.present ? data.dataKind.value : this.dataKind,
      comparabilityKey: data.comparabilityKey.present
          ? data.comparabilityKey.value
          : this.comparabilityKey,
      outboundDate: data.outboundDate.present
          ? data.outboundDate.value
          : this.outboundDate,
      inboundDate: data.inboundDate.present
          ? data.inboundDate.value
          : this.inboundDate,
      totalMinor: data.totalMinor.present
          ? data.totalMinor.value
          : this.totalMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      passengerCount: data.passengerCount.present
          ? data.passengerCount.value
          : this.passengerCount,
      completeness: data.completeness.present
          ? data.completeness.value
          : this.completeness,
      outboundStops: data.outboundStops.present
          ? data.outboundStops.value
          : this.outboundStops,
      inboundStops: data.inboundStops.present
          ? data.inboundStops.value
          : this.inboundStops,
      departureAt: data.departureAt.present
          ? data.departureAt.value
          : this.departureAt,
      carriers: data.carriers.present ? data.carriers.value : this.carriers,
      sellerName: data.sellerName.present
          ? data.sellerName.value
          : this.sellerName,
      sellerUrl: data.sellerUrl.present ? data.sellerUrl.value : this.sellerUrl,
      observedAt: data.observedAt.present
          ? data.observedAt.value
          : this.observedAt,
      pinnedAt: data.pinnedAt.present ? data.pinnedAt.value : this.pinnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObservationRow(')
          ..write('id: $id, ')
          ..write('watchId: $watchId, ')
          ..write('profileId: $profileId, ')
          ..write('providerId: $providerId, ')
          ..write('dataKind: $dataKind, ')
          ..write('comparabilityKey: $comparabilityKey, ')
          ..write('outboundDate: $outboundDate, ')
          ..write('inboundDate: $inboundDate, ')
          ..write('totalMinor: $totalMinor, ')
          ..write('currency: $currency, ')
          ..write('passengerCount: $passengerCount, ')
          ..write('completeness: $completeness, ')
          ..write('outboundStops: $outboundStops, ')
          ..write('inboundStops: $inboundStops, ')
          ..write('departureAt: $departureAt, ')
          ..write('carriers: $carriers, ')
          ..write('sellerName: $sellerName, ')
          ..write('sellerUrl: $sellerUrl, ')
          ..write('observedAt: $observedAt, ')
          ..write('pinnedAt: $pinnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    watchId,
    profileId,
    providerId,
    dataKind,
    comparabilityKey,
    outboundDate,
    inboundDate,
    totalMinor,
    currency,
    passengerCount,
    completeness,
    outboundStops,
    inboundStops,
    departureAt,
    carriers,
    sellerName,
    sellerUrl,
    observedAt,
    pinnedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObservationRow &&
          other.id == this.id &&
          other.watchId == this.watchId &&
          other.profileId == this.profileId &&
          other.providerId == this.providerId &&
          other.dataKind == this.dataKind &&
          other.comparabilityKey == this.comparabilityKey &&
          other.outboundDate == this.outboundDate &&
          other.inboundDate == this.inboundDate &&
          other.totalMinor == this.totalMinor &&
          other.currency == this.currency &&
          other.passengerCount == this.passengerCount &&
          other.completeness == this.completeness &&
          other.outboundStops == this.outboundStops &&
          other.inboundStops == this.inboundStops &&
          other.departureAt == this.departureAt &&
          other.carriers == this.carriers &&
          other.sellerName == this.sellerName &&
          other.sellerUrl == this.sellerUrl &&
          other.observedAt == this.observedAt &&
          other.pinnedAt == this.pinnedAt);
}

class PriceObservationsCompanion extends UpdateCompanion<ObservationRow> {
  final Value<String> id;
  final Value<String> watchId;
  final Value<String> profileId;
  final Value<String> providerId;
  final Value<ProviderDataKind> dataKind;
  final Value<String> comparabilityKey;
  final Value<String> outboundDate;
  final Value<String?> inboundDate;
  final Value<int> totalMinor;
  final Value<String> currency;
  final Value<int> passengerCount;
  final Value<PriceCompleteness> completeness;
  final Value<int> outboundStops;
  final Value<int?> inboundStops;
  final Value<DateTime> departureAt;
  final Value<String> carriers;
  final Value<String> sellerName;
  final Value<String> sellerUrl;
  final Value<DateTime> observedAt;
  final Value<DateTime?> pinnedAt;
  final Value<int> rowid;
  const PriceObservationsCompanion({
    this.id = const Value.absent(),
    this.watchId = const Value.absent(),
    this.profileId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.dataKind = const Value.absent(),
    this.comparabilityKey = const Value.absent(),
    this.outboundDate = const Value.absent(),
    this.inboundDate = const Value.absent(),
    this.totalMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.passengerCount = const Value.absent(),
    this.completeness = const Value.absent(),
    this.outboundStops = const Value.absent(),
    this.inboundStops = const Value.absent(),
    this.departureAt = const Value.absent(),
    this.carriers = const Value.absent(),
    this.sellerName = const Value.absent(),
    this.sellerUrl = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PriceObservationsCompanion.insert({
    required String id,
    required String watchId,
    required String profileId,
    required String providerId,
    required ProviderDataKind dataKind,
    required String comparabilityKey,
    required String outboundDate,
    this.inboundDate = const Value.absent(),
    required int totalMinor,
    required String currency,
    required int passengerCount,
    required PriceCompleteness completeness,
    required int outboundStops,
    this.inboundStops = const Value.absent(),
    required DateTime departureAt,
    required String carriers,
    required String sellerName,
    required String sellerUrl,
    required DateTime observedAt,
    this.pinnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       watchId = Value(watchId),
       profileId = Value(profileId),
       providerId = Value(providerId),
       dataKind = Value(dataKind),
       comparabilityKey = Value(comparabilityKey),
       outboundDate = Value(outboundDate),
       totalMinor = Value(totalMinor),
       currency = Value(currency),
       passengerCount = Value(passengerCount),
       completeness = Value(completeness),
       outboundStops = Value(outboundStops),
       departureAt = Value(departureAt),
       carriers = Value(carriers),
       sellerName = Value(sellerName),
       sellerUrl = Value(sellerUrl),
       observedAt = Value(observedAt);
  static Insertable<ObservationRow> custom({
    Expression<String>? id,
    Expression<String>? watchId,
    Expression<String>? profileId,
    Expression<String>? providerId,
    Expression<String>? dataKind,
    Expression<String>? comparabilityKey,
    Expression<String>? outboundDate,
    Expression<String>? inboundDate,
    Expression<int>? totalMinor,
    Expression<String>? currency,
    Expression<int>? passengerCount,
    Expression<String>? completeness,
    Expression<int>? outboundStops,
    Expression<int>? inboundStops,
    Expression<DateTime>? departureAt,
    Expression<String>? carriers,
    Expression<String>? sellerName,
    Expression<String>? sellerUrl,
    Expression<DateTime>? observedAt,
    Expression<DateTime>? pinnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (watchId != null) 'watch_id': watchId,
      if (profileId != null) 'profile_id': profileId,
      if (providerId != null) 'provider_id': providerId,
      if (dataKind != null) 'data_kind': dataKind,
      if (comparabilityKey != null) 'comparability_key': comparabilityKey,
      if (outboundDate != null) 'outbound_date': outboundDate,
      if (inboundDate != null) 'inbound_date': inboundDate,
      if (totalMinor != null) 'total_minor': totalMinor,
      if (currency != null) 'currency': currency,
      if (passengerCount != null) 'passenger_count': passengerCount,
      if (completeness != null) 'completeness': completeness,
      if (outboundStops != null) 'outbound_stops': outboundStops,
      if (inboundStops != null) 'inbound_stops': inboundStops,
      if (departureAt != null) 'departure_at': departureAt,
      if (carriers != null) 'carriers': carriers,
      if (sellerName != null) 'seller_name': sellerName,
      if (sellerUrl != null) 'seller_url': sellerUrl,
      if (observedAt != null) 'observed_at': observedAt,
      if (pinnedAt != null) 'pinned_at': pinnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PriceObservationsCompanion copyWith({
    Value<String>? id,
    Value<String>? watchId,
    Value<String>? profileId,
    Value<String>? providerId,
    Value<ProviderDataKind>? dataKind,
    Value<String>? comparabilityKey,
    Value<String>? outboundDate,
    Value<String?>? inboundDate,
    Value<int>? totalMinor,
    Value<String>? currency,
    Value<int>? passengerCount,
    Value<PriceCompleteness>? completeness,
    Value<int>? outboundStops,
    Value<int?>? inboundStops,
    Value<DateTime>? departureAt,
    Value<String>? carriers,
    Value<String>? sellerName,
    Value<String>? sellerUrl,
    Value<DateTime>? observedAt,
    Value<DateTime?>? pinnedAt,
    Value<int>? rowid,
  }) {
    return PriceObservationsCompanion(
      id: id ?? this.id,
      watchId: watchId ?? this.watchId,
      profileId: profileId ?? this.profileId,
      providerId: providerId ?? this.providerId,
      dataKind: dataKind ?? this.dataKind,
      comparabilityKey: comparabilityKey ?? this.comparabilityKey,
      outboundDate: outboundDate ?? this.outboundDate,
      inboundDate: inboundDate ?? this.inboundDate,
      totalMinor: totalMinor ?? this.totalMinor,
      currency: currency ?? this.currency,
      passengerCount: passengerCount ?? this.passengerCount,
      completeness: completeness ?? this.completeness,
      outboundStops: outboundStops ?? this.outboundStops,
      inboundStops: inboundStops ?? this.inboundStops,
      departureAt: departureAt ?? this.departureAt,
      carriers: carriers ?? this.carriers,
      sellerName: sellerName ?? this.sellerName,
      sellerUrl: sellerUrl ?? this.sellerUrl,
      observedAt: observedAt ?? this.observedAt,
      pinnedAt: pinnedAt ?? this.pinnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (watchId.present) {
      map['watch_id'] = Variable<String>(watchId.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (dataKind.present) {
      map['data_kind'] = Variable<String>(
        $PriceObservationsTable.$converterdataKind.toSql(dataKind.value),
      );
    }
    if (comparabilityKey.present) {
      map['comparability_key'] = Variable<String>(comparabilityKey.value);
    }
    if (outboundDate.present) {
      map['outbound_date'] = Variable<String>(outboundDate.value);
    }
    if (inboundDate.present) {
      map['inbound_date'] = Variable<String>(inboundDate.value);
    }
    if (totalMinor.present) {
      map['total_minor'] = Variable<int>(totalMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (passengerCount.present) {
      map['passenger_count'] = Variable<int>(passengerCount.value);
    }
    if (completeness.present) {
      map['completeness'] = Variable<String>(
        $PriceObservationsTable.$convertercompleteness.toSql(
          completeness.value,
        ),
      );
    }
    if (outboundStops.present) {
      map['outbound_stops'] = Variable<int>(outboundStops.value);
    }
    if (inboundStops.present) {
      map['inbound_stops'] = Variable<int>(inboundStops.value);
    }
    if (departureAt.present) {
      map['departure_at'] = Variable<DateTime>(departureAt.value);
    }
    if (carriers.present) {
      map['carriers'] = Variable<String>(carriers.value);
    }
    if (sellerName.present) {
      map['seller_name'] = Variable<String>(sellerName.value);
    }
    if (sellerUrl.present) {
      map['seller_url'] = Variable<String>(sellerUrl.value);
    }
    if (observedAt.present) {
      map['observed_at'] = Variable<DateTime>(observedAt.value);
    }
    if (pinnedAt.present) {
      map['pinned_at'] = Variable<DateTime>(pinnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceObservationsCompanion(')
          ..write('id: $id, ')
          ..write('watchId: $watchId, ')
          ..write('profileId: $profileId, ')
          ..write('providerId: $providerId, ')
          ..write('dataKind: $dataKind, ')
          ..write('comparabilityKey: $comparabilityKey, ')
          ..write('outboundDate: $outboundDate, ')
          ..write('inboundDate: $inboundDate, ')
          ..write('totalMinor: $totalMinor, ')
          ..write('currency: $currency, ')
          ..write('passengerCount: $passengerCount, ')
          ..write('completeness: $completeness, ')
          ..write('outboundStops: $outboundStops, ')
          ..write('inboundStops: $inboundStops, ')
          ..write('departureAt: $departureAt, ')
          ..write('carriers: $carriers, ')
          ..write('sellerName: $sellerName, ')
          ..write('sellerUrl: $sellerUrl, ')
          ..write('observedAt: $observedAt, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ThresholdStatesTable extends ThresholdStates
    with TableInfo<$ThresholdStatesTable, ThresholdStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThresholdStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _watchIdMeta = const VerificationMeta(
    'watchId',
  );
  @override
  late final GeneratedColumn<String> watchId = GeneratedColumn<String>(
    'watch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES watches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _comparabilityKeyMeta = const VerificationMeta(
    'comparabilityKey',
  );
  @override
  late final GeneratedColumn<String> comparabilityKey = GeneratedColumn<String>(
    'comparability_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 4000,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atOrBelowMeta = const VerificationMeta(
    'atOrBelow',
  );
  @override
  late final GeneratedColumn<bool> atOrBelow = GeneratedColumn<bool>(
    'at_or_below',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("at_or_below" IN (0, 1))',
    ),
  );
  static const VerificationMeta _thresholdMinorMeta = const VerificationMeta(
    'thresholdMinor',
  );
  @override
  late final GeneratedColumn<int> thresholdMinor = GeneratedColumn<int>(
    'threshold_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thresholdCurrencyMeta = const VerificationMeta(
    'thresholdCurrency',
  );
  @override
  late final GeneratedColumn<String> thresholdCurrency =
      GeneratedColumn<String>(
        'threshold_currency',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 3,
          maxTextLength: 3,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    watchId,
    comparabilityKey,
    atOrBelow,
    thresholdMinor,
    thresholdCurrency,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'threshold_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ThresholdStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('watch_id')) {
      context.handle(
        _watchIdMeta,
        watchId.isAcceptableOrUnknown(data['watch_id']!, _watchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_watchIdMeta);
    }
    if (data.containsKey('comparability_key')) {
      context.handle(
        _comparabilityKeyMeta,
        comparabilityKey.isAcceptableOrUnknown(
          data['comparability_key']!,
          _comparabilityKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_comparabilityKeyMeta);
    }
    if (data.containsKey('at_or_below')) {
      context.handle(
        _atOrBelowMeta,
        atOrBelow.isAcceptableOrUnknown(data['at_or_below']!, _atOrBelowMeta),
      );
    } else if (isInserting) {
      context.missing(_atOrBelowMeta);
    }
    if (data.containsKey('threshold_minor')) {
      context.handle(
        _thresholdMinorMeta,
        thresholdMinor.isAcceptableOrUnknown(
          data['threshold_minor']!,
          _thresholdMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_thresholdMinorMeta);
    }
    if (data.containsKey('threshold_currency')) {
      context.handle(
        _thresholdCurrencyMeta,
        thresholdCurrency.isAcceptableOrUnknown(
          data['threshold_currency']!,
          _thresholdCurrencyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_thresholdCurrencyMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {watchId, comparabilityKey};
  @override
  ThresholdStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThresholdStateRow(
      watchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watch_id'],
      )!,
      comparabilityKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comparability_key'],
      )!,
      atOrBelow: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}at_or_below'],
      )!,
      thresholdMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}threshold_minor'],
      )!,
      thresholdCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}threshold_currency'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ThresholdStatesTable createAlias(String alias) {
    return $ThresholdStatesTable(attachedDatabase, alias);
  }
}

class ThresholdStateRow extends DataClass
    implements Insertable<ThresholdStateRow> {
  final String watchId;
  final String comparabilityKey;
  final bool atOrBelow;
  final int thresholdMinor;
  final String thresholdCurrency;
  final DateTime updatedAt;
  const ThresholdStateRow({
    required this.watchId,
    required this.comparabilityKey,
    required this.atOrBelow,
    required this.thresholdMinor,
    required this.thresholdCurrency,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['watch_id'] = Variable<String>(watchId);
    map['comparability_key'] = Variable<String>(comparabilityKey);
    map['at_or_below'] = Variable<bool>(atOrBelow);
    map['threshold_minor'] = Variable<int>(thresholdMinor);
    map['threshold_currency'] = Variable<String>(thresholdCurrency);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ThresholdStatesCompanion toCompanion(bool nullToAbsent) {
    return ThresholdStatesCompanion(
      watchId: Value(watchId),
      comparabilityKey: Value(comparabilityKey),
      atOrBelow: Value(atOrBelow),
      thresholdMinor: Value(thresholdMinor),
      thresholdCurrency: Value(thresholdCurrency),
      updatedAt: Value(updatedAt),
    );
  }

  factory ThresholdStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ThresholdStateRow(
      watchId: serializer.fromJson<String>(json['watchId']),
      comparabilityKey: serializer.fromJson<String>(json['comparabilityKey']),
      atOrBelow: serializer.fromJson<bool>(json['atOrBelow']),
      thresholdMinor: serializer.fromJson<int>(json['thresholdMinor']),
      thresholdCurrency: serializer.fromJson<String>(json['thresholdCurrency']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'watchId': serializer.toJson<String>(watchId),
      'comparabilityKey': serializer.toJson<String>(comparabilityKey),
      'atOrBelow': serializer.toJson<bool>(atOrBelow),
      'thresholdMinor': serializer.toJson<int>(thresholdMinor),
      'thresholdCurrency': serializer.toJson<String>(thresholdCurrency),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ThresholdStateRow copyWith({
    String? watchId,
    String? comparabilityKey,
    bool? atOrBelow,
    int? thresholdMinor,
    String? thresholdCurrency,
    DateTime? updatedAt,
  }) => ThresholdStateRow(
    watchId: watchId ?? this.watchId,
    comparabilityKey: comparabilityKey ?? this.comparabilityKey,
    atOrBelow: atOrBelow ?? this.atOrBelow,
    thresholdMinor: thresholdMinor ?? this.thresholdMinor,
    thresholdCurrency: thresholdCurrency ?? this.thresholdCurrency,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ThresholdStateRow copyWithCompanion(ThresholdStatesCompanion data) {
    return ThresholdStateRow(
      watchId: data.watchId.present ? data.watchId.value : this.watchId,
      comparabilityKey: data.comparabilityKey.present
          ? data.comparabilityKey.value
          : this.comparabilityKey,
      atOrBelow: data.atOrBelow.present ? data.atOrBelow.value : this.atOrBelow,
      thresholdMinor: data.thresholdMinor.present
          ? data.thresholdMinor.value
          : this.thresholdMinor,
      thresholdCurrency: data.thresholdCurrency.present
          ? data.thresholdCurrency.value
          : this.thresholdCurrency,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ThresholdStateRow(')
          ..write('watchId: $watchId, ')
          ..write('comparabilityKey: $comparabilityKey, ')
          ..write('atOrBelow: $atOrBelow, ')
          ..write('thresholdMinor: $thresholdMinor, ')
          ..write('thresholdCurrency: $thresholdCurrency, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    watchId,
    comparabilityKey,
    atOrBelow,
    thresholdMinor,
    thresholdCurrency,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ThresholdStateRow &&
          other.watchId == this.watchId &&
          other.comparabilityKey == this.comparabilityKey &&
          other.atOrBelow == this.atOrBelow &&
          other.thresholdMinor == this.thresholdMinor &&
          other.thresholdCurrency == this.thresholdCurrency &&
          other.updatedAt == this.updatedAt);
}

class ThresholdStatesCompanion extends UpdateCompanion<ThresholdStateRow> {
  final Value<String> watchId;
  final Value<String> comparabilityKey;
  final Value<bool> atOrBelow;
  final Value<int> thresholdMinor;
  final Value<String> thresholdCurrency;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ThresholdStatesCompanion({
    this.watchId = const Value.absent(),
    this.comparabilityKey = const Value.absent(),
    this.atOrBelow = const Value.absent(),
    this.thresholdMinor = const Value.absent(),
    this.thresholdCurrency = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ThresholdStatesCompanion.insert({
    required String watchId,
    required String comparabilityKey,
    required bool atOrBelow,
    required int thresholdMinor,
    required String thresholdCurrency,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : watchId = Value(watchId),
       comparabilityKey = Value(comparabilityKey),
       atOrBelow = Value(atOrBelow),
       thresholdMinor = Value(thresholdMinor),
       thresholdCurrency = Value(thresholdCurrency),
       updatedAt = Value(updatedAt);
  static Insertable<ThresholdStateRow> custom({
    Expression<String>? watchId,
    Expression<String>? comparabilityKey,
    Expression<bool>? atOrBelow,
    Expression<int>? thresholdMinor,
    Expression<String>? thresholdCurrency,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (watchId != null) 'watch_id': watchId,
      if (comparabilityKey != null) 'comparability_key': comparabilityKey,
      if (atOrBelow != null) 'at_or_below': atOrBelow,
      if (thresholdMinor != null) 'threshold_minor': thresholdMinor,
      if (thresholdCurrency != null) 'threshold_currency': thresholdCurrency,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ThresholdStatesCompanion copyWith({
    Value<String>? watchId,
    Value<String>? comparabilityKey,
    Value<bool>? atOrBelow,
    Value<int>? thresholdMinor,
    Value<String>? thresholdCurrency,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ThresholdStatesCompanion(
      watchId: watchId ?? this.watchId,
      comparabilityKey: comparabilityKey ?? this.comparabilityKey,
      atOrBelow: atOrBelow ?? this.atOrBelow,
      thresholdMinor: thresholdMinor ?? this.thresholdMinor,
      thresholdCurrency: thresholdCurrency ?? this.thresholdCurrency,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (watchId.present) {
      map['watch_id'] = Variable<String>(watchId.value);
    }
    if (comparabilityKey.present) {
      map['comparability_key'] = Variable<String>(comparabilityKey.value);
    }
    if (atOrBelow.present) {
      map['at_or_below'] = Variable<bool>(atOrBelow.value);
    }
    if (thresholdMinor.present) {
      map['threshold_minor'] = Variable<int>(thresholdMinor.value);
    }
    if (thresholdCurrency.present) {
      map['threshold_currency'] = Variable<String>(thresholdCurrency.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThresholdStatesCompanion(')
          ..write('watchId: $watchId, ')
          ..write('comparabilityKey: $comparabilityKey, ')
          ..write('atOrBelow: $atOrBelow, ')
          ..write('thresholdMinor: $thresholdMinor, ')
          ..write('thresholdCurrency: $thresholdCurrency, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationDeliveriesTable extends NotificationDeliveries
    with TableInfo<$NotificationDeliveriesTable, DeliveryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationDeliveriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _watchIdMeta = const VerificationMeta(
    'watchId',
  );
  @override
  late final GeneratedColumn<String> watchId = GeneratedColumn<String>(
    'watch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES watches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _observationIdMeta = const VerificationMeta(
    'observationId',
  );
  @override
  late final GeneratedColumn<String> observationId = GeneratedColumn<String>(
    'observation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES price_observations (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AlertKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AlertKind>($NotificationDeliveriesTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<NotificationChannel, String>
  channel =
      GeneratedColumn<String>(
        'channel',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<NotificationChannel>(
        $NotificationDeliveriesTable.$converterchannel,
      );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 4200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeliveryStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeliveryStatus>(
        $NotificationDeliveriesTable.$converterstatus,
      );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<DateTime> sentAt = GeneratedColumn<DateTime>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    watchId,
    observationId,
    kind,
    channel,
    idempotencyKey,
    status,
    attempts,
    nextAttemptAt,
    lastErrorCode,
    createdAt,
    sentAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_deliveries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeliveryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('watch_id')) {
      context.handle(
        _watchIdMeta,
        watchId.isAcceptableOrUnknown(data['watch_id']!, _watchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_watchIdMeta);
    }
    if (data.containsKey('observation_id')) {
      context.handle(
        _observationIdMeta,
        observationId.isAcceptableOrUnknown(
          data['observation_id']!,
          _observationIdMeta,
        ),
      );
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {idempotencyKey, channel},
  ];
  @override
  DeliveryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeliveryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      watchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watch_id'],
      )!,
      observationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observation_id'],
      ),
      kind: $NotificationDeliveriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      channel: $NotificationDeliveriesTable.$converterchannel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}channel'],
        )!,
      ),
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      status: $NotificationDeliveriesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sent_at'],
      ),
    );
  }

  @override
  $NotificationDeliveriesTable createAlias(String alias) {
    return $NotificationDeliveriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AlertKind, String, String> $converterkind =
      const EnumNameConverter<AlertKind>(AlertKind.values);
  static JsonTypeConverter2<NotificationChannel, String, String>
  $converterchannel = const EnumNameConverter<NotificationChannel>(
    NotificationChannel.values,
  );
  static JsonTypeConverter2<DeliveryStatus, String, String> $converterstatus =
      const EnumNameConverter<DeliveryStatus>(DeliveryStatus.values);
}

class DeliveryRow extends DataClass implements Insertable<DeliveryRow> {
  final String id;
  final String profileId;
  final String watchId;
  final String? observationId;
  final AlertKind kind;
  final NotificationChannel channel;
  final String idempotencyKey;
  final DeliveryStatus status;
  final int attempts;
  final DateTime? nextAttemptAt;

  /// Stable code only; never upstream messages, addresses or tokens.
  final String? lastErrorCode;
  final DateTime createdAt;
  final DateTime? sentAt;
  const DeliveryRow({
    required this.id,
    required this.profileId,
    required this.watchId,
    this.observationId,
    required this.kind,
    required this.channel,
    required this.idempotencyKey,
    required this.status,
    required this.attempts,
    this.nextAttemptAt,
    this.lastErrorCode,
    required this.createdAt,
    this.sentAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['watch_id'] = Variable<String>(watchId);
    if (!nullToAbsent || observationId != null) {
      map['observation_id'] = Variable<String>(observationId);
    }
    {
      map['kind'] = Variable<String>(
        $NotificationDeliveriesTable.$converterkind.toSql(kind),
      );
    }
    {
      map['channel'] = Variable<String>(
        $NotificationDeliveriesTable.$converterchannel.toSql(channel),
      );
    }
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    {
      map['status'] = Variable<String>(
        $NotificationDeliveriesTable.$converterstatus.toSql(status),
      );
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<DateTime>(sentAt);
    }
    return map;
  }

  NotificationDeliveriesCompanion toCompanion(bool nullToAbsent) {
    return NotificationDeliveriesCompanion(
      id: Value(id),
      profileId: Value(profileId),
      watchId: Value(watchId),
      observationId: observationId == null && nullToAbsent
          ? const Value.absent()
          : Value(observationId),
      kind: Value(kind),
      channel: Value(channel),
      idempotencyKey: Value(idempotencyKey),
      status: Value(status),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      createdAt: Value(createdAt),
      sentAt: sentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAt),
    );
  }

  factory DeliveryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeliveryRow(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      watchId: serializer.fromJson<String>(json['watchId']),
      observationId: serializer.fromJson<String?>(json['observationId']),
      kind: $NotificationDeliveriesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      channel: $NotificationDeliveriesTable.$converterchannel.fromJson(
        serializer.fromJson<String>(json['channel']),
      ),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      status: $NotificationDeliveriesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      sentAt: serializer.fromJson<DateTime?>(json['sentAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'watchId': serializer.toJson<String>(watchId),
      'observationId': serializer.toJson<String?>(observationId),
      'kind': serializer.toJson<String>(
        $NotificationDeliveriesTable.$converterkind.toJson(kind),
      ),
      'channel': serializer.toJson<String>(
        $NotificationDeliveriesTable.$converterchannel.toJson(channel),
      ),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'status': serializer.toJson<String>(
        $NotificationDeliveriesTable.$converterstatus.toJson(status),
      ),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'sentAt': serializer.toJson<DateTime?>(sentAt),
    };
  }

  DeliveryRow copyWith({
    String? id,
    String? profileId,
    String? watchId,
    Value<String?> observationId = const Value.absent(),
    AlertKind? kind,
    NotificationChannel? channel,
    String? idempotencyKey,
    DeliveryStatus? status,
    int? attempts,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> sentAt = const Value.absent(),
  }) => DeliveryRow(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    watchId: watchId ?? this.watchId,
    observationId: observationId.present
        ? observationId.value
        : this.observationId,
    kind: kind ?? this.kind,
    channel: channel ?? this.channel,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    createdAt: createdAt ?? this.createdAt,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
  );
  DeliveryRow copyWithCompanion(NotificationDeliveriesCompanion data) {
    return DeliveryRow(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      watchId: data.watchId.present ? data.watchId.value : this.watchId,
      observationId: data.observationId.present
          ? data.observationId.value
          : this.observationId,
      kind: data.kind.present ? data.kind.value : this.kind,
      channel: data.channel.present ? data.channel.value : this.channel,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryRow(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('watchId: $watchId, ')
          ..write('observationId: $observationId, ')
          ..write('kind: $kind, ')
          ..write('channel: $channel, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('sentAt: $sentAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    watchId,
    observationId,
    kind,
    channel,
    idempotencyKey,
    status,
    attempts,
    nextAttemptAt,
    lastErrorCode,
    createdAt,
    sentAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeliveryRow &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.watchId == this.watchId &&
          other.observationId == this.observationId &&
          other.kind == this.kind &&
          other.channel == this.channel &&
          other.idempotencyKey == this.idempotencyKey &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastErrorCode == this.lastErrorCode &&
          other.createdAt == this.createdAt &&
          other.sentAt == this.sentAt);
}

class NotificationDeliveriesCompanion extends UpdateCompanion<DeliveryRow> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> watchId;
  final Value<String?> observationId;
  final Value<AlertKind> kind;
  final Value<NotificationChannel> channel;
  final Value<String> idempotencyKey;
  final Value<DeliveryStatus> status;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastErrorCode;
  final Value<DateTime> createdAt;
  final Value<DateTime?> sentAt;
  final Value<int> rowid;
  const NotificationDeliveriesCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.watchId = const Value.absent(),
    this.observationId = const Value.absent(),
    this.kind = const Value.absent(),
    this.channel = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationDeliveriesCompanion.insert({
    required String id,
    required String profileId,
    required String watchId,
    this.observationId = const Value.absent(),
    required AlertKind kind,
    required NotificationChannel channel,
    required String idempotencyKey,
    required DeliveryStatus status,
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    required DateTime createdAt,
    this.sentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       watchId = Value(watchId),
       kind = Value(kind),
       channel = Value(channel),
       idempotencyKey = Value(idempotencyKey),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<DeliveryRow> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? watchId,
    Expression<String>? observationId,
    Expression<String>? kind,
    Expression<String>? channel,
    Expression<String>? idempotencyKey,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastErrorCode,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? sentAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (watchId != null) 'watch_id': watchId,
      if (observationId != null) 'observation_id': observationId,
      if (kind != null) 'kind': kind,
      if (channel != null) 'channel': channel,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (createdAt != null) 'created_at': createdAt,
      if (sentAt != null) 'sent_at': sentAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationDeliveriesCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? watchId,
    Value<String?>? observationId,
    Value<AlertKind>? kind,
    Value<NotificationChannel>? channel,
    Value<String>? idempotencyKey,
    Value<DeliveryStatus>? status,
    Value<int>? attempts,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastErrorCode,
    Value<DateTime>? createdAt,
    Value<DateTime?>? sentAt,
    Value<int>? rowid,
  }) {
    return NotificationDeliveriesCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      watchId: watchId ?? this.watchId,
      observationId: observationId ?? this.observationId,
      kind: kind ?? this.kind,
      channel: channel ?? this.channel,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      createdAt: createdAt ?? this.createdAt,
      sentAt: sentAt ?? this.sentAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (watchId.present) {
      map['watch_id'] = Variable<String>(watchId.value);
    }
    if (observationId.present) {
      map['observation_id'] = Variable<String>(observationId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $NotificationDeliveriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (channel.present) {
      map['channel'] = Variable<String>(
        $NotificationDeliveriesTable.$converterchannel.toSql(channel.value),
      );
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $NotificationDeliveriesTable.$converterstatus.toSql(status.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<DateTime>(sentAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationDeliveriesCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('watchId: $watchId, ')
          ..write('observationId: $observationId, ')
          ..write('kind: $kind, ')
          ..write('channel: $channel, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('sentAt: $sentAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AirportsTable extends Airports
    with TableInfo<$AirportsTable, AirportRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AirportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _iataMeta = const VerificationMeta('iata');
  @override
  late final GeneratedColumn<String> iata = GeneratedColumn<String>(
    'iata',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityIataMeta = const VerificationMeta(
    'cityIata',
  );
  @override
  late final GeneratedColumn<String> cityIata = GeneratedColumn<String>(
    'city_iata',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameUkMeta = const VerificationMeta('nameUk');
  @override
  late final GeneratedColumn<String> nameUk = GeneratedColumn<String>(
    'name_uk',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityEnMeta = const VerificationMeta('cityEn');
  @override
  late final GeneratedColumn<String> cityEn = GeneratedColumn<String>(
    'city_en',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityUkMeta = const VerificationMeta('cityUk');
  @override
  late final GeneratedColumn<String> cityUk = GeneratedColumn<String>(
    'city_uk',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 64),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    iata,
    cityIata,
    countryCode,
    nameEn,
    nameUk,
    cityEn,
    cityUk,
    timeZone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'airports';
  @override
  VerificationContext validateIntegrity(
    Insertable<AirportRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('iata')) {
      context.handle(
        _iataMeta,
        iata.isAcceptableOrUnknown(data['iata']!, _iataMeta),
      );
    } else if (isInserting) {
      context.missing(_iataMeta);
    }
    if (data.containsKey('city_iata')) {
      context.handle(
        _cityIataMeta,
        cityIata.isAcceptableOrUnknown(data['city_iata']!, _cityIataMeta),
      );
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countryCodeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_uk')) {
      context.handle(
        _nameUkMeta,
        nameUk.isAcceptableOrUnknown(data['name_uk']!, _nameUkMeta),
      );
    }
    if (data.containsKey('city_en')) {
      context.handle(
        _cityEnMeta,
        cityEn.isAcceptableOrUnknown(data['city_en']!, _cityEnMeta),
      );
    } else if (isInserting) {
      context.missing(_cityEnMeta);
    }
    if (data.containsKey('city_uk')) {
      context.handle(
        _cityUkMeta,
        cityUk.isAcceptableOrUnknown(data['city_uk']!, _cityUkMeta),
      );
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {iata};
  @override
  AirportRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AirportRow(
      iata: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iata'],
      )!,
      cityIata: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city_iata'],
      ),
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameUk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_uk'],
      ),
      cityEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city_en'],
      )!,
      cityUk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city_uk'],
      ),
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      ),
    );
  }

  @override
  $AirportsTable createAlias(String alias) {
    return $AirportsTable(attachedDatabase, alias);
  }
}

class AirportRow extends DataClass implements Insertable<AirportRow> {
  final String iata;
  final String? cityIata;
  final String countryCode;
  final String nameEn;
  final String? nameUk;
  final String cityEn;
  final String? cityUk;

  /// IANA zone, e.g. `Europe/Kyiv`.
  final String? timeZone;
  const AirportRow({
    required this.iata,
    this.cityIata,
    required this.countryCode,
    required this.nameEn,
    this.nameUk,
    required this.cityEn,
    this.cityUk,
    this.timeZone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['iata'] = Variable<String>(iata);
    if (!nullToAbsent || cityIata != null) {
      map['city_iata'] = Variable<String>(cityIata);
    }
    map['country_code'] = Variable<String>(countryCode);
    map['name_en'] = Variable<String>(nameEn);
    if (!nullToAbsent || nameUk != null) {
      map['name_uk'] = Variable<String>(nameUk);
    }
    map['city_en'] = Variable<String>(cityEn);
    if (!nullToAbsent || cityUk != null) {
      map['city_uk'] = Variable<String>(cityUk);
    }
    if (!nullToAbsent || timeZone != null) {
      map['time_zone'] = Variable<String>(timeZone);
    }
    return map;
  }

  AirportsCompanion toCompanion(bool nullToAbsent) {
    return AirportsCompanion(
      iata: Value(iata),
      cityIata: cityIata == null && nullToAbsent
          ? const Value.absent()
          : Value(cityIata),
      countryCode: Value(countryCode),
      nameEn: Value(nameEn),
      nameUk: nameUk == null && nullToAbsent
          ? const Value.absent()
          : Value(nameUk),
      cityEn: Value(cityEn),
      cityUk: cityUk == null && nullToAbsent
          ? const Value.absent()
          : Value(cityUk),
      timeZone: timeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(timeZone),
    );
  }

  factory AirportRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AirportRow(
      iata: serializer.fromJson<String>(json['iata']),
      cityIata: serializer.fromJson<String?>(json['cityIata']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameUk: serializer.fromJson<String?>(json['nameUk']),
      cityEn: serializer.fromJson<String>(json['cityEn']),
      cityUk: serializer.fromJson<String?>(json['cityUk']),
      timeZone: serializer.fromJson<String?>(json['timeZone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'iata': serializer.toJson<String>(iata),
      'cityIata': serializer.toJson<String?>(cityIata),
      'countryCode': serializer.toJson<String>(countryCode),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameUk': serializer.toJson<String?>(nameUk),
      'cityEn': serializer.toJson<String>(cityEn),
      'cityUk': serializer.toJson<String?>(cityUk),
      'timeZone': serializer.toJson<String?>(timeZone),
    };
  }

  AirportRow copyWith({
    String? iata,
    Value<String?> cityIata = const Value.absent(),
    String? countryCode,
    String? nameEn,
    Value<String?> nameUk = const Value.absent(),
    String? cityEn,
    Value<String?> cityUk = const Value.absent(),
    Value<String?> timeZone = const Value.absent(),
  }) => AirportRow(
    iata: iata ?? this.iata,
    cityIata: cityIata.present ? cityIata.value : this.cityIata,
    countryCode: countryCode ?? this.countryCode,
    nameEn: nameEn ?? this.nameEn,
    nameUk: nameUk.present ? nameUk.value : this.nameUk,
    cityEn: cityEn ?? this.cityEn,
    cityUk: cityUk.present ? cityUk.value : this.cityUk,
    timeZone: timeZone.present ? timeZone.value : this.timeZone,
  );
  AirportRow copyWithCompanion(AirportsCompanion data) {
    return AirportRow(
      iata: data.iata.present ? data.iata.value : this.iata,
      cityIata: data.cityIata.present ? data.cityIata.value : this.cityIata,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameUk: data.nameUk.present ? data.nameUk.value : this.nameUk,
      cityEn: data.cityEn.present ? data.cityEn.value : this.cityEn,
      cityUk: data.cityUk.present ? data.cityUk.value : this.cityUk,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AirportRow(')
          ..write('iata: $iata, ')
          ..write('cityIata: $cityIata, ')
          ..write('countryCode: $countryCode, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameUk: $nameUk, ')
          ..write('cityEn: $cityEn, ')
          ..write('cityUk: $cityUk, ')
          ..write('timeZone: $timeZone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    iata,
    cityIata,
    countryCode,
    nameEn,
    nameUk,
    cityEn,
    cityUk,
    timeZone,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AirportRow &&
          other.iata == this.iata &&
          other.cityIata == this.cityIata &&
          other.countryCode == this.countryCode &&
          other.nameEn == this.nameEn &&
          other.nameUk == this.nameUk &&
          other.cityEn == this.cityEn &&
          other.cityUk == this.cityUk &&
          other.timeZone == this.timeZone);
}

class AirportsCompanion extends UpdateCompanion<AirportRow> {
  final Value<String> iata;
  final Value<String?> cityIata;
  final Value<String> countryCode;
  final Value<String> nameEn;
  final Value<String?> nameUk;
  final Value<String> cityEn;
  final Value<String?> cityUk;
  final Value<String?> timeZone;
  final Value<int> rowid;
  const AirportsCompanion({
    this.iata = const Value.absent(),
    this.cityIata = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameUk = const Value.absent(),
    this.cityEn = const Value.absent(),
    this.cityUk = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AirportsCompanion.insert({
    required String iata,
    this.cityIata = const Value.absent(),
    required String countryCode,
    required String nameEn,
    this.nameUk = const Value.absent(),
    required String cityEn,
    this.cityUk = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : iata = Value(iata),
       countryCode = Value(countryCode),
       nameEn = Value(nameEn),
       cityEn = Value(cityEn);
  static Insertable<AirportRow> custom({
    Expression<String>? iata,
    Expression<String>? cityIata,
    Expression<String>? countryCode,
    Expression<String>? nameEn,
    Expression<String>? nameUk,
    Expression<String>? cityEn,
    Expression<String>? cityUk,
    Expression<String>? timeZone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (iata != null) 'iata': iata,
      if (cityIata != null) 'city_iata': cityIata,
      if (countryCode != null) 'country_code': countryCode,
      if (nameEn != null) 'name_en': nameEn,
      if (nameUk != null) 'name_uk': nameUk,
      if (cityEn != null) 'city_en': cityEn,
      if (cityUk != null) 'city_uk': cityUk,
      if (timeZone != null) 'time_zone': timeZone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AirportsCompanion copyWith({
    Value<String>? iata,
    Value<String?>? cityIata,
    Value<String>? countryCode,
    Value<String>? nameEn,
    Value<String?>? nameUk,
    Value<String>? cityEn,
    Value<String?>? cityUk,
    Value<String?>? timeZone,
    Value<int>? rowid,
  }) {
    return AirportsCompanion(
      iata: iata ?? this.iata,
      cityIata: cityIata ?? this.cityIata,
      countryCode: countryCode ?? this.countryCode,
      nameEn: nameEn ?? this.nameEn,
      nameUk: nameUk ?? this.nameUk,
      cityEn: cityEn ?? this.cityEn,
      cityUk: cityUk ?? this.cityUk,
      timeZone: timeZone ?? this.timeZone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (iata.present) {
      map['iata'] = Variable<String>(iata.value);
    }
    if (cityIata.present) {
      map['city_iata'] = Variable<String>(cityIata.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameUk.present) {
      map['name_uk'] = Variable<String>(nameUk.value);
    }
    if (cityEn.present) {
      map['city_en'] = Variable<String>(cityEn.value);
    }
    if (cityUk.present) {
      map['city_uk'] = Variable<String>(cityUk.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AirportsCompanion(')
          ..write('iata: $iata, ')
          ..write('cityIata: $cityIata, ')
          ..write('countryCode: $countryCode, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameUk: $nameUk, ')
          ..write('cityEn: $cityEn, ')
          ..write('cityUk: $cityUk, ')
          ..write('timeZone: $timeZone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExchangeRateSnapshotsTable extends ExchangeRateSnapshots
    with TableInfo<$ExchangeRateSnapshotsTable, RateSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExchangeRateSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rateDateMeta = const VerificationMeta(
    'rateDate',
  );
  @override
  late final GeneratedColumn<String> rateDate = GeneratedColumn<String>(
    'rate_date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, source, rateDate, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exchange_rate_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<RateSnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('rate_date')) {
      context.handle(
        _rateDateMeta,
        rateDate.isAcceptableOrUnknown(data['rate_date']!, _rateDateMeta),
      );
    } else if (isInserting) {
      context.missing(_rateDateMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {source, rateDate},
  ];
  @override
  RateSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RateSnapshotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      rateDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rate_date'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $ExchangeRateSnapshotsTable createAlias(String alias) {
    return $ExchangeRateSnapshotsTable(attachedDatabase, alias);
  }
}

class RateSnapshotRow extends DataClass implements Insertable<RateSnapshotRow> {
  final int id;
  final String source;
  final String rateDate;
  final DateTime fetchedAt;
  const RateSnapshotRow({
    required this.id,
    required this.source,
    required this.rateDate,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source'] = Variable<String>(source);
    map['rate_date'] = Variable<String>(rateDate);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ExchangeRateSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return ExchangeRateSnapshotsCompanion(
      id: Value(id),
      source: Value(source),
      rateDate: Value(rateDate),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory RateSnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RateSnapshotRow(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      rateDate: serializer.fromJson<String>(json['rateDate']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String>(source),
      'rateDate': serializer.toJson<String>(rateDate),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  RateSnapshotRow copyWith({
    int? id,
    String? source,
    String? rateDate,
    DateTime? fetchedAt,
  }) => RateSnapshotRow(
    id: id ?? this.id,
    source: source ?? this.source,
    rateDate: rateDate ?? this.rateDate,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  RateSnapshotRow copyWithCompanion(ExchangeRateSnapshotsCompanion data) {
    return RateSnapshotRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      rateDate: data.rateDate.present ? data.rateDate.value : this.rateDate,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RateSnapshotRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('rateDate: $rateDate, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, source, rateDate, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RateSnapshotRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.rateDate == this.rateDate &&
          other.fetchedAt == this.fetchedAt);
}

class ExchangeRateSnapshotsCompanion extends UpdateCompanion<RateSnapshotRow> {
  final Value<int> id;
  final Value<String> source;
  final Value<String> rateDate;
  final Value<DateTime> fetchedAt;
  const ExchangeRateSnapshotsCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.rateDate = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  ExchangeRateSnapshotsCompanion.insert({
    this.id = const Value.absent(),
    required String source,
    required String rateDate,
    required DateTime fetchedAt,
  }) : source = Value(source),
       rateDate = Value(rateDate),
       fetchedAt = Value(fetchedAt);
  static Insertable<RateSnapshotRow> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? rateDate,
    Expression<DateTime>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (rateDate != null) 'rate_date': rateDate,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  ExchangeRateSnapshotsCompanion copyWith({
    Value<int>? id,
    Value<String>? source,
    Value<String>? rateDate,
    Value<DateTime>? fetchedAt,
  }) {
    return ExchangeRateSnapshotsCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      rateDate: rateDate ?? this.rateDate,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rateDate.present) {
      map['rate_date'] = Variable<String>(rateDate.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRateSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('rateDate: $rateDate, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $ExchangeRatesTable extends ExchangeRates
    with TableInfo<$ExchangeRatesTable, RateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExchangeRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _snapshotIdMeta = const VerificationMeta(
    'snapshotId',
  );
  @override
  late final GeneratedColumn<int> snapshotId = GeneratedColumn<int>(
    'snapshot_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exchange_rate_snapshots (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numeratorMeta = const VerificationMeta(
    'numerator',
  );
  @override
  late final GeneratedColumn<String> numerator = GeneratedColumn<String>(
    'numerator',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _denominatorMeta = const VerificationMeta(
    'denominator',
  );
  @override
  late final GeneratedColumn<String> denominator = GeneratedColumn<String>(
    'denominator',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    snapshotId,
    currency,
    numerator,
    denominator,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exchange_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<RateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('snapshot_id')) {
      context.handle(
        _snapshotIdMeta,
        snapshotId.isAcceptableOrUnknown(data['snapshot_id']!, _snapshotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_snapshotIdMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('numerator')) {
      context.handle(
        _numeratorMeta,
        numerator.isAcceptableOrUnknown(data['numerator']!, _numeratorMeta),
      );
    } else if (isInserting) {
      context.missing(_numeratorMeta);
    }
    if (data.containsKey('denominator')) {
      context.handle(
        _denominatorMeta,
        denominator.isAcceptableOrUnknown(
          data['denominator']!,
          _denominatorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_denominatorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {snapshotId, currency};
  @override
  RateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RateRow(
      snapshotId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snapshot_id'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      numerator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numerator'],
      )!,
      denominator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}denominator'],
      )!,
    );
  }

  @override
  $ExchangeRatesTable createAlias(String alias) {
    return $ExchangeRatesTable(attachedDatabase, alias);
  }
}

class RateRow extends DataClass implements Insertable<RateRow> {
  final int snapshotId;
  final String currency;
  final String numerator;
  final String denominator;
  const RateRow({
    required this.snapshotId,
    required this.currency,
    required this.numerator,
    required this.denominator,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['snapshot_id'] = Variable<int>(snapshotId);
    map['currency'] = Variable<String>(currency);
    map['numerator'] = Variable<String>(numerator);
    map['denominator'] = Variable<String>(denominator);
    return map;
  }

  ExchangeRatesCompanion toCompanion(bool nullToAbsent) {
    return ExchangeRatesCompanion(
      snapshotId: Value(snapshotId),
      currency: Value(currency),
      numerator: Value(numerator),
      denominator: Value(denominator),
    );
  }

  factory RateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RateRow(
      snapshotId: serializer.fromJson<int>(json['snapshotId']),
      currency: serializer.fromJson<String>(json['currency']),
      numerator: serializer.fromJson<String>(json['numerator']),
      denominator: serializer.fromJson<String>(json['denominator']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'snapshotId': serializer.toJson<int>(snapshotId),
      'currency': serializer.toJson<String>(currency),
      'numerator': serializer.toJson<String>(numerator),
      'denominator': serializer.toJson<String>(denominator),
    };
  }

  RateRow copyWith({
    int? snapshotId,
    String? currency,
    String? numerator,
    String? denominator,
  }) => RateRow(
    snapshotId: snapshotId ?? this.snapshotId,
    currency: currency ?? this.currency,
    numerator: numerator ?? this.numerator,
    denominator: denominator ?? this.denominator,
  );
  RateRow copyWithCompanion(ExchangeRatesCompanion data) {
    return RateRow(
      snapshotId: data.snapshotId.present
          ? data.snapshotId.value
          : this.snapshotId,
      currency: data.currency.present ? data.currency.value : this.currency,
      numerator: data.numerator.present ? data.numerator.value : this.numerator,
      denominator: data.denominator.present
          ? data.denominator.value
          : this.denominator,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RateRow(')
          ..write('snapshotId: $snapshotId, ')
          ..write('currency: $currency, ')
          ..write('numerator: $numerator, ')
          ..write('denominator: $denominator')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(snapshotId, currency, numerator, denominator);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RateRow &&
          other.snapshotId == this.snapshotId &&
          other.currency == this.currency &&
          other.numerator == this.numerator &&
          other.denominator == this.denominator);
}

class ExchangeRatesCompanion extends UpdateCompanion<RateRow> {
  final Value<int> snapshotId;
  final Value<String> currency;
  final Value<String> numerator;
  final Value<String> denominator;
  final Value<int> rowid;
  const ExchangeRatesCompanion({
    this.snapshotId = const Value.absent(),
    this.currency = const Value.absent(),
    this.numerator = const Value.absent(),
    this.denominator = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExchangeRatesCompanion.insert({
    required int snapshotId,
    required String currency,
    required String numerator,
    required String denominator,
    this.rowid = const Value.absent(),
  }) : snapshotId = Value(snapshotId),
       currency = Value(currency),
       numerator = Value(numerator),
       denominator = Value(denominator);
  static Insertable<RateRow> custom({
    Expression<int>? snapshotId,
    Expression<String>? currency,
    Expression<String>? numerator,
    Expression<String>? denominator,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (snapshotId != null) 'snapshot_id': snapshotId,
      if (currency != null) 'currency': currency,
      if (numerator != null) 'numerator': numerator,
      if (denominator != null) 'denominator': denominator,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExchangeRatesCompanion copyWith({
    Value<int>? snapshotId,
    Value<String>? currency,
    Value<String>? numerator,
    Value<String>? denominator,
    Value<int>? rowid,
  }) {
    return ExchangeRatesCompanion(
      snapshotId: snapshotId ?? this.snapshotId,
      currency: currency ?? this.currency,
      numerator: numerator ?? this.numerator,
      denominator: denominator ?? this.denominator,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (snapshotId.present) {
      map['snapshot_id'] = Variable<int>(snapshotId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (numerator.present) {
      map['numerator'] = Variable<String>(numerator.value);
    }
    if (denominator.present) {
      map['denominator'] = Variable<String>(denominator.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRatesCompanion(')
          ..write('snapshotId: $snapshotId, ')
          ..write('currency: $currency, ')
          ..write('numerator: $numerator, ')
          ..write('denominator: $denominator, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $WatchesTable watches = $WatchesTable(this);
  late final $AlertRulesTable alertRules = $AlertRulesTable(this);
  late final $PriceObservationsTable priceObservations =
      $PriceObservationsTable(this);
  late final $ThresholdStatesTable thresholdStates = $ThresholdStatesTable(
    this,
  );
  late final $NotificationDeliveriesTable notificationDeliveries =
      $NotificationDeliveriesTable(this);
  late final $AirportsTable airports = $AirportsTable(this);
  late final $ExchangeRateSnapshotsTable exchangeRateSnapshots =
      $ExchangeRateSnapshotsTable(this);
  late final $ExchangeRatesTable exchangeRates = $ExchangeRatesTable(this);
  late final Index watchesProfileStatus = Index(
    'watches_profile_status',
    'CREATE INDEX watches_profile_status ON watches (profile_id, status)',
  );
  late final Index obsWatchKeyTime = Index(
    'obs_watch_key_time',
    'CREATE INDEX obs_watch_key_time ON price_observations (watch_id, comparability_key, observed_at)',
  );
  late final Index obsProfileTime = Index(
    'obs_profile_time',
    'CREATE INDEX obs_profile_time ON price_observations (profile_id, observed_at)',
  );
  late final Index deliveriesWatchTime = Index(
    'deliveries_watch_time',
    'CREATE INDEX deliveries_watch_time ON notification_deliveries (watch_id, created_at)',
  );
  late final Index airportsCity = Index(
    'airports_city',
    'CREATE INDEX airports_city ON airports (city_iata)',
  );
  late final Index airportsCountry = Index(
    'airports_country',
    'CREATE INDEX airports_country ON airports (country_code)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    watches,
    alertRules,
    priceObservations,
    thresholdStates,
    notificationDeliveries,
    airports,
    exchangeRateSnapshots,
    exchangeRates,
    watchesProfileStatus,
    obsWatchKeyTime,
    obsProfileTime,
    deliveriesWatchTime,
    airportsCity,
    airportsCountry,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('watches', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'watches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('alert_rules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'watches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('price_observations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('price_observations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'watches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('threshold_states', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notification_deliveries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'watches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notification_deliveries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'price_observations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notification_deliveries', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exchange_rate_snapshots',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exchange_rates', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String id,
  required ProfileKind kind,
  Value<String?> displayName,
  Value<String?> authUserId,
  required String locale,
  required String displayCurrency,
  required String market,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> id,
  Value<ProfileKind> kind,
  Value<String?> displayName,
  Value<String?> authUserId,
  Value<String> locale,
  Value<String> displayCurrency,
  Value<String> market,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$ProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $ProfilesTable, ProfileRow> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WatchesTable, List<WatchRow>> _watchesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.watches,
    aliasName: 'profiles__id__watches__profile_id',
  );

  $$WatchesTableProcessedTableManager get watchesRefs {
    final manager = $$WatchesTableTableManager(
      $_db,
      $_db.watches,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_watchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PriceObservationsTable, List<ObservationRow>>
  _priceObservationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.priceObservations,
        aliasName: 'profiles__id__price_observations__profile_id',
      );

  $$PriceObservationsTableProcessedTableManager get priceObservationsRefs {
    final manager = $$PriceObservationsTableTableManager(
      $_db,
      $_db.priceObservations,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _priceObservationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotificationDeliveriesTable, List<DeliveryRow>>
  _notificationDeliveriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.notificationDeliveries,
        aliasName: 'profiles__id__notification_deliveries__profile_id',
      );

  $$NotificationDeliveriesTableProcessedTableManager
  get notificationDeliveriesRefs {
    final manager = $$NotificationDeliveriesTableTableManager(
      $_db,
      $_db.notificationDeliveries,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _notificationDeliveriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProfileKind, ProfileKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authUserId => $composableBuilder(
    column: $table.authUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayCurrency => $composableBuilder(
    column: $table.displayCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> watchesRefs(
    Expression<bool> Function($$WatchesTableFilterComposer f) f,
  ) {
    final $$WatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableFilterComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> priceObservationsRefs(
    Expression<bool> Function($$PriceObservationsTableFilterComposer f) f,
  ) {
    final $$PriceObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceObservations,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceObservationsTableFilterComposer(
            $db: $db,
            $table: $db.priceObservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notificationDeliveriesRefs(
    Expression<bool> Function($$NotificationDeliveriesTableFilterComposer f) f,
  ) {
    final $$NotificationDeliveriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationDeliveries,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationDeliveriesTableFilterComposer(
                $db: $db,
                $table: $db.notificationDeliveries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authUserId => $composableBuilder(
    column: $table.authUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayCurrency => $composableBuilder(
    column: $table.displayCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProfileKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authUserId => $composableBuilder(
    column: $table.authUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get displayCurrency => $composableBuilder(
    column: $table.displayCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get market =>
      $composableBuilder(column: $table.market, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> watchesRefs<T extends Object>(
    Expression<T> Function($$WatchesTableAnnotationComposer a) f,
  ) {
    final $$WatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> priceObservationsRefs<T extends Object>(
    Expression<T> Function($$PriceObservationsTableAnnotationComposer a) f,
  ) {
    final $$PriceObservationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.priceObservations,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PriceObservationsTableAnnotationComposer(
                $db: $db,
                $table: $db.priceObservations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> notificationDeliveriesRefs<T extends Object>(
    Expression<T> Function($$NotificationDeliveriesTableAnnotationComposer a) f,
  ) {
    final $$NotificationDeliveriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationDeliveries,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationDeliveriesTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationDeliveries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          ProfileRow,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (ProfileRow, $$ProfilesTableReferences),
          ProfileRow,
          PrefetchHooks Function({
            bool watchesRefs,
            bool priceObservationsRefs,
            bool notificationDeliveriesRefs,
          })
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<ProfileKind> kind = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> authUserId = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> displayCurrency = const Value.absent(),
                Value<String> market = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                kind: kind,
                displayName: displayName,
                authUserId: authUserId,
                locale: locale,
                displayCurrency: displayCurrency,
                market: market,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required ProfileKind kind,
                Value<String?> displayName = const Value.absent(),
                Value<String?> authUserId = const Value.absent(),
                required String locale,
                required String displayCurrency,
                required String market,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                kind: kind,
                displayName: displayName,
                authUserId: authUserId,
                locale: locale,
                displayCurrency: displayCurrency,
                market: market,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, ProfileRow>(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                watchesRefs = false,
                priceObservationsRefs = false,
                notificationDeliveriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (watchesRefs) db.watches,
                    if (priceObservationsRefs) db.priceObservations,
                    if (notificationDeliveriesRefs) db.notificationDeliveries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (watchesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          WatchRow,
                          $WatchesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._watchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).watchesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (priceObservationsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          ObservationRow,
                          $PriceObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._priceObservationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).priceObservationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (notificationDeliveriesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          DeliveryRow,
                          $NotificationDeliveriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._notificationDeliveriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationDeliveriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      ProfileRow,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (ProfileRow, $$ProfilesTableReferences),
      ProfileRow,
      PrefetchHooks Function({
        bool watchesRefs,
        bool priceObservationsRefs,
        bool notificationDeliveriesRefs,
      })
    >;
typedef $$WatchesTableCreateCompanionBuilder = WatchesCompanion Function({
  required String id,
  required String profileId,
  required WatchStatus status,
  required PlaceKind originKind,
  required String originCode,
  required PlaceKind destinationKind,
  required String destinationCode,
  required TripType tripType,
  required String outboundDate,
  required int outboundFlexDays,
  Value<String?> inboundDate,
  Value<int?> inboundFlexDays,
  required int adults,
  Value<String> childAges,
  required CabinClass cabin,
  required String market,
  required String displayCurrency,
  required String comparabilitySignature,
  Value<DateTime?> lastCheckedAt,
  Value<DateTime?> lastSuccessAt,
  Value<String?> lastErrorCode,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$WatchesTableUpdateCompanionBuilder = WatchesCompanion Function({
  Value<String> id,
  Value<String> profileId,
  Value<WatchStatus> status,
  Value<PlaceKind> originKind,
  Value<String> originCode,
  Value<PlaceKind> destinationKind,
  Value<String> destinationCode,
  Value<TripType> tripType,
  Value<String> outboundDate,
  Value<int> outboundFlexDays,
  Value<String?> inboundDate,
  Value<int?> inboundFlexDays,
  Value<int> adults,
  Value<String> childAges,
  Value<CabinClass> cabin,
  Value<String> market,
  Value<String> displayCurrency,
  Value<String> comparabilitySignature,
  Value<DateTime?> lastCheckedAt,
  Value<DateTime?> lastSuccessAt,
  Value<String?> lastErrorCode,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$WatchesTableReferences
    extends BaseReferences<_$AppDatabase, $WatchesTable, WatchRow> {
  $$WatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('watches__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AlertRulesTable, List<AlertRuleRow>>
  _alertRulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alertRules,
    aliasName: 'watches__id__alert_rules__watch_id',
  );

  $$AlertRulesTableProcessedTableManager get alertRulesRefs {
    final manager = $$AlertRulesTableTableManager(
      $_db,
      $_db.alertRules,
    ).filter((f) => f.watchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_alertRulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PriceObservationsTable, List<ObservationRow>>
  _priceObservationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.priceObservations,
        aliasName: 'watches__id__price_observations__watch_id',
      );

  $$PriceObservationsTableProcessedTableManager get priceObservationsRefs {
    final manager = $$PriceObservationsTableTableManager(
      $_db,
      $_db.priceObservations,
    ).filter((f) => f.watchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _priceObservationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ThresholdStatesTable, List<ThresholdStateRow>>
  _thresholdStatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.thresholdStates,
    aliasName: 'watches__id__threshold_states__watch_id',
  );

  $$ThresholdStatesTableProcessedTableManager get thresholdStatesRefs {
    final manager = $$ThresholdStatesTableTableManager(
      $_db,
      $_db.thresholdStates,
    ).filter((f) => f.watchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _thresholdStatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotificationDeliveriesTable, List<DeliveryRow>>
  _notificationDeliveriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.notificationDeliveries,
        aliasName: 'watches__id__notification_deliveries__watch_id',
      );

  $$NotificationDeliveriesTableProcessedTableManager
  get notificationDeliveriesRefs {
    final manager = $$NotificationDeliveriesTableTableManager(
      $_db,
      $_db.notificationDeliveries,
    ).filter((f) => f.watchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _notificationDeliveriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WatchesTableFilterComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<WatchStatus, WatchStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<PlaceKind, PlaceKind, String> get originKind =>
      $composableBuilder(
        column: $table.originKind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get originCode => $composableBuilder(
    column: $table.originCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PlaceKind, PlaceKind, String>
  get destinationKind => $composableBuilder(
    column: $table.destinationKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get destinationCode => $composableBuilder(
    column: $table.destinationCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TripType, TripType, String> get tripType =>
      $composableBuilder(
        column: $table.tripType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get outboundDate => $composableBuilder(
    column: $table.outboundDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outboundFlexDays => $composableBuilder(
    column: $table.outboundFlexDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inboundDate => $composableBuilder(
    column: $table.inboundDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inboundFlexDays => $composableBuilder(
    column: $table.inboundFlexDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get adults => $composableBuilder(
    column: $table.adults,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childAges => $composableBuilder(
    column: $table.childAges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CabinClass, CabinClass, String> get cabin =>
      $composableBuilder(
        column: $table.cabin,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayCurrency => $composableBuilder(
    column: $table.displayCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comparabilitySignature => $composableBuilder(
    column: $table.comparabilitySignature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> alertRulesRefs(
    Expression<bool> Function($$AlertRulesTableFilterComposer f) f,
  ) {
    final $$AlertRulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertRules,
      getReferencedColumn: (t) => t.watchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertRulesTableFilterComposer(
            $db: $db,
            $table: $db.alertRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> priceObservationsRefs(
    Expression<bool> Function($$PriceObservationsTableFilterComposer f) f,
  ) {
    final $$PriceObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceObservations,
      getReferencedColumn: (t) => t.watchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceObservationsTableFilterComposer(
            $db: $db,
            $table: $db.priceObservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> thresholdStatesRefs(
    Expression<bool> Function($$ThresholdStatesTableFilterComposer f) f,
  ) {
    final $$ThresholdStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.thresholdStates,
      getReferencedColumn: (t) => t.watchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThresholdStatesTableFilterComposer(
            $db: $db,
            $table: $db.thresholdStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notificationDeliveriesRefs(
    Expression<bool> Function($$NotificationDeliveriesTableFilterComposer f) f,
  ) {
    final $$NotificationDeliveriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationDeliveries,
          getReferencedColumn: (t) => t.watchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationDeliveriesTableFilterComposer(
                $db: $db,
                $table: $db.notificationDeliveries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originKind => $composableBuilder(
    column: $table.originKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originCode => $composableBuilder(
    column: $table.originCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationKind => $composableBuilder(
    column: $table.destinationKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationCode => $composableBuilder(
    column: $table.destinationCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tripType => $composableBuilder(
    column: $table.tripType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outboundDate => $composableBuilder(
    column: $table.outboundDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outboundFlexDays => $composableBuilder(
    column: $table.outboundFlexDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inboundDate => $composableBuilder(
    column: $table.inboundDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inboundFlexDays => $composableBuilder(
    column: $table.inboundFlexDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get adults => $composableBuilder(
    column: $table.adults,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childAges => $composableBuilder(
    column: $table.childAges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cabin => $composableBuilder(
    column: $table.cabin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get market => $composableBuilder(
    column: $table.market,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayCurrency => $composableBuilder(
    column: $table.displayCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comparabilitySignature => $composableBuilder(
    column: $table.comparabilitySignature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<WatchStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlaceKind, String> get originKind =>
      $composableBuilder(
        column: $table.originKind,
        builder: (column) => column,
      );

  GeneratedColumn<String> get originCode => $composableBuilder(
    column: $table.originCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PlaceKind, String> get destinationKind =>
      $composableBuilder(
        column: $table.destinationKind,
        builder: (column) => column,
      );

  GeneratedColumn<String> get destinationCode => $composableBuilder(
    column: $table.destinationCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<TripType, String> get tripType =>
      $composableBuilder(column: $table.tripType, builder: (column) => column);

  GeneratedColumn<String> get outboundDate => $composableBuilder(
    column: $table.outboundDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outboundFlexDays => $composableBuilder(
    column: $table.outboundFlexDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inboundDate => $composableBuilder(
    column: $table.inboundDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get inboundFlexDays => $composableBuilder(
    column: $table.inboundFlexDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get adults =>
      $composableBuilder(column: $table.adults, builder: (column) => column);

  GeneratedColumn<String> get childAges =>
      $composableBuilder(column: $table.childAges, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CabinClass, String> get cabin =>
      $composableBuilder(column: $table.cabin, builder: (column) => column);

  GeneratedColumn<String> get market =>
      $composableBuilder(column: $table.market, builder: (column) => column);

  GeneratedColumn<String> get displayCurrency => $composableBuilder(
    column: $table.displayCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comparabilitySignature => $composableBuilder(
    column: $table.comparabilitySignature,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> alertRulesRefs<T extends Object>(
    Expression<T> Function($$AlertRulesTableAnnotationComposer a) f,
  ) {
    final $$AlertRulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertRules,
      getReferencedColumn: (t) => t.watchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertRulesTableAnnotationComposer(
            $db: $db,
            $table: $db.alertRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> priceObservationsRefs<T extends Object>(
    Expression<T> Function($$PriceObservationsTableAnnotationComposer a) f,
  ) {
    final $$PriceObservationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.priceObservations,
          getReferencedColumn: (t) => t.watchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PriceObservationsTableAnnotationComposer(
                $db: $db,
                $table: $db.priceObservations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> thresholdStatesRefs<T extends Object>(
    Expression<T> Function($$ThresholdStatesTableAnnotationComposer a) f,
  ) {
    final $$ThresholdStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.thresholdStates,
      getReferencedColumn: (t) => t.watchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThresholdStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.thresholdStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notificationDeliveriesRefs<T extends Object>(
    Expression<T> Function($$NotificationDeliveriesTableAnnotationComposer a) f,
  ) {
    final $$NotificationDeliveriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationDeliveries,
          getReferencedColumn: (t) => t.watchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationDeliveriesTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationDeliveries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchesTable,
          WatchRow,
          $$WatchesTableFilterComposer,
          $$WatchesTableOrderingComposer,
          $$WatchesTableAnnotationComposer,
          $$WatchesTableCreateCompanionBuilder,
          $$WatchesTableUpdateCompanionBuilder,
          (WatchRow, $$WatchesTableReferences),
          WatchRow,
          PrefetchHooks Function({
            bool profileId,
            bool alertRulesRefs,
            bool priceObservationsRefs,
            bool thresholdStatesRefs,
            bool notificationDeliveriesRefs,
          })
        > {
  $$WatchesTableTableManager(_$AppDatabase db, $WatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<WatchStatus> status = const Value.absent(),
                Value<PlaceKind> originKind = const Value.absent(),
                Value<String> originCode = const Value.absent(),
                Value<PlaceKind> destinationKind = const Value.absent(),
                Value<String> destinationCode = const Value.absent(),
                Value<TripType> tripType = const Value.absent(),
                Value<String> outboundDate = const Value.absent(),
                Value<int> outboundFlexDays = const Value.absent(),
                Value<String?> inboundDate = const Value.absent(),
                Value<int?> inboundFlexDays = const Value.absent(),
                Value<int> adults = const Value.absent(),
                Value<String> childAges = const Value.absent(),
                Value<CabinClass> cabin = const Value.absent(),
                Value<String> market = const Value.absent(),
                Value<String> displayCurrency = const Value.absent(),
                Value<String> comparabilitySignature = const Value.absent(),
                Value<DateTime?> lastCheckedAt = const Value.absent(),
                Value<DateTime?> lastSuccessAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchesCompanion(
                id: id,
                profileId: profileId,
                status: status,
                originKind: originKind,
                originCode: originCode,
                destinationKind: destinationKind,
                destinationCode: destinationCode,
                tripType: tripType,
                outboundDate: outboundDate,
                outboundFlexDays: outboundFlexDays,
                inboundDate: inboundDate,
                inboundFlexDays: inboundFlexDays,
                adults: adults,
                childAges: childAges,
                cabin: cabin,
                market: market,
                displayCurrency: displayCurrency,
                comparabilitySignature: comparabilitySignature,
                lastCheckedAt: lastCheckedAt,
                lastSuccessAt: lastSuccessAt,
                lastErrorCode: lastErrorCode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required WatchStatus status,
                required PlaceKind originKind,
                required String originCode,
                required PlaceKind destinationKind,
                required String destinationCode,
                required TripType tripType,
                required String outboundDate,
                required int outboundFlexDays,
                Value<String?> inboundDate = const Value.absent(),
                Value<int?> inboundFlexDays = const Value.absent(),
                required int adults,
                Value<String> childAges = const Value.absent(),
                required CabinClass cabin,
                required String market,
                required String displayCurrency,
                required String comparabilitySignature,
                Value<DateTime?> lastCheckedAt = const Value.absent(),
                Value<DateTime?> lastSuccessAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WatchesCompanion.insert(
                id: id,
                profileId: profileId,
                status: status,
                originKind: originKind,
                originCode: originCode,
                destinationKind: destinationKind,
                destinationCode: destinationCode,
                tripType: tripType,
                outboundDate: outboundDate,
                outboundFlexDays: outboundFlexDays,
                inboundDate: inboundDate,
                inboundFlexDays: inboundFlexDays,
                adults: adults,
                childAges: childAges,
                cabin: cabin,
                market: market,
                displayCurrency: displayCurrency,
                comparabilitySignature: comparabilitySignature,
                lastCheckedAt: lastCheckedAt,
                lastSuccessAt: lastSuccessAt,
                lastErrorCode: lastErrorCode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchesTable, WatchRow>(table),
                  $$WatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileId = false,
                alertRulesRefs = false,
                priceObservationsRefs = false,
                thresholdStatesRefs = false,
                notificationDeliveriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (alertRulesRefs) db.alertRules,
                    if (priceObservationsRefs) db.priceObservations,
                    if (thresholdStatesRefs) db.thresholdStates,
                    if (notificationDeliveriesRefs) db.notificationDeliveries,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$WatchesTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$WatchesTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (alertRulesRefs)
                        await $_getPrefetchedDataByColumns<
                          WatchRow,
                          $WatchesTable,
                          AlertRuleRow,
                          $AlertRulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WatchesTableReferences
                              ._alertRulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).alertRulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'watch_id',
                          typedResults: items,
                        ),
                      if (priceObservationsRefs)
                        await $_getPrefetchedDataByColumns<
                          WatchRow,
                          $WatchesTable,
                          ObservationRow,
                          $PriceObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WatchesTableReferences
                              ._priceObservationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).priceObservationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'watch_id',
                          typedResults: items,
                        ),
                      if (thresholdStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          WatchRow,
                          $WatchesTable,
                          ThresholdStateRow,
                          $ThresholdStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WatchesTableReferences
                              ._thresholdStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).thresholdStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'watch_id',
                          typedResults: items,
                        ),
                      if (notificationDeliveriesRefs)
                        await $_getPrefetchedDataByColumns<
                          WatchRow,
                          $WatchesTable,
                          DeliveryRow,
                          $NotificationDeliveriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WatchesTableReferences
                              ._notificationDeliveriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationDeliveriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'watch_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchesTable,
      WatchRow,
      $$WatchesTableFilterComposer,
      $$WatchesTableOrderingComposer,
      $$WatchesTableAnnotationComposer,
      $$WatchesTableCreateCompanionBuilder,
      $$WatchesTableUpdateCompanionBuilder,
      (WatchRow, $$WatchesTableReferences),
      WatchRow,
      PrefetchHooks Function({
        bool profileId,
        bool alertRulesRefs,
        bool priceObservationsRefs,
        bool thresholdStatesRefs,
        bool notificationDeliveriesRefs,
      })
    >;
typedef $$AlertRulesTableCreateCompanionBuilder = AlertRulesCompanion Function({
  required String watchId,
  Value<int> dropThresholdBp,
  Value<int?> urgentMaxMinor,
  Value<String?> urgentMaxCurrency,
  Value<int> alternativeDateDays,
  Value<int> dropCooldownMinutes,
  Value<int> maxAlertsPer24h,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$AlertRulesTableUpdateCompanionBuilder = AlertRulesCompanion Function({
  Value<String> watchId,
  Value<int> dropThresholdBp,
  Value<int?> urgentMaxMinor,
  Value<String?> urgentMaxCurrency,
  Value<int> alternativeDateDays,
  Value<int> dropCooldownMinutes,
  Value<int> maxAlertsPer24h,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$AlertRulesTableReferences
    extends BaseReferences<_$AppDatabase, $AlertRulesTable, AlertRuleRow> {
  $$AlertRulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WatchesTable _watchIdTable(_$AppDatabase db) =>
      db.watches.createAlias('alert_rules__watch_id__watches__id');

  $$WatchesTableProcessedTableManager get watchId {
    final $_column = $_itemColumn<String>('watch_id')!;

    final manager = $$WatchesTableTableManager(
      $_db,
      $_db.watches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_watchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlertRulesTableFilterComposer
    extends Composer<_$AppDatabase, $AlertRulesTable> {
  $$AlertRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dropThresholdBp => $composableBuilder(
    column: $table.dropThresholdBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgentMaxMinor => $composableBuilder(
    column: $table.urgentMaxMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urgentMaxCurrency => $composableBuilder(
    column: $table.urgentMaxCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alternativeDateDays => $composableBuilder(
    column: $table.alternativeDateDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dropCooldownMinutes => $composableBuilder(
    column: $table.dropCooldownMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxAlertsPer24h => $composableBuilder(
    column: $table.maxAlertsPer24h,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WatchesTableFilterComposer get watchId {
    final $$WatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableFilterComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertRulesTable> {
  $$AlertRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dropThresholdBp => $composableBuilder(
    column: $table.dropThresholdBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgentMaxMinor => $composableBuilder(
    column: $table.urgentMaxMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urgentMaxCurrency => $composableBuilder(
    column: $table.urgentMaxCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alternativeDateDays => $composableBuilder(
    column: $table.alternativeDateDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dropCooldownMinutes => $composableBuilder(
    column: $table.dropCooldownMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxAlertsPer24h => $composableBuilder(
    column: $table.maxAlertsPer24h,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WatchesTableOrderingComposer get watchId {
    final $$WatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableOrderingComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertRulesTable> {
  $$AlertRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dropThresholdBp => $composableBuilder(
    column: $table.dropThresholdBp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get urgentMaxMinor => $composableBuilder(
    column: $table.urgentMaxMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get urgentMaxCurrency => $composableBuilder(
    column: $table.urgentMaxCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get alternativeDateDays => $composableBuilder(
    column: $table.alternativeDateDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dropCooldownMinutes => $composableBuilder(
    column: $table.dropCooldownMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxAlertsPer24h => $composableBuilder(
    column: $table.maxAlertsPer24h,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$WatchesTableAnnotationComposer get watchId {
    final $$WatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertRulesTable,
          AlertRuleRow,
          $$AlertRulesTableFilterComposer,
          $$AlertRulesTableOrderingComposer,
          $$AlertRulesTableAnnotationComposer,
          $$AlertRulesTableCreateCompanionBuilder,
          $$AlertRulesTableUpdateCompanionBuilder,
          (AlertRuleRow, $$AlertRulesTableReferences),
          AlertRuleRow,
          PrefetchHooks Function({bool watchId})
        > {
  $$AlertRulesTableTableManager(_$AppDatabase db, $AlertRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> watchId = const Value.absent(),
                Value<int> dropThresholdBp = const Value.absent(),
                Value<int?> urgentMaxMinor = const Value.absent(),
                Value<String?> urgentMaxCurrency = const Value.absent(),
                Value<int> alternativeDateDays = const Value.absent(),
                Value<int> dropCooldownMinutes = const Value.absent(),
                Value<int> maxAlertsPer24h = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlertRulesCompanion(
                watchId: watchId,
                dropThresholdBp: dropThresholdBp,
                urgentMaxMinor: urgentMaxMinor,
                urgentMaxCurrency: urgentMaxCurrency,
                alternativeDateDays: alternativeDateDays,
                dropCooldownMinutes: dropCooldownMinutes,
                maxAlertsPer24h: maxAlertsPer24h,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String watchId,
                Value<int> dropThresholdBp = const Value.absent(),
                Value<int?> urgentMaxMinor = const Value.absent(),
                Value<String?> urgentMaxCurrency = const Value.absent(),
                Value<int> alternativeDateDays = const Value.absent(),
                Value<int> dropCooldownMinutes = const Value.absent(),
                Value<int> maxAlertsPer24h = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AlertRulesCompanion.insert(
                watchId: watchId,
                dropThresholdBp: dropThresholdBp,
                urgentMaxMinor: urgentMaxMinor,
                urgentMaxCurrency: urgentMaxCurrency,
                alternativeDateDays: alternativeDateDays,
                dropCooldownMinutes: dropCooldownMinutes,
                maxAlertsPer24h: maxAlertsPer24h,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertRulesTable, AlertRuleRow>(table),
                  $$AlertRulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({watchId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (watchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.watchId,
                        referencedTable: $$AlertRulesTableReferences
                            ._watchIdTable(db),
                        referencedColumn: $$AlertRulesTableReferences
                            ._watchIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AlertRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertRulesTable,
      AlertRuleRow,
      $$AlertRulesTableFilterComposer,
      $$AlertRulesTableOrderingComposer,
      $$AlertRulesTableAnnotationComposer,
      $$AlertRulesTableCreateCompanionBuilder,
      $$AlertRulesTableUpdateCompanionBuilder,
      (AlertRuleRow, $$AlertRulesTableReferences),
      AlertRuleRow,
      PrefetchHooks Function({bool watchId})
    >;
typedef $$PriceObservationsTableCreateCompanionBuilder =
    PriceObservationsCompanion Function({
      required String id,
      required String watchId,
      required String profileId,
      required String providerId,
      required ProviderDataKind dataKind,
      required String comparabilityKey,
      required String outboundDate,
      Value<String?> inboundDate,
      required int totalMinor,
      required String currency,
      required int passengerCount,
      required PriceCompleteness completeness,
      required int outboundStops,
      Value<int?> inboundStops,
      required DateTime departureAt,
      required String carriers,
      required String sellerName,
      required String sellerUrl,
      required DateTime observedAt,
      Value<DateTime?> pinnedAt,
      Value<int> rowid,
    });
typedef $$PriceObservationsTableUpdateCompanionBuilder =
    PriceObservationsCompanion Function({
      Value<String> id,
      Value<String> watchId,
      Value<String> profileId,
      Value<String> providerId,
      Value<ProviderDataKind> dataKind,
      Value<String> comparabilityKey,
      Value<String> outboundDate,
      Value<String?> inboundDate,
      Value<int> totalMinor,
      Value<String> currency,
      Value<int> passengerCount,
      Value<PriceCompleteness> completeness,
      Value<int> outboundStops,
      Value<int?> inboundStops,
      Value<DateTime> departureAt,
      Value<String> carriers,
      Value<String> sellerName,
      Value<String> sellerUrl,
      Value<DateTime> observedAt,
      Value<DateTime?> pinnedAt,
      Value<int> rowid,
    });

final class $$PriceObservationsTableReferences
    extends
        BaseReferences<_$AppDatabase, $PriceObservationsTable, ObservationRow> {
  $$PriceObservationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WatchesTable _watchIdTable(_$AppDatabase db) =>
      db.watches.createAlias('price_observations__watch_id__watches__id');

  $$WatchesTableProcessedTableManager get watchId {
    final $_column = $_itemColumn<String>('watch_id')!;

    final manager = $$WatchesTableTableManager(
      $_db,
      $_db.watches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_watchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('price_observations__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$NotificationDeliveriesTable, List<DeliveryRow>>
  _notificationDeliveriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.notificationDeliveries,
        aliasName:
            'price_observations__id__notification_deliveries__observation_id',
      );

  $$NotificationDeliveriesTableProcessedTableManager
  get notificationDeliveriesRefs {
    final manager = $$NotificationDeliveriesTableTableManager(
      $_db,
      $_db.notificationDeliveries,
    ).filter((f) => f.observationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _notificationDeliveriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PriceObservationsTableFilterComposer
    extends Composer<_$AppDatabase, $PriceObservationsTable> {
  $$PriceObservationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProviderDataKind, ProviderDataKind, String>
  get dataKind => $composableBuilder(
    column: $table.dataKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get comparabilityKey => $composableBuilder(
    column: $table.comparabilityKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outboundDate => $composableBuilder(
    column: $table.outboundDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inboundDate => $composableBuilder(
    column: $table.inboundDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMinor => $composableBuilder(
    column: $table.totalMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get passengerCount => $composableBuilder(
    column: $table.passengerCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PriceCompleteness, PriceCompleteness, String>
  get completeness => $composableBuilder(
    column: $table.completeness,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get outboundStops => $composableBuilder(
    column: $table.outboundStops,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inboundStops => $composableBuilder(
    column: $table.inboundStops,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get departureAt => $composableBuilder(
    column: $table.departureAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carriers => $composableBuilder(
    column: $table.carriers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sellerName => $composableBuilder(
    column: $table.sellerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sellerUrl => $composableBuilder(
    column: $table.sellerUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pinnedAt => $composableBuilder(
    column: $table.pinnedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WatchesTableFilterComposer get watchId {
    final $$WatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableFilterComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> notificationDeliveriesRefs(
    Expression<bool> Function($$NotificationDeliveriesTableFilterComposer f) f,
  ) {
    final $$NotificationDeliveriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationDeliveries,
          getReferencedColumn: (t) => t.observationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationDeliveriesTableFilterComposer(
                $db: $db,
                $table: $db.notificationDeliveries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PriceObservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceObservationsTable> {
  $$PriceObservationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataKind => $composableBuilder(
    column: $table.dataKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comparabilityKey => $composableBuilder(
    column: $table.comparabilityKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outboundDate => $composableBuilder(
    column: $table.outboundDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inboundDate => $composableBuilder(
    column: $table.inboundDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMinor => $composableBuilder(
    column: $table.totalMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get passengerCount => $composableBuilder(
    column: $table.passengerCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completeness => $composableBuilder(
    column: $table.completeness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outboundStops => $composableBuilder(
    column: $table.outboundStops,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inboundStops => $composableBuilder(
    column: $table.inboundStops,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get departureAt => $composableBuilder(
    column: $table.departureAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carriers => $composableBuilder(
    column: $table.carriers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sellerName => $composableBuilder(
    column: $table.sellerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sellerUrl => $composableBuilder(
    column: $table.sellerUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pinnedAt => $composableBuilder(
    column: $table.pinnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WatchesTableOrderingComposer get watchId {
    final $$WatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableOrderingComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceObservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceObservationsTable> {
  $$PriceObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ProviderDataKind, String> get dataKind =>
      $composableBuilder(column: $table.dataKind, builder: (column) => column);

  GeneratedColumn<String> get comparabilityKey => $composableBuilder(
    column: $table.comparabilityKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get outboundDate => $composableBuilder(
    column: $table.outboundDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inboundDate => $composableBuilder(
    column: $table.inboundDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalMinor => $composableBuilder(
    column: $table.totalMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get passengerCount => $composableBuilder(
    column: $table.passengerCount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PriceCompleteness, String>
  get completeness => $composableBuilder(
    column: $table.completeness,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outboundStops => $composableBuilder(
    column: $table.outboundStops,
    builder: (column) => column,
  );

  GeneratedColumn<int> get inboundStops => $composableBuilder(
    column: $table.inboundStops,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get departureAt => $composableBuilder(
    column: $table.departureAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get carriers =>
      $composableBuilder(column: $table.carriers, builder: (column) => column);

  GeneratedColumn<String> get sellerName => $composableBuilder(
    column: $table.sellerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sellerUrl =>
      $composableBuilder(column: $table.sellerUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pinnedAt =>
      $composableBuilder(column: $table.pinnedAt, builder: (column) => column);

  $$WatchesTableAnnotationComposer get watchId {
    final $$WatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> notificationDeliveriesRefs<T extends Object>(
    Expression<T> Function($$NotificationDeliveriesTableAnnotationComposer a) f,
  ) {
    final $$NotificationDeliveriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationDeliveries,
          getReferencedColumn: (t) => t.observationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationDeliveriesTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationDeliveries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PriceObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceObservationsTable,
          ObservationRow,
          $$PriceObservationsTableFilterComposer,
          $$PriceObservationsTableOrderingComposer,
          $$PriceObservationsTableAnnotationComposer,
          $$PriceObservationsTableCreateCompanionBuilder,
          $$PriceObservationsTableUpdateCompanionBuilder,
          (ObservationRow, $$PriceObservationsTableReferences),
          ObservationRow,
          PrefetchHooks Function({
            bool watchId,
            bool profileId,
            bool notificationDeliveriesRefs,
          })
        > {
  $$PriceObservationsTableTableManager(
    _$AppDatabase db,
    $PriceObservationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceObservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceObservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceObservationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> watchId = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> providerId = const Value.absent(),
                Value<ProviderDataKind> dataKind = const Value.absent(),
                Value<String> comparabilityKey = const Value.absent(),
                Value<String> outboundDate = const Value.absent(),
                Value<String?> inboundDate = const Value.absent(),
                Value<int> totalMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> passengerCount = const Value.absent(),
                Value<PriceCompleteness> completeness = const Value.absent(),
                Value<int> outboundStops = const Value.absent(),
                Value<int?> inboundStops = const Value.absent(),
                Value<DateTime> departureAt = const Value.absent(),
                Value<String> carriers = const Value.absent(),
                Value<String> sellerName = const Value.absent(),
                Value<String> sellerUrl = const Value.absent(),
                Value<DateTime> observedAt = const Value.absent(),
                Value<DateTime?> pinnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PriceObservationsCompanion(
                id: id,
                watchId: watchId,
                profileId: profileId,
                providerId: providerId,
                dataKind: dataKind,
                comparabilityKey: comparabilityKey,
                outboundDate: outboundDate,
                inboundDate: inboundDate,
                totalMinor: totalMinor,
                currency: currency,
                passengerCount: passengerCount,
                completeness: completeness,
                outboundStops: outboundStops,
                inboundStops: inboundStops,
                departureAt: departureAt,
                carriers: carriers,
                sellerName: sellerName,
                sellerUrl: sellerUrl,
                observedAt: observedAt,
                pinnedAt: pinnedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String watchId,
                required String profileId,
                required String providerId,
                required ProviderDataKind dataKind,
                required String comparabilityKey,
                required String outboundDate,
                Value<String?> inboundDate = const Value.absent(),
                required int totalMinor,
                required String currency,
                required int passengerCount,
                required PriceCompleteness completeness,
                required int outboundStops,
                Value<int?> inboundStops = const Value.absent(),
                required DateTime departureAt,
                required String carriers,
                required String sellerName,
                required String sellerUrl,
                required DateTime observedAt,
                Value<DateTime?> pinnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PriceObservationsCompanion.insert(
                id: id,
                watchId: watchId,
                profileId: profileId,
                providerId: providerId,
                dataKind: dataKind,
                comparabilityKey: comparabilityKey,
                outboundDate: outboundDate,
                inboundDate: inboundDate,
                totalMinor: totalMinor,
                currency: currency,
                passengerCount: passengerCount,
                completeness: completeness,
                outboundStops: outboundStops,
                inboundStops: inboundStops,
                departureAt: departureAt,
                carriers: carriers,
                sellerName: sellerName,
                sellerUrl: sellerUrl,
                observedAt: observedAt,
                pinnedAt: pinnedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PriceObservationsTable, ObservationRow>(table),
                  $$PriceObservationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                watchId = false,
                profileId = false,
                notificationDeliveriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (notificationDeliveriesRefs) db.notificationDeliveries,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (watchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.watchId,
                            referencedTable: $$PriceObservationsTableReferences
                                ._watchIdTable(db),
                            referencedColumn: $$PriceObservationsTableReferences
                                ._watchIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$PriceObservationsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$PriceObservationsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (notificationDeliveriesRefs)
                        await $_getPrefetchedDataByColumns<
                          ObservationRow,
                          $PriceObservationsTable,
                          DeliveryRow,
                          $NotificationDeliveriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PriceObservationsTableReferences
                              ._notificationDeliveriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PriceObservationsTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationDeliveriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'observation_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PriceObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceObservationsTable,
      ObservationRow,
      $$PriceObservationsTableFilterComposer,
      $$PriceObservationsTableOrderingComposer,
      $$PriceObservationsTableAnnotationComposer,
      $$PriceObservationsTableCreateCompanionBuilder,
      $$PriceObservationsTableUpdateCompanionBuilder,
      (ObservationRow, $$PriceObservationsTableReferences),
      ObservationRow,
      PrefetchHooks Function({
        bool watchId,
        bool profileId,
        bool notificationDeliveriesRefs,
      })
    >;
typedef $$ThresholdStatesTableCreateCompanionBuilder =
    ThresholdStatesCompanion Function({
      required String watchId,
      required String comparabilityKey,
      required bool atOrBelow,
      required int thresholdMinor,
      required String thresholdCurrency,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ThresholdStatesTableUpdateCompanionBuilder =
    ThresholdStatesCompanion Function({
      Value<String> watchId,
      Value<String> comparabilityKey,
      Value<bool> atOrBelow,
      Value<int> thresholdMinor,
      Value<String> thresholdCurrency,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ThresholdStatesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ThresholdStatesTable,
          ThresholdStateRow
        > {
  $$ThresholdStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WatchesTable _watchIdTable(_$AppDatabase db) =>
      db.watches.createAlias('threshold_states__watch_id__watches__id');

  $$WatchesTableProcessedTableManager get watchId {
    final $_column = $_itemColumn<String>('watch_id')!;

    final manager = $$WatchesTableTableManager(
      $_db,
      $_db.watches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_watchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ThresholdStatesTableFilterComposer
    extends Composer<_$AppDatabase, $ThresholdStatesTable> {
  $$ThresholdStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get comparabilityKey => $composableBuilder(
    column: $table.comparabilityKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get atOrBelow => $composableBuilder(
    column: $table.atOrBelow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get thresholdMinor => $composableBuilder(
    column: $table.thresholdMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thresholdCurrency => $composableBuilder(
    column: $table.thresholdCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WatchesTableFilterComposer get watchId {
    final $$WatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableFilterComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ThresholdStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ThresholdStatesTable> {
  $$ThresholdStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get comparabilityKey => $composableBuilder(
    column: $table.comparabilityKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get atOrBelow => $composableBuilder(
    column: $table.atOrBelow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get thresholdMinor => $composableBuilder(
    column: $table.thresholdMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thresholdCurrency => $composableBuilder(
    column: $table.thresholdCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WatchesTableOrderingComposer get watchId {
    final $$WatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableOrderingComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ThresholdStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThresholdStatesTable> {
  $$ThresholdStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get comparabilityKey => $composableBuilder(
    column: $table.comparabilityKey,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get atOrBelow =>
      $composableBuilder(column: $table.atOrBelow, builder: (column) => column);

  GeneratedColumn<int> get thresholdMinor => $composableBuilder(
    column: $table.thresholdMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thresholdCurrency => $composableBuilder(
    column: $table.thresholdCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$WatchesTableAnnotationComposer get watchId {
    final $$WatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ThresholdStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThresholdStatesTable,
          ThresholdStateRow,
          $$ThresholdStatesTableFilterComposer,
          $$ThresholdStatesTableOrderingComposer,
          $$ThresholdStatesTableAnnotationComposer,
          $$ThresholdStatesTableCreateCompanionBuilder,
          $$ThresholdStatesTableUpdateCompanionBuilder,
          (ThresholdStateRow, $$ThresholdStatesTableReferences),
          ThresholdStateRow,
          PrefetchHooks Function({bool watchId})
        > {
  $$ThresholdStatesTableTableManager(
    _$AppDatabase db,
    $ThresholdStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThresholdStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThresholdStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThresholdStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> watchId = const Value.absent(),
                Value<String> comparabilityKey = const Value.absent(),
                Value<bool> atOrBelow = const Value.absent(),
                Value<int> thresholdMinor = const Value.absent(),
                Value<String> thresholdCurrency = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ThresholdStatesCompanion(
                watchId: watchId,
                comparabilityKey: comparabilityKey,
                atOrBelow: atOrBelow,
                thresholdMinor: thresholdMinor,
                thresholdCurrency: thresholdCurrency,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String watchId,
                required String comparabilityKey,
                required bool atOrBelow,
                required int thresholdMinor,
                required String thresholdCurrency,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ThresholdStatesCompanion.insert(
                watchId: watchId,
                comparabilityKey: comparabilityKey,
                atOrBelow: atOrBelow,
                thresholdMinor: thresholdMinor,
                thresholdCurrency: thresholdCurrency,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ThresholdStatesTable, ThresholdStateRow>(table),
                  $$ThresholdStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({watchId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (watchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.watchId,
                        referencedTable: $$ThresholdStatesTableReferences
                            ._watchIdTable(db),
                        referencedColumn: $$ThresholdStatesTableReferences
                            ._watchIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ThresholdStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThresholdStatesTable,
      ThresholdStateRow,
      $$ThresholdStatesTableFilterComposer,
      $$ThresholdStatesTableOrderingComposer,
      $$ThresholdStatesTableAnnotationComposer,
      $$ThresholdStatesTableCreateCompanionBuilder,
      $$ThresholdStatesTableUpdateCompanionBuilder,
      (ThresholdStateRow, $$ThresholdStatesTableReferences),
      ThresholdStateRow,
      PrefetchHooks Function({bool watchId})
    >;
typedef $$NotificationDeliveriesTableCreateCompanionBuilder =
    NotificationDeliveriesCompanion Function({
      required String id,
      required String profileId,
      required String watchId,
      Value<String?> observationId,
      required AlertKind kind,
      required NotificationChannel channel,
      required String idempotencyKey,
      required DeliveryStatus status,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastErrorCode,
      required DateTime createdAt,
      Value<DateTime?> sentAt,
      Value<int> rowid,
    });
typedef $$NotificationDeliveriesTableUpdateCompanionBuilder =
    NotificationDeliveriesCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> watchId,
      Value<String?> observationId,
      Value<AlertKind> kind,
      Value<NotificationChannel> channel,
      Value<String> idempotencyKey,
      Value<DeliveryStatus> status,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastErrorCode,
      Value<DateTime> createdAt,
      Value<DateTime?> sentAt,
      Value<int> rowid,
    });

final class $$NotificationDeliveriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $NotificationDeliveriesTable,
          DeliveryRow
        > {
  $$NotificationDeliveriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AppDatabase db) => db.profiles
      .createAlias('notification_deliveries__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WatchesTable _watchIdTable(_$AppDatabase db) =>
      db.watches.createAlias('notification_deliveries__watch_id__watches__id');

  $$WatchesTableProcessedTableManager get watchId {
    final $_column = $_itemColumn<String>('watch_id')!;

    final manager = $$WatchesTableTableManager(
      $_db,
      $_db.watches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_watchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PriceObservationsTable _observationIdTable(_$AppDatabase db) =>
      db.priceObservations.createAlias(
        'notification_deliveries__observation_id__price_observations__id',
      );

  $$PriceObservationsTableProcessedTableManager? get observationId {
    final $_column = $_itemColumn<String>('observation_id');
    if ($_column == null) return null;
    final manager = $$PriceObservationsTableTableManager(
      $_db,
      $_db.priceObservations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_observationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NotificationDeliveriesTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationDeliveriesTable> {
  $$NotificationDeliveriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AlertKind, AlertKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<
    NotificationChannel,
    NotificationChannel,
    String
  >
  get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeliveryStatus, DeliveryStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WatchesTableFilterComposer get watchId {
    final $$WatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableFilterComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PriceObservationsTableFilterComposer get observationId {
    final $$PriceObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.observationId,
      referencedTable: $db.priceObservations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceObservationsTableFilterComposer(
            $db: $db,
            $table: $db.priceObservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationDeliveriesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationDeliveriesTable> {
  $$NotificationDeliveriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WatchesTableOrderingComposer get watchId {
    final $$WatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableOrderingComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PriceObservationsTableOrderingComposer get observationId {
    final $$PriceObservationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.observationId,
      referencedTable: $db.priceObservations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceObservationsTableOrderingComposer(
            $db: $db,
            $table: $db.priceObservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationDeliveriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationDeliveriesTable> {
  $$NotificationDeliveriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AlertKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<NotificationChannel, String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DeliveryStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WatchesTableAnnotationComposer get watchId {
    final $$WatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watchId,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PriceObservationsTableAnnotationComposer get observationId {
    final $$PriceObservationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.observationId,
          referencedTable: $db.priceObservations,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PriceObservationsTableAnnotationComposer(
                $db: $db,
                $table: $db.priceObservations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$NotificationDeliveriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationDeliveriesTable,
          DeliveryRow,
          $$NotificationDeliveriesTableFilterComposer,
          $$NotificationDeliveriesTableOrderingComposer,
          $$NotificationDeliveriesTableAnnotationComposer,
          $$NotificationDeliveriesTableCreateCompanionBuilder,
          $$NotificationDeliveriesTableUpdateCompanionBuilder,
          (DeliveryRow, $$NotificationDeliveriesTableReferences),
          DeliveryRow,
          PrefetchHooks Function({
            bool profileId,
            bool watchId,
            bool observationId,
          })
        > {
  $$NotificationDeliveriesTableTableManager(
    _$AppDatabase db,
    $NotificationDeliveriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationDeliveriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$NotificationDeliveriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationDeliveriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> watchId = const Value.absent(),
                Value<String?> observationId = const Value.absent(),
                Value<AlertKind> kind = const Value.absent(),
                Value<NotificationChannel> channel = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<DeliveryStatus> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationDeliveriesCompanion(
                id: id,
                profileId: profileId,
                watchId: watchId,
                observationId: observationId,
                kind: kind,
                channel: channel,
                idempotencyKey: idempotencyKey,
                status: status,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                createdAt: createdAt,
                sentAt: sentAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String watchId,
                Value<String?> observationId = const Value.absent(),
                required AlertKind kind,
                required NotificationChannel channel,
                required String idempotencyKey,
                required DeliveryStatus status,
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> sentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationDeliveriesCompanion.insert(
                id: id,
                profileId: profileId,
                watchId: watchId,
                observationId: observationId,
                kind: kind,
                channel: channel,
                idempotencyKey: idempotencyKey,
                status: status,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                createdAt: createdAt,
                sentAt: sentAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotificationDeliveriesTable, DeliveryRow>(table),
                  $$NotificationDeliveriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, watchId = false, observationId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable:
                                $$NotificationDeliveriesTableReferences
                                    ._profileIdTable(db),
                            referencedColumn:
                                $$NotificationDeliveriesTableReferences
                                    ._profileIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (watchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.watchId,
                            referencedTable:
                                $$NotificationDeliveriesTableReferences
                                    ._watchIdTable(db),
                            referencedColumn:
                                $$NotificationDeliveriesTableReferences
                                    ._watchIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (observationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.observationId,
                            referencedTable:
                                $$NotificationDeliveriesTableReferences
                                    ._observationIdTable(db),
                            referencedColumn:
                                $$NotificationDeliveriesTableReferences
                                    ._observationIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$NotificationDeliveriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationDeliveriesTable,
      DeliveryRow,
      $$NotificationDeliveriesTableFilterComposer,
      $$NotificationDeliveriesTableOrderingComposer,
      $$NotificationDeliveriesTableAnnotationComposer,
      $$NotificationDeliveriesTableCreateCompanionBuilder,
      $$NotificationDeliveriesTableUpdateCompanionBuilder,
      (DeliveryRow, $$NotificationDeliveriesTableReferences),
      DeliveryRow,
      PrefetchHooks Function({bool profileId, bool watchId, bool observationId})
    >;
typedef $$AirportsTableCreateCompanionBuilder = AirportsCompanion Function({
  required String iata,
  Value<String?> cityIata,
  required String countryCode,
  required String nameEn,
  Value<String?> nameUk,
  required String cityEn,
  Value<String?> cityUk,
  Value<String?> timeZone,
  Value<int> rowid,
});
typedef $$AirportsTableUpdateCompanionBuilder = AirportsCompanion Function({
  Value<String> iata,
  Value<String?> cityIata,
  Value<String> countryCode,
  Value<String> nameEn,
  Value<String?> nameUk,
  Value<String> cityEn,
  Value<String?> cityUk,
  Value<String?> timeZone,
  Value<int> rowid,
});

class $$AirportsTableFilterComposer
    extends Composer<_$AppDatabase, $AirportsTable> {
  $$AirportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get iata => $composableBuilder(
    column: $table.iata,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cityIata => $composableBuilder(
    column: $table.cityIata,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameUk => $composableBuilder(
    column: $table.nameUk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cityEn => $composableBuilder(
    column: $table.cityEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cityUk => $composableBuilder(
    column: $table.cityUk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AirportsTableOrderingComposer
    extends Composer<_$AppDatabase, $AirportsTable> {
  $$AirportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get iata => $composableBuilder(
    column: $table.iata,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cityIata => $composableBuilder(
    column: $table.cityIata,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameUk => $composableBuilder(
    column: $table.nameUk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cityEn => $composableBuilder(
    column: $table.cityEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cityUk => $composableBuilder(
    column: $table.cityUk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AirportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AirportsTable> {
  $$AirportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get iata =>
      $composableBuilder(column: $table.iata, builder: (column) => column);

  GeneratedColumn<String> get cityIata =>
      $composableBuilder(column: $table.cityIata, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameUk =>
      $composableBuilder(column: $table.nameUk, builder: (column) => column);

  GeneratedColumn<String> get cityEn =>
      $composableBuilder(column: $table.cityEn, builder: (column) => column);

  GeneratedColumn<String> get cityUk =>
      $composableBuilder(column: $table.cityUk, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);
}

class $$AirportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AirportsTable,
          AirportRow,
          $$AirportsTableFilterComposer,
          $$AirportsTableOrderingComposer,
          $$AirportsTableAnnotationComposer,
          $$AirportsTableCreateCompanionBuilder,
          $$AirportsTableUpdateCompanionBuilder,
          (
            AirportRow,
            BaseReferences<_$AppDatabase, $AirportsTable, AirportRow>,
          ),
          AirportRow,
          PrefetchHooks Function()
        > {
  $$AirportsTableTableManager(_$AppDatabase db, $AirportsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AirportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AirportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AirportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> iata = const Value.absent(),
                Value<String?> cityIata = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String?> nameUk = const Value.absent(),
                Value<String> cityEn = const Value.absent(),
                Value<String?> cityUk = const Value.absent(),
                Value<String?> timeZone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AirportsCompanion(
                iata: iata,
                cityIata: cityIata,
                countryCode: countryCode,
                nameEn: nameEn,
                nameUk: nameUk,
                cityEn: cityEn,
                cityUk: cityUk,
                timeZone: timeZone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String iata,
                Value<String?> cityIata = const Value.absent(),
                required String countryCode,
                required String nameEn,
                Value<String?> nameUk = const Value.absent(),
                required String cityEn,
                Value<String?> cityUk = const Value.absent(),
                Value<String?> timeZone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AirportsCompanion.insert(
                iata: iata,
                cityIata: cityIata,
                countryCode: countryCode,
                nameEn: nameEn,
                nameUk: nameUk,
                cityEn: cityEn,
                cityUk: cityUk,
                timeZone: timeZone,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AirportsTable, AirportRow>(table),
                  BaseReferences<_$AppDatabase, $AirportsTable, AirportRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AirportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AirportsTable,
      AirportRow,
      $$AirportsTableFilterComposer,
      $$AirportsTableOrderingComposer,
      $$AirportsTableAnnotationComposer,
      $$AirportsTableCreateCompanionBuilder,
      $$AirportsTableUpdateCompanionBuilder,
      (AirportRow, BaseReferences<_$AppDatabase, $AirportsTable, AirportRow>),
      AirportRow,
      PrefetchHooks Function()
    >;
typedef $$ExchangeRateSnapshotsTableCreateCompanionBuilder =
    ExchangeRateSnapshotsCompanion Function({
      Value<int> id,
      required String source,
      required String rateDate,
      required DateTime fetchedAt,
    });
typedef $$ExchangeRateSnapshotsTableUpdateCompanionBuilder =
    ExchangeRateSnapshotsCompanion Function({
      Value<int> id,
      Value<String> source,
      Value<String> rateDate,
      Value<DateTime> fetchedAt,
    });

final class $$ExchangeRateSnapshotsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExchangeRateSnapshotsTable,
          RateSnapshotRow
        > {
  $$ExchangeRateSnapshotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ExchangeRatesTable, List<RateRow>>
  _exchangeRatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.exchangeRates,
    aliasName: 'exchange_rate_snapshots__id__exchange_rates__snapshot_id',
  );

  $$ExchangeRatesTableProcessedTableManager get exchangeRatesRefs {
    final manager = $$ExchangeRatesTableTableManager(
      $_db,
      $_db.exchangeRates,
    ).filter((f) => f.snapshotId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_exchangeRatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExchangeRateSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $ExchangeRateSnapshotsTable> {
  $$ExchangeRateSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rateDate => $composableBuilder(
    column: $table.rateDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> exchangeRatesRefs(
    Expression<bool> Function($$ExchangeRatesTableFilterComposer f) f,
  ) {
    final $$ExchangeRatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exchangeRates,
      getReferencedColumn: (t) => t.snapshotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExchangeRatesTableFilterComposer(
            $db: $db,
            $table: $db.exchangeRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExchangeRateSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExchangeRateSnapshotsTable> {
  $$ExchangeRateSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rateDate => $composableBuilder(
    column: $table.rateDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExchangeRateSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExchangeRateSnapshotsTable> {
  $$ExchangeRateSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get rateDate =>
      $composableBuilder(column: $table.rateDate, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  Expression<T> exchangeRatesRefs<T extends Object>(
    Expression<T> Function($$ExchangeRatesTableAnnotationComposer a) f,
  ) {
    final $$ExchangeRatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exchangeRates,
      getReferencedColumn: (t) => t.snapshotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExchangeRatesTableAnnotationComposer(
            $db: $db,
            $table: $db.exchangeRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExchangeRateSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExchangeRateSnapshotsTable,
          RateSnapshotRow,
          $$ExchangeRateSnapshotsTableFilterComposer,
          $$ExchangeRateSnapshotsTableOrderingComposer,
          $$ExchangeRateSnapshotsTableAnnotationComposer,
          $$ExchangeRateSnapshotsTableCreateCompanionBuilder,
          $$ExchangeRateSnapshotsTableUpdateCompanionBuilder,
          (RateSnapshotRow, $$ExchangeRateSnapshotsTableReferences),
          RateSnapshotRow,
          PrefetchHooks Function({bool exchangeRatesRefs})
        > {
  $$ExchangeRateSnapshotsTableTableManager(
    _$AppDatabase db,
    $ExchangeRateSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExchangeRateSnapshotsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ExchangeRateSnapshotsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExchangeRateSnapshotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> rateDate = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => ExchangeRateSnapshotsCompanion(
                id: id,
                source: source,
                rateDate: rateDate,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String source,
                required String rateDate,
                required DateTime fetchedAt,
              }) => ExchangeRateSnapshotsCompanion.insert(
                id: id,
                source: source,
                rateDate: rateDate,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExchangeRateSnapshotsTable, RateSnapshotRow>(
                    table,
                  ),
                  $$ExchangeRateSnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({exchangeRatesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (exchangeRatesRefs) db.exchangeRates,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (exchangeRatesRefs)
                    await $_getPrefetchedDataByColumns<
                      RateSnapshotRow,
                      $ExchangeRateSnapshotsTable,
                      RateRow,
                      $ExchangeRatesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ExchangeRateSnapshotsTableReferences
                          ._exchangeRatesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExchangeRateSnapshotsTableReferences(
                            db,
                            table,
                            p0,
                          ).exchangeRatesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'snapshot_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ExchangeRateSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExchangeRateSnapshotsTable,
      RateSnapshotRow,
      $$ExchangeRateSnapshotsTableFilterComposer,
      $$ExchangeRateSnapshotsTableOrderingComposer,
      $$ExchangeRateSnapshotsTableAnnotationComposer,
      $$ExchangeRateSnapshotsTableCreateCompanionBuilder,
      $$ExchangeRateSnapshotsTableUpdateCompanionBuilder,
      (RateSnapshotRow, $$ExchangeRateSnapshotsTableReferences),
      RateSnapshotRow,
      PrefetchHooks Function({bool exchangeRatesRefs})
    >;
typedef $$ExchangeRatesTableCreateCompanionBuilder =
    ExchangeRatesCompanion Function({
      required int snapshotId,
      required String currency,
      required String numerator,
      required String denominator,
      Value<int> rowid,
    });
typedef $$ExchangeRatesTableUpdateCompanionBuilder =
    ExchangeRatesCompanion Function({
      Value<int> snapshotId,
      Value<String> currency,
      Value<String> numerator,
      Value<String> denominator,
      Value<int> rowid,
    });

final class $$ExchangeRatesTableReferences
    extends BaseReferences<_$AppDatabase, $ExchangeRatesTable, RateRow> {
  $$ExchangeRatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExchangeRateSnapshotsTable _snapshotIdTable(_$AppDatabase db) => db
      .exchangeRateSnapshots
      .createAlias('exchange_rates__snapshot_id__exchange_rate_snapshots__id');

  $$ExchangeRateSnapshotsTableProcessedTableManager get snapshotId {
    final $_column = $_itemColumn<int>('snapshot_id')!;

    final manager = $$ExchangeRateSnapshotsTableTableManager(
      $_db,
      $_db.exchangeRateSnapshots,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_snapshotIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExchangeRatesTableFilterComposer
    extends Composer<_$AppDatabase, $ExchangeRatesTable> {
  $$ExchangeRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numerator => $composableBuilder(
    column: $table.numerator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get denominator => $composableBuilder(
    column: $table.denominator,
    builder: (column) => ColumnFilters(column),
  );

  $$ExchangeRateSnapshotsTableFilterComposer get snapshotId {
    final $$ExchangeRateSnapshotsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.snapshotId,
          referencedTable: $db.exchangeRateSnapshots,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExchangeRateSnapshotsTableFilterComposer(
                $db: $db,
                $table: $db.exchangeRateSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ExchangeRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExchangeRatesTable> {
  $$ExchangeRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numerator => $composableBuilder(
    column: $table.numerator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get denominator => $composableBuilder(
    column: $table.denominator,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExchangeRateSnapshotsTableOrderingComposer get snapshotId {
    final $$ExchangeRateSnapshotsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.snapshotId,
          referencedTable: $db.exchangeRateSnapshots,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExchangeRateSnapshotsTableOrderingComposer(
                $db: $db,
                $table: $db.exchangeRateSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ExchangeRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExchangeRatesTable> {
  $$ExchangeRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get numerator =>
      $composableBuilder(column: $table.numerator, builder: (column) => column);

  GeneratedColumn<String> get denominator => $composableBuilder(
    column: $table.denominator,
    builder: (column) => column,
  );

  $$ExchangeRateSnapshotsTableAnnotationComposer get snapshotId {
    final $$ExchangeRateSnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.snapshotId,
          referencedTable: $db.exchangeRateSnapshots,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExchangeRateSnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.exchangeRateSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ExchangeRatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExchangeRatesTable,
          RateRow,
          $$ExchangeRatesTableFilterComposer,
          $$ExchangeRatesTableOrderingComposer,
          $$ExchangeRatesTableAnnotationComposer,
          $$ExchangeRatesTableCreateCompanionBuilder,
          $$ExchangeRatesTableUpdateCompanionBuilder,
          (RateRow, $$ExchangeRatesTableReferences),
          RateRow,
          PrefetchHooks Function({bool snapshotId})
        > {
  $$ExchangeRatesTableTableManager(_$AppDatabase db, $ExchangeRatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExchangeRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExchangeRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExchangeRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> snapshotId = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> numerator = const Value.absent(),
                Value<String> denominator = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExchangeRatesCompanion(
                snapshotId: snapshotId,
                currency: currency,
                numerator: numerator,
                denominator: denominator,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int snapshotId,
                required String currency,
                required String numerator,
                required String denominator,
                Value<int> rowid = const Value.absent(),
              }) => ExchangeRatesCompanion.insert(
                snapshotId: snapshotId,
                currency: currency,
                numerator: numerator,
                denominator: denominator,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExchangeRatesTable, RateRow>(table),
                  $$ExchangeRatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({snapshotId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (snapshotId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.snapshotId,
                        referencedTable: $$ExchangeRatesTableReferences
                            ._snapshotIdTable(db),
                        referencedColumn: $$ExchangeRatesTableReferences
                            ._snapshotIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ExchangeRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExchangeRatesTable,
      RateRow,
      $$ExchangeRatesTableFilterComposer,
      $$ExchangeRatesTableOrderingComposer,
      $$ExchangeRatesTableAnnotationComposer,
      $$ExchangeRatesTableCreateCompanionBuilder,
      $$ExchangeRatesTableUpdateCompanionBuilder,
      (RateRow, $$ExchangeRatesTableReferences),
      RateRow,
      PrefetchHooks Function({bool snapshotId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$WatchesTableTableManager get watches =>
      $$WatchesTableTableManager(_db, _db.watches);
  $$AlertRulesTableTableManager get alertRules =>
      $$AlertRulesTableTableManager(_db, _db.alertRules);
  $$PriceObservationsTableTableManager get priceObservations =>
      $$PriceObservationsTableTableManager(_db, _db.priceObservations);
  $$ThresholdStatesTableTableManager get thresholdStates =>
      $$ThresholdStatesTableTableManager(_db, _db.thresholdStates);
  $$NotificationDeliveriesTableTableManager get notificationDeliveries =>
      $$NotificationDeliveriesTableTableManager(
        _db,
        _db.notificationDeliveries,
      );
  $$AirportsTableTableManager get airports =>
      $$AirportsTableTableManager(_db, _db.airports);
  $$ExchangeRateSnapshotsTableTableManager get exchangeRateSnapshots =>
      $$ExchangeRateSnapshotsTableTableManager(_db, _db.exchangeRateSnapshots);
  $$ExchangeRatesTableTableManager get exchangeRates =>
      $$ExchangeRatesTableTableManager(_db, _db.exchangeRates);
}
