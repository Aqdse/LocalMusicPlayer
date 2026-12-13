// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schema_v6_database.dart';

// ignore_for_file: type=lint
class MusicSources extends Table with TableInfo<MusicSources, MusicSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MusicSources(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _sourceUriMeta = const VerificationMeta(
    'sourceUri',
  );
  late final GeneratedColumn<String> sourceUri = GeneratedColumn<String>(
    'source_uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _normalizedSourceUriMeta =
      const VerificationMeta('normalizedSourceUri');
  late final GeneratedColumn<String> normalizedSourceUri =
      GeneratedColumn<String>(
        'normalized_source_uri',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (source_type IN (\'folder\', \'single_file\'))',
  );
  static const VerificationMeta _accessStatusMeta = const VerificationMeta(
    'accessStatus',
  );
  late final GeneratedColumn<String> accessStatus = GeneratedColumn<String>(
    'access_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (access_status IN (\'available\', \'unavailable\', \'permission_denied\'))',
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  late final GeneratedColumn<int> isEnabled = GeneratedColumn<int>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1 CHECK (is_enabled IN (0, 1))',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _platformAccessDataJsonMeta =
      const VerificationMeta('platformAccessDataJson');
  late final GeneratedColumn<String> platformAccessDataJson =
      GeneratedColumn<String>(
        'platform_access_data_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    sourceUri,
    normalizedSourceUri,
    displayName,
    sourceType,
    accessStatus,
    isEnabled,
    platformAccessDataJson,
    addedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'music_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<MusicSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('source_uri')) {
      context.handle(
        _sourceUriMeta,
        sourceUri.isAcceptableOrUnknown(data['source_uri']!, _sourceUriMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUriMeta);
    }
    if (data.containsKey('normalized_source_uri')) {
      context.handle(
        _normalizedSourceUriMeta,
        normalizedSourceUri.isAcceptableOrUnknown(
          data['normalized_source_uri']!,
          _normalizedSourceUriMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedSourceUriMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('access_status')) {
      context.handle(
        _accessStatusMeta,
        accessStatus.isAcceptableOrUnknown(
          data['access_status']!,
          _accessStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accessStatusMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('platform_access_data_json')) {
      context.handle(
        _platformAccessDataJsonMeta,
        platformAccessDataJson.isAcceptableOrUnknown(
          data['platform_access_data_json']!,
          _platformAccessDataJsonMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId};
  @override
  MusicSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MusicSource(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      sourceUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_uri'],
      )!,
      normalizedSourceUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_source_uri'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      accessStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_status'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_enabled'],
      )!,
      platformAccessDataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform_access_data_json'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  MusicSources createAlias(String alias) {
    return MusicSources(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class MusicSource extends DataClass implements Insertable<MusicSource> {
  final String sourceId;
  final String sourceUri;
  final String normalizedSourceUri;
  final String displayName;
  final String sourceType;
  final String accessStatus;
  final int isEnabled;
  final String? platformAccessDataJson;
  final int addedAt;
  final int? deletedAt;
  const MusicSource({
    required this.sourceId,
    required this.sourceUri,
    required this.normalizedSourceUri,
    required this.displayName,
    required this.sourceType,
    required this.accessStatus,
    required this.isEnabled,
    this.platformAccessDataJson,
    required this.addedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['source_uri'] = Variable<String>(sourceUri);
    map['normalized_source_uri'] = Variable<String>(normalizedSourceUri);
    map['display_name'] = Variable<String>(displayName);
    map['source_type'] = Variable<String>(sourceType);
    map['access_status'] = Variable<String>(accessStatus);
    map['is_enabled'] = Variable<int>(isEnabled);
    if (!nullToAbsent || platformAccessDataJson != null) {
      map['platform_access_data_json'] = Variable<String>(
        platformAccessDataJson,
      );
    }
    map['added_at'] = Variable<int>(addedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  MusicSourcesCompanion toCompanion(bool nullToAbsent) {
    return MusicSourcesCompanion(
      sourceId: Value(sourceId),
      sourceUri: Value(sourceUri),
      normalizedSourceUri: Value(normalizedSourceUri),
      displayName: Value(displayName),
      sourceType: Value(sourceType),
      accessStatus: Value(accessStatus),
      isEnabled: Value(isEnabled),
      platformAccessDataJson: platformAccessDataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(platformAccessDataJson),
      addedAt: Value(addedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory MusicSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MusicSource(
      sourceId: serializer.fromJson<String>(json['source_id']),
      sourceUri: serializer.fromJson<String>(json['source_uri']),
      normalizedSourceUri: serializer.fromJson<String>(
        json['normalized_source_uri'],
      ),
      displayName: serializer.fromJson<String>(json['display_name']),
      sourceType: serializer.fromJson<String>(json['source_type']),
      accessStatus: serializer.fromJson<String>(json['access_status']),
      isEnabled: serializer.fromJson<int>(json['is_enabled']),
      platformAccessDataJson: serializer.fromJson<String?>(
        json['platform_access_data_json'],
      ),
      addedAt: serializer.fromJson<int>(json['added_at']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source_id': serializer.toJson<String>(sourceId),
      'source_uri': serializer.toJson<String>(sourceUri),
      'normalized_source_uri': serializer.toJson<String>(normalizedSourceUri),
      'display_name': serializer.toJson<String>(displayName),
      'source_type': serializer.toJson<String>(sourceType),
      'access_status': serializer.toJson<String>(accessStatus),
      'is_enabled': serializer.toJson<int>(isEnabled),
      'platform_access_data_json': serializer.toJson<String?>(
        platformAccessDataJson,
      ),
      'added_at': serializer.toJson<int>(addedAt),
      'deleted_at': serializer.toJson<int?>(deletedAt),
    };
  }

  MusicSource copyWith({
    String? sourceId,
    String? sourceUri,
    String? normalizedSourceUri,
    String? displayName,
    String? sourceType,
    String? accessStatus,
    int? isEnabled,
    Value<String?> platformAccessDataJson = const Value.absent(),
    int? addedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => MusicSource(
    sourceId: sourceId ?? this.sourceId,
    sourceUri: sourceUri ?? this.sourceUri,
    normalizedSourceUri: normalizedSourceUri ?? this.normalizedSourceUri,
    displayName: displayName ?? this.displayName,
    sourceType: sourceType ?? this.sourceType,
    accessStatus: accessStatus ?? this.accessStatus,
    isEnabled: isEnabled ?? this.isEnabled,
    platformAccessDataJson: platformAccessDataJson.present
        ? platformAccessDataJson.value
        : this.platformAccessDataJson,
    addedAt: addedAt ?? this.addedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  MusicSource copyWithCompanion(MusicSourcesCompanion data) {
    return MusicSource(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceUri: data.sourceUri.present ? data.sourceUri.value : this.sourceUri,
      normalizedSourceUri: data.normalizedSourceUri.present
          ? data.normalizedSourceUri.value
          : this.normalizedSourceUri,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      accessStatus: data.accessStatus.present
          ? data.accessStatus.value
          : this.accessStatus,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      platformAccessDataJson: data.platformAccessDataJson.present
          ? data.platformAccessDataJson.value
          : this.platformAccessDataJson,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MusicSource(')
          ..write('sourceId: $sourceId, ')
          ..write('sourceUri: $sourceUri, ')
          ..write('normalizedSourceUri: $normalizedSourceUri, ')
          ..write('displayName: $displayName, ')
          ..write('sourceType: $sourceType, ')
          ..write('accessStatus: $accessStatus, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('platformAccessDataJson: $platformAccessDataJson, ')
          ..write('addedAt: $addedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    sourceUri,
    normalizedSourceUri,
    displayName,
    sourceType,
    accessStatus,
    isEnabled,
    platformAccessDataJson,
    addedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MusicSource &&
          other.sourceId == this.sourceId &&
          other.sourceUri == this.sourceUri &&
          other.normalizedSourceUri == this.normalizedSourceUri &&
          other.displayName == this.displayName &&
          other.sourceType == this.sourceType &&
          other.accessStatus == this.accessStatus &&
          other.isEnabled == this.isEnabled &&
          other.platformAccessDataJson == this.platformAccessDataJson &&
          other.addedAt == this.addedAt &&
          other.deletedAt == this.deletedAt);
}

class MusicSourcesCompanion extends UpdateCompanion<MusicSource> {
  final Value<String> sourceId;
  final Value<String> sourceUri;
  final Value<String> normalizedSourceUri;
  final Value<String> displayName;
  final Value<String> sourceType;
  final Value<String> accessStatus;
  final Value<int> isEnabled;
  final Value<String?> platformAccessDataJson;
  final Value<int> addedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const MusicSourcesCompanion({
    this.sourceId = const Value.absent(),
    this.sourceUri = const Value.absent(),
    this.normalizedSourceUri = const Value.absent(),
    this.displayName = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.accessStatus = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.platformAccessDataJson = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MusicSourcesCompanion.insert({
    required String sourceId,
    required String sourceUri,
    required String normalizedSourceUri,
    required String displayName,
    required String sourceType,
    required String accessStatus,
    this.isEnabled = const Value.absent(),
    this.platformAccessDataJson = const Value.absent(),
    required int addedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       sourceUri = Value(sourceUri),
       normalizedSourceUri = Value(normalizedSourceUri),
       displayName = Value(displayName),
       sourceType = Value(sourceType),
       accessStatus = Value(accessStatus),
       addedAt = Value(addedAt);
  static Insertable<MusicSource> custom({
    Expression<String>? sourceId,
    Expression<String>? sourceUri,
    Expression<String>? normalizedSourceUri,
    Expression<String>? displayName,
    Expression<String>? sourceType,
    Expression<String>? accessStatus,
    Expression<int>? isEnabled,
    Expression<String>? platformAccessDataJson,
    Expression<int>? addedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (sourceUri != null) 'source_uri': sourceUri,
      if (normalizedSourceUri != null)
        'normalized_source_uri': normalizedSourceUri,
      if (displayName != null) 'display_name': displayName,
      if (sourceType != null) 'source_type': sourceType,
      if (accessStatus != null) 'access_status': accessStatus,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (platformAccessDataJson != null)
        'platform_access_data_json': platformAccessDataJson,
      if (addedAt != null) 'added_at': addedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MusicSourcesCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? sourceUri,
    Value<String>? normalizedSourceUri,
    Value<String>? displayName,
    Value<String>? sourceType,
    Value<String>? accessStatus,
    Value<int>? isEnabled,
    Value<String?>? platformAccessDataJson,
    Value<int>? addedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return MusicSourcesCompanion(
      sourceId: sourceId ?? this.sourceId,
      sourceUri: sourceUri ?? this.sourceUri,
      normalizedSourceUri: normalizedSourceUri ?? this.normalizedSourceUri,
      displayName: displayName ?? this.displayName,
      sourceType: sourceType ?? this.sourceType,
      accessStatus: accessStatus ?? this.accessStatus,
      isEnabled: isEnabled ?? this.isEnabled,
      platformAccessDataJson:
          platformAccessDataJson ?? this.platformAccessDataJson,
      addedAt: addedAt ?? this.addedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceUri.present) {
      map['source_uri'] = Variable<String>(sourceUri.value);
    }
    if (normalizedSourceUri.present) {
      map['normalized_source_uri'] = Variable<String>(
        normalizedSourceUri.value,
      );
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (accessStatus.present) {
      map['access_status'] = Variable<String>(accessStatus.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<int>(isEnabled.value);
    }
    if (platformAccessDataJson.present) {
      map['platform_access_data_json'] = Variable<String>(
        platformAccessDataJson.value,
      );
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MusicSourcesCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('sourceUri: $sourceUri, ')
          ..write('normalizedSourceUri: $normalizedSourceUri, ')
          ..write('displayName: $displayName, ')
          ..write('sourceType: $sourceType, ')
          ..write('accessStatus: $accessStatus, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('platformAccessDataJson: $platformAccessDataJson, ')
          ..write('addedAt: $addedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SourceScanRuns extends Table
    with TableInfo<SourceScanRuns, SourceScanRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SourceScanRuns(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scanIdMeta = const VerificationMeta('scanId');
  late final GeneratedColumn<String> scanId = GeneratedColumn<String>(
    'scan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _scanTypeMeta = const VerificationMeta(
    'scanType',
  );
  late final GeneratedColumn<String> scanType = GeneratedColumn<String>(
    'scan_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (scan_type IN (\'light\', \'incremental\', \'full\'))',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (status IN (\'queued\', \'running\', \'paused\', \'completed\', \'failed\', \'cancelled\'))',
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  late final GeneratedColumn<int> finishedAt = GeneratedColumn<int>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _filesDiscoveredMeta = const VerificationMeta(
    'filesDiscovered',
  );
  late final GeneratedColumn<int> filesDiscovered = GeneratedColumn<int>(
    'files_discovered',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (files_discovered >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _filesNewMeta = const VerificationMeta(
    'filesNew',
  );
  late final GeneratedColumn<int> filesNew = GeneratedColumn<int>(
    'files_new',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (files_new >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _filesChangedMeta = const VerificationMeta(
    'filesChanged',
  );
  late final GeneratedColumn<int> filesChanged = GeneratedColumn<int>(
    'files_changed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (files_changed >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _errorCountMeta = const VerificationMeta(
    'errorCount',
  );
  late final GeneratedColumn<int> errorCount = GeneratedColumn<int>(
    'error_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (error_count >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    scanId,
    sourceId,
    scanType,
    status,
    startedAt,
    updatedAt,
    finishedAt,
    filesDiscovered,
    filesNew,
    filesChanged,
    errorCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_scan_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceScanRun> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scan_id')) {
      context.handle(
        _scanIdMeta,
        scanId.isAcceptableOrUnknown(data['scan_id']!, _scanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scanIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('scan_type')) {
      context.handle(
        _scanTypeMeta,
        scanType.isAcceptableOrUnknown(data['scan_type']!, _scanTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_scanTypeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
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
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('files_discovered')) {
      context.handle(
        _filesDiscoveredMeta,
        filesDiscovered.isAcceptableOrUnknown(
          data['files_discovered']!,
          _filesDiscoveredMeta,
        ),
      );
    }
    if (data.containsKey('files_new')) {
      context.handle(
        _filesNewMeta,
        filesNew.isAcceptableOrUnknown(data['files_new']!, _filesNewMeta),
      );
    }
    if (data.containsKey('files_changed')) {
      context.handle(
        _filesChangedMeta,
        filesChanged.isAcceptableOrUnknown(
          data['files_changed']!,
          _filesChangedMeta,
        ),
      );
    }
    if (data.containsKey('error_count')) {
      context.handle(
        _errorCountMeta,
        errorCount.isAcceptableOrUnknown(data['error_count']!, _errorCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scanId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {scanId, sourceId},
  ];
  @override
  SourceScanRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceScanRun(
      scanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scan_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      scanType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scan_type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finished_at'],
      ),
      filesDiscovered: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}files_discovered'],
      )!,
      filesNew: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}files_new'],
      )!,
      filesChanged: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}files_changed'],
      )!,
      errorCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}error_count'],
      )!,
    );
  }

  @override
  SourceScanRuns createAlias(String alias) {
    return SourceScanRuns(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(scan_id, source_id)',
    'FOREIGN KEY(source_id)REFERENCES music_sources(source_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SourceScanRun extends DataClass implements Insertable<SourceScanRun> {
  final String scanId;
  final String sourceId;
  final String scanType;
  final String status;
  final int? startedAt;
  final int updatedAt;
  final int? finishedAt;
  final int filesDiscovered;
  final int filesNew;
  final int filesChanged;
  final int errorCount;
  const SourceScanRun({
    required this.scanId,
    required this.sourceId,
    required this.scanType,
    required this.status,
    this.startedAt,
    required this.updatedAt,
    this.finishedAt,
    required this.filesDiscovered,
    required this.filesNew,
    required this.filesChanged,
    required this.errorCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scan_id'] = Variable<String>(scanId);
    map['source_id'] = Variable<String>(sourceId);
    map['scan_type'] = Variable<String>(scanType);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<int>(startedAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<int>(finishedAt);
    }
    map['files_discovered'] = Variable<int>(filesDiscovered);
    map['files_new'] = Variable<int>(filesNew);
    map['files_changed'] = Variable<int>(filesChanged);
    map['error_count'] = Variable<int>(errorCount);
    return map;
  }

  SourceScanRunsCompanion toCompanion(bool nullToAbsent) {
    return SourceScanRunsCompanion(
      scanId: Value(scanId),
      sourceId: Value(sourceId),
      scanType: Value(scanType),
      status: Value(status),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      updatedAt: Value(updatedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      filesDiscovered: Value(filesDiscovered),
      filesNew: Value(filesNew),
      filesChanged: Value(filesChanged),
      errorCount: Value(errorCount),
    );
  }

  factory SourceScanRun.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceScanRun(
      scanId: serializer.fromJson<String>(json['scan_id']),
      sourceId: serializer.fromJson<String>(json['source_id']),
      scanType: serializer.fromJson<String>(json['scan_type']),
      status: serializer.fromJson<String>(json['status']),
      startedAt: serializer.fromJson<int?>(json['started_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      finishedAt: serializer.fromJson<int?>(json['finished_at']),
      filesDiscovered: serializer.fromJson<int>(json['files_discovered']),
      filesNew: serializer.fromJson<int>(json['files_new']),
      filesChanged: serializer.fromJson<int>(json['files_changed']),
      errorCount: serializer.fromJson<int>(json['error_count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scan_id': serializer.toJson<String>(scanId),
      'source_id': serializer.toJson<String>(sourceId),
      'scan_type': serializer.toJson<String>(scanType),
      'status': serializer.toJson<String>(status),
      'started_at': serializer.toJson<int?>(startedAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'finished_at': serializer.toJson<int?>(finishedAt),
      'files_discovered': serializer.toJson<int>(filesDiscovered),
      'files_new': serializer.toJson<int>(filesNew),
      'files_changed': serializer.toJson<int>(filesChanged),
      'error_count': serializer.toJson<int>(errorCount),
    };
  }

  SourceScanRun copyWith({
    String? scanId,
    String? sourceId,
    String? scanType,
    String? status,
    Value<int?> startedAt = const Value.absent(),
    int? updatedAt,
    Value<int?> finishedAt = const Value.absent(),
    int? filesDiscovered,
    int? filesNew,
    int? filesChanged,
    int? errorCount,
  }) => SourceScanRun(
    scanId: scanId ?? this.scanId,
    sourceId: sourceId ?? this.sourceId,
    scanType: scanType ?? this.scanType,
    status: status ?? this.status,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    filesDiscovered: filesDiscovered ?? this.filesDiscovered,
    filesNew: filesNew ?? this.filesNew,
    filesChanged: filesChanged ?? this.filesChanged,
    errorCount: errorCount ?? this.errorCount,
  );
  SourceScanRun copyWithCompanion(SourceScanRunsCompanion data) {
    return SourceScanRun(
      scanId: data.scanId.present ? data.scanId.value : this.scanId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      scanType: data.scanType.present ? data.scanType.value : this.scanType,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      filesDiscovered: data.filesDiscovered.present
          ? data.filesDiscovered.value
          : this.filesDiscovered,
      filesNew: data.filesNew.present ? data.filesNew.value : this.filesNew,
      filesChanged: data.filesChanged.present
          ? data.filesChanged.value
          : this.filesChanged,
      errorCount: data.errorCount.present
          ? data.errorCount.value
          : this.errorCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceScanRun(')
          ..write('scanId: $scanId, ')
          ..write('sourceId: $sourceId, ')
          ..write('scanType: $scanType, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('filesDiscovered: $filesDiscovered, ')
          ..write('filesNew: $filesNew, ')
          ..write('filesChanged: $filesChanged, ')
          ..write('errorCount: $errorCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    scanId,
    sourceId,
    scanType,
    status,
    startedAt,
    updatedAt,
    finishedAt,
    filesDiscovered,
    filesNew,
    filesChanged,
    errorCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceScanRun &&
          other.scanId == this.scanId &&
          other.sourceId == this.sourceId &&
          other.scanType == this.scanType &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.updatedAt == this.updatedAt &&
          other.finishedAt == this.finishedAt &&
          other.filesDiscovered == this.filesDiscovered &&
          other.filesNew == this.filesNew &&
          other.filesChanged == this.filesChanged &&
          other.errorCount == this.errorCount);
}

class SourceScanRunsCompanion extends UpdateCompanion<SourceScanRun> {
  final Value<String> scanId;
  final Value<String> sourceId;
  final Value<String> scanType;
  final Value<String> status;
  final Value<int?> startedAt;
  final Value<int> updatedAt;
  final Value<int?> finishedAt;
  final Value<int> filesDiscovered;
  final Value<int> filesNew;
  final Value<int> filesChanged;
  final Value<int> errorCount;
  final Value<int> rowid;
  const SourceScanRunsCompanion({
    this.scanId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.scanType = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.filesDiscovered = const Value.absent(),
    this.filesNew = const Value.absent(),
    this.filesChanged = const Value.absent(),
    this.errorCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceScanRunsCompanion.insert({
    required String scanId,
    required String sourceId,
    required String scanType,
    required String status,
    this.startedAt = const Value.absent(),
    required int updatedAt,
    this.finishedAt = const Value.absent(),
    this.filesDiscovered = const Value.absent(),
    this.filesNew = const Value.absent(),
    this.filesChanged = const Value.absent(),
    this.errorCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : scanId = Value(scanId),
       sourceId = Value(sourceId),
       scanType = Value(scanType),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<SourceScanRun> custom({
    Expression<String>? scanId,
    Expression<String>? sourceId,
    Expression<String>? scanType,
    Expression<String>? status,
    Expression<int>? startedAt,
    Expression<int>? updatedAt,
    Expression<int>? finishedAt,
    Expression<int>? filesDiscovered,
    Expression<int>? filesNew,
    Expression<int>? filesChanged,
    Expression<int>? errorCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scanId != null) 'scan_id': scanId,
      if (sourceId != null) 'source_id': sourceId,
      if (scanType != null) 'scan_type': scanType,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (filesDiscovered != null) 'files_discovered': filesDiscovered,
      if (filesNew != null) 'files_new': filesNew,
      if (filesChanged != null) 'files_changed': filesChanged,
      if (errorCount != null) 'error_count': errorCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceScanRunsCompanion copyWith({
    Value<String>? scanId,
    Value<String>? sourceId,
    Value<String>? scanType,
    Value<String>? status,
    Value<int?>? startedAt,
    Value<int>? updatedAt,
    Value<int?>? finishedAt,
    Value<int>? filesDiscovered,
    Value<int>? filesNew,
    Value<int>? filesChanged,
    Value<int>? errorCount,
    Value<int>? rowid,
  }) {
    return SourceScanRunsCompanion(
      scanId: scanId ?? this.scanId,
      sourceId: sourceId ?? this.sourceId,
      scanType: scanType ?? this.scanType,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      filesDiscovered: filesDiscovered ?? this.filesDiscovered,
      filesNew: filesNew ?? this.filesNew,
      filesChanged: filesChanged ?? this.filesChanged,
      errorCount: errorCount ?? this.errorCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scanId.present) {
      map['scan_id'] = Variable<String>(scanId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (scanType.present) {
      map['scan_type'] = Variable<String>(scanType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<int>(finishedAt.value);
    }
    if (filesDiscovered.present) {
      map['files_discovered'] = Variable<int>(filesDiscovered.value);
    }
    if (filesNew.present) {
      map['files_new'] = Variable<int>(filesNew.value);
    }
    if (filesChanged.present) {
      map['files_changed'] = Variable<int>(filesChanged.value);
    }
    if (errorCount.present) {
      map['error_count'] = Variable<int>(errorCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceScanRunsCompanion(')
          ..write('scanId: $scanId, ')
          ..write('sourceId: $sourceId, ')
          ..write('scanType: $scanType, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('filesDiscovered: $filesDiscovered, ')
          ..write('filesNew: $filesNew, ')
          ..write('filesChanged: $filesChanged, ')
          ..write('errorCount: $errorCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SourceScanState extends Table
    with TableInfo<SourceScanState, SourceScanStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SourceScanState(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _lastLightCheckAtMeta = const VerificationMeta(
    'lastLightCheckAt',
  );
  late final GeneratedColumn<int> lastLightCheckAt = GeneratedColumn<int>(
    'last_light_check_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _lastSuccessfulScanAtMeta =
      const VerificationMeta('lastSuccessfulScanAt');
  late final GeneratedColumn<int> lastSuccessfulScanAt = GeneratedColumn<int>(
    'last_successful_scan_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _lastFullScanAtMeta = const VerificationMeta(
    'lastFullScanAt',
  );
  late final GeneratedColumn<int> lastFullScanAt = GeneratedColumn<int>(
    'last_full_scan_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _lastScanIdMeta = const VerificationMeta(
    'lastScanId',
  );
  late final GeneratedColumn<String> lastScanId = GeneratedColumn<String>(
    'last_scan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _resumeCheckpointMeta = const VerificationMeta(
    'resumeCheckpoint',
  );
  late final GeneratedColumn<String> resumeCheckpoint = GeneratedColumn<String>(
    'resume_checkpoint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    lastLightCheckAt,
    lastSuccessfulScanAt,
    lastFullScanAt,
    lastScanId,
    resumeCheckpoint,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_scan_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceScanStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('last_light_check_at')) {
      context.handle(
        _lastLightCheckAtMeta,
        lastLightCheckAt.isAcceptableOrUnknown(
          data['last_light_check_at']!,
          _lastLightCheckAtMeta,
        ),
      );
    }
    if (data.containsKey('last_successful_scan_at')) {
      context.handle(
        _lastSuccessfulScanAtMeta,
        lastSuccessfulScanAt.isAcceptableOrUnknown(
          data['last_successful_scan_at']!,
          _lastSuccessfulScanAtMeta,
        ),
      );
    }
    if (data.containsKey('last_full_scan_at')) {
      context.handle(
        _lastFullScanAtMeta,
        lastFullScanAt.isAcceptableOrUnknown(
          data['last_full_scan_at']!,
          _lastFullScanAtMeta,
        ),
      );
    }
    if (data.containsKey('last_scan_id')) {
      context.handle(
        _lastScanIdMeta,
        lastScanId.isAcceptableOrUnknown(
          data['last_scan_id']!,
          _lastScanIdMeta,
        ),
      );
    }
    if (data.containsKey('resume_checkpoint')) {
      context.handle(
        _resumeCheckpointMeta,
        resumeCheckpoint.isAcceptableOrUnknown(
          data['resume_checkpoint']!,
          _resumeCheckpointMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId};
  @override
  SourceScanStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceScanStateData(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      lastLightCheckAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_light_check_at'],
      ),
      lastSuccessfulScanAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_successful_scan_at'],
      ),
      lastFullScanAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_full_scan_at'],
      ),
      lastScanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_scan_id'],
      ),
      resumeCheckpoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resume_checkpoint'],
      ),
    );
  }

  @override
  SourceScanState createAlias(String alias) {
    return SourceScanState(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(source_id)REFERENCES music_sources(source_id)ON DELETE CASCADE',
    'FOREIGN KEY(last_scan_id, source_id)REFERENCES source_scan_runs(scan_id, source_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SourceScanStateData extends DataClass
    implements Insertable<SourceScanStateData> {
  final String sourceId;
  final int? lastLightCheckAt;
  final int? lastSuccessfulScanAt;
  final int? lastFullScanAt;
  final String? lastScanId;
  final String? resumeCheckpoint;
  const SourceScanStateData({
    required this.sourceId,
    this.lastLightCheckAt,
    this.lastSuccessfulScanAt,
    this.lastFullScanAt,
    this.lastScanId,
    this.resumeCheckpoint,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    if (!nullToAbsent || lastLightCheckAt != null) {
      map['last_light_check_at'] = Variable<int>(lastLightCheckAt);
    }
    if (!nullToAbsent || lastSuccessfulScanAt != null) {
      map['last_successful_scan_at'] = Variable<int>(lastSuccessfulScanAt);
    }
    if (!nullToAbsent || lastFullScanAt != null) {
      map['last_full_scan_at'] = Variable<int>(lastFullScanAt);
    }
    if (!nullToAbsent || lastScanId != null) {
      map['last_scan_id'] = Variable<String>(lastScanId);
    }
    if (!nullToAbsent || resumeCheckpoint != null) {
      map['resume_checkpoint'] = Variable<String>(resumeCheckpoint);
    }
    return map;
  }

  SourceScanStateCompanion toCompanion(bool nullToAbsent) {
    return SourceScanStateCompanion(
      sourceId: Value(sourceId),
      lastLightCheckAt: lastLightCheckAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastLightCheckAt),
      lastSuccessfulScanAt: lastSuccessfulScanAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessfulScanAt),
      lastFullScanAt: lastFullScanAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFullScanAt),
      lastScanId: lastScanId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScanId),
      resumeCheckpoint: resumeCheckpoint == null && nullToAbsent
          ? const Value.absent()
          : Value(resumeCheckpoint),
    );
  }

  factory SourceScanStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceScanStateData(
      sourceId: serializer.fromJson<String>(json['source_id']),
      lastLightCheckAt: serializer.fromJson<int?>(json['last_light_check_at']),
      lastSuccessfulScanAt: serializer.fromJson<int?>(
        json['last_successful_scan_at'],
      ),
      lastFullScanAt: serializer.fromJson<int?>(json['last_full_scan_at']),
      lastScanId: serializer.fromJson<String?>(json['last_scan_id']),
      resumeCheckpoint: serializer.fromJson<String?>(json['resume_checkpoint']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source_id': serializer.toJson<String>(sourceId),
      'last_light_check_at': serializer.toJson<int?>(lastLightCheckAt),
      'last_successful_scan_at': serializer.toJson<int?>(lastSuccessfulScanAt),
      'last_full_scan_at': serializer.toJson<int?>(lastFullScanAt),
      'last_scan_id': serializer.toJson<String?>(lastScanId),
      'resume_checkpoint': serializer.toJson<String?>(resumeCheckpoint),
    };
  }

  SourceScanStateData copyWith({
    String? sourceId,
    Value<int?> lastLightCheckAt = const Value.absent(),
    Value<int?> lastSuccessfulScanAt = const Value.absent(),
    Value<int?> lastFullScanAt = const Value.absent(),
    Value<String?> lastScanId = const Value.absent(),
    Value<String?> resumeCheckpoint = const Value.absent(),
  }) => SourceScanStateData(
    sourceId: sourceId ?? this.sourceId,
    lastLightCheckAt: lastLightCheckAt.present
        ? lastLightCheckAt.value
        : this.lastLightCheckAt,
    lastSuccessfulScanAt: lastSuccessfulScanAt.present
        ? lastSuccessfulScanAt.value
        : this.lastSuccessfulScanAt,
    lastFullScanAt: lastFullScanAt.present
        ? lastFullScanAt.value
        : this.lastFullScanAt,
    lastScanId: lastScanId.present ? lastScanId.value : this.lastScanId,
    resumeCheckpoint: resumeCheckpoint.present
        ? resumeCheckpoint.value
        : this.resumeCheckpoint,
  );
  SourceScanStateData copyWithCompanion(SourceScanStateCompanion data) {
    return SourceScanStateData(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      lastLightCheckAt: data.lastLightCheckAt.present
          ? data.lastLightCheckAt.value
          : this.lastLightCheckAt,
      lastSuccessfulScanAt: data.lastSuccessfulScanAt.present
          ? data.lastSuccessfulScanAt.value
          : this.lastSuccessfulScanAt,
      lastFullScanAt: data.lastFullScanAt.present
          ? data.lastFullScanAt.value
          : this.lastFullScanAt,
      lastScanId: data.lastScanId.present
          ? data.lastScanId.value
          : this.lastScanId,
      resumeCheckpoint: data.resumeCheckpoint.present
          ? data.resumeCheckpoint.value
          : this.resumeCheckpoint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceScanStateData(')
          ..write('sourceId: $sourceId, ')
          ..write('lastLightCheckAt: $lastLightCheckAt, ')
          ..write('lastSuccessfulScanAt: $lastSuccessfulScanAt, ')
          ..write('lastFullScanAt: $lastFullScanAt, ')
          ..write('lastScanId: $lastScanId, ')
          ..write('resumeCheckpoint: $resumeCheckpoint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    lastLightCheckAt,
    lastSuccessfulScanAt,
    lastFullScanAt,
    lastScanId,
    resumeCheckpoint,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceScanStateData &&
          other.sourceId == this.sourceId &&
          other.lastLightCheckAt == this.lastLightCheckAt &&
          other.lastSuccessfulScanAt == this.lastSuccessfulScanAt &&
          other.lastFullScanAt == this.lastFullScanAt &&
          other.lastScanId == this.lastScanId &&
          other.resumeCheckpoint == this.resumeCheckpoint);
}

class SourceScanStateCompanion extends UpdateCompanion<SourceScanStateData> {
  final Value<String> sourceId;
  final Value<int?> lastLightCheckAt;
  final Value<int?> lastSuccessfulScanAt;
  final Value<int?> lastFullScanAt;
  final Value<String?> lastScanId;
  final Value<String?> resumeCheckpoint;
  final Value<int> rowid;
  const SourceScanStateCompanion({
    this.sourceId = const Value.absent(),
    this.lastLightCheckAt = const Value.absent(),
    this.lastSuccessfulScanAt = const Value.absent(),
    this.lastFullScanAt = const Value.absent(),
    this.lastScanId = const Value.absent(),
    this.resumeCheckpoint = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceScanStateCompanion.insert({
    required String sourceId,
    this.lastLightCheckAt = const Value.absent(),
    this.lastSuccessfulScanAt = const Value.absent(),
    this.lastFullScanAt = const Value.absent(),
    this.lastScanId = const Value.absent(),
    this.resumeCheckpoint = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId);
  static Insertable<SourceScanStateData> custom({
    Expression<String>? sourceId,
    Expression<int>? lastLightCheckAt,
    Expression<int>? lastSuccessfulScanAt,
    Expression<int>? lastFullScanAt,
    Expression<String>? lastScanId,
    Expression<String>? resumeCheckpoint,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (lastLightCheckAt != null) 'last_light_check_at': lastLightCheckAt,
      if (lastSuccessfulScanAt != null)
        'last_successful_scan_at': lastSuccessfulScanAt,
      if (lastFullScanAt != null) 'last_full_scan_at': lastFullScanAt,
      if (lastScanId != null) 'last_scan_id': lastScanId,
      if (resumeCheckpoint != null) 'resume_checkpoint': resumeCheckpoint,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceScanStateCompanion copyWith({
    Value<String>? sourceId,
    Value<int?>? lastLightCheckAt,
    Value<int?>? lastSuccessfulScanAt,
    Value<int?>? lastFullScanAt,
    Value<String?>? lastScanId,
    Value<String?>? resumeCheckpoint,
    Value<int>? rowid,
  }) {
    return SourceScanStateCompanion(
      sourceId: sourceId ?? this.sourceId,
      lastLightCheckAt: lastLightCheckAt ?? this.lastLightCheckAt,
      lastSuccessfulScanAt: lastSuccessfulScanAt ?? this.lastSuccessfulScanAt,
      lastFullScanAt: lastFullScanAt ?? this.lastFullScanAt,
      lastScanId: lastScanId ?? this.lastScanId,
      resumeCheckpoint: resumeCheckpoint ?? this.resumeCheckpoint,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (lastLightCheckAt.present) {
      map['last_light_check_at'] = Variable<int>(lastLightCheckAt.value);
    }
    if (lastSuccessfulScanAt.present) {
      map['last_successful_scan_at'] = Variable<int>(
        lastSuccessfulScanAt.value,
      );
    }
    if (lastFullScanAt.present) {
      map['last_full_scan_at'] = Variable<int>(lastFullScanAt.value);
    }
    if (lastScanId.present) {
      map['last_scan_id'] = Variable<String>(lastScanId.value);
    }
    if (resumeCheckpoint.present) {
      map['resume_checkpoint'] = Variable<String>(resumeCheckpoint.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceScanStateCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('lastLightCheckAt: $lastLightCheckAt, ')
          ..write('lastSuccessfulScanAt: $lastSuccessfulScanAt, ')
          ..write('lastFullScanAt: $lastFullScanAt, ')
          ..write('lastScanId: $lastScanId, ')
          ..write('resumeCheckpoint: $resumeCheckpoint, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Tracks extends Table with TableInfo<Tracks, Track> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tracks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _recordStatusMeta = const VerificationMeta(
    'recordStatus',
  );
  late final GeneratedColumn<String> recordStatus = GeneratedColumn<String>(
    'record_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'active\' CHECK (record_status IN (\'active\', \'merged\', \'archived\'))',
    defaultValue: const CustomExpression('\'active\''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    trackId,
    createdAt,
    updatedAt,
    recordStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Track> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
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
    if (data.containsKey('record_status')) {
      context.handle(
        _recordStatusMeta,
        recordStatus.isAcceptableOrUnknown(
          data['record_status']!,
          _recordStatusMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  Track map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Track(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      recordStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_status'],
      )!,
    );
  }

  @override
  Tracks createAlias(String alias) {
    return Tracks(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Track extends DataClass implements Insertable<Track> {
  final String trackId;
  final int createdAt;
  final int updatedAt;
  final String recordStatus;
  const Track({
    required this.trackId,
    required this.createdAt,
    required this.updatedAt,
    required this.recordStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['record_status'] = Variable<String>(recordStatus);
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      trackId: Value(trackId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      recordStatus: Value(recordStatus),
    );
  }

  factory Track.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Track(
      trackId: serializer.fromJson<String>(json['track_id']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      recordStatus: serializer.fromJson<String>(json['record_status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'record_status': serializer.toJson<String>(recordStatus),
    };
  }

  Track copyWith({
    String? trackId,
    int? createdAt,
    int? updatedAt,
    String? recordStatus,
  }) => Track(
    trackId: trackId ?? this.trackId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    recordStatus: recordStatus ?? this.recordStatus,
  );
  Track copyWithCompanion(TracksCompanion data) {
    return Track(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      recordStatus: data.recordStatus.present
          ? data.recordStatus.value
          : this.recordStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Track(')
          ..write('trackId: $trackId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('recordStatus: $recordStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, createdAt, updatedAt, recordStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Track &&
          other.trackId == this.trackId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.recordStatus == this.recordStatus);
}

class TracksCompanion extends UpdateCompanion<Track> {
  final Value<String> trackId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<String> recordStatus;
  final Value<int> rowid;
  const TracksCompanion({
    this.trackId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.recordStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TracksCompanion.insert({
    required String trackId,
    required int createdAt,
    required int updatedAt,
    this.recordStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Track> custom({
    Expression<String>? trackId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? recordStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (recordStatus != null) 'record_status': recordStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TracksCompanion copyWith({
    Value<String>? trackId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<String>? recordStatus,
    Value<int>? rowid,
  }) {
    return TracksCompanion(
      trackId: trackId ?? this.trackId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      recordStatus: recordStatus ?? this.recordStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (recordStatus.present) {
      map['record_status'] = Variable<String>(recordStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('trackId: $trackId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('recordStatus: $recordStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AudioFiles extends Table with TableInfo<AudioFiles, AudioFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AudioFiles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _audioFileIdMeta = const VerificationMeta(
    'audioFileId',
  );
  late final GeneratedColumn<String> audioFileId = GeneratedColumn<String>(
    'audio_file_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (file_size IS NULL OR file_size >= 0)',
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  late final GeneratedColumn<int> modifiedAt = GeneratedColumn<int>(
    'modified_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _codecMeta = const VerificationMeta('codec');
  late final GeneratedColumn<String> codec = GeneratedColumn<String>(
    'codec',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (duration_ms IS NULL OR duration_ms >= 0)',
  );
  static const VerificationMeta _bitrateMeta = const VerificationMeta(
    'bitrate',
  );
  late final GeneratedColumn<int> bitrate = GeneratedColumn<int>(
    'bitrate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (bitrate IS NULL OR bitrate > 0)',
  );
  static const VerificationMeta _sampleRateMeta = const VerificationMeta(
    'sampleRate',
  );
  late final GeneratedColumn<int> sampleRate = GeneratedColumn<int>(
    'sample_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (sample_rate IS NULL OR sample_rate > 0)',
  );
  static const VerificationMeta _totalSamplesMeta = const VerificationMeta(
    'totalSamples',
  );
  late final GeneratedColumn<int> totalSamples = GeneratedColumn<int>(
    'total_samples',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (total_samples IS NULL OR total_samples >= 0)',
  );
  static const VerificationMeta _channelsMeta = const VerificationMeta(
    'channels',
  );
  late final GeneratedColumn<int> channels = GeneratedColumn<int>(
    'channels',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (channels IS NULL OR channels > 0)',
  );
  static const VerificationMeta _bitDepthMeta = const VerificationMeta(
    'bitDepth',
  );
  late final GeneratedColumn<int> bitDepth = GeneratedColumn<int>(
    'bit_depth',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (bit_depth IS NULL OR bit_depth > 0)',
  );
  static const VerificationMeta _fingerprintValueMeta = const VerificationMeta(
    'fingerprintValue',
  );
  late final GeneratedColumn<String> fingerprintValue = GeneratedColumn<String>(
    'fingerprint_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fingerprintAlgorithmMeta =
      const VerificationMeta('fingerprintAlgorithm');
  late final GeneratedColumn<String> fingerprintAlgorithm =
      GeneratedColumn<String>(
        'fingerprint_algorithm',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _fingerprintVersionMeta =
      const VerificationMeta('fingerprintVersion');
  late final GeneratedColumn<String> fingerprintVersion =
      GeneratedColumn<String>(
        'fingerprint_version',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _fingerprintedAtMeta = const VerificationMeta(
    'fingerprintedAt',
  );
  late final GeneratedColumn<int> fingerprintedAt = GeneratedColumn<int>(
    'fingerprinted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    audioFileId,
    fileSize,
    modifiedAt,
    format,
    codec,
    durationMs,
    bitrate,
    sampleRate,
    totalSamples,
    channels,
    bitDepth,
    fingerprintValue,
    fingerprintAlgorithm,
    fingerprintVersion,
    fingerprintedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('audio_file_id')) {
      context.handle(
        _audioFileIdMeta,
        audioFileId.isAcceptableOrUnknown(
          data['audio_file_id']!,
          _audioFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_audioFileIdMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    }
    if (data.containsKey('codec')) {
      context.handle(
        _codecMeta,
        codec.isAcceptableOrUnknown(data['codec']!, _codecMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('bitrate')) {
      context.handle(
        _bitrateMeta,
        bitrate.isAcceptableOrUnknown(data['bitrate']!, _bitrateMeta),
      );
    }
    if (data.containsKey('sample_rate')) {
      context.handle(
        _sampleRateMeta,
        sampleRate.isAcceptableOrUnknown(data['sample_rate']!, _sampleRateMeta),
      );
    }
    if (data.containsKey('total_samples')) {
      context.handle(
        _totalSamplesMeta,
        totalSamples.isAcceptableOrUnknown(
          data['total_samples']!,
          _totalSamplesMeta,
        ),
      );
    }
    if (data.containsKey('channels')) {
      context.handle(
        _channelsMeta,
        channels.isAcceptableOrUnknown(data['channels']!, _channelsMeta),
      );
    }
    if (data.containsKey('bit_depth')) {
      context.handle(
        _bitDepthMeta,
        bitDepth.isAcceptableOrUnknown(data['bit_depth']!, _bitDepthMeta),
      );
    }
    if (data.containsKey('fingerprint_value')) {
      context.handle(
        _fingerprintValueMeta,
        fingerprintValue.isAcceptableOrUnknown(
          data['fingerprint_value']!,
          _fingerprintValueMeta,
        ),
      );
    }
    if (data.containsKey('fingerprint_algorithm')) {
      context.handle(
        _fingerprintAlgorithmMeta,
        fingerprintAlgorithm.isAcceptableOrUnknown(
          data['fingerprint_algorithm']!,
          _fingerprintAlgorithmMeta,
        ),
      );
    }
    if (data.containsKey('fingerprint_version')) {
      context.handle(
        _fingerprintVersionMeta,
        fingerprintVersion.isAcceptableOrUnknown(
          data['fingerprint_version']!,
          _fingerprintVersionMeta,
        ),
      );
    }
    if (data.containsKey('fingerprinted_at')) {
      context.handle(
        _fingerprintedAtMeta,
        fingerprintedAt.isAcceptableOrUnknown(
          data['fingerprinted_at']!,
          _fingerprintedAtMeta,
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
  Set<GeneratedColumn> get $primaryKey => {audioFileId};
  @override
  AudioFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioFile(
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      ),
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      ),
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      ),
      codec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codec'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      bitrate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bitrate'],
      ),
      sampleRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_rate'],
      ),
      totalSamples: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_samples'],
      ),
      channels: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}channels'],
      ),
      bitDepth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bit_depth'],
      ),
      fingerprintValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint_value'],
      ),
      fingerprintAlgorithm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint_algorithm'],
      ),
      fingerprintVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint_version'],
      ),
      fingerprintedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fingerprinted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  AudioFiles createAlias(String alias) {
    return AudioFiles(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK((fingerprint_value IS NULL AND fingerprint_algorithm IS NULL AND fingerprint_version IS NULL AND fingerprinted_at IS NULL)OR(fingerprint_value IS NOT NULL AND fingerprint_algorithm IS NOT NULL AND fingerprint_version IS NOT NULL AND fingerprinted_at IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AudioFile extends DataClass implements Insertable<AudioFile> {
  final String audioFileId;
  final int? fileSize;
  final int? modifiedAt;
  final String? format;
  final String? codec;
  final int? durationMs;
  final int? bitrate;
  final int? sampleRate;
  final int? totalSamples;
  final int? channels;
  final int? bitDepth;
  final String? fingerprintValue;
  final String? fingerprintAlgorithm;
  final String? fingerprintVersion;
  final int? fingerprintedAt;
  final int createdAt;
  final int updatedAt;
  const AudioFile({
    required this.audioFileId,
    this.fileSize,
    this.modifiedAt,
    this.format,
    this.codec,
    this.durationMs,
    this.bitrate,
    this.sampleRate,
    this.totalSamples,
    this.channels,
    this.bitDepth,
    this.fingerprintValue,
    this.fingerprintAlgorithm,
    this.fingerprintVersion,
    this.fingerprintedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['audio_file_id'] = Variable<String>(audioFileId);
    if (!nullToAbsent || fileSize != null) {
      map['file_size'] = Variable<int>(fileSize);
    }
    if (!nullToAbsent || modifiedAt != null) {
      map['modified_at'] = Variable<int>(modifiedAt);
    }
    if (!nullToAbsent || format != null) {
      map['format'] = Variable<String>(format);
    }
    if (!nullToAbsent || codec != null) {
      map['codec'] = Variable<String>(codec);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || bitrate != null) {
      map['bitrate'] = Variable<int>(bitrate);
    }
    if (!nullToAbsent || sampleRate != null) {
      map['sample_rate'] = Variable<int>(sampleRate);
    }
    if (!nullToAbsent || totalSamples != null) {
      map['total_samples'] = Variable<int>(totalSamples);
    }
    if (!nullToAbsent || channels != null) {
      map['channels'] = Variable<int>(channels);
    }
    if (!nullToAbsent || bitDepth != null) {
      map['bit_depth'] = Variable<int>(bitDepth);
    }
    if (!nullToAbsent || fingerprintValue != null) {
      map['fingerprint_value'] = Variable<String>(fingerprintValue);
    }
    if (!nullToAbsent || fingerprintAlgorithm != null) {
      map['fingerprint_algorithm'] = Variable<String>(fingerprintAlgorithm);
    }
    if (!nullToAbsent || fingerprintVersion != null) {
      map['fingerprint_version'] = Variable<String>(fingerprintVersion);
    }
    if (!nullToAbsent || fingerprintedAt != null) {
      map['fingerprinted_at'] = Variable<int>(fingerprintedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AudioFilesCompanion toCompanion(bool nullToAbsent) {
    return AudioFilesCompanion(
      audioFileId: Value(audioFileId),
      fileSize: fileSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSize),
      modifiedAt: modifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedAt),
      format: format == null && nullToAbsent
          ? const Value.absent()
          : Value(format),
      codec: codec == null && nullToAbsent
          ? const Value.absent()
          : Value(codec),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      bitrate: bitrate == null && nullToAbsent
          ? const Value.absent()
          : Value(bitrate),
      sampleRate: sampleRate == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleRate),
      totalSamples: totalSamples == null && nullToAbsent
          ? const Value.absent()
          : Value(totalSamples),
      channels: channels == null && nullToAbsent
          ? const Value.absent()
          : Value(channels),
      bitDepth: bitDepth == null && nullToAbsent
          ? const Value.absent()
          : Value(bitDepth),
      fingerprintValue: fingerprintValue == null && nullToAbsent
          ? const Value.absent()
          : Value(fingerprintValue),
      fingerprintAlgorithm: fingerprintAlgorithm == null && nullToAbsent
          ? const Value.absent()
          : Value(fingerprintAlgorithm),
      fingerprintVersion: fingerprintVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(fingerprintVersion),
      fingerprintedAt: fingerprintedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(fingerprintedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AudioFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioFile(
      audioFileId: serializer.fromJson<String>(json['audio_file_id']),
      fileSize: serializer.fromJson<int?>(json['file_size']),
      modifiedAt: serializer.fromJson<int?>(json['modified_at']),
      format: serializer.fromJson<String?>(json['format']),
      codec: serializer.fromJson<String?>(json['codec']),
      durationMs: serializer.fromJson<int?>(json['duration_ms']),
      bitrate: serializer.fromJson<int?>(json['bitrate']),
      sampleRate: serializer.fromJson<int?>(json['sample_rate']),
      totalSamples: serializer.fromJson<int?>(json['total_samples']),
      channels: serializer.fromJson<int?>(json['channels']),
      bitDepth: serializer.fromJson<int?>(json['bit_depth']),
      fingerprintValue: serializer.fromJson<String?>(json['fingerprint_value']),
      fingerprintAlgorithm: serializer.fromJson<String?>(
        json['fingerprint_algorithm'],
      ),
      fingerprintVersion: serializer.fromJson<String?>(
        json['fingerprint_version'],
      ),
      fingerprintedAt: serializer.fromJson<int?>(json['fingerprinted_at']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'audio_file_id': serializer.toJson<String>(audioFileId),
      'file_size': serializer.toJson<int?>(fileSize),
      'modified_at': serializer.toJson<int?>(modifiedAt),
      'format': serializer.toJson<String?>(format),
      'codec': serializer.toJson<String?>(codec),
      'duration_ms': serializer.toJson<int?>(durationMs),
      'bitrate': serializer.toJson<int?>(bitrate),
      'sample_rate': serializer.toJson<int?>(sampleRate),
      'total_samples': serializer.toJson<int?>(totalSamples),
      'channels': serializer.toJson<int?>(channels),
      'bit_depth': serializer.toJson<int?>(bitDepth),
      'fingerprint_value': serializer.toJson<String?>(fingerprintValue),
      'fingerprint_algorithm': serializer.toJson<String?>(fingerprintAlgorithm),
      'fingerprint_version': serializer.toJson<String?>(fingerprintVersion),
      'fingerprinted_at': serializer.toJson<int?>(fingerprintedAt),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  AudioFile copyWith({
    String? audioFileId,
    Value<int?> fileSize = const Value.absent(),
    Value<int?> modifiedAt = const Value.absent(),
    Value<String?> format = const Value.absent(),
    Value<String?> codec = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> bitrate = const Value.absent(),
    Value<int?> sampleRate = const Value.absent(),
    Value<int?> totalSamples = const Value.absent(),
    Value<int?> channels = const Value.absent(),
    Value<int?> bitDepth = const Value.absent(),
    Value<String?> fingerprintValue = const Value.absent(),
    Value<String?> fingerprintAlgorithm = const Value.absent(),
    Value<String?> fingerprintVersion = const Value.absent(),
    Value<int?> fingerprintedAt = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => AudioFile(
    audioFileId: audioFileId ?? this.audioFileId,
    fileSize: fileSize.present ? fileSize.value : this.fileSize,
    modifiedAt: modifiedAt.present ? modifiedAt.value : this.modifiedAt,
    format: format.present ? format.value : this.format,
    codec: codec.present ? codec.value : this.codec,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    bitrate: bitrate.present ? bitrate.value : this.bitrate,
    sampleRate: sampleRate.present ? sampleRate.value : this.sampleRate,
    totalSamples: totalSamples.present ? totalSamples.value : this.totalSamples,
    channels: channels.present ? channels.value : this.channels,
    bitDepth: bitDepth.present ? bitDepth.value : this.bitDepth,
    fingerprintValue: fingerprintValue.present
        ? fingerprintValue.value
        : this.fingerprintValue,
    fingerprintAlgorithm: fingerprintAlgorithm.present
        ? fingerprintAlgorithm.value
        : this.fingerprintAlgorithm,
    fingerprintVersion: fingerprintVersion.present
        ? fingerprintVersion.value
        : this.fingerprintVersion,
    fingerprintedAt: fingerprintedAt.present
        ? fingerprintedAt.value
        : this.fingerprintedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AudioFile copyWithCompanion(AudioFilesCompanion data) {
    return AudioFile(
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      format: data.format.present ? data.format.value : this.format,
      codec: data.codec.present ? data.codec.value : this.codec,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      bitrate: data.bitrate.present ? data.bitrate.value : this.bitrate,
      sampleRate: data.sampleRate.present
          ? data.sampleRate.value
          : this.sampleRate,
      totalSamples: data.totalSamples.present
          ? data.totalSamples.value
          : this.totalSamples,
      channels: data.channels.present ? data.channels.value : this.channels,
      bitDepth: data.bitDepth.present ? data.bitDepth.value : this.bitDepth,
      fingerprintValue: data.fingerprintValue.present
          ? data.fingerprintValue.value
          : this.fingerprintValue,
      fingerprintAlgorithm: data.fingerprintAlgorithm.present
          ? data.fingerprintAlgorithm.value
          : this.fingerprintAlgorithm,
      fingerprintVersion: data.fingerprintVersion.present
          ? data.fingerprintVersion.value
          : this.fingerprintVersion,
      fingerprintedAt: data.fingerprintedAt.present
          ? data.fingerprintedAt.value
          : this.fingerprintedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioFile(')
          ..write('audioFileId: $audioFileId, ')
          ..write('fileSize: $fileSize, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('format: $format, ')
          ..write('codec: $codec, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('totalSamples: $totalSamples, ')
          ..write('channels: $channels, ')
          ..write('bitDepth: $bitDepth, ')
          ..write('fingerprintValue: $fingerprintValue, ')
          ..write('fingerprintAlgorithm: $fingerprintAlgorithm, ')
          ..write('fingerprintVersion: $fingerprintVersion, ')
          ..write('fingerprintedAt: $fingerprintedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    audioFileId,
    fileSize,
    modifiedAt,
    format,
    codec,
    durationMs,
    bitrate,
    sampleRate,
    totalSamples,
    channels,
    bitDepth,
    fingerprintValue,
    fingerprintAlgorithm,
    fingerprintVersion,
    fingerprintedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioFile &&
          other.audioFileId == this.audioFileId &&
          other.fileSize == this.fileSize &&
          other.modifiedAt == this.modifiedAt &&
          other.format == this.format &&
          other.codec == this.codec &&
          other.durationMs == this.durationMs &&
          other.bitrate == this.bitrate &&
          other.sampleRate == this.sampleRate &&
          other.totalSamples == this.totalSamples &&
          other.channels == this.channels &&
          other.bitDepth == this.bitDepth &&
          other.fingerprintValue == this.fingerprintValue &&
          other.fingerprintAlgorithm == this.fingerprintAlgorithm &&
          other.fingerprintVersion == this.fingerprintVersion &&
          other.fingerprintedAt == this.fingerprintedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AudioFilesCompanion extends UpdateCompanion<AudioFile> {
  final Value<String> audioFileId;
  final Value<int?> fileSize;
  final Value<int?> modifiedAt;
  final Value<String?> format;
  final Value<String?> codec;
  final Value<int?> durationMs;
  final Value<int?> bitrate;
  final Value<int?> sampleRate;
  final Value<int?> totalSamples;
  final Value<int?> channels;
  final Value<int?> bitDepth;
  final Value<String?> fingerprintValue;
  final Value<String?> fingerprintAlgorithm;
  final Value<String?> fingerprintVersion;
  final Value<int?> fingerprintedAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AudioFilesCompanion({
    this.audioFileId = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.format = const Value.absent(),
    this.codec = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.totalSamples = const Value.absent(),
    this.channels = const Value.absent(),
    this.bitDepth = const Value.absent(),
    this.fingerprintValue = const Value.absent(),
    this.fingerprintAlgorithm = const Value.absent(),
    this.fingerprintVersion = const Value.absent(),
    this.fingerprintedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioFilesCompanion.insert({
    required String audioFileId,
    this.fileSize = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.format = const Value.absent(),
    this.codec = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.totalSamples = const Value.absent(),
    this.channels = const Value.absent(),
    this.bitDepth = const Value.absent(),
    this.fingerprintValue = const Value.absent(),
    this.fingerprintAlgorithm = const Value.absent(),
    this.fingerprintVersion = const Value.absent(),
    this.fingerprintedAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : audioFileId = Value(audioFileId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AudioFile> custom({
    Expression<String>? audioFileId,
    Expression<int>? fileSize,
    Expression<int>? modifiedAt,
    Expression<String>? format,
    Expression<String>? codec,
    Expression<int>? durationMs,
    Expression<int>? bitrate,
    Expression<int>? sampleRate,
    Expression<int>? totalSamples,
    Expression<int>? channels,
    Expression<int>? bitDepth,
    Expression<String>? fingerprintValue,
    Expression<String>? fingerprintAlgorithm,
    Expression<String>? fingerprintVersion,
    Expression<int>? fingerprintedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (fileSize != null) 'file_size': fileSize,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (format != null) 'format': format,
      if (codec != null) 'codec': codec,
      if (durationMs != null) 'duration_ms': durationMs,
      if (bitrate != null) 'bitrate': bitrate,
      if (sampleRate != null) 'sample_rate': sampleRate,
      if (totalSamples != null) 'total_samples': totalSamples,
      if (channels != null) 'channels': channels,
      if (bitDepth != null) 'bit_depth': bitDepth,
      if (fingerprintValue != null) 'fingerprint_value': fingerprintValue,
      if (fingerprintAlgorithm != null)
        'fingerprint_algorithm': fingerprintAlgorithm,
      if (fingerprintVersion != null) 'fingerprint_version': fingerprintVersion,
      if (fingerprintedAt != null) 'fingerprinted_at': fingerprintedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioFilesCompanion copyWith({
    Value<String>? audioFileId,
    Value<int?>? fileSize,
    Value<int?>? modifiedAt,
    Value<String?>? format,
    Value<String?>? codec,
    Value<int?>? durationMs,
    Value<int?>? bitrate,
    Value<int?>? sampleRate,
    Value<int?>? totalSamples,
    Value<int?>? channels,
    Value<int?>? bitDepth,
    Value<String?>? fingerprintValue,
    Value<String?>? fingerprintAlgorithm,
    Value<String?>? fingerprintVersion,
    Value<int?>? fingerprintedAt,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AudioFilesCompanion(
      audioFileId: audioFileId ?? this.audioFileId,
      fileSize: fileSize ?? this.fileSize,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      format: format ?? this.format,
      codec: codec ?? this.codec,
      durationMs: durationMs ?? this.durationMs,
      bitrate: bitrate ?? this.bitrate,
      sampleRate: sampleRate ?? this.sampleRate,
      totalSamples: totalSamples ?? this.totalSamples,
      channels: channels ?? this.channels,
      bitDepth: bitDepth ?? this.bitDepth,
      fingerprintValue: fingerprintValue ?? this.fingerprintValue,
      fingerprintAlgorithm: fingerprintAlgorithm ?? this.fingerprintAlgorithm,
      fingerprintVersion: fingerprintVersion ?? this.fingerprintVersion,
      fingerprintedAt: fingerprintedAt ?? this.fingerprintedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<int>(modifiedAt.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (codec.present) {
      map['codec'] = Variable<String>(codec.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (bitrate.present) {
      map['bitrate'] = Variable<int>(bitrate.value);
    }
    if (sampleRate.present) {
      map['sample_rate'] = Variable<int>(sampleRate.value);
    }
    if (totalSamples.present) {
      map['total_samples'] = Variable<int>(totalSamples.value);
    }
    if (channels.present) {
      map['channels'] = Variable<int>(channels.value);
    }
    if (bitDepth.present) {
      map['bit_depth'] = Variable<int>(bitDepth.value);
    }
    if (fingerprintValue.present) {
      map['fingerprint_value'] = Variable<String>(fingerprintValue.value);
    }
    if (fingerprintAlgorithm.present) {
      map['fingerprint_algorithm'] = Variable<String>(
        fingerprintAlgorithm.value,
      );
    }
    if (fingerprintVersion.present) {
      map['fingerprint_version'] = Variable<String>(fingerprintVersion.value);
    }
    if (fingerprintedAt.present) {
      map['fingerprinted_at'] = Variable<int>(fingerprintedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioFilesCompanion(')
          ..write('audioFileId: $audioFileId, ')
          ..write('fileSize: $fileSize, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('format: $format, ')
          ..write('codec: $codec, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('totalSamples: $totalSamples, ')
          ..write('channels: $channels, ')
          ..write('bitDepth: $bitDepth, ')
          ..write('fingerprintValue: $fingerprintValue, ')
          ..write('fingerprintAlgorithm: $fingerprintAlgorithm, ')
          ..write('fingerprintVersion: $fingerprintVersion, ')
          ..write('fingerprintedAt: $fingerprintedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AudioFileLocations extends Table
    with TableInfo<AudioFileLocations, AudioFileLocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AudioFileLocations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _audioFileIdMeta = const VerificationMeta(
    'audioFileId',
  );
  late final GeneratedColumn<String> audioFileId = GeneratedColumn<String>(
    'audio_file_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _locationUriMeta = const VerificationMeta(
    'locationUri',
  );
  late final GeneratedColumn<String> locationUri = GeneratedColumn<String>(
    'location_uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _normalizedUriMeta = const VerificationMeta(
    'normalizedUri',
  );
  late final GeneratedColumn<String> normalizedUri = GeneratedColumn<String>(
    'normalized_uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (display_name IS NULL OR length(trim(display_name)) > 0)',
  );
  static const VerificationMeta _isCurrentMeta = const VerificationMeta(
    'isCurrent',
  );
  late final GeneratedColumn<int> isCurrent = GeneratedColumn<int>(
    'is_current',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (is_current IN (0, 1))',
  );
  static const VerificationMeta _validFromMeta = const VerificationMeta(
    'validFrom',
  );
  late final GeneratedColumn<int> validFrom = GeneratedColumn<int>(
    'valid_from',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _validToMeta = const VerificationMeta(
    'validTo',
  );
  late final GeneratedColumn<int> validTo = GeneratedColumn<int>(
    'valid_to',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    locationId,
    audioFileId,
    locationUri,
    normalizedUri,
    displayName,
    isCurrent,
    validFrom,
    validTo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_file_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioFileLocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('audio_file_id')) {
      context.handle(
        _audioFileIdMeta,
        audioFileId.isAcceptableOrUnknown(
          data['audio_file_id']!,
          _audioFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_audioFileIdMeta);
    }
    if (data.containsKey('location_uri')) {
      context.handle(
        _locationUriMeta,
        locationUri.isAcceptableOrUnknown(
          data['location_uri']!,
          _locationUriMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_locationUriMeta);
    }
    if (data.containsKey('normalized_uri')) {
      context.handle(
        _normalizedUriMeta,
        normalizedUri.isAcceptableOrUnknown(
          data['normalized_uri']!,
          _normalizedUriMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedUriMeta);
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
    if (data.containsKey('is_current')) {
      context.handle(
        _isCurrentMeta,
        isCurrent.isAcceptableOrUnknown(data['is_current']!, _isCurrentMeta),
      );
    } else if (isInserting) {
      context.missing(_isCurrentMeta);
    }
    if (data.containsKey('valid_from')) {
      context.handle(
        _validFromMeta,
        validFrom.isAcceptableOrUnknown(data['valid_from']!, _validFromMeta),
      );
    } else if (isInserting) {
      context.missing(_validFromMeta);
    }
    if (data.containsKey('valid_to')) {
      context.handle(
        _validToMeta,
        validTo.isAcceptableOrUnknown(data['valid_to']!, _validToMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {locationId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {locationId, audioFileId},
  ];
  @override
  AudioFileLocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioFileLocation(
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
      locationUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_uri'],
      )!,
      normalizedUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_uri'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      isCurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_current'],
      )!,
      validFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valid_from'],
      )!,
      validTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valid_to'],
      ),
    );
  }

  @override
  AudioFileLocations createAlias(String alias) {
    return AudioFileLocations(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(location_id, audio_file_id)',
    'CHECK((is_current = 1 AND valid_to IS NULL)OR(is_current = 0 AND valid_to IS NOT NULL))',
    'CHECK(valid_to IS NULL OR valid_from <= valid_to)',
    'FOREIGN KEY(audio_file_id)REFERENCES audio_files(audio_file_id)ON DELETE CASCADE',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AudioFileLocation extends DataClass
    implements Insertable<AudioFileLocation> {
  final String locationId;
  final String audioFileId;
  final String locationUri;
  final String normalizedUri;
  final String? displayName;
  final int isCurrent;
  final int validFrom;
  final int? validTo;
  const AudioFileLocation({
    required this.locationId,
    required this.audioFileId,
    required this.locationUri,
    required this.normalizedUri,
    this.displayName,
    required this.isCurrent,
    required this.validFrom,
    this.validTo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['location_id'] = Variable<String>(locationId);
    map['audio_file_id'] = Variable<String>(audioFileId);
    map['location_uri'] = Variable<String>(locationUri);
    map['normalized_uri'] = Variable<String>(normalizedUri);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['is_current'] = Variable<int>(isCurrent);
    map['valid_from'] = Variable<int>(validFrom);
    if (!nullToAbsent || validTo != null) {
      map['valid_to'] = Variable<int>(validTo);
    }
    return map;
  }

  AudioFileLocationsCompanion toCompanion(bool nullToAbsent) {
    return AudioFileLocationsCompanion(
      locationId: Value(locationId),
      audioFileId: Value(audioFileId),
      locationUri: Value(locationUri),
      normalizedUri: Value(normalizedUri),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      isCurrent: Value(isCurrent),
      validFrom: Value(validFrom),
      validTo: validTo == null && nullToAbsent
          ? const Value.absent()
          : Value(validTo),
    );
  }

  factory AudioFileLocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioFileLocation(
      locationId: serializer.fromJson<String>(json['location_id']),
      audioFileId: serializer.fromJson<String>(json['audio_file_id']),
      locationUri: serializer.fromJson<String>(json['location_uri']),
      normalizedUri: serializer.fromJson<String>(json['normalized_uri']),
      displayName: serializer.fromJson<String?>(json['display_name']),
      isCurrent: serializer.fromJson<int>(json['is_current']),
      validFrom: serializer.fromJson<int>(json['valid_from']),
      validTo: serializer.fromJson<int?>(json['valid_to']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'location_id': serializer.toJson<String>(locationId),
      'audio_file_id': serializer.toJson<String>(audioFileId),
      'location_uri': serializer.toJson<String>(locationUri),
      'normalized_uri': serializer.toJson<String>(normalizedUri),
      'display_name': serializer.toJson<String?>(displayName),
      'is_current': serializer.toJson<int>(isCurrent),
      'valid_from': serializer.toJson<int>(validFrom),
      'valid_to': serializer.toJson<int?>(validTo),
    };
  }

  AudioFileLocation copyWith({
    String? locationId,
    String? audioFileId,
    String? locationUri,
    String? normalizedUri,
    Value<String?> displayName = const Value.absent(),
    int? isCurrent,
    int? validFrom,
    Value<int?> validTo = const Value.absent(),
  }) => AudioFileLocation(
    locationId: locationId ?? this.locationId,
    audioFileId: audioFileId ?? this.audioFileId,
    locationUri: locationUri ?? this.locationUri,
    normalizedUri: normalizedUri ?? this.normalizedUri,
    displayName: displayName.present ? displayName.value : this.displayName,
    isCurrent: isCurrent ?? this.isCurrent,
    validFrom: validFrom ?? this.validFrom,
    validTo: validTo.present ? validTo.value : this.validTo,
  );
  AudioFileLocation copyWithCompanion(AudioFileLocationsCompanion data) {
    return AudioFileLocation(
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
      locationUri: data.locationUri.present
          ? data.locationUri.value
          : this.locationUri,
      normalizedUri: data.normalizedUri.present
          ? data.normalizedUri.value
          : this.normalizedUri,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      isCurrent: data.isCurrent.present ? data.isCurrent.value : this.isCurrent,
      validFrom: data.validFrom.present ? data.validFrom.value : this.validFrom,
      validTo: data.validTo.present ? data.validTo.value : this.validTo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioFileLocation(')
          ..write('locationId: $locationId, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('locationUri: $locationUri, ')
          ..write('normalizedUri: $normalizedUri, ')
          ..write('displayName: $displayName, ')
          ..write('isCurrent: $isCurrent, ')
          ..write('validFrom: $validFrom, ')
          ..write('validTo: $validTo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    locationId,
    audioFileId,
    locationUri,
    normalizedUri,
    displayName,
    isCurrent,
    validFrom,
    validTo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioFileLocation &&
          other.locationId == this.locationId &&
          other.audioFileId == this.audioFileId &&
          other.locationUri == this.locationUri &&
          other.normalizedUri == this.normalizedUri &&
          other.displayName == this.displayName &&
          other.isCurrent == this.isCurrent &&
          other.validFrom == this.validFrom &&
          other.validTo == this.validTo);
}

class AudioFileLocationsCompanion extends UpdateCompanion<AudioFileLocation> {
  final Value<String> locationId;
  final Value<String> audioFileId;
  final Value<String> locationUri;
  final Value<String> normalizedUri;
  final Value<String?> displayName;
  final Value<int> isCurrent;
  final Value<int> validFrom;
  final Value<int?> validTo;
  final Value<int> rowid;
  const AudioFileLocationsCompanion({
    this.locationId = const Value.absent(),
    this.audioFileId = const Value.absent(),
    this.locationUri = const Value.absent(),
    this.normalizedUri = const Value.absent(),
    this.displayName = const Value.absent(),
    this.isCurrent = const Value.absent(),
    this.validFrom = const Value.absent(),
    this.validTo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioFileLocationsCompanion.insert({
    required String locationId,
    required String audioFileId,
    required String locationUri,
    required String normalizedUri,
    this.displayName = const Value.absent(),
    required int isCurrent,
    required int validFrom,
    this.validTo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : locationId = Value(locationId),
       audioFileId = Value(audioFileId),
       locationUri = Value(locationUri),
       normalizedUri = Value(normalizedUri),
       isCurrent = Value(isCurrent),
       validFrom = Value(validFrom);
  static Insertable<AudioFileLocation> custom({
    Expression<String>? locationId,
    Expression<String>? audioFileId,
    Expression<String>? locationUri,
    Expression<String>? normalizedUri,
    Expression<String>? displayName,
    Expression<int>? isCurrent,
    Expression<int>? validFrom,
    Expression<int>? validTo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (locationId != null) 'location_id': locationId,
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (locationUri != null) 'location_uri': locationUri,
      if (normalizedUri != null) 'normalized_uri': normalizedUri,
      if (displayName != null) 'display_name': displayName,
      if (isCurrent != null) 'is_current': isCurrent,
      if (validFrom != null) 'valid_from': validFrom,
      if (validTo != null) 'valid_to': validTo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioFileLocationsCompanion copyWith({
    Value<String>? locationId,
    Value<String>? audioFileId,
    Value<String>? locationUri,
    Value<String>? normalizedUri,
    Value<String?>? displayName,
    Value<int>? isCurrent,
    Value<int>? validFrom,
    Value<int?>? validTo,
    Value<int>? rowid,
  }) {
    return AudioFileLocationsCompanion(
      locationId: locationId ?? this.locationId,
      audioFileId: audioFileId ?? this.audioFileId,
      locationUri: locationUri ?? this.locationUri,
      normalizedUri: normalizedUri ?? this.normalizedUri,
      displayName: displayName ?? this.displayName,
      isCurrent: isCurrent ?? this.isCurrent,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
    }
    if (locationUri.present) {
      map['location_uri'] = Variable<String>(locationUri.value);
    }
    if (normalizedUri.present) {
      map['normalized_uri'] = Variable<String>(normalizedUri.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (isCurrent.present) {
      map['is_current'] = Variable<int>(isCurrent.value);
    }
    if (validFrom.present) {
      map['valid_from'] = Variable<int>(validFrom.value);
    }
    if (validTo.present) {
      map['valid_to'] = Variable<int>(validTo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioFileLocationsCompanion(')
          ..write('locationId: $locationId, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('locationUri: $locationUri, ')
          ..write('normalizedUri: $normalizedUri, ')
          ..write('displayName: $displayName, ')
          ..write('isCurrent: $isCurrent, ')
          ..write('validFrom: $validFrom, ')
          ..write('validTo: $validTo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SourceAudioFiles extends Table
    with TableInfo<SourceAudioFiles, SourceAudioFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SourceAudioFiles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _audioFileIdMeta = const VerificationMeta(
    'audioFileId',
  );
  late final GeneratedColumn<String> audioFileId = GeneratedColumn<String>(
    'audio_file_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _firstSeenAtMeta = const VerificationMeta(
    'firstSeenAt',
  );
  late final GeneratedColumn<int> firstSeenAt = GeneratedColumn<int>(
    'first_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  late final GeneratedColumn<int> lastSeenAt = GeneratedColumn<int>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lastScanIdMeta = const VerificationMeta(
    'lastScanId',
  );
  late final GeneratedColumn<String> lastScanId = GeneratedColumn<String>(
    'last_scan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _presenceStatusMeta = const VerificationMeta(
    'presenceStatus',
  );
  late final GeneratedColumn<String> presenceStatus = GeneratedColumn<String>(
    'presence_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (presence_status IN (\'present\', \'not_seen\', \'unknown\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    audioFileId,
    locationId,
    relativePath,
    firstSeenAt,
    lastSeenAt,
    lastScanId,
    presenceStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_audio_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceAudioFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('audio_file_id')) {
      context.handle(
        _audioFileIdMeta,
        audioFileId.isAcceptableOrUnknown(
          data['audio_file_id']!,
          _audioFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_audioFileIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
        _firstSeenAtMeta,
        firstSeenAt.isAcceptableOrUnknown(
          data['first_seen_at']!,
          _firstSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstSeenAtMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    if (data.containsKey('last_scan_id')) {
      context.handle(
        _lastScanIdMeta,
        lastScanId.isAcceptableOrUnknown(
          data['last_scan_id']!,
          _lastScanIdMeta,
        ),
      );
    }
    if (data.containsKey('presence_status')) {
      context.handle(
        _presenceStatusMeta,
        presenceStatus.isAcceptableOrUnknown(
          data['presence_status']!,
          _presenceStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presenceStatusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, locationId};
  @override
  SourceAudioFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceAudioFile(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      ),
      firstSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_seen_at'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen_at'],
      )!,
      lastScanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_scan_id'],
      ),
      presenceStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presence_status'],
      )!,
    );
  }

  @override
  SourceAudioFiles createAlias(String alias) {
    return SourceAudioFiles(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(source_id, location_id)',
    'CHECK(first_seen_at <= last_seen_at)',
    'FOREIGN KEY(source_id)REFERENCES music_sources(source_id)ON DELETE RESTRICT',
    'FOREIGN KEY(location_id, audio_file_id)REFERENCES audio_file_locations(location_id, audio_file_id)ON DELETE CASCADE',
    'FOREIGN KEY(last_scan_id, source_id)REFERENCES source_scan_runs(scan_id, source_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SourceAudioFile extends DataClass implements Insertable<SourceAudioFile> {
  final String sourceId;
  final String audioFileId;
  final String locationId;
  final String? relativePath;
  final int firstSeenAt;
  final int lastSeenAt;
  final String? lastScanId;
  final String presenceStatus;
  const SourceAudioFile({
    required this.sourceId,
    required this.audioFileId,
    required this.locationId,
    this.relativePath,
    required this.firstSeenAt,
    required this.lastSeenAt,
    this.lastScanId,
    required this.presenceStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['audio_file_id'] = Variable<String>(audioFileId);
    map['location_id'] = Variable<String>(locationId);
    if (!nullToAbsent || relativePath != null) {
      map['relative_path'] = Variable<String>(relativePath);
    }
    map['first_seen_at'] = Variable<int>(firstSeenAt);
    map['last_seen_at'] = Variable<int>(lastSeenAt);
    if (!nullToAbsent || lastScanId != null) {
      map['last_scan_id'] = Variable<String>(lastScanId);
    }
    map['presence_status'] = Variable<String>(presenceStatus);
    return map;
  }

  SourceAudioFilesCompanion toCompanion(bool nullToAbsent) {
    return SourceAudioFilesCompanion(
      sourceId: Value(sourceId),
      audioFileId: Value(audioFileId),
      locationId: Value(locationId),
      relativePath: relativePath == null && nullToAbsent
          ? const Value.absent()
          : Value(relativePath),
      firstSeenAt: Value(firstSeenAt),
      lastSeenAt: Value(lastSeenAt),
      lastScanId: lastScanId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScanId),
      presenceStatus: Value(presenceStatus),
    );
  }

  factory SourceAudioFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceAudioFile(
      sourceId: serializer.fromJson<String>(json['source_id']),
      audioFileId: serializer.fromJson<String>(json['audio_file_id']),
      locationId: serializer.fromJson<String>(json['location_id']),
      relativePath: serializer.fromJson<String?>(json['relative_path']),
      firstSeenAt: serializer.fromJson<int>(json['first_seen_at']),
      lastSeenAt: serializer.fromJson<int>(json['last_seen_at']),
      lastScanId: serializer.fromJson<String?>(json['last_scan_id']),
      presenceStatus: serializer.fromJson<String>(json['presence_status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source_id': serializer.toJson<String>(sourceId),
      'audio_file_id': serializer.toJson<String>(audioFileId),
      'location_id': serializer.toJson<String>(locationId),
      'relative_path': serializer.toJson<String?>(relativePath),
      'first_seen_at': serializer.toJson<int>(firstSeenAt),
      'last_seen_at': serializer.toJson<int>(lastSeenAt),
      'last_scan_id': serializer.toJson<String?>(lastScanId),
      'presence_status': serializer.toJson<String>(presenceStatus),
    };
  }

  SourceAudioFile copyWith({
    String? sourceId,
    String? audioFileId,
    String? locationId,
    Value<String?> relativePath = const Value.absent(),
    int? firstSeenAt,
    int? lastSeenAt,
    Value<String?> lastScanId = const Value.absent(),
    String? presenceStatus,
  }) => SourceAudioFile(
    sourceId: sourceId ?? this.sourceId,
    audioFileId: audioFileId ?? this.audioFileId,
    locationId: locationId ?? this.locationId,
    relativePath: relativePath.present ? relativePath.value : this.relativePath,
    firstSeenAt: firstSeenAt ?? this.firstSeenAt,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    lastScanId: lastScanId.present ? lastScanId.value : this.lastScanId,
    presenceStatus: presenceStatus ?? this.presenceStatus,
  );
  SourceAudioFile copyWithCompanion(SourceAudioFilesCompanion data) {
    return SourceAudioFile(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
      lastScanId: data.lastScanId.present
          ? data.lastScanId.value
          : this.lastScanId,
      presenceStatus: data.presenceStatus.present
          ? data.presenceStatus.value
          : this.presenceStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceAudioFile(')
          ..write('sourceId: $sourceId, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('locationId: $locationId, ')
          ..write('relativePath: $relativePath, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('lastScanId: $lastScanId, ')
          ..write('presenceStatus: $presenceStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    audioFileId,
    locationId,
    relativePath,
    firstSeenAt,
    lastSeenAt,
    lastScanId,
    presenceStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceAudioFile &&
          other.sourceId == this.sourceId &&
          other.audioFileId == this.audioFileId &&
          other.locationId == this.locationId &&
          other.relativePath == this.relativePath &&
          other.firstSeenAt == this.firstSeenAt &&
          other.lastSeenAt == this.lastSeenAt &&
          other.lastScanId == this.lastScanId &&
          other.presenceStatus == this.presenceStatus);
}

class SourceAudioFilesCompanion extends UpdateCompanion<SourceAudioFile> {
  final Value<String> sourceId;
  final Value<String> audioFileId;
  final Value<String> locationId;
  final Value<String?> relativePath;
  final Value<int> firstSeenAt;
  final Value<int> lastSeenAt;
  final Value<String?> lastScanId;
  final Value<String> presenceStatus;
  final Value<int> rowid;
  const SourceAudioFilesCompanion({
    this.sourceId = const Value.absent(),
    this.audioFileId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.lastScanId = const Value.absent(),
    this.presenceStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceAudioFilesCompanion.insert({
    required String sourceId,
    required String audioFileId,
    required String locationId,
    this.relativePath = const Value.absent(),
    required int firstSeenAt,
    required int lastSeenAt,
    this.lastScanId = const Value.absent(),
    required String presenceStatus,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       audioFileId = Value(audioFileId),
       locationId = Value(locationId),
       firstSeenAt = Value(firstSeenAt),
       lastSeenAt = Value(lastSeenAt),
       presenceStatus = Value(presenceStatus);
  static Insertable<SourceAudioFile> custom({
    Expression<String>? sourceId,
    Expression<String>? audioFileId,
    Expression<String>? locationId,
    Expression<String>? relativePath,
    Expression<int>? firstSeenAt,
    Expression<int>? lastSeenAt,
    Expression<String>? lastScanId,
    Expression<String>? presenceStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (locationId != null) 'location_id': locationId,
      if (relativePath != null) 'relative_path': relativePath,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (lastScanId != null) 'last_scan_id': lastScanId,
      if (presenceStatus != null) 'presence_status': presenceStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceAudioFilesCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? audioFileId,
    Value<String>? locationId,
    Value<String?>? relativePath,
    Value<int>? firstSeenAt,
    Value<int>? lastSeenAt,
    Value<String?>? lastScanId,
    Value<String>? presenceStatus,
    Value<int>? rowid,
  }) {
    return SourceAudioFilesCompanion(
      sourceId: sourceId ?? this.sourceId,
      audioFileId: audioFileId ?? this.audioFileId,
      locationId: locationId ?? this.locationId,
      relativePath: relativePath ?? this.relativePath,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      lastScanId: lastScanId ?? this.lastScanId,
      presenceStatus: presenceStatus ?? this.presenceStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<int>(firstSeenAt.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<int>(lastSeenAt.value);
    }
    if (lastScanId.present) {
      map['last_scan_id'] = Variable<String>(lastScanId.value);
    }
    if (presenceStatus.present) {
      map['presence_status'] = Variable<String>(presenceStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceAudioFilesCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('locationId: $locationId, ')
          ..write('relativePath: $relativePath, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('lastScanId: $lastScanId, ')
          ..write('presenceStatus: $presenceStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ArtworkAssets extends Table with TableInfo<ArtworkAssets, ArtworkAsset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ArtworkAssets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _artworkAssetIdMeta = const VerificationMeta(
    'artworkAssetId',
  );
  late final GeneratedColumn<String> artworkAssetId = GeneratedColumn<String>(
    'artwork_asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _storagePathMeta = const VerificationMeta(
    'storagePath',
  );
  late final GeneratedColumn<String> storagePath = GeneratedColumn<String>(
    'storage_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (file_size IS NULL OR file_size >= 0)',
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (width IS NULL OR width > 0)',
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (height IS NULL OR height > 0)',
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    artworkAssetId,
    storagePath,
    mimeType,
    fileSize,
    width,
    height,
    contentHash,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artwork_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArtworkAsset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('artwork_asset_id')) {
      context.handle(
        _artworkAssetIdMeta,
        artworkAssetId.isAcceptableOrUnknown(
          data['artwork_asset_id']!,
          _artworkAssetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_artworkAssetIdMeta);
    }
    if (data.containsKey('storage_path')) {
      context.handle(
        _storagePathMeta,
        storagePath.isAcceptableOrUnknown(
          data['storage_path']!,
          _storagePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_storagePathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {artworkAssetId};
  @override
  ArtworkAsset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtworkAsset(
      artworkAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_asset_id'],
      )!,
      storagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}storage_path'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  ArtworkAssets createAlias(String alias) {
    return ArtworkAssets(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class ArtworkAsset extends DataClass implements Insertable<ArtworkAsset> {
  final String artworkAssetId;
  final String storagePath;
  final String mimeType;
  final int? fileSize;
  final int? width;
  final int? height;
  final String? contentHash;
  final int createdAt;
  const ArtworkAsset({
    required this.artworkAssetId,
    required this.storagePath,
    required this.mimeType,
    this.fileSize,
    this.width,
    this.height,
    this.contentHash,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['artwork_asset_id'] = Variable<String>(artworkAssetId);
    map['storage_path'] = Variable<String>(storagePath);
    map['mime_type'] = Variable<String>(mimeType);
    if (!nullToAbsent || fileSize != null) {
      map['file_size'] = Variable<int>(fileSize);
    }
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ArtworkAssetsCompanion toCompanion(bool nullToAbsent) {
    return ArtworkAssetsCompanion(
      artworkAssetId: Value(artworkAssetId),
      storagePath: Value(storagePath),
      mimeType: Value(mimeType),
      fileSize: fileSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fileSize),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
      createdAt: Value(createdAt),
    );
  }

  factory ArtworkAsset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtworkAsset(
      artworkAssetId: serializer.fromJson<String>(json['artwork_asset_id']),
      storagePath: serializer.fromJson<String>(json['storage_path']),
      mimeType: serializer.fromJson<String>(json['mime_type']),
      fileSize: serializer.fromJson<int?>(json['file_size']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      contentHash: serializer.fromJson<String?>(json['content_hash']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'artwork_asset_id': serializer.toJson<String>(artworkAssetId),
      'storage_path': serializer.toJson<String>(storagePath),
      'mime_type': serializer.toJson<String>(mimeType),
      'file_size': serializer.toJson<int?>(fileSize),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'content_hash': serializer.toJson<String?>(contentHash),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  ArtworkAsset copyWith({
    String? artworkAssetId,
    String? storagePath,
    String? mimeType,
    Value<int?> fileSize = const Value.absent(),
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<String?> contentHash = const Value.absent(),
    int? createdAt,
  }) => ArtworkAsset(
    artworkAssetId: artworkAssetId ?? this.artworkAssetId,
    storagePath: storagePath ?? this.storagePath,
    mimeType: mimeType ?? this.mimeType,
    fileSize: fileSize.present ? fileSize.value : this.fileSize,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
    createdAt: createdAt ?? this.createdAt,
  );
  ArtworkAsset copyWithCompanion(ArtworkAssetsCompanion data) {
    return ArtworkAsset(
      artworkAssetId: data.artworkAssetId.present
          ? data.artworkAssetId.value
          : this.artworkAssetId,
      storagePath: data.storagePath.present
          ? data.storagePath.value
          : this.storagePath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtworkAsset(')
          ..write('artworkAssetId: $artworkAssetId, ')
          ..write('storagePath: $storagePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('fileSize: $fileSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('contentHash: $contentHash, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    artworkAssetId,
    storagePath,
    mimeType,
    fileSize,
    width,
    height,
    contentHash,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArtworkAsset &&
          other.artworkAssetId == this.artworkAssetId &&
          other.storagePath == this.storagePath &&
          other.mimeType == this.mimeType &&
          other.fileSize == this.fileSize &&
          other.width == this.width &&
          other.height == this.height &&
          other.contentHash == this.contentHash &&
          other.createdAt == this.createdAt);
}

class ArtworkAssetsCompanion extends UpdateCompanion<ArtworkAsset> {
  final Value<String> artworkAssetId;
  final Value<String> storagePath;
  final Value<String> mimeType;
  final Value<int?> fileSize;
  final Value<int?> width;
  final Value<int?> height;
  final Value<String?> contentHash;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ArtworkAssetsCompanion({
    this.artworkAssetId = const Value.absent(),
    this.storagePath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtworkAssetsCompanion.insert({
    required String artworkAssetId,
    required String storagePath,
    required String mimeType,
    this.fileSize = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.contentHash = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : artworkAssetId = Value(artworkAssetId),
       storagePath = Value(storagePath),
       mimeType = Value(mimeType),
       createdAt = Value(createdAt);
  static Insertable<ArtworkAsset> custom({
    Expression<String>? artworkAssetId,
    Expression<String>? storagePath,
    Expression<String>? mimeType,
    Expression<int>? fileSize,
    Expression<int>? width,
    Expression<int>? height,
    Expression<String>? contentHash,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (artworkAssetId != null) 'artwork_asset_id': artworkAssetId,
      if (storagePath != null) 'storage_path': storagePath,
      if (mimeType != null) 'mime_type': mimeType,
      if (fileSize != null) 'file_size': fileSize,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (contentHash != null) 'content_hash': contentHash,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtworkAssetsCompanion copyWith({
    Value<String>? artworkAssetId,
    Value<String>? storagePath,
    Value<String>? mimeType,
    Value<int?>? fileSize,
    Value<int?>? width,
    Value<int?>? height,
    Value<String?>? contentHash,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ArtworkAssetsCompanion(
      artworkAssetId: artworkAssetId ?? this.artworkAssetId,
      storagePath: storagePath ?? this.storagePath,
      mimeType: mimeType ?? this.mimeType,
      fileSize: fileSize ?? this.fileSize,
      width: width ?? this.width,
      height: height ?? this.height,
      contentHash: contentHash ?? this.contentHash,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (artworkAssetId.present) {
      map['artwork_asset_id'] = Variable<String>(artworkAssetId.value);
    }
    if (storagePath.present) {
      map['storage_path'] = Variable<String>(storagePath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtworkAssetsCompanion(')
          ..write('artworkAssetId: $artworkAssetId, ')
          ..write('storagePath: $storagePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('fileSize: $fileSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('contentHash: $contentHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AudioFileMetadata extends Table
    with TableInfo<AudioFileMetadata, AudioFileMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AudioFileMetadata(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _audioFileIdMeta = const VerificationMeta(
    'audioFileId',
  );
  late final GeneratedColumn<String> audioFileId = GeneratedColumn<String>(
    'audio_file_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (track_number IS NULL OR track_number > 0)',
  );
  static const VerificationMeta _trackTotalMeta = const VerificationMeta(
    'trackTotal',
  );
  late final GeneratedColumn<int> trackTotal = GeneratedColumn<int>(
    'track_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (track_total IS NULL OR track_total > 0)',
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (year IS NULL OR year > 0)',
  );
  static const VerificationMeta _artworkAssetIdMeta = const VerificationMeta(
    'artworkAssetId',
  );
  late final GeneratedColumn<String> artworkAssetId = GeneratedColumn<String>(
    'artwork_asset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _coverMimeTypeMeta = const VerificationMeta(
    'coverMimeType',
  );
  late final GeneratedColumn<String> coverMimeType = GeneratedColumn<String>(
    'cover_mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _coverTypeMeta = const VerificationMeta(
    'coverType',
  );
  late final GeneratedColumn<String> coverType = GeneratedColumn<String>(
    'cover_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _extraMetadataJsonMeta = const VerificationMeta(
    'extraMetadataJson',
  );
  late final GeneratedColumn<String> extraMetadataJson =
      GeneratedColumn<String>(
        'extra_metadata_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  late final GeneratedColumn<int> readAt = GeneratedColumn<int>(
    'read_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    audioFileId,
    title,
    artist,
    album,
    trackNumber,
    trackTotal,
    year,
    artworkAssetId,
    coverMimeType,
    coverType,
    extraMetadataJson,
    readAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_file_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioFileMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('audio_file_id')) {
      context.handle(
        _audioFileIdMeta,
        audioFileId.isAcceptableOrUnknown(
          data['audio_file_id']!,
          _audioFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_audioFileIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    }
    if (data.containsKey('track_total')) {
      context.handle(
        _trackTotalMeta,
        trackTotal.isAcceptableOrUnknown(data['track_total']!, _trackTotalMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('artwork_asset_id')) {
      context.handle(
        _artworkAssetIdMeta,
        artworkAssetId.isAcceptableOrUnknown(
          data['artwork_asset_id']!,
          _artworkAssetIdMeta,
        ),
      );
    }
    if (data.containsKey('cover_mime_type')) {
      context.handle(
        _coverMimeTypeMeta,
        coverMimeType.isAcceptableOrUnknown(
          data['cover_mime_type']!,
          _coverMimeTypeMeta,
        ),
      );
    }
    if (data.containsKey('cover_type')) {
      context.handle(
        _coverTypeMeta,
        coverType.isAcceptableOrUnknown(data['cover_type']!, _coverTypeMeta),
      );
    }
    if (data.containsKey('extra_metadata_json')) {
      context.handle(
        _extraMetadataJsonMeta,
        extraMetadataJson.isAcceptableOrUnknown(
          data['extra_metadata_json']!,
          _extraMetadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    } else if (isInserting) {
      context.missing(_readAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {audioFileId};
  @override
  AudioFileMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioFileMetadataData(
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      ),
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      ),
      trackTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_total'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      artworkAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_asset_id'],
      ),
      coverMimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_mime_type'],
      ),
      coverType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_type'],
      ),
      extraMetadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_metadata_json'],
      ),
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_at'],
      )!,
    );
  }

  @override
  AudioFileMetadata createAlias(String alias) {
    return AudioFileMetadata(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(audio_file_id)REFERENCES audio_files(audio_file_id)ON DELETE CASCADE',
    'FOREIGN KEY(artwork_asset_id)REFERENCES artwork_assets(artwork_asset_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AudioFileMetadataData extends DataClass
    implements Insertable<AudioFileMetadataData> {
  final String audioFileId;
  final String? title;
  final String? artist;
  final String? album;
  final int? trackNumber;
  final int? trackTotal;
  final int? year;
  final String? artworkAssetId;
  final String? coverMimeType;
  final String? coverType;
  final String? extraMetadataJson;
  final int readAt;
  const AudioFileMetadataData({
    required this.audioFileId,
    this.title,
    this.artist,
    this.album,
    this.trackNumber,
    this.trackTotal,
    this.year,
    this.artworkAssetId,
    this.coverMimeType,
    this.coverType,
    this.extraMetadataJson,
    required this.readAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['audio_file_id'] = Variable<String>(audioFileId);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || album != null) {
      map['album'] = Variable<String>(album);
    }
    if (!nullToAbsent || trackNumber != null) {
      map['track_number'] = Variable<int>(trackNumber);
    }
    if (!nullToAbsent || trackTotal != null) {
      map['track_total'] = Variable<int>(trackTotal);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || artworkAssetId != null) {
      map['artwork_asset_id'] = Variable<String>(artworkAssetId);
    }
    if (!nullToAbsent || coverMimeType != null) {
      map['cover_mime_type'] = Variable<String>(coverMimeType);
    }
    if (!nullToAbsent || coverType != null) {
      map['cover_type'] = Variable<String>(coverType);
    }
    if (!nullToAbsent || extraMetadataJson != null) {
      map['extra_metadata_json'] = Variable<String>(extraMetadataJson);
    }
    map['read_at'] = Variable<int>(readAt);
    return map;
  }

  AudioFileMetadataCompanion toCompanion(bool nullToAbsent) {
    return AudioFileMetadataCompanion(
      audioFileId: Value(audioFileId),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      album: album == null && nullToAbsent
          ? const Value.absent()
          : Value(album),
      trackNumber: trackNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNumber),
      trackTotal: trackTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(trackTotal),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      artworkAssetId: artworkAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkAssetId),
      coverMimeType: coverMimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(coverMimeType),
      coverType: coverType == null && nullToAbsent
          ? const Value.absent()
          : Value(coverType),
      extraMetadataJson: extraMetadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(extraMetadataJson),
      readAt: Value(readAt),
    );
  }

  factory AudioFileMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioFileMetadataData(
      audioFileId: serializer.fromJson<String>(json['audio_file_id']),
      title: serializer.fromJson<String?>(json['title']),
      artist: serializer.fromJson<String?>(json['artist']),
      album: serializer.fromJson<String?>(json['album']),
      trackNumber: serializer.fromJson<int?>(json['track_number']),
      trackTotal: serializer.fromJson<int?>(json['track_total']),
      year: serializer.fromJson<int?>(json['year']),
      artworkAssetId: serializer.fromJson<String?>(json['artwork_asset_id']),
      coverMimeType: serializer.fromJson<String?>(json['cover_mime_type']),
      coverType: serializer.fromJson<String?>(json['cover_type']),
      extraMetadataJson: serializer.fromJson<String?>(
        json['extra_metadata_json'],
      ),
      readAt: serializer.fromJson<int>(json['read_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'audio_file_id': serializer.toJson<String>(audioFileId),
      'title': serializer.toJson<String?>(title),
      'artist': serializer.toJson<String?>(artist),
      'album': serializer.toJson<String?>(album),
      'track_number': serializer.toJson<int?>(trackNumber),
      'track_total': serializer.toJson<int?>(trackTotal),
      'year': serializer.toJson<int?>(year),
      'artwork_asset_id': serializer.toJson<String?>(artworkAssetId),
      'cover_mime_type': serializer.toJson<String?>(coverMimeType),
      'cover_type': serializer.toJson<String?>(coverType),
      'extra_metadata_json': serializer.toJson<String?>(extraMetadataJson),
      'read_at': serializer.toJson<int>(readAt),
    };
  }

  AudioFileMetadataData copyWith({
    String? audioFileId,
    Value<String?> title = const Value.absent(),
    Value<String?> artist = const Value.absent(),
    Value<String?> album = const Value.absent(),
    Value<int?> trackNumber = const Value.absent(),
    Value<int?> trackTotal = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<String?> artworkAssetId = const Value.absent(),
    Value<String?> coverMimeType = const Value.absent(),
    Value<String?> coverType = const Value.absent(),
    Value<String?> extraMetadataJson = const Value.absent(),
    int? readAt,
  }) => AudioFileMetadataData(
    audioFileId: audioFileId ?? this.audioFileId,
    title: title.present ? title.value : this.title,
    artist: artist.present ? artist.value : this.artist,
    album: album.present ? album.value : this.album,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    trackTotal: trackTotal.present ? trackTotal.value : this.trackTotal,
    year: year.present ? year.value : this.year,
    artworkAssetId: artworkAssetId.present
        ? artworkAssetId.value
        : this.artworkAssetId,
    coverMimeType: coverMimeType.present
        ? coverMimeType.value
        : this.coverMimeType,
    coverType: coverType.present ? coverType.value : this.coverType,
    extraMetadataJson: extraMetadataJson.present
        ? extraMetadataJson.value
        : this.extraMetadataJson,
    readAt: readAt ?? this.readAt,
  );
  AudioFileMetadataData copyWithCompanion(AudioFileMetadataCompanion data) {
    return AudioFileMetadataData(
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      album: data.album.present ? data.album.value : this.album,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      trackTotal: data.trackTotal.present
          ? data.trackTotal.value
          : this.trackTotal,
      year: data.year.present ? data.year.value : this.year,
      artworkAssetId: data.artworkAssetId.present
          ? data.artworkAssetId.value
          : this.artworkAssetId,
      coverMimeType: data.coverMimeType.present
          ? data.coverMimeType.value
          : this.coverMimeType,
      coverType: data.coverType.present ? data.coverType.value : this.coverType,
      extraMetadataJson: data.extraMetadataJson.present
          ? data.extraMetadataJson.value
          : this.extraMetadataJson,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioFileMetadataData(')
          ..write('audioFileId: $audioFileId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('trackTotal: $trackTotal, ')
          ..write('year: $year, ')
          ..write('artworkAssetId: $artworkAssetId, ')
          ..write('coverMimeType: $coverMimeType, ')
          ..write('coverType: $coverType, ')
          ..write('extraMetadataJson: $extraMetadataJson, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    audioFileId,
    title,
    artist,
    album,
    trackNumber,
    trackTotal,
    year,
    artworkAssetId,
    coverMimeType,
    coverType,
    extraMetadataJson,
    readAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioFileMetadataData &&
          other.audioFileId == this.audioFileId &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.album == this.album &&
          other.trackNumber == this.trackNumber &&
          other.trackTotal == this.trackTotal &&
          other.year == this.year &&
          other.artworkAssetId == this.artworkAssetId &&
          other.coverMimeType == this.coverMimeType &&
          other.coverType == this.coverType &&
          other.extraMetadataJson == this.extraMetadataJson &&
          other.readAt == this.readAt);
}

class AudioFileMetadataCompanion
    extends UpdateCompanion<AudioFileMetadataData> {
  final Value<String> audioFileId;
  final Value<String?> title;
  final Value<String?> artist;
  final Value<String?> album;
  final Value<int?> trackNumber;
  final Value<int?> trackTotal;
  final Value<int?> year;
  final Value<String?> artworkAssetId;
  final Value<String?> coverMimeType;
  final Value<String?> coverType;
  final Value<String?> extraMetadataJson;
  final Value<int> readAt;
  final Value<int> rowid;
  const AudioFileMetadataCompanion({
    this.audioFileId = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.trackTotal = const Value.absent(),
    this.year = const Value.absent(),
    this.artworkAssetId = const Value.absent(),
    this.coverMimeType = const Value.absent(),
    this.coverType = const Value.absent(),
    this.extraMetadataJson = const Value.absent(),
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioFileMetadataCompanion.insert({
    required String audioFileId,
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.album = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.trackTotal = const Value.absent(),
    this.year = const Value.absent(),
    this.artworkAssetId = const Value.absent(),
    this.coverMimeType = const Value.absent(),
    this.coverType = const Value.absent(),
    this.extraMetadataJson = const Value.absent(),
    required int readAt,
    this.rowid = const Value.absent(),
  }) : audioFileId = Value(audioFileId),
       readAt = Value(readAt);
  static Insertable<AudioFileMetadataData> custom({
    Expression<String>? audioFileId,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? album,
    Expression<int>? trackNumber,
    Expression<int>? trackTotal,
    Expression<int>? year,
    Expression<String>? artworkAssetId,
    Expression<String>? coverMimeType,
    Expression<String>? coverType,
    Expression<String>? extraMetadataJson,
    Expression<int>? readAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (album != null) 'album': album,
      if (trackNumber != null) 'track_number': trackNumber,
      if (trackTotal != null) 'track_total': trackTotal,
      if (year != null) 'year': year,
      if (artworkAssetId != null) 'artwork_asset_id': artworkAssetId,
      if (coverMimeType != null) 'cover_mime_type': coverMimeType,
      if (coverType != null) 'cover_type': coverType,
      if (extraMetadataJson != null) 'extra_metadata_json': extraMetadataJson,
      if (readAt != null) 'read_at': readAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioFileMetadataCompanion copyWith({
    Value<String>? audioFileId,
    Value<String?>? title,
    Value<String?>? artist,
    Value<String?>? album,
    Value<int?>? trackNumber,
    Value<int?>? trackTotal,
    Value<int?>? year,
    Value<String?>? artworkAssetId,
    Value<String?>? coverMimeType,
    Value<String?>? coverType,
    Value<String?>? extraMetadataJson,
    Value<int>? readAt,
    Value<int>? rowid,
  }) {
    return AudioFileMetadataCompanion(
      audioFileId: audioFileId ?? this.audioFileId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      trackNumber: trackNumber ?? this.trackNumber,
      trackTotal: trackTotal ?? this.trackTotal,
      year: year ?? this.year,
      artworkAssetId: artworkAssetId ?? this.artworkAssetId,
      coverMimeType: coverMimeType ?? this.coverMimeType,
      coverType: coverType ?? this.coverType,
      extraMetadataJson: extraMetadataJson ?? this.extraMetadataJson,
      readAt: readAt ?? this.readAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (trackTotal.present) {
      map['track_total'] = Variable<int>(trackTotal.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (artworkAssetId.present) {
      map['artwork_asset_id'] = Variable<String>(artworkAssetId.value);
    }
    if (coverMimeType.present) {
      map['cover_mime_type'] = Variable<String>(coverMimeType.value);
    }
    if (coverType.present) {
      map['cover_type'] = Variable<String>(coverType.value);
    }
    if (extraMetadataJson.present) {
      map['extra_metadata_json'] = Variable<String>(extraMetadataJson.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<int>(readAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioFileMetadataCompanion(')
          ..write('audioFileId: $audioFileId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('album: $album, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('trackTotal: $trackTotal, ')
          ..write('year: $year, ')
          ..write('artworkAssetId: $artworkAssetId, ')
          ..write('coverMimeType: $coverMimeType, ')
          ..write('coverType: $coverType, ')
          ..write('extraMetadataJson: $extraMetadataJson, ')
          ..write('readAt: $readAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Albums extends Table with TableInfo<Albums, Album> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Albums(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _normalizedTitleMeta = const VerificationMeta(
    'normalizedTitle',
  );
  late final GeneratedColumn<String> normalizedTitle = GeneratedColumn<String>(
    'normalized_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _titleOriginMeta = const VerificationMeta(
    'titleOrigin',
  );
  late final GeneratedColumn<String> titleOrigin = GeneratedColumn<String>(
    'title_origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (title_origin IN (\'user\', \'cue\', \'legacy\'))',
  );
  static const VerificationMeta _titleSourceCueRevisionIdMeta =
      const VerificationMeta('titleSourceCueRevisionId');
  late final GeneratedColumn<String> titleSourceCueRevisionId =
      GeneratedColumn<String>(
        'title_source_cue_revision_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _releaseYearMeta = const VerificationMeta(
    'releaseYear',
  );
  late final GeneratedColumn<int> releaseYear = GeneratedColumn<int>(
    'release_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (release_year IS NULL OR release_year > 0)',
  );
  static const VerificationMeta _releaseDateMeta = const VerificationMeta(
    'releaseDate',
  );
  late final GeneratedColumn<String> releaseDate = GeneratedColumn<String>(
    'release_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _albumTypeMeta = const VerificationMeta(
    'albumType',
  );
  late final GeneratedColumn<String> albumType = GeneratedColumn<String>(
    'album_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _editionMeta = const VerificationMeta(
    'edition',
  );
  late final GeneratedColumn<String> edition = GeneratedColumn<String>(
    'edition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _catalogNumberMeta = const VerificationMeta(
    'catalogNumber',
  );
  late final GeneratedColumn<String> catalogNumber = GeneratedColumn<String>(
    'catalog_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    albumId,
    title,
    normalizedTitle,
    titleOrigin,
    titleSourceCueRevisionId,
    releaseYear,
    releaseDate,
    albumType,
    edition,
    label,
    catalogNumber,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'albums';
  @override
  VerificationContext validateIntegrity(
    Insertable<Album> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('normalized_title')) {
      context.handle(
        _normalizedTitleMeta,
        normalizedTitle.isAcceptableOrUnknown(
          data['normalized_title']!,
          _normalizedTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedTitleMeta);
    }
    if (data.containsKey('title_origin')) {
      context.handle(
        _titleOriginMeta,
        titleOrigin.isAcceptableOrUnknown(
          data['title_origin']!,
          _titleOriginMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_titleOriginMeta);
    }
    if (data.containsKey('title_source_cue_revision_id')) {
      context.handle(
        _titleSourceCueRevisionIdMeta,
        titleSourceCueRevisionId.isAcceptableOrUnknown(
          data['title_source_cue_revision_id']!,
          _titleSourceCueRevisionIdMeta,
        ),
      );
    }
    if (data.containsKey('release_year')) {
      context.handle(
        _releaseYearMeta,
        releaseYear.isAcceptableOrUnknown(
          data['release_year']!,
          _releaseYearMeta,
        ),
      );
    }
    if (data.containsKey('release_date')) {
      context.handle(
        _releaseDateMeta,
        releaseDate.isAcceptableOrUnknown(
          data['release_date']!,
          _releaseDateMeta,
        ),
      );
    }
    if (data.containsKey('album_type')) {
      context.handle(
        _albumTypeMeta,
        albumType.isAcceptableOrUnknown(data['album_type']!, _albumTypeMeta),
      );
    }
    if (data.containsKey('edition')) {
      context.handle(
        _editionMeta,
        edition.isAcceptableOrUnknown(data['edition']!, _editionMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('catalog_number')) {
      context.handle(
        _catalogNumberMeta,
        catalogNumber.isAcceptableOrUnknown(
          data['catalog_number']!,
          _catalogNumberMeta,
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
  Set<GeneratedColumn> get $primaryKey => {albumId};
  @override
  Album map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Album(
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      normalizedTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_title'],
      )!,
      titleOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_origin'],
      )!,
      titleSourceCueRevisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_source_cue_revision_id'],
      ),
      releaseYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}release_year'],
      ),
      releaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}release_date'],
      ),
      albumType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_type'],
      ),
      edition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      catalogNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_number'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Albums createAlias(String alias) {
    return Albums(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK((title_origin = \'cue\' AND title_source_cue_revision_id IS NOT NULL)OR(title_origin IN (\'user\', \'legacy\') AND title_source_cue_revision_id IS NULL))',
    'FOREIGN KEY(title_source_cue_revision_id)REFERENCES cue_sheet_revisions(revision_id)ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Album extends DataClass implements Insertable<Album> {
  final String albumId;
  final String title;
  final String normalizedTitle;
  final String titleOrigin;
  final String? titleSourceCueRevisionId;
  final int? releaseYear;
  final String? releaseDate;
  final String? albumType;
  final String? edition;
  final String? label;
  final String? catalogNumber;
  final int createdAt;
  final int updatedAt;
  const Album({
    required this.albumId,
    required this.title,
    required this.normalizedTitle,
    required this.titleOrigin,
    this.titleSourceCueRevisionId,
    this.releaseYear,
    this.releaseDate,
    this.albumType,
    this.edition,
    this.label,
    this.catalogNumber,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_id'] = Variable<String>(albumId);
    map['title'] = Variable<String>(title);
    map['normalized_title'] = Variable<String>(normalizedTitle);
    map['title_origin'] = Variable<String>(titleOrigin);
    if (!nullToAbsent || titleSourceCueRevisionId != null) {
      map['title_source_cue_revision_id'] = Variable<String>(
        titleSourceCueRevisionId,
      );
    }
    if (!nullToAbsent || releaseYear != null) {
      map['release_year'] = Variable<int>(releaseYear);
    }
    if (!nullToAbsent || releaseDate != null) {
      map['release_date'] = Variable<String>(releaseDate);
    }
    if (!nullToAbsent || albumType != null) {
      map['album_type'] = Variable<String>(albumType);
    }
    if (!nullToAbsent || edition != null) {
      map['edition'] = Variable<String>(edition);
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || catalogNumber != null) {
      map['catalog_number'] = Variable<String>(catalogNumber);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AlbumsCompanion toCompanion(bool nullToAbsent) {
    return AlbumsCompanion(
      albumId: Value(albumId),
      title: Value(title),
      normalizedTitle: Value(normalizedTitle),
      titleOrigin: Value(titleOrigin),
      titleSourceCueRevisionId: titleSourceCueRevisionId == null && nullToAbsent
          ? const Value.absent()
          : Value(titleSourceCueRevisionId),
      releaseYear: releaseYear == null && nullToAbsent
          ? const Value.absent()
          : Value(releaseYear),
      releaseDate: releaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(releaseDate),
      albumType: albumType == null && nullToAbsent
          ? const Value.absent()
          : Value(albumType),
      edition: edition == null && nullToAbsent
          ? const Value.absent()
          : Value(edition),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      catalogNumber: catalogNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(catalogNumber),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Album.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Album(
      albumId: serializer.fromJson<String>(json['album_id']),
      title: serializer.fromJson<String>(json['title']),
      normalizedTitle: serializer.fromJson<String>(json['normalized_title']),
      titleOrigin: serializer.fromJson<String>(json['title_origin']),
      titleSourceCueRevisionId: serializer.fromJson<String?>(
        json['title_source_cue_revision_id'],
      ),
      releaseYear: serializer.fromJson<int?>(json['release_year']),
      releaseDate: serializer.fromJson<String?>(json['release_date']),
      albumType: serializer.fromJson<String?>(json['album_type']),
      edition: serializer.fromJson<String?>(json['edition']),
      label: serializer.fromJson<String?>(json['label']),
      catalogNumber: serializer.fromJson<String?>(json['catalog_number']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'album_id': serializer.toJson<String>(albumId),
      'title': serializer.toJson<String>(title),
      'normalized_title': serializer.toJson<String>(normalizedTitle),
      'title_origin': serializer.toJson<String>(titleOrigin),
      'title_source_cue_revision_id': serializer.toJson<String?>(
        titleSourceCueRevisionId,
      ),
      'release_year': serializer.toJson<int?>(releaseYear),
      'release_date': serializer.toJson<String?>(releaseDate),
      'album_type': serializer.toJson<String?>(albumType),
      'edition': serializer.toJson<String?>(edition),
      'label': serializer.toJson<String?>(label),
      'catalog_number': serializer.toJson<String?>(catalogNumber),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  Album copyWith({
    String? albumId,
    String? title,
    String? normalizedTitle,
    String? titleOrigin,
    Value<String?> titleSourceCueRevisionId = const Value.absent(),
    Value<int?> releaseYear = const Value.absent(),
    Value<String?> releaseDate = const Value.absent(),
    Value<String?> albumType = const Value.absent(),
    Value<String?> edition = const Value.absent(),
    Value<String?> label = const Value.absent(),
    Value<String?> catalogNumber = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => Album(
    albumId: albumId ?? this.albumId,
    title: title ?? this.title,
    normalizedTitle: normalizedTitle ?? this.normalizedTitle,
    titleOrigin: titleOrigin ?? this.titleOrigin,
    titleSourceCueRevisionId: titleSourceCueRevisionId.present
        ? titleSourceCueRevisionId.value
        : this.titleSourceCueRevisionId,
    releaseYear: releaseYear.present ? releaseYear.value : this.releaseYear,
    releaseDate: releaseDate.present ? releaseDate.value : this.releaseDate,
    albumType: albumType.present ? albumType.value : this.albumType,
    edition: edition.present ? edition.value : this.edition,
    label: label.present ? label.value : this.label,
    catalogNumber: catalogNumber.present
        ? catalogNumber.value
        : this.catalogNumber,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Album copyWithCompanion(AlbumsCompanion data) {
    return Album(
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      title: data.title.present ? data.title.value : this.title,
      normalizedTitle: data.normalizedTitle.present
          ? data.normalizedTitle.value
          : this.normalizedTitle,
      titleOrigin: data.titleOrigin.present
          ? data.titleOrigin.value
          : this.titleOrigin,
      titleSourceCueRevisionId: data.titleSourceCueRevisionId.present
          ? data.titleSourceCueRevisionId.value
          : this.titleSourceCueRevisionId,
      releaseYear: data.releaseYear.present
          ? data.releaseYear.value
          : this.releaseYear,
      releaseDate: data.releaseDate.present
          ? data.releaseDate.value
          : this.releaseDate,
      albumType: data.albumType.present ? data.albumType.value : this.albumType,
      edition: data.edition.present ? data.edition.value : this.edition,
      label: data.label.present ? data.label.value : this.label,
      catalogNumber: data.catalogNumber.present
          ? data.catalogNumber.value
          : this.catalogNumber,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Album(')
          ..write('albumId: $albumId, ')
          ..write('title: $title, ')
          ..write('normalizedTitle: $normalizedTitle, ')
          ..write('titleOrigin: $titleOrigin, ')
          ..write('titleSourceCueRevisionId: $titleSourceCueRevisionId, ')
          ..write('releaseYear: $releaseYear, ')
          ..write('releaseDate: $releaseDate, ')
          ..write('albumType: $albumType, ')
          ..write('edition: $edition, ')
          ..write('label: $label, ')
          ..write('catalogNumber: $catalogNumber, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    albumId,
    title,
    normalizedTitle,
    titleOrigin,
    titleSourceCueRevisionId,
    releaseYear,
    releaseDate,
    albumType,
    edition,
    label,
    catalogNumber,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Album &&
          other.albumId == this.albumId &&
          other.title == this.title &&
          other.normalizedTitle == this.normalizedTitle &&
          other.titleOrigin == this.titleOrigin &&
          other.titleSourceCueRevisionId == this.titleSourceCueRevisionId &&
          other.releaseYear == this.releaseYear &&
          other.releaseDate == this.releaseDate &&
          other.albumType == this.albumType &&
          other.edition == this.edition &&
          other.label == this.label &&
          other.catalogNumber == this.catalogNumber &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AlbumsCompanion extends UpdateCompanion<Album> {
  final Value<String> albumId;
  final Value<String> title;
  final Value<String> normalizedTitle;
  final Value<String> titleOrigin;
  final Value<String?> titleSourceCueRevisionId;
  final Value<int?> releaseYear;
  final Value<String?> releaseDate;
  final Value<String?> albumType;
  final Value<String?> edition;
  final Value<String?> label;
  final Value<String?> catalogNumber;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AlbumsCompanion({
    this.albumId = const Value.absent(),
    this.title = const Value.absent(),
    this.normalizedTitle = const Value.absent(),
    this.titleOrigin = const Value.absent(),
    this.titleSourceCueRevisionId = const Value.absent(),
    this.releaseYear = const Value.absent(),
    this.releaseDate = const Value.absent(),
    this.albumType = const Value.absent(),
    this.edition = const Value.absent(),
    this.label = const Value.absent(),
    this.catalogNumber = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumsCompanion.insert({
    required String albumId,
    required String title,
    required String normalizedTitle,
    required String titleOrigin,
    this.titleSourceCueRevisionId = const Value.absent(),
    this.releaseYear = const Value.absent(),
    this.releaseDate = const Value.absent(),
    this.albumType = const Value.absent(),
    this.edition = const Value.absent(),
    this.label = const Value.absent(),
    this.catalogNumber = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId),
       title = Value(title),
       normalizedTitle = Value(normalizedTitle),
       titleOrigin = Value(titleOrigin),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Album> custom({
    Expression<String>? albumId,
    Expression<String>? title,
    Expression<String>? normalizedTitle,
    Expression<String>? titleOrigin,
    Expression<String>? titleSourceCueRevisionId,
    Expression<int>? releaseYear,
    Expression<String>? releaseDate,
    Expression<String>? albumType,
    Expression<String>? edition,
    Expression<String>? label,
    Expression<String>? catalogNumber,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumId != null) 'album_id': albumId,
      if (title != null) 'title': title,
      if (normalizedTitle != null) 'normalized_title': normalizedTitle,
      if (titleOrigin != null) 'title_origin': titleOrigin,
      if (titleSourceCueRevisionId != null)
        'title_source_cue_revision_id': titleSourceCueRevisionId,
      if (releaseYear != null) 'release_year': releaseYear,
      if (releaseDate != null) 'release_date': releaseDate,
      if (albumType != null) 'album_type': albumType,
      if (edition != null) 'edition': edition,
      if (label != null) 'label': label,
      if (catalogNumber != null) 'catalog_number': catalogNumber,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumsCompanion copyWith({
    Value<String>? albumId,
    Value<String>? title,
    Value<String>? normalizedTitle,
    Value<String>? titleOrigin,
    Value<String?>? titleSourceCueRevisionId,
    Value<int?>? releaseYear,
    Value<String?>? releaseDate,
    Value<String?>? albumType,
    Value<String?>? edition,
    Value<String?>? label,
    Value<String?>? catalogNumber,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AlbumsCompanion(
      albumId: albumId ?? this.albumId,
      title: title ?? this.title,
      normalizedTitle: normalizedTitle ?? this.normalizedTitle,
      titleOrigin: titleOrigin ?? this.titleOrigin,
      titleSourceCueRevisionId:
          titleSourceCueRevisionId ?? this.titleSourceCueRevisionId,
      releaseYear: releaseYear ?? this.releaseYear,
      releaseDate: releaseDate ?? this.releaseDate,
      albumType: albumType ?? this.albumType,
      edition: edition ?? this.edition,
      label: label ?? this.label,
      catalogNumber: catalogNumber ?? this.catalogNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (normalizedTitle.present) {
      map['normalized_title'] = Variable<String>(normalizedTitle.value);
    }
    if (titleOrigin.present) {
      map['title_origin'] = Variable<String>(titleOrigin.value);
    }
    if (titleSourceCueRevisionId.present) {
      map['title_source_cue_revision_id'] = Variable<String>(
        titleSourceCueRevisionId.value,
      );
    }
    if (releaseYear.present) {
      map['release_year'] = Variable<int>(releaseYear.value);
    }
    if (releaseDate.present) {
      map['release_date'] = Variable<String>(releaseDate.value);
    }
    if (albumType.present) {
      map['album_type'] = Variable<String>(albumType.value);
    }
    if (edition.present) {
      map['edition'] = Variable<String>(edition.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (catalogNumber.present) {
      map['catalog_number'] = Variable<String>(catalogNumber.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumsCompanion(')
          ..write('albumId: $albumId, ')
          ..write('title: $title, ')
          ..write('normalizedTitle: $normalizedTitle, ')
          ..write('titleOrigin: $titleOrigin, ')
          ..write('titleSourceCueRevisionId: $titleSourceCueRevisionId, ')
          ..write('releaseYear: $releaseYear, ')
          ..write('releaseDate: $releaseDate, ')
          ..write('albumType: $albumType, ')
          ..write('edition: $edition, ')
          ..write('label: $label, ')
          ..write('catalogNumber: $catalogNumber, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CueSheets extends Table with TableInfo<CueSheets, CueSheet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CueSheets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cueSheetIdMeta = const VerificationMeta(
    'cueSheetId',
  );
  late final GeneratedColumn<String> cueSheetId = GeneratedColumn<String>(
    'cue_sheet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sourceKindMeta = const VerificationMeta(
    'sourceKind',
  );
  late final GeneratedColumn<String> sourceKind = GeneratedColumn<String>(
    'source_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (source_kind IN (\'external\', \'embedded\'))',
  );
  static const VerificationMeta _sourceLocatorMeta = const VerificationMeta(
    'sourceLocator',
  );
  late final GeneratedColumn<String> sourceLocator = GeneratedColumn<String>(
    'source_locator',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _normalizedSourceLocatorMeta =
      const VerificationMeta('normalizedSourceLocator');
  late final GeneratedColumn<String> normalizedSourceLocator =
      GeneratedColumn<String>(
        'normalized_source_locator',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _embeddedAudioFileIdMeta =
      const VerificationMeta('embeddedAudioFileId');
  late final GeneratedColumn<String> embeddedAudioFileId =
      GeneratedColumn<String>(
        'embedded_audio_file_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _lastAppliedRevisionIdMeta =
      const VerificationMeta('lastAppliedRevisionId');
  late final GeneratedColumn<String> lastAppliedRevisionId =
      GeneratedColumn<String>(
        'last_applied_revision_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    cueSheetId,
    albumId,
    sourceKind,
    sourceLocator,
    normalizedSourceLocator,
    embeddedAudioFileId,
    lastAppliedRevisionId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cue_sheets';
  @override
  VerificationContext validateIntegrity(
    Insertable<CueSheet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cue_sheet_id')) {
      context.handle(
        _cueSheetIdMeta,
        cueSheetId.isAcceptableOrUnknown(
          data['cue_sheet_id']!,
          _cueSheetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cueSheetIdMeta);
    }
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    }
    if (data.containsKey('source_kind')) {
      context.handle(
        _sourceKindMeta,
        sourceKind.isAcceptableOrUnknown(data['source_kind']!, _sourceKindMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKindMeta);
    }
    if (data.containsKey('source_locator')) {
      context.handle(
        _sourceLocatorMeta,
        sourceLocator.isAcceptableOrUnknown(
          data['source_locator']!,
          _sourceLocatorMeta,
        ),
      );
    }
    if (data.containsKey('normalized_source_locator')) {
      context.handle(
        _normalizedSourceLocatorMeta,
        normalizedSourceLocator.isAcceptableOrUnknown(
          data['normalized_source_locator']!,
          _normalizedSourceLocatorMeta,
        ),
      );
    }
    if (data.containsKey('embedded_audio_file_id')) {
      context.handle(
        _embeddedAudioFileIdMeta,
        embeddedAudioFileId.isAcceptableOrUnknown(
          data['embedded_audio_file_id']!,
          _embeddedAudioFileIdMeta,
        ),
      );
    }
    if (data.containsKey('last_applied_revision_id')) {
      context.handle(
        _lastAppliedRevisionIdMeta,
        lastAppliedRevisionId.isAcceptableOrUnknown(
          data['last_applied_revision_id']!,
          _lastAppliedRevisionIdMeta,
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
  Set<GeneratedColumn> get $primaryKey => {cueSheetId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {cueSheetId, lastAppliedRevisionId},
  ];
  @override
  CueSheet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CueSheet(
      cueSheetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cue_sheet_id'],
      )!,
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      ),
      sourceKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_kind'],
      )!,
      sourceLocator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_locator'],
      ),
      normalizedSourceLocator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_source_locator'],
      ),
      embeddedAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}embedded_audio_file_id'],
      ),
      lastAppliedRevisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_applied_revision_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  CueSheets createAlias(String alias) {
    return CueSheets(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(cue_sheet_id, last_applied_revision_id)',
    'CHECK((source_kind = \'external\' AND source_locator IS NOT NULL AND normalized_source_locator IS NOT NULL AND embedded_audio_file_id IS NULL)OR(source_kind = \'embedded\' AND source_locator IS NULL AND normalized_source_locator IS NULL AND embedded_audio_file_id IS NOT NULL))',
    'FOREIGN KEY(album_id)REFERENCES albums(album_id)ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    'FOREIGN KEY(embedded_audio_file_id)REFERENCES audio_files(audio_file_id)ON DELETE RESTRICT',
    'FOREIGN KEY(cue_sheet_id, last_applied_revision_id)REFERENCES cue_sheet_revisions(cue_sheet_id, revision_id)DEFERRABLE INITIALLY DEFERRED',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CueSheet extends DataClass implements Insertable<CueSheet> {
  final String cueSheetId;
  final String? albumId;
  final String sourceKind;
  final String? sourceLocator;
  final String? normalizedSourceLocator;
  final String? embeddedAudioFileId;
  final String? lastAppliedRevisionId;
  final int createdAt;
  final int updatedAt;
  const CueSheet({
    required this.cueSheetId,
    this.albumId,
    required this.sourceKind,
    this.sourceLocator,
    this.normalizedSourceLocator,
    this.embeddedAudioFileId,
    this.lastAppliedRevisionId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cue_sheet_id'] = Variable<String>(cueSheetId);
    if (!nullToAbsent || albumId != null) {
      map['album_id'] = Variable<String>(albumId);
    }
    map['source_kind'] = Variable<String>(sourceKind);
    if (!nullToAbsent || sourceLocator != null) {
      map['source_locator'] = Variable<String>(sourceLocator);
    }
    if (!nullToAbsent || normalizedSourceLocator != null) {
      map['normalized_source_locator'] = Variable<String>(
        normalizedSourceLocator,
      );
    }
    if (!nullToAbsent || embeddedAudioFileId != null) {
      map['embedded_audio_file_id'] = Variable<String>(embeddedAudioFileId);
    }
    if (!nullToAbsent || lastAppliedRevisionId != null) {
      map['last_applied_revision_id'] = Variable<String>(lastAppliedRevisionId);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CueSheetsCompanion toCompanion(bool nullToAbsent) {
    return CueSheetsCompanion(
      cueSheetId: Value(cueSheetId),
      albumId: albumId == null && nullToAbsent
          ? const Value.absent()
          : Value(albumId),
      sourceKind: Value(sourceKind),
      sourceLocator: sourceLocator == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceLocator),
      normalizedSourceLocator: normalizedSourceLocator == null && nullToAbsent
          ? const Value.absent()
          : Value(normalizedSourceLocator),
      embeddedAudioFileId: embeddedAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(embeddedAudioFileId),
      lastAppliedRevisionId: lastAppliedRevisionId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAppliedRevisionId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CueSheet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CueSheet(
      cueSheetId: serializer.fromJson<String>(json['cue_sheet_id']),
      albumId: serializer.fromJson<String?>(json['album_id']),
      sourceKind: serializer.fromJson<String>(json['source_kind']),
      sourceLocator: serializer.fromJson<String?>(json['source_locator']),
      normalizedSourceLocator: serializer.fromJson<String?>(
        json['normalized_source_locator'],
      ),
      embeddedAudioFileId: serializer.fromJson<String?>(
        json['embedded_audio_file_id'],
      ),
      lastAppliedRevisionId: serializer.fromJson<String?>(
        json['last_applied_revision_id'],
      ),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cue_sheet_id': serializer.toJson<String>(cueSheetId),
      'album_id': serializer.toJson<String?>(albumId),
      'source_kind': serializer.toJson<String>(sourceKind),
      'source_locator': serializer.toJson<String?>(sourceLocator),
      'normalized_source_locator': serializer.toJson<String?>(
        normalizedSourceLocator,
      ),
      'embedded_audio_file_id': serializer.toJson<String?>(embeddedAudioFileId),
      'last_applied_revision_id': serializer.toJson<String?>(
        lastAppliedRevisionId,
      ),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  CueSheet copyWith({
    String? cueSheetId,
    Value<String?> albumId = const Value.absent(),
    String? sourceKind,
    Value<String?> sourceLocator = const Value.absent(),
    Value<String?> normalizedSourceLocator = const Value.absent(),
    Value<String?> embeddedAudioFileId = const Value.absent(),
    Value<String?> lastAppliedRevisionId = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => CueSheet(
    cueSheetId: cueSheetId ?? this.cueSheetId,
    albumId: albumId.present ? albumId.value : this.albumId,
    sourceKind: sourceKind ?? this.sourceKind,
    sourceLocator: sourceLocator.present
        ? sourceLocator.value
        : this.sourceLocator,
    normalizedSourceLocator: normalizedSourceLocator.present
        ? normalizedSourceLocator.value
        : this.normalizedSourceLocator,
    embeddedAudioFileId: embeddedAudioFileId.present
        ? embeddedAudioFileId.value
        : this.embeddedAudioFileId,
    lastAppliedRevisionId: lastAppliedRevisionId.present
        ? lastAppliedRevisionId.value
        : this.lastAppliedRevisionId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CueSheet copyWithCompanion(CueSheetsCompanion data) {
    return CueSheet(
      cueSheetId: data.cueSheetId.present
          ? data.cueSheetId.value
          : this.cueSheetId,
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      sourceKind: data.sourceKind.present
          ? data.sourceKind.value
          : this.sourceKind,
      sourceLocator: data.sourceLocator.present
          ? data.sourceLocator.value
          : this.sourceLocator,
      normalizedSourceLocator: data.normalizedSourceLocator.present
          ? data.normalizedSourceLocator.value
          : this.normalizedSourceLocator,
      embeddedAudioFileId: data.embeddedAudioFileId.present
          ? data.embeddedAudioFileId.value
          : this.embeddedAudioFileId,
      lastAppliedRevisionId: data.lastAppliedRevisionId.present
          ? data.lastAppliedRevisionId.value
          : this.lastAppliedRevisionId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CueSheet(')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('albumId: $albumId, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('sourceLocator: $sourceLocator, ')
          ..write('normalizedSourceLocator: $normalizedSourceLocator, ')
          ..write('embeddedAudioFileId: $embeddedAudioFileId, ')
          ..write('lastAppliedRevisionId: $lastAppliedRevisionId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cueSheetId,
    albumId,
    sourceKind,
    sourceLocator,
    normalizedSourceLocator,
    embeddedAudioFileId,
    lastAppliedRevisionId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CueSheet &&
          other.cueSheetId == this.cueSheetId &&
          other.albumId == this.albumId &&
          other.sourceKind == this.sourceKind &&
          other.sourceLocator == this.sourceLocator &&
          other.normalizedSourceLocator == this.normalizedSourceLocator &&
          other.embeddedAudioFileId == this.embeddedAudioFileId &&
          other.lastAppliedRevisionId == this.lastAppliedRevisionId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CueSheetsCompanion extends UpdateCompanion<CueSheet> {
  final Value<String> cueSheetId;
  final Value<String?> albumId;
  final Value<String> sourceKind;
  final Value<String?> sourceLocator;
  final Value<String?> normalizedSourceLocator;
  final Value<String?> embeddedAudioFileId;
  final Value<String?> lastAppliedRevisionId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const CueSheetsCompanion({
    this.cueSheetId = const Value.absent(),
    this.albumId = const Value.absent(),
    this.sourceKind = const Value.absent(),
    this.sourceLocator = const Value.absent(),
    this.normalizedSourceLocator = const Value.absent(),
    this.embeddedAudioFileId = const Value.absent(),
    this.lastAppliedRevisionId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CueSheetsCompanion.insert({
    required String cueSheetId,
    this.albumId = const Value.absent(),
    required String sourceKind,
    this.sourceLocator = const Value.absent(),
    this.normalizedSourceLocator = const Value.absent(),
    this.embeddedAudioFileId = const Value.absent(),
    this.lastAppliedRevisionId = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : cueSheetId = Value(cueSheetId),
       sourceKind = Value(sourceKind),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CueSheet> custom({
    Expression<String>? cueSheetId,
    Expression<String>? albumId,
    Expression<String>? sourceKind,
    Expression<String>? sourceLocator,
    Expression<String>? normalizedSourceLocator,
    Expression<String>? embeddedAudioFileId,
    Expression<String>? lastAppliedRevisionId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cueSheetId != null) 'cue_sheet_id': cueSheetId,
      if (albumId != null) 'album_id': albumId,
      if (sourceKind != null) 'source_kind': sourceKind,
      if (sourceLocator != null) 'source_locator': sourceLocator,
      if (normalizedSourceLocator != null)
        'normalized_source_locator': normalizedSourceLocator,
      if (embeddedAudioFileId != null)
        'embedded_audio_file_id': embeddedAudioFileId,
      if (lastAppliedRevisionId != null)
        'last_applied_revision_id': lastAppliedRevisionId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CueSheetsCompanion copyWith({
    Value<String>? cueSheetId,
    Value<String?>? albumId,
    Value<String>? sourceKind,
    Value<String?>? sourceLocator,
    Value<String?>? normalizedSourceLocator,
    Value<String?>? embeddedAudioFileId,
    Value<String?>? lastAppliedRevisionId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return CueSheetsCompanion(
      cueSheetId: cueSheetId ?? this.cueSheetId,
      albumId: albumId ?? this.albumId,
      sourceKind: sourceKind ?? this.sourceKind,
      sourceLocator: sourceLocator ?? this.sourceLocator,
      normalizedSourceLocator:
          normalizedSourceLocator ?? this.normalizedSourceLocator,
      embeddedAudioFileId: embeddedAudioFileId ?? this.embeddedAudioFileId,
      lastAppliedRevisionId:
          lastAppliedRevisionId ?? this.lastAppliedRevisionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cueSheetId.present) {
      map['cue_sheet_id'] = Variable<String>(cueSheetId.value);
    }
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (sourceKind.present) {
      map['source_kind'] = Variable<String>(sourceKind.value);
    }
    if (sourceLocator.present) {
      map['source_locator'] = Variable<String>(sourceLocator.value);
    }
    if (normalizedSourceLocator.present) {
      map['normalized_source_locator'] = Variable<String>(
        normalizedSourceLocator.value,
      );
    }
    if (embeddedAudioFileId.present) {
      map['embedded_audio_file_id'] = Variable<String>(
        embeddedAudioFileId.value,
      );
    }
    if (lastAppliedRevisionId.present) {
      map['last_applied_revision_id'] = Variable<String>(
        lastAppliedRevisionId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CueSheetsCompanion(')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('albumId: $albumId, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('sourceLocator: $sourceLocator, ')
          ..write('normalizedSourceLocator: $normalizedSourceLocator, ')
          ..write('embeddedAudioFileId: $embeddedAudioFileId, ')
          ..write('lastAppliedRevisionId: $lastAppliedRevisionId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CueSheetRevisions extends Table
    with TableInfo<CueSheetRevisions, CueSheetRevision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CueSheetRevisions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _revisionIdMeta = const VerificationMeta(
    'revisionId',
  );
  late final GeneratedColumn<String> revisionId = GeneratedColumn<String>(
    'revision_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _cueSheetIdMeta = const VerificationMeta(
    'cueSheetId',
  );
  late final GeneratedColumn<String> cueSheetId = GeneratedColumn<String>(
    'cue_sheet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _parserVersionMeta = const VerificationMeta(
    'parserVersion',
  );
  late final GeneratedColumn<String> parserVersion = GeneratedColumn<String>(
    'parser_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(parser_version)) > 0)',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (status IN (\'validated\', \'active\', \'active_with_errors\', \'conflict\', \'invalid\', \'unsupported\', \'superseded\'))',
  );
  static const VerificationMeta _diagnosticsJsonMeta = const VerificationMeta(
    'diagnosticsJson',
  );
  late final GeneratedColumn<String> diagnosticsJson = GeneratedColumn<String>(
    'diagnostics_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _parsedAtMeta = const VerificationMeta(
    'parsedAt',
  );
  late final GeneratedColumn<int> parsedAt = GeneratedColumn<int>(
    'parsed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rawContentMeta = const VerificationMeta(
    'rawContent',
  );
  late final GeneratedColumn<Uint8List> rawContent = GeneratedColumn<Uint8List>(
    'raw_content',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceTimeUnitMeta = const VerificationMeta(
    'sourceTimeUnit',
  );
  late final GeneratedColumn<String> sourceTimeUnit = GeneratedColumn<String>(
    'source_time_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (source_time_unit IN (\'cd_frames\', \'samples\'))',
  );
  static const VerificationMeta _sourceEncodingMeta = const VerificationMeta(
    'sourceEncoding',
  );
  late final GeneratedColumn<String> sourceEncoding = GeneratedColumn<String>(
    'source_encoding',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _leadOutValueMeta = const VerificationMeta(
    'leadOutValue',
  );
  late final GeneratedColumn<int> leadOutValue = GeneratedColumn<int>(
    'lead_out_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _albumMetadataJsonMeta = const VerificationMeta(
    'albumMetadataJson',
  );
  late final GeneratedColumn<String> albumMetadataJson =
      GeneratedColumn<String>(
        'album_metadata_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  @override
  List<GeneratedColumn> get $columns => [
    revisionId,
    cueSheetId,
    contentHash,
    parserVersion,
    status,
    diagnosticsJson,
    parsedAt,
    rawContent,
    sourceTimeUnit,
    sourceEncoding,
    leadOutValue,
    albumMetadataJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cue_sheet_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CueSheetRevision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('revision_id')) {
      context.handle(
        _revisionIdMeta,
        revisionId.isAcceptableOrUnknown(data['revision_id']!, _revisionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionIdMeta);
    }
    if (data.containsKey('cue_sheet_id')) {
      context.handle(
        _cueSheetIdMeta,
        cueSheetId.isAcceptableOrUnknown(
          data['cue_sheet_id']!,
          _cueSheetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cueSheetIdMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    if (data.containsKey('parser_version')) {
      context.handle(
        _parserVersionMeta,
        parserVersion.isAcceptableOrUnknown(
          data['parser_version']!,
          _parserVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parserVersionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('diagnostics_json')) {
      context.handle(
        _diagnosticsJsonMeta,
        diagnosticsJson.isAcceptableOrUnknown(
          data['diagnostics_json']!,
          _diagnosticsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diagnosticsJsonMeta);
    }
    if (data.containsKey('parsed_at')) {
      context.handle(
        _parsedAtMeta,
        parsedAt.isAcceptableOrUnknown(data['parsed_at']!, _parsedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_parsedAtMeta);
    }
    if (data.containsKey('raw_content')) {
      context.handle(
        _rawContentMeta,
        rawContent.isAcceptableOrUnknown(data['raw_content']!, _rawContentMeta),
      );
    } else if (isInserting) {
      context.missing(_rawContentMeta);
    }
    if (data.containsKey('source_time_unit')) {
      context.handle(
        _sourceTimeUnitMeta,
        sourceTimeUnit.isAcceptableOrUnknown(
          data['source_time_unit']!,
          _sourceTimeUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceTimeUnitMeta);
    }
    if (data.containsKey('source_encoding')) {
      context.handle(
        _sourceEncodingMeta,
        sourceEncoding.isAcceptableOrUnknown(
          data['source_encoding']!,
          _sourceEncodingMeta,
        ),
      );
    }
    if (data.containsKey('lead_out_value')) {
      context.handle(
        _leadOutValueMeta,
        leadOutValue.isAcceptableOrUnknown(
          data['lead_out_value']!,
          _leadOutValueMeta,
        ),
      );
    }
    if (data.containsKey('album_metadata_json')) {
      context.handle(
        _albumMetadataJsonMeta,
        albumMetadataJson.isAcceptableOrUnknown(
          data['album_metadata_json']!,
          _albumMetadataJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {revisionId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {cueSheetId, revisionId},
    {cueSheetId, contentHash, parserVersion},
  ];
  @override
  CueSheetRevision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CueSheetRevision(
      revisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision_id'],
      )!,
      cueSheetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cue_sheet_id'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      parserVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parser_version'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      diagnosticsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagnostics_json'],
      )!,
      parsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parsed_at'],
      )!,
      rawContent: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}raw_content'],
      )!,
      sourceTimeUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_time_unit'],
      )!,
      sourceEncoding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_encoding'],
      ),
      leadOutValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lead_out_value'],
      ),
      albumMetadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_metadata_json'],
      ),
    );
  }

  @override
  CueSheetRevisions createAlias(String alias) {
    return CueSheetRevisions(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK((source_time_unit = \'cd_frames\' AND source_encoding IS NOT NULL AND source_encoding IN (\'utf8\', \'utf8_bom\', \'unsupported\', \'windows_1251\', \'utf16le_bom\', \'utf16be_bom\') AND lead_out_value IS NULL)OR(source_time_unit = \'samples\' AND source_encoding IS NULL AND lead_out_value IS NOT NULL AND lead_out_value >= 0))',
    'CHECK(length(content_hash) = 64 AND content_hash NOT GLOB \'*[^0-9a-f]*\')',
    'UNIQUE(cue_sheet_id, revision_id)',
    'UNIQUE(cue_sheet_id, content_hash, parser_version)',
    'FOREIGN KEY(cue_sheet_id)REFERENCES cue_sheets(cue_sheet_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CueSheetRevision extends DataClass
    implements Insertable<CueSheetRevision> {
  final String revisionId;
  final String cueSheetId;
  final String contentHash;
  final String parserVersion;
  final String status;
  final String diagnosticsJson;
  final int parsedAt;
  final Uint8List rawContent;
  final String sourceTimeUnit;
  final String? sourceEncoding;
  final int? leadOutValue;
  final String? albumMetadataJson;
  const CueSheetRevision({
    required this.revisionId,
    required this.cueSheetId,
    required this.contentHash,
    required this.parserVersion,
    required this.status,
    required this.diagnosticsJson,
    required this.parsedAt,
    required this.rawContent,
    required this.sourceTimeUnit,
    this.sourceEncoding,
    this.leadOutValue,
    this.albumMetadataJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['revision_id'] = Variable<String>(revisionId);
    map['cue_sheet_id'] = Variable<String>(cueSheetId);
    map['content_hash'] = Variable<String>(contentHash);
    map['parser_version'] = Variable<String>(parserVersion);
    map['status'] = Variable<String>(status);
    map['diagnostics_json'] = Variable<String>(diagnosticsJson);
    map['parsed_at'] = Variable<int>(parsedAt);
    map['raw_content'] = Variable<Uint8List>(rawContent);
    map['source_time_unit'] = Variable<String>(sourceTimeUnit);
    if (!nullToAbsent || sourceEncoding != null) {
      map['source_encoding'] = Variable<String>(sourceEncoding);
    }
    if (!nullToAbsent || leadOutValue != null) {
      map['lead_out_value'] = Variable<int>(leadOutValue);
    }
    if (!nullToAbsent || albumMetadataJson != null) {
      map['album_metadata_json'] = Variable<String>(albumMetadataJson);
    }
    return map;
  }

  CueSheetRevisionsCompanion toCompanion(bool nullToAbsent) {
    return CueSheetRevisionsCompanion(
      revisionId: Value(revisionId),
      cueSheetId: Value(cueSheetId),
      contentHash: Value(contentHash),
      parserVersion: Value(parserVersion),
      status: Value(status),
      diagnosticsJson: Value(diagnosticsJson),
      parsedAt: Value(parsedAt),
      rawContent: Value(rawContent),
      sourceTimeUnit: Value(sourceTimeUnit),
      sourceEncoding: sourceEncoding == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceEncoding),
      leadOutValue: leadOutValue == null && nullToAbsent
          ? const Value.absent()
          : Value(leadOutValue),
      albumMetadataJson: albumMetadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(albumMetadataJson),
    );
  }

  factory CueSheetRevision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CueSheetRevision(
      revisionId: serializer.fromJson<String>(json['revision_id']),
      cueSheetId: serializer.fromJson<String>(json['cue_sheet_id']),
      contentHash: serializer.fromJson<String>(json['content_hash']),
      parserVersion: serializer.fromJson<String>(json['parser_version']),
      status: serializer.fromJson<String>(json['status']),
      diagnosticsJson: serializer.fromJson<String>(json['diagnostics_json']),
      parsedAt: serializer.fromJson<int>(json['parsed_at']),
      rawContent: serializer.fromJson<Uint8List>(json['raw_content']),
      sourceTimeUnit: serializer.fromJson<String>(json['source_time_unit']),
      sourceEncoding: serializer.fromJson<String?>(json['source_encoding']),
      leadOutValue: serializer.fromJson<int?>(json['lead_out_value']),
      albumMetadataJson: serializer.fromJson<String?>(
        json['album_metadata_json'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'revision_id': serializer.toJson<String>(revisionId),
      'cue_sheet_id': serializer.toJson<String>(cueSheetId),
      'content_hash': serializer.toJson<String>(contentHash),
      'parser_version': serializer.toJson<String>(parserVersion),
      'status': serializer.toJson<String>(status),
      'diagnostics_json': serializer.toJson<String>(diagnosticsJson),
      'parsed_at': serializer.toJson<int>(parsedAt),
      'raw_content': serializer.toJson<Uint8List>(rawContent),
      'source_time_unit': serializer.toJson<String>(sourceTimeUnit),
      'source_encoding': serializer.toJson<String?>(sourceEncoding),
      'lead_out_value': serializer.toJson<int?>(leadOutValue),
      'album_metadata_json': serializer.toJson<String?>(albumMetadataJson),
    };
  }

  CueSheetRevision copyWith({
    String? revisionId,
    String? cueSheetId,
    String? contentHash,
    String? parserVersion,
    String? status,
    String? diagnosticsJson,
    int? parsedAt,
    Uint8List? rawContent,
    String? sourceTimeUnit,
    Value<String?> sourceEncoding = const Value.absent(),
    Value<int?> leadOutValue = const Value.absent(),
    Value<String?> albumMetadataJson = const Value.absent(),
  }) => CueSheetRevision(
    revisionId: revisionId ?? this.revisionId,
    cueSheetId: cueSheetId ?? this.cueSheetId,
    contentHash: contentHash ?? this.contentHash,
    parserVersion: parserVersion ?? this.parserVersion,
    status: status ?? this.status,
    diagnosticsJson: diagnosticsJson ?? this.diagnosticsJson,
    parsedAt: parsedAt ?? this.parsedAt,
    rawContent: rawContent ?? this.rawContent,
    sourceTimeUnit: sourceTimeUnit ?? this.sourceTimeUnit,
    sourceEncoding: sourceEncoding.present
        ? sourceEncoding.value
        : this.sourceEncoding,
    leadOutValue: leadOutValue.present ? leadOutValue.value : this.leadOutValue,
    albumMetadataJson: albumMetadataJson.present
        ? albumMetadataJson.value
        : this.albumMetadataJson,
  );
  CueSheetRevision copyWithCompanion(CueSheetRevisionsCompanion data) {
    return CueSheetRevision(
      revisionId: data.revisionId.present
          ? data.revisionId.value
          : this.revisionId,
      cueSheetId: data.cueSheetId.present
          ? data.cueSheetId.value
          : this.cueSheetId,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      parserVersion: data.parserVersion.present
          ? data.parserVersion.value
          : this.parserVersion,
      status: data.status.present ? data.status.value : this.status,
      diagnosticsJson: data.diagnosticsJson.present
          ? data.diagnosticsJson.value
          : this.diagnosticsJson,
      parsedAt: data.parsedAt.present ? data.parsedAt.value : this.parsedAt,
      rawContent: data.rawContent.present
          ? data.rawContent.value
          : this.rawContent,
      sourceTimeUnit: data.sourceTimeUnit.present
          ? data.sourceTimeUnit.value
          : this.sourceTimeUnit,
      sourceEncoding: data.sourceEncoding.present
          ? data.sourceEncoding.value
          : this.sourceEncoding,
      leadOutValue: data.leadOutValue.present
          ? data.leadOutValue.value
          : this.leadOutValue,
      albumMetadataJson: data.albumMetadataJson.present
          ? data.albumMetadataJson.value
          : this.albumMetadataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CueSheetRevision(')
          ..write('revisionId: $revisionId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('contentHash: $contentHash, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('status: $status, ')
          ..write('diagnosticsJson: $diagnosticsJson, ')
          ..write('parsedAt: $parsedAt, ')
          ..write('rawContent: $rawContent, ')
          ..write('sourceTimeUnit: $sourceTimeUnit, ')
          ..write('sourceEncoding: $sourceEncoding, ')
          ..write('leadOutValue: $leadOutValue, ')
          ..write('albumMetadataJson: $albumMetadataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    revisionId,
    cueSheetId,
    contentHash,
    parserVersion,
    status,
    diagnosticsJson,
    parsedAt,
    $driftBlobEquality.hash(rawContent),
    sourceTimeUnit,
    sourceEncoding,
    leadOutValue,
    albumMetadataJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CueSheetRevision &&
          other.revisionId == this.revisionId &&
          other.cueSheetId == this.cueSheetId &&
          other.contentHash == this.contentHash &&
          other.parserVersion == this.parserVersion &&
          other.status == this.status &&
          other.diagnosticsJson == this.diagnosticsJson &&
          other.parsedAt == this.parsedAt &&
          $driftBlobEquality.equals(other.rawContent, this.rawContent) &&
          other.sourceTimeUnit == this.sourceTimeUnit &&
          other.sourceEncoding == this.sourceEncoding &&
          other.leadOutValue == this.leadOutValue &&
          other.albumMetadataJson == this.albumMetadataJson);
}

class CueSheetRevisionsCompanion extends UpdateCompanion<CueSheetRevision> {
  final Value<String> revisionId;
  final Value<String> cueSheetId;
  final Value<String> contentHash;
  final Value<String> parserVersion;
  final Value<String> status;
  final Value<String> diagnosticsJson;
  final Value<int> parsedAt;
  final Value<Uint8List> rawContent;
  final Value<String> sourceTimeUnit;
  final Value<String?> sourceEncoding;
  final Value<int?> leadOutValue;
  final Value<String?> albumMetadataJson;
  final Value<int> rowid;
  const CueSheetRevisionsCompanion({
    this.revisionId = const Value.absent(),
    this.cueSheetId = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.parserVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.diagnosticsJson = const Value.absent(),
    this.parsedAt = const Value.absent(),
    this.rawContent = const Value.absent(),
    this.sourceTimeUnit = const Value.absent(),
    this.sourceEncoding = const Value.absent(),
    this.leadOutValue = const Value.absent(),
    this.albumMetadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CueSheetRevisionsCompanion.insert({
    required String revisionId,
    required String cueSheetId,
    required String contentHash,
    required String parserVersion,
    required String status,
    required String diagnosticsJson,
    required int parsedAt,
    required Uint8List rawContent,
    required String sourceTimeUnit,
    this.sourceEncoding = const Value.absent(),
    this.leadOutValue = const Value.absent(),
    this.albumMetadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : revisionId = Value(revisionId),
       cueSheetId = Value(cueSheetId),
       contentHash = Value(contentHash),
       parserVersion = Value(parserVersion),
       status = Value(status),
       diagnosticsJson = Value(diagnosticsJson),
       parsedAt = Value(parsedAt),
       rawContent = Value(rawContent),
       sourceTimeUnit = Value(sourceTimeUnit);
  static Insertable<CueSheetRevision> custom({
    Expression<String>? revisionId,
    Expression<String>? cueSheetId,
    Expression<String>? contentHash,
    Expression<String>? parserVersion,
    Expression<String>? status,
    Expression<String>? diagnosticsJson,
    Expression<int>? parsedAt,
    Expression<Uint8List>? rawContent,
    Expression<String>? sourceTimeUnit,
    Expression<String>? sourceEncoding,
    Expression<int>? leadOutValue,
    Expression<String>? albumMetadataJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (revisionId != null) 'revision_id': revisionId,
      if (cueSheetId != null) 'cue_sheet_id': cueSheetId,
      if (contentHash != null) 'content_hash': contentHash,
      if (parserVersion != null) 'parser_version': parserVersion,
      if (status != null) 'status': status,
      if (diagnosticsJson != null) 'diagnostics_json': diagnosticsJson,
      if (parsedAt != null) 'parsed_at': parsedAt,
      if (rawContent != null) 'raw_content': rawContent,
      if (sourceTimeUnit != null) 'source_time_unit': sourceTimeUnit,
      if (sourceEncoding != null) 'source_encoding': sourceEncoding,
      if (leadOutValue != null) 'lead_out_value': leadOutValue,
      if (albumMetadataJson != null) 'album_metadata_json': albumMetadataJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CueSheetRevisionsCompanion copyWith({
    Value<String>? revisionId,
    Value<String>? cueSheetId,
    Value<String>? contentHash,
    Value<String>? parserVersion,
    Value<String>? status,
    Value<String>? diagnosticsJson,
    Value<int>? parsedAt,
    Value<Uint8List>? rawContent,
    Value<String>? sourceTimeUnit,
    Value<String?>? sourceEncoding,
    Value<int?>? leadOutValue,
    Value<String?>? albumMetadataJson,
    Value<int>? rowid,
  }) {
    return CueSheetRevisionsCompanion(
      revisionId: revisionId ?? this.revisionId,
      cueSheetId: cueSheetId ?? this.cueSheetId,
      contentHash: contentHash ?? this.contentHash,
      parserVersion: parserVersion ?? this.parserVersion,
      status: status ?? this.status,
      diagnosticsJson: diagnosticsJson ?? this.diagnosticsJson,
      parsedAt: parsedAt ?? this.parsedAt,
      rawContent: rawContent ?? this.rawContent,
      sourceTimeUnit: sourceTimeUnit ?? this.sourceTimeUnit,
      sourceEncoding: sourceEncoding ?? this.sourceEncoding,
      leadOutValue: leadOutValue ?? this.leadOutValue,
      albumMetadataJson: albumMetadataJson ?? this.albumMetadataJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (revisionId.present) {
      map['revision_id'] = Variable<String>(revisionId.value);
    }
    if (cueSheetId.present) {
      map['cue_sheet_id'] = Variable<String>(cueSheetId.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (parserVersion.present) {
      map['parser_version'] = Variable<String>(parserVersion.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (diagnosticsJson.present) {
      map['diagnostics_json'] = Variable<String>(diagnosticsJson.value);
    }
    if (parsedAt.present) {
      map['parsed_at'] = Variable<int>(parsedAt.value);
    }
    if (rawContent.present) {
      map['raw_content'] = Variable<Uint8List>(rawContent.value);
    }
    if (sourceTimeUnit.present) {
      map['source_time_unit'] = Variable<String>(sourceTimeUnit.value);
    }
    if (sourceEncoding.present) {
      map['source_encoding'] = Variable<String>(sourceEncoding.value);
    }
    if (leadOutValue.present) {
      map['lead_out_value'] = Variable<int>(leadOutValue.value);
    }
    if (albumMetadataJson.present) {
      map['album_metadata_json'] = Variable<String>(albumMetadataJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CueSheetRevisionsCompanion(')
          ..write('revisionId: $revisionId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('contentHash: $contentHash, ')
          ..write('parserVersion: $parserVersion, ')
          ..write('status: $status, ')
          ..write('diagnosticsJson: $diagnosticsJson, ')
          ..write('parsedAt: $parsedAt, ')
          ..write('rawContent: $rawContent, ')
          ..write('sourceTimeUnit: $sourceTimeUnit, ')
          ..write('sourceEncoding: $sourceEncoding, ')
          ..write('leadOutValue: $leadOutValue, ')
          ..write('albumMetadataJson: $albumMetadataJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CueSheetFileReferences extends Table
    with TableInfo<CueSheetFileReferences, CueSheetFileReference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CueSheetFileReferences(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fileReferenceIdMeta = const VerificationMeta(
    'fileReferenceId',
  );
  late final GeneratedColumn<String> fileReferenceId = GeneratedColumn<String>(
    'file_reference_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _revisionIdMeta = const VerificationMeta(
    'revisionId',
  );
  late final GeneratedColumn<String> revisionId = GeneratedColumn<String>(
    'revision_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fileOrdinalMeta = const VerificationMeta(
    'fileOrdinal',
  );
  late final GeneratedColumn<int> fileOrdinal = GeneratedColumn<int>(
    'file_ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (file_ordinal >= 0)',
  );
  static const VerificationMeta _declaredFileNameMeta = const VerificationMeta(
    'declaredFileName',
  );
  late final GeneratedColumn<String> declaredFileName = GeneratedColumn<String>(
    'declared_file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(declared_file_name)) > 0)',
  );
  static const VerificationMeta _fileTypeMeta = const VerificationMeta(
    'fileType',
  );
  late final GeneratedColumn<String> fileType = GeneratedColumn<String>(
    'file_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(file_type)) > 0)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    fileReferenceId,
    revisionId,
    fileOrdinal,
    declaredFileName,
    fileType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cue_sheet_file_references';
  @override
  VerificationContext validateIntegrity(
    Insertable<CueSheetFileReference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('file_reference_id')) {
      context.handle(
        _fileReferenceIdMeta,
        fileReferenceId.isAcceptableOrUnknown(
          data['file_reference_id']!,
          _fileReferenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileReferenceIdMeta);
    }
    if (data.containsKey('revision_id')) {
      context.handle(
        _revisionIdMeta,
        revisionId.isAcceptableOrUnknown(data['revision_id']!, _revisionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionIdMeta);
    }
    if (data.containsKey('file_ordinal')) {
      context.handle(
        _fileOrdinalMeta,
        fileOrdinal.isAcceptableOrUnknown(
          data['file_ordinal']!,
          _fileOrdinalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileOrdinalMeta);
    }
    if (data.containsKey('declared_file_name')) {
      context.handle(
        _declaredFileNameMeta,
        declaredFileName.isAcceptableOrUnknown(
          data['declared_file_name']!,
          _declaredFileNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_declaredFileNameMeta);
    }
    if (data.containsKey('file_type')) {
      context.handle(
        _fileTypeMeta,
        fileType.isAcceptableOrUnknown(data['file_type']!, _fileTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_fileTypeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fileReferenceId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {revisionId, fileOrdinal},
    {revisionId, fileReferenceId},
  ];
  @override
  CueSheetFileReference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CueSheetFileReference(
      fileReferenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_reference_id'],
      )!,
      revisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision_id'],
      )!,
      fileOrdinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_ordinal'],
      )!,
      declaredFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}declared_file_name'],
      )!,
      fileType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_type'],
      )!,
    );
  }

  @override
  CueSheetFileReferences createAlias(String alias) {
    return CueSheetFileReferences(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(revision_id, file_ordinal)',
    'UNIQUE(revision_id, file_reference_id)',
    'FOREIGN KEY(revision_id)REFERENCES cue_sheet_revisions(revision_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CueSheetFileReference extends DataClass
    implements Insertable<CueSheetFileReference> {
  final String fileReferenceId;
  final String revisionId;
  final int fileOrdinal;
  final String declaredFileName;
  final String fileType;
  const CueSheetFileReference({
    required this.fileReferenceId,
    required this.revisionId,
    required this.fileOrdinal,
    required this.declaredFileName,
    required this.fileType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['file_reference_id'] = Variable<String>(fileReferenceId);
    map['revision_id'] = Variable<String>(revisionId);
    map['file_ordinal'] = Variable<int>(fileOrdinal);
    map['declared_file_name'] = Variable<String>(declaredFileName);
    map['file_type'] = Variable<String>(fileType);
    return map;
  }

  CueSheetFileReferencesCompanion toCompanion(bool nullToAbsent) {
    return CueSheetFileReferencesCompanion(
      fileReferenceId: Value(fileReferenceId),
      revisionId: Value(revisionId),
      fileOrdinal: Value(fileOrdinal),
      declaredFileName: Value(declaredFileName),
      fileType: Value(fileType),
    );
  }

  factory CueSheetFileReference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CueSheetFileReference(
      fileReferenceId: serializer.fromJson<String>(json['file_reference_id']),
      revisionId: serializer.fromJson<String>(json['revision_id']),
      fileOrdinal: serializer.fromJson<int>(json['file_ordinal']),
      declaredFileName: serializer.fromJson<String>(json['declared_file_name']),
      fileType: serializer.fromJson<String>(json['file_type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'file_reference_id': serializer.toJson<String>(fileReferenceId),
      'revision_id': serializer.toJson<String>(revisionId),
      'file_ordinal': serializer.toJson<int>(fileOrdinal),
      'declared_file_name': serializer.toJson<String>(declaredFileName),
      'file_type': serializer.toJson<String>(fileType),
    };
  }

  CueSheetFileReference copyWith({
    String? fileReferenceId,
    String? revisionId,
    int? fileOrdinal,
    String? declaredFileName,
    String? fileType,
  }) => CueSheetFileReference(
    fileReferenceId: fileReferenceId ?? this.fileReferenceId,
    revisionId: revisionId ?? this.revisionId,
    fileOrdinal: fileOrdinal ?? this.fileOrdinal,
    declaredFileName: declaredFileName ?? this.declaredFileName,
    fileType: fileType ?? this.fileType,
  );
  CueSheetFileReference copyWithCompanion(
    CueSheetFileReferencesCompanion data,
  ) {
    return CueSheetFileReference(
      fileReferenceId: data.fileReferenceId.present
          ? data.fileReferenceId.value
          : this.fileReferenceId,
      revisionId: data.revisionId.present
          ? data.revisionId.value
          : this.revisionId,
      fileOrdinal: data.fileOrdinal.present
          ? data.fileOrdinal.value
          : this.fileOrdinal,
      declaredFileName: data.declaredFileName.present
          ? data.declaredFileName.value
          : this.declaredFileName,
      fileType: data.fileType.present ? data.fileType.value : this.fileType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CueSheetFileReference(')
          ..write('fileReferenceId: $fileReferenceId, ')
          ..write('revisionId: $revisionId, ')
          ..write('fileOrdinal: $fileOrdinal, ')
          ..write('declaredFileName: $declaredFileName, ')
          ..write('fileType: $fileType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    fileReferenceId,
    revisionId,
    fileOrdinal,
    declaredFileName,
    fileType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CueSheetFileReference &&
          other.fileReferenceId == this.fileReferenceId &&
          other.revisionId == this.revisionId &&
          other.fileOrdinal == this.fileOrdinal &&
          other.declaredFileName == this.declaredFileName &&
          other.fileType == this.fileType);
}

class CueSheetFileReferencesCompanion
    extends UpdateCompanion<CueSheetFileReference> {
  final Value<String> fileReferenceId;
  final Value<String> revisionId;
  final Value<int> fileOrdinal;
  final Value<String> declaredFileName;
  final Value<String> fileType;
  final Value<int> rowid;
  const CueSheetFileReferencesCompanion({
    this.fileReferenceId = const Value.absent(),
    this.revisionId = const Value.absent(),
    this.fileOrdinal = const Value.absent(),
    this.declaredFileName = const Value.absent(),
    this.fileType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CueSheetFileReferencesCompanion.insert({
    required String fileReferenceId,
    required String revisionId,
    required int fileOrdinal,
    required String declaredFileName,
    required String fileType,
    this.rowid = const Value.absent(),
  }) : fileReferenceId = Value(fileReferenceId),
       revisionId = Value(revisionId),
       fileOrdinal = Value(fileOrdinal),
       declaredFileName = Value(declaredFileName),
       fileType = Value(fileType);
  static Insertable<CueSheetFileReference> custom({
    Expression<String>? fileReferenceId,
    Expression<String>? revisionId,
    Expression<int>? fileOrdinal,
    Expression<String>? declaredFileName,
    Expression<String>? fileType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fileReferenceId != null) 'file_reference_id': fileReferenceId,
      if (revisionId != null) 'revision_id': revisionId,
      if (fileOrdinal != null) 'file_ordinal': fileOrdinal,
      if (declaredFileName != null) 'declared_file_name': declaredFileName,
      if (fileType != null) 'file_type': fileType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CueSheetFileReferencesCompanion copyWith({
    Value<String>? fileReferenceId,
    Value<String>? revisionId,
    Value<int>? fileOrdinal,
    Value<String>? declaredFileName,
    Value<String>? fileType,
    Value<int>? rowid,
  }) {
    return CueSheetFileReferencesCompanion(
      fileReferenceId: fileReferenceId ?? this.fileReferenceId,
      revisionId: revisionId ?? this.revisionId,
      fileOrdinal: fileOrdinal ?? this.fileOrdinal,
      declaredFileName: declaredFileName ?? this.declaredFileName,
      fileType: fileType ?? this.fileType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fileReferenceId.present) {
      map['file_reference_id'] = Variable<String>(fileReferenceId.value);
    }
    if (revisionId.present) {
      map['revision_id'] = Variable<String>(revisionId.value);
    }
    if (fileOrdinal.present) {
      map['file_ordinal'] = Variable<int>(fileOrdinal.value);
    }
    if (declaredFileName.present) {
      map['declared_file_name'] = Variable<String>(declaredFileName.value);
    }
    if (fileType.present) {
      map['file_type'] = Variable<String>(fileType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CueSheetFileReferencesCompanion(')
          ..write('fileReferenceId: $fileReferenceId, ')
          ..write('revisionId: $revisionId, ')
          ..write('fileOrdinal: $fileOrdinal, ')
          ..write('declaredFileName: $declaredFileName, ')
          ..write('fileType: $fileType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CueSheetTracks extends Table
    with TableInfo<CueSheetTracks, CueSheetTrack> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CueSheetTracks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cueSheetTrackIdMeta = const VerificationMeta(
    'cueSheetTrackId',
  );
  late final GeneratedColumn<String> cueSheetTrackId = GeneratedColumn<String>(
    'cue_sheet_track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _revisionIdMeta = const VerificationMeta(
    'revisionId',
  );
  late final GeneratedColumn<String> revisionId = GeneratedColumn<String>(
    'revision_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fileReferenceIdMeta = const VerificationMeta(
    'fileReferenceId',
  );
  late final GeneratedColumn<String> fileReferenceId = GeneratedColumn<String>(
    'file_reference_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (track_number > 0)',
  );
  static const VerificationMeta _trackTypeMeta = const VerificationMeta(
    'trackType',
  );
  late final GeneratedColumn<String> trackType = GeneratedColumn<String>(
    'track_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _index00ValueMeta = const VerificationMeta(
    'index00Value',
  );
  late final GeneratedColumn<int> index00Value = GeneratedColumn<int>(
    'index00_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _index01ValueMeta = const VerificationMeta(
    'index01Value',
  );
  late final GeneratedColumn<int> index01Value = GeneratedColumn<int>(
    'index01_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (index01_value >= 0)',
  );
  static const VerificationMeta _indexPositionsJsonMeta =
      const VerificationMeta('indexPositionsJson');
  late final GeneratedColumn<String> indexPositionsJson =
      GeneratedColumn<String>(
        'index_positions_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  static const VerificationMeta _pregapValueMeta = const VerificationMeta(
    'pregapValue',
  );
  late final GeneratedColumn<int> pregapValue = GeneratedColumn<int>(
    'pregap_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (pregap_value IS NULL OR pregap_value >= 0)',
  );
  static const VerificationMeta _postgapValueMeta = const VerificationMeta(
    'postgapValue',
  );
  late final GeneratedColumn<int> postgapValue = GeneratedColumn<int>(
    'postgap_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (postgap_value IS NULL OR postgap_value >= 0)',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _performerMeta = const VerificationMeta(
    'performer',
  );
  late final GeneratedColumn<String> performer = GeneratedColumn<String>(
    'performer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _songwriterMeta = const VerificationMeta(
    'songwriter',
  );
  late final GeneratedColumn<String> songwriter = GeneratedColumn<String>(
    'songwriter',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isrcMeta = const VerificationMeta('isrc');
  late final GeneratedColumn<String> isrc = GeneratedColumn<String>(
    'isrc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _flagsJsonMeta = const VerificationMeta(
    'flagsJson',
  );
  late final GeneratedColumn<String> flagsJson = GeneratedColumn<String>(
    'flags_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _remJsonMeta = const VerificationMeta(
    'remJson',
  );
  late final GeneratedColumn<String> remJson = GeneratedColumn<String>(
    'rem_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _diagnosticsJsonMeta = const VerificationMeta(
    'diagnosticsJson',
  );
  late final GeneratedColumn<String> diagnosticsJson = GeneratedColumn<String>(
    'diagnostics_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    cueSheetTrackId,
    revisionId,
    fileReferenceId,
    trackNumber,
    trackType,
    index00Value,
    index01Value,
    indexPositionsJson,
    pregapValue,
    postgapValue,
    title,
    performer,
    songwriter,
    isrc,
    flagsJson,
    remJson,
    diagnosticsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cue_sheet_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<CueSheetTrack> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cue_sheet_track_id')) {
      context.handle(
        _cueSheetTrackIdMeta,
        cueSheetTrackId.isAcceptableOrUnknown(
          data['cue_sheet_track_id']!,
          _cueSheetTrackIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cueSheetTrackIdMeta);
    }
    if (data.containsKey('revision_id')) {
      context.handle(
        _revisionIdMeta,
        revisionId.isAcceptableOrUnknown(data['revision_id']!, _revisionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionIdMeta);
    }
    if (data.containsKey('file_reference_id')) {
      context.handle(
        _fileReferenceIdMeta,
        fileReferenceId.isAcceptableOrUnknown(
          data['file_reference_id']!,
          _fileReferenceIdMeta,
        ),
      );
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackNumberMeta);
    }
    if (data.containsKey('track_type')) {
      context.handle(
        _trackTypeMeta,
        trackType.isAcceptableOrUnknown(data['track_type']!, _trackTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_trackTypeMeta);
    }
    if (data.containsKey('index00_value')) {
      context.handle(
        _index00ValueMeta,
        index00Value.isAcceptableOrUnknown(
          data['index00_value']!,
          _index00ValueMeta,
        ),
      );
    }
    if (data.containsKey('index01_value')) {
      context.handle(
        _index01ValueMeta,
        index01Value.isAcceptableOrUnknown(
          data['index01_value']!,
          _index01ValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_index01ValueMeta);
    }
    if (data.containsKey('index_positions_json')) {
      context.handle(
        _indexPositionsJsonMeta,
        indexPositionsJson.isAcceptableOrUnknown(
          data['index_positions_json']!,
          _indexPositionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_indexPositionsJsonMeta);
    }
    if (data.containsKey('pregap_value')) {
      context.handle(
        _pregapValueMeta,
        pregapValue.isAcceptableOrUnknown(
          data['pregap_value']!,
          _pregapValueMeta,
        ),
      );
    }
    if (data.containsKey('postgap_value')) {
      context.handle(
        _postgapValueMeta,
        postgapValue.isAcceptableOrUnknown(
          data['postgap_value']!,
          _postgapValueMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('performer')) {
      context.handle(
        _performerMeta,
        performer.isAcceptableOrUnknown(data['performer']!, _performerMeta),
      );
    }
    if (data.containsKey('songwriter')) {
      context.handle(
        _songwriterMeta,
        songwriter.isAcceptableOrUnknown(data['songwriter']!, _songwriterMeta),
      );
    }
    if (data.containsKey('isrc')) {
      context.handle(
        _isrcMeta,
        isrc.isAcceptableOrUnknown(data['isrc']!, _isrcMeta),
      );
    }
    if (data.containsKey('flags_json')) {
      context.handle(
        _flagsJsonMeta,
        flagsJson.isAcceptableOrUnknown(data['flags_json']!, _flagsJsonMeta),
      );
    }
    if (data.containsKey('rem_json')) {
      context.handle(
        _remJsonMeta,
        remJson.isAcceptableOrUnknown(data['rem_json']!, _remJsonMeta),
      );
    }
    if (data.containsKey('diagnostics_json')) {
      context.handle(
        _diagnosticsJsonMeta,
        diagnosticsJson.isAcceptableOrUnknown(
          data['diagnostics_json']!,
          _diagnosticsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cueSheetTrackId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {revisionId, trackNumber},
  ];
  @override
  CueSheetTrack map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CueSheetTrack(
      cueSheetTrackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cue_sheet_track_id'],
      )!,
      revisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision_id'],
      )!,
      fileReferenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_reference_id'],
      ),
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      )!,
      trackType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_type'],
      )!,
      index00Value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}index00_value'],
      ),
      index01Value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}index01_value'],
      )!,
      indexPositionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}index_positions_json'],
      )!,
      pregapValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pregap_value'],
      ),
      postgapValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}postgap_value'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      performer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performer'],
      ),
      songwriter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}songwriter'],
      ),
      isrc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}isrc'],
      ),
      flagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flags_json'],
      ),
      remJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rem_json'],
      ),
      diagnosticsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagnostics_json'],
      ),
    );
  }

  @override
  CueSheetTracks createAlias(String alias) {
    return CueSheetTracks(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(revision_id, track_number)',
    'CHECK(index00_value IS NULL OR(index00_value >= 0 AND index00_value <= index01_value))',
    'FOREIGN KEY(revision_id)REFERENCES cue_sheet_revisions(revision_id)ON DELETE RESTRICT',
    'FOREIGN KEY(revision_id, file_reference_id)REFERENCES cue_sheet_file_references(revision_id, file_reference_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CueSheetTrack extends DataClass implements Insertable<CueSheetTrack> {
  final String cueSheetTrackId;
  final String revisionId;
  final String? fileReferenceId;
  final int trackNumber;
  final String trackType;
  final int? index00Value;
  final int index01Value;
  final String indexPositionsJson;
  final int? pregapValue;
  final int? postgapValue;
  final String? title;
  final String? performer;
  final String? songwriter;
  final String? isrc;
  final String? flagsJson;
  final String? remJson;
  final String? diagnosticsJson;
  const CueSheetTrack({
    required this.cueSheetTrackId,
    required this.revisionId,
    this.fileReferenceId,
    required this.trackNumber,
    required this.trackType,
    this.index00Value,
    required this.index01Value,
    required this.indexPositionsJson,
    this.pregapValue,
    this.postgapValue,
    this.title,
    this.performer,
    this.songwriter,
    this.isrc,
    this.flagsJson,
    this.remJson,
    this.diagnosticsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cue_sheet_track_id'] = Variable<String>(cueSheetTrackId);
    map['revision_id'] = Variable<String>(revisionId);
    if (!nullToAbsent || fileReferenceId != null) {
      map['file_reference_id'] = Variable<String>(fileReferenceId);
    }
    map['track_number'] = Variable<int>(trackNumber);
    map['track_type'] = Variable<String>(trackType);
    if (!nullToAbsent || index00Value != null) {
      map['index00_value'] = Variable<int>(index00Value);
    }
    map['index01_value'] = Variable<int>(index01Value);
    map['index_positions_json'] = Variable<String>(indexPositionsJson);
    if (!nullToAbsent || pregapValue != null) {
      map['pregap_value'] = Variable<int>(pregapValue);
    }
    if (!nullToAbsent || postgapValue != null) {
      map['postgap_value'] = Variable<int>(postgapValue);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || performer != null) {
      map['performer'] = Variable<String>(performer);
    }
    if (!nullToAbsent || songwriter != null) {
      map['songwriter'] = Variable<String>(songwriter);
    }
    if (!nullToAbsent || isrc != null) {
      map['isrc'] = Variable<String>(isrc);
    }
    if (!nullToAbsent || flagsJson != null) {
      map['flags_json'] = Variable<String>(flagsJson);
    }
    if (!nullToAbsent || remJson != null) {
      map['rem_json'] = Variable<String>(remJson);
    }
    if (!nullToAbsent || diagnosticsJson != null) {
      map['diagnostics_json'] = Variable<String>(diagnosticsJson);
    }
    return map;
  }

  CueSheetTracksCompanion toCompanion(bool nullToAbsent) {
    return CueSheetTracksCompanion(
      cueSheetTrackId: Value(cueSheetTrackId),
      revisionId: Value(revisionId),
      fileReferenceId: fileReferenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(fileReferenceId),
      trackNumber: Value(trackNumber),
      trackType: Value(trackType),
      index00Value: index00Value == null && nullToAbsent
          ? const Value.absent()
          : Value(index00Value),
      index01Value: Value(index01Value),
      indexPositionsJson: Value(indexPositionsJson),
      pregapValue: pregapValue == null && nullToAbsent
          ? const Value.absent()
          : Value(pregapValue),
      postgapValue: postgapValue == null && nullToAbsent
          ? const Value.absent()
          : Value(postgapValue),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      performer: performer == null && nullToAbsent
          ? const Value.absent()
          : Value(performer),
      songwriter: songwriter == null && nullToAbsent
          ? const Value.absent()
          : Value(songwriter),
      isrc: isrc == null && nullToAbsent ? const Value.absent() : Value(isrc),
      flagsJson: flagsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(flagsJson),
      remJson: remJson == null && nullToAbsent
          ? const Value.absent()
          : Value(remJson),
      diagnosticsJson: diagnosticsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(diagnosticsJson),
    );
  }

  factory CueSheetTrack.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CueSheetTrack(
      cueSheetTrackId: serializer.fromJson<String>(json['cue_sheet_track_id']),
      revisionId: serializer.fromJson<String>(json['revision_id']),
      fileReferenceId: serializer.fromJson<String?>(json['file_reference_id']),
      trackNumber: serializer.fromJson<int>(json['track_number']),
      trackType: serializer.fromJson<String>(json['track_type']),
      index00Value: serializer.fromJson<int?>(json['index00_value']),
      index01Value: serializer.fromJson<int>(json['index01_value']),
      indexPositionsJson: serializer.fromJson<String>(
        json['index_positions_json'],
      ),
      pregapValue: serializer.fromJson<int?>(json['pregap_value']),
      postgapValue: serializer.fromJson<int?>(json['postgap_value']),
      title: serializer.fromJson<String?>(json['title']),
      performer: serializer.fromJson<String?>(json['performer']),
      songwriter: serializer.fromJson<String?>(json['songwriter']),
      isrc: serializer.fromJson<String?>(json['isrc']),
      flagsJson: serializer.fromJson<String?>(json['flags_json']),
      remJson: serializer.fromJson<String?>(json['rem_json']),
      diagnosticsJson: serializer.fromJson<String?>(json['diagnostics_json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cue_sheet_track_id': serializer.toJson<String>(cueSheetTrackId),
      'revision_id': serializer.toJson<String>(revisionId),
      'file_reference_id': serializer.toJson<String?>(fileReferenceId),
      'track_number': serializer.toJson<int>(trackNumber),
      'track_type': serializer.toJson<String>(trackType),
      'index00_value': serializer.toJson<int?>(index00Value),
      'index01_value': serializer.toJson<int>(index01Value),
      'index_positions_json': serializer.toJson<String>(indexPositionsJson),
      'pregap_value': serializer.toJson<int?>(pregapValue),
      'postgap_value': serializer.toJson<int?>(postgapValue),
      'title': serializer.toJson<String?>(title),
      'performer': serializer.toJson<String?>(performer),
      'songwriter': serializer.toJson<String?>(songwriter),
      'isrc': serializer.toJson<String?>(isrc),
      'flags_json': serializer.toJson<String?>(flagsJson),
      'rem_json': serializer.toJson<String?>(remJson),
      'diagnostics_json': serializer.toJson<String?>(diagnosticsJson),
    };
  }

  CueSheetTrack copyWith({
    String? cueSheetTrackId,
    String? revisionId,
    Value<String?> fileReferenceId = const Value.absent(),
    int? trackNumber,
    String? trackType,
    Value<int?> index00Value = const Value.absent(),
    int? index01Value,
    String? indexPositionsJson,
    Value<int?> pregapValue = const Value.absent(),
    Value<int?> postgapValue = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> performer = const Value.absent(),
    Value<String?> songwriter = const Value.absent(),
    Value<String?> isrc = const Value.absent(),
    Value<String?> flagsJson = const Value.absent(),
    Value<String?> remJson = const Value.absent(),
    Value<String?> diagnosticsJson = const Value.absent(),
  }) => CueSheetTrack(
    cueSheetTrackId: cueSheetTrackId ?? this.cueSheetTrackId,
    revisionId: revisionId ?? this.revisionId,
    fileReferenceId: fileReferenceId.present
        ? fileReferenceId.value
        : this.fileReferenceId,
    trackNumber: trackNumber ?? this.trackNumber,
    trackType: trackType ?? this.trackType,
    index00Value: index00Value.present ? index00Value.value : this.index00Value,
    index01Value: index01Value ?? this.index01Value,
    indexPositionsJson: indexPositionsJson ?? this.indexPositionsJson,
    pregapValue: pregapValue.present ? pregapValue.value : this.pregapValue,
    postgapValue: postgapValue.present ? postgapValue.value : this.postgapValue,
    title: title.present ? title.value : this.title,
    performer: performer.present ? performer.value : this.performer,
    songwriter: songwriter.present ? songwriter.value : this.songwriter,
    isrc: isrc.present ? isrc.value : this.isrc,
    flagsJson: flagsJson.present ? flagsJson.value : this.flagsJson,
    remJson: remJson.present ? remJson.value : this.remJson,
    diagnosticsJson: diagnosticsJson.present
        ? diagnosticsJson.value
        : this.diagnosticsJson,
  );
  CueSheetTrack copyWithCompanion(CueSheetTracksCompanion data) {
    return CueSheetTrack(
      cueSheetTrackId: data.cueSheetTrackId.present
          ? data.cueSheetTrackId.value
          : this.cueSheetTrackId,
      revisionId: data.revisionId.present
          ? data.revisionId.value
          : this.revisionId,
      fileReferenceId: data.fileReferenceId.present
          ? data.fileReferenceId.value
          : this.fileReferenceId,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      trackType: data.trackType.present ? data.trackType.value : this.trackType,
      index00Value: data.index00Value.present
          ? data.index00Value.value
          : this.index00Value,
      index01Value: data.index01Value.present
          ? data.index01Value.value
          : this.index01Value,
      indexPositionsJson: data.indexPositionsJson.present
          ? data.indexPositionsJson.value
          : this.indexPositionsJson,
      pregapValue: data.pregapValue.present
          ? data.pregapValue.value
          : this.pregapValue,
      postgapValue: data.postgapValue.present
          ? data.postgapValue.value
          : this.postgapValue,
      title: data.title.present ? data.title.value : this.title,
      performer: data.performer.present ? data.performer.value : this.performer,
      songwriter: data.songwriter.present
          ? data.songwriter.value
          : this.songwriter,
      isrc: data.isrc.present ? data.isrc.value : this.isrc,
      flagsJson: data.flagsJson.present ? data.flagsJson.value : this.flagsJson,
      remJson: data.remJson.present ? data.remJson.value : this.remJson,
      diagnosticsJson: data.diagnosticsJson.present
          ? data.diagnosticsJson.value
          : this.diagnosticsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CueSheetTrack(')
          ..write('cueSheetTrackId: $cueSheetTrackId, ')
          ..write('revisionId: $revisionId, ')
          ..write('fileReferenceId: $fileReferenceId, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('trackType: $trackType, ')
          ..write('index00Value: $index00Value, ')
          ..write('index01Value: $index01Value, ')
          ..write('indexPositionsJson: $indexPositionsJson, ')
          ..write('pregapValue: $pregapValue, ')
          ..write('postgapValue: $postgapValue, ')
          ..write('title: $title, ')
          ..write('performer: $performer, ')
          ..write('songwriter: $songwriter, ')
          ..write('isrc: $isrc, ')
          ..write('flagsJson: $flagsJson, ')
          ..write('remJson: $remJson, ')
          ..write('diagnosticsJson: $diagnosticsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cueSheetTrackId,
    revisionId,
    fileReferenceId,
    trackNumber,
    trackType,
    index00Value,
    index01Value,
    indexPositionsJson,
    pregapValue,
    postgapValue,
    title,
    performer,
    songwriter,
    isrc,
    flagsJson,
    remJson,
    diagnosticsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CueSheetTrack &&
          other.cueSheetTrackId == this.cueSheetTrackId &&
          other.revisionId == this.revisionId &&
          other.fileReferenceId == this.fileReferenceId &&
          other.trackNumber == this.trackNumber &&
          other.trackType == this.trackType &&
          other.index00Value == this.index00Value &&
          other.index01Value == this.index01Value &&
          other.indexPositionsJson == this.indexPositionsJson &&
          other.pregapValue == this.pregapValue &&
          other.postgapValue == this.postgapValue &&
          other.title == this.title &&
          other.performer == this.performer &&
          other.songwriter == this.songwriter &&
          other.isrc == this.isrc &&
          other.flagsJson == this.flagsJson &&
          other.remJson == this.remJson &&
          other.diagnosticsJson == this.diagnosticsJson);
}

class CueSheetTracksCompanion extends UpdateCompanion<CueSheetTrack> {
  final Value<String> cueSheetTrackId;
  final Value<String> revisionId;
  final Value<String?> fileReferenceId;
  final Value<int> trackNumber;
  final Value<String> trackType;
  final Value<int?> index00Value;
  final Value<int> index01Value;
  final Value<String> indexPositionsJson;
  final Value<int?> pregapValue;
  final Value<int?> postgapValue;
  final Value<String?> title;
  final Value<String?> performer;
  final Value<String?> songwriter;
  final Value<String?> isrc;
  final Value<String?> flagsJson;
  final Value<String?> remJson;
  final Value<String?> diagnosticsJson;
  final Value<int> rowid;
  const CueSheetTracksCompanion({
    this.cueSheetTrackId = const Value.absent(),
    this.revisionId = const Value.absent(),
    this.fileReferenceId = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.trackType = const Value.absent(),
    this.index00Value = const Value.absent(),
    this.index01Value = const Value.absent(),
    this.indexPositionsJson = const Value.absent(),
    this.pregapValue = const Value.absent(),
    this.postgapValue = const Value.absent(),
    this.title = const Value.absent(),
    this.performer = const Value.absent(),
    this.songwriter = const Value.absent(),
    this.isrc = const Value.absent(),
    this.flagsJson = const Value.absent(),
    this.remJson = const Value.absent(),
    this.diagnosticsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CueSheetTracksCompanion.insert({
    required String cueSheetTrackId,
    required String revisionId,
    this.fileReferenceId = const Value.absent(),
    required int trackNumber,
    required String trackType,
    this.index00Value = const Value.absent(),
    required int index01Value,
    required String indexPositionsJson,
    this.pregapValue = const Value.absent(),
    this.postgapValue = const Value.absent(),
    this.title = const Value.absent(),
    this.performer = const Value.absent(),
    this.songwriter = const Value.absent(),
    this.isrc = const Value.absent(),
    this.flagsJson = const Value.absent(),
    this.remJson = const Value.absent(),
    this.diagnosticsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cueSheetTrackId = Value(cueSheetTrackId),
       revisionId = Value(revisionId),
       trackNumber = Value(trackNumber),
       trackType = Value(trackType),
       index01Value = Value(index01Value),
       indexPositionsJson = Value(indexPositionsJson);
  static Insertable<CueSheetTrack> custom({
    Expression<String>? cueSheetTrackId,
    Expression<String>? revisionId,
    Expression<String>? fileReferenceId,
    Expression<int>? trackNumber,
    Expression<String>? trackType,
    Expression<int>? index00Value,
    Expression<int>? index01Value,
    Expression<String>? indexPositionsJson,
    Expression<int>? pregapValue,
    Expression<int>? postgapValue,
    Expression<String>? title,
    Expression<String>? performer,
    Expression<String>? songwriter,
    Expression<String>? isrc,
    Expression<String>? flagsJson,
    Expression<String>? remJson,
    Expression<String>? diagnosticsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cueSheetTrackId != null) 'cue_sheet_track_id': cueSheetTrackId,
      if (revisionId != null) 'revision_id': revisionId,
      if (fileReferenceId != null) 'file_reference_id': fileReferenceId,
      if (trackNumber != null) 'track_number': trackNumber,
      if (trackType != null) 'track_type': trackType,
      if (index00Value != null) 'index00_value': index00Value,
      if (index01Value != null) 'index01_value': index01Value,
      if (indexPositionsJson != null)
        'index_positions_json': indexPositionsJson,
      if (pregapValue != null) 'pregap_value': pregapValue,
      if (postgapValue != null) 'postgap_value': postgapValue,
      if (title != null) 'title': title,
      if (performer != null) 'performer': performer,
      if (songwriter != null) 'songwriter': songwriter,
      if (isrc != null) 'isrc': isrc,
      if (flagsJson != null) 'flags_json': flagsJson,
      if (remJson != null) 'rem_json': remJson,
      if (diagnosticsJson != null) 'diagnostics_json': diagnosticsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CueSheetTracksCompanion copyWith({
    Value<String>? cueSheetTrackId,
    Value<String>? revisionId,
    Value<String?>? fileReferenceId,
    Value<int>? trackNumber,
    Value<String>? trackType,
    Value<int?>? index00Value,
    Value<int>? index01Value,
    Value<String>? indexPositionsJson,
    Value<int?>? pregapValue,
    Value<int?>? postgapValue,
    Value<String?>? title,
    Value<String?>? performer,
    Value<String?>? songwriter,
    Value<String?>? isrc,
    Value<String?>? flagsJson,
    Value<String?>? remJson,
    Value<String?>? diagnosticsJson,
    Value<int>? rowid,
  }) {
    return CueSheetTracksCompanion(
      cueSheetTrackId: cueSheetTrackId ?? this.cueSheetTrackId,
      revisionId: revisionId ?? this.revisionId,
      fileReferenceId: fileReferenceId ?? this.fileReferenceId,
      trackNumber: trackNumber ?? this.trackNumber,
      trackType: trackType ?? this.trackType,
      index00Value: index00Value ?? this.index00Value,
      index01Value: index01Value ?? this.index01Value,
      indexPositionsJson: indexPositionsJson ?? this.indexPositionsJson,
      pregapValue: pregapValue ?? this.pregapValue,
      postgapValue: postgapValue ?? this.postgapValue,
      title: title ?? this.title,
      performer: performer ?? this.performer,
      songwriter: songwriter ?? this.songwriter,
      isrc: isrc ?? this.isrc,
      flagsJson: flagsJson ?? this.flagsJson,
      remJson: remJson ?? this.remJson,
      diagnosticsJson: diagnosticsJson ?? this.diagnosticsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cueSheetTrackId.present) {
      map['cue_sheet_track_id'] = Variable<String>(cueSheetTrackId.value);
    }
    if (revisionId.present) {
      map['revision_id'] = Variable<String>(revisionId.value);
    }
    if (fileReferenceId.present) {
      map['file_reference_id'] = Variable<String>(fileReferenceId.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (trackType.present) {
      map['track_type'] = Variable<String>(trackType.value);
    }
    if (index00Value.present) {
      map['index00_value'] = Variable<int>(index00Value.value);
    }
    if (index01Value.present) {
      map['index01_value'] = Variable<int>(index01Value.value);
    }
    if (indexPositionsJson.present) {
      map['index_positions_json'] = Variable<String>(indexPositionsJson.value);
    }
    if (pregapValue.present) {
      map['pregap_value'] = Variable<int>(pregapValue.value);
    }
    if (postgapValue.present) {
      map['postgap_value'] = Variable<int>(postgapValue.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (performer.present) {
      map['performer'] = Variable<String>(performer.value);
    }
    if (songwriter.present) {
      map['songwriter'] = Variable<String>(songwriter.value);
    }
    if (isrc.present) {
      map['isrc'] = Variable<String>(isrc.value);
    }
    if (flagsJson.present) {
      map['flags_json'] = Variable<String>(flagsJson.value);
    }
    if (remJson.present) {
      map['rem_json'] = Variable<String>(remJson.value);
    }
    if (diagnosticsJson.present) {
      map['diagnostics_json'] = Variable<String>(diagnosticsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CueSheetTracksCompanion(')
          ..write('cueSheetTrackId: $cueSheetTrackId, ')
          ..write('revisionId: $revisionId, ')
          ..write('fileReferenceId: $fileReferenceId, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('trackType: $trackType, ')
          ..write('index00Value: $index00Value, ')
          ..write('index01Value: $index01Value, ')
          ..write('indexPositionsJson: $indexPositionsJson, ')
          ..write('pregapValue: $pregapValue, ')
          ..write('postgapValue: $postgapValue, ')
          ..write('title: $title, ')
          ..write('performer: $performer, ')
          ..write('songwriter: $songwriter, ')
          ..write('isrc: $isrc, ')
          ..write('flagsJson: $flagsJson, ')
          ..write('remJson: $remJson, ')
          ..write('diagnosticsJson: $diagnosticsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrackAudioFileSegments extends Table
    with TableInfo<TrackAudioFileSegments, TrackAudioFileSegment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackAudioFileSegments(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _audioFileIdMeta = const VerificationMeta(
    'audioFileId',
  );
  late final GeneratedColumn<String> audioFileId = GeneratedColumn<String>(
    'audio_file_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _cueSheetTrackIdMeta = const VerificationMeta(
    'cueSheetTrackId',
  );
  late final GeneratedColumn<String> cueSheetTrackId = GeneratedColumn<String>(
    'cue_sheet_track_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE',
  );
  static const VerificationMeta _startSampleMeta = const VerificationMeta(
    'startSample',
  );
  late final GeneratedColumn<int> startSample = GeneratedColumn<int>(
    'start_sample',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _endSampleMeta = const VerificationMeta(
    'endSample',
  );
  late final GeneratedColumn<int> endSample = GeneratedColumn<int>(
    'end_sample',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  late final GeneratedColumn<int> isActive = GeneratedColumn<int>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    segmentId,
    trackId,
    audioFileId,
    cueSheetTrackId,
    startSample,
    endSample,
    isActive,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_audio_file_segments';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackAudioFileSegment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_segmentIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('audio_file_id')) {
      context.handle(
        _audioFileIdMeta,
        audioFileId.isAcceptableOrUnknown(
          data['audio_file_id']!,
          _audioFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_audioFileIdMeta);
    }
    if (data.containsKey('cue_sheet_track_id')) {
      context.handle(
        _cueSheetTrackIdMeta,
        cueSheetTrackId.isAcceptableOrUnknown(
          data['cue_sheet_track_id']!,
          _cueSheetTrackIdMeta,
        ),
      );
    }
    if (data.containsKey('start_sample')) {
      context.handle(
        _startSampleMeta,
        startSample.isAcceptableOrUnknown(
          data['start_sample']!,
          _startSampleMeta,
        ),
      );
    }
    if (data.containsKey('end_sample')) {
      context.handle(
        _endSampleMeta,
        endSample.isAcceptableOrUnknown(data['end_sample']!, _endSampleMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {segmentId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {segmentId, trackId},
  ];
  @override
  TrackAudioFileSegment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackAudioFileSegment(
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
      cueSheetTrackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cue_sheet_track_id'],
      ),
      startSample: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_sample'],
      ),
      endSample: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_sample'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  TrackAudioFileSegments createAlias(String alias) {
    return TrackAudioFileSegments(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(segment_id, track_id)',
    'CHECK((cue_sheet_track_id IS NULL AND start_sample IS NULL AND end_sample IS NULL)OR(cue_sheet_track_id IS NOT NULL AND start_sample IS NOT NULL AND start_sample >= 0 AND(end_sample IS NULL OR end_sample > start_sample)))',
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(audio_file_id)REFERENCES audio_files(audio_file_id)ON DELETE CASCADE',
    'FOREIGN KEY(cue_sheet_track_id)REFERENCES cue_sheet_tracks(cue_sheet_track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackAudioFileSegment extends DataClass
    implements Insertable<TrackAudioFileSegment> {
  final String segmentId;
  final String trackId;
  final String audioFileId;
  final String? cueSheetTrackId;
  final int? startSample;
  final int? endSample;
  final int isActive;
  final int createdAt;
  const TrackAudioFileSegment({
    required this.segmentId,
    required this.trackId,
    required this.audioFileId,
    this.cueSheetTrackId,
    this.startSample,
    this.endSample,
    required this.isActive,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['segment_id'] = Variable<String>(segmentId);
    map['track_id'] = Variable<String>(trackId);
    map['audio_file_id'] = Variable<String>(audioFileId);
    if (!nullToAbsent || cueSheetTrackId != null) {
      map['cue_sheet_track_id'] = Variable<String>(cueSheetTrackId);
    }
    if (!nullToAbsent || startSample != null) {
      map['start_sample'] = Variable<int>(startSample);
    }
    if (!nullToAbsent || endSample != null) {
      map['end_sample'] = Variable<int>(endSample);
    }
    map['is_active'] = Variable<int>(isActive);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TrackAudioFileSegmentsCompanion toCompanion(bool nullToAbsent) {
    return TrackAudioFileSegmentsCompanion(
      segmentId: Value(segmentId),
      trackId: Value(trackId),
      audioFileId: Value(audioFileId),
      cueSheetTrackId: cueSheetTrackId == null && nullToAbsent
          ? const Value.absent()
          : Value(cueSheetTrackId),
      startSample: startSample == null && nullToAbsent
          ? const Value.absent()
          : Value(startSample),
      endSample: endSample == null && nullToAbsent
          ? const Value.absent()
          : Value(endSample),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory TrackAudioFileSegment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackAudioFileSegment(
      segmentId: serializer.fromJson<String>(json['segment_id']),
      trackId: serializer.fromJson<String>(json['track_id']),
      audioFileId: serializer.fromJson<String>(json['audio_file_id']),
      cueSheetTrackId: serializer.fromJson<String?>(json['cue_sheet_track_id']),
      startSample: serializer.fromJson<int?>(json['start_sample']),
      endSample: serializer.fromJson<int?>(json['end_sample']),
      isActive: serializer.fromJson<int>(json['is_active']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'segment_id': serializer.toJson<String>(segmentId),
      'track_id': serializer.toJson<String>(trackId),
      'audio_file_id': serializer.toJson<String>(audioFileId),
      'cue_sheet_track_id': serializer.toJson<String?>(cueSheetTrackId),
      'start_sample': serializer.toJson<int?>(startSample),
      'end_sample': serializer.toJson<int?>(endSample),
      'is_active': serializer.toJson<int>(isActive),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  TrackAudioFileSegment copyWith({
    String? segmentId,
    String? trackId,
    String? audioFileId,
    Value<String?> cueSheetTrackId = const Value.absent(),
    Value<int?> startSample = const Value.absent(),
    Value<int?> endSample = const Value.absent(),
    int? isActive,
    int? createdAt,
  }) => TrackAudioFileSegment(
    segmentId: segmentId ?? this.segmentId,
    trackId: trackId ?? this.trackId,
    audioFileId: audioFileId ?? this.audioFileId,
    cueSheetTrackId: cueSheetTrackId.present
        ? cueSheetTrackId.value
        : this.cueSheetTrackId,
    startSample: startSample.present ? startSample.value : this.startSample,
    endSample: endSample.present ? endSample.value : this.endSample,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
  );
  TrackAudioFileSegment copyWithCompanion(
    TrackAudioFileSegmentsCompanion data,
  ) {
    return TrackAudioFileSegment(
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
      cueSheetTrackId: data.cueSheetTrackId.present
          ? data.cueSheetTrackId.value
          : this.cueSheetTrackId,
      startSample: data.startSample.present
          ? data.startSample.value
          : this.startSample,
      endSample: data.endSample.present ? data.endSample.value : this.endSample,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackAudioFileSegment(')
          ..write('segmentId: $segmentId, ')
          ..write('trackId: $trackId, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('cueSheetTrackId: $cueSheetTrackId, ')
          ..write('startSample: $startSample, ')
          ..write('endSample: $endSample, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    segmentId,
    trackId,
    audioFileId,
    cueSheetTrackId,
    startSample,
    endSample,
    isActive,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackAudioFileSegment &&
          other.segmentId == this.segmentId &&
          other.trackId == this.trackId &&
          other.audioFileId == this.audioFileId &&
          other.cueSheetTrackId == this.cueSheetTrackId &&
          other.startSample == this.startSample &&
          other.endSample == this.endSample &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class TrackAudioFileSegmentsCompanion
    extends UpdateCompanion<TrackAudioFileSegment> {
  final Value<String> segmentId;
  final Value<String> trackId;
  final Value<String> audioFileId;
  final Value<String?> cueSheetTrackId;
  final Value<int?> startSample;
  final Value<int?> endSample;
  final Value<int> isActive;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TrackAudioFileSegmentsCompanion({
    this.segmentId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.audioFileId = const Value.absent(),
    this.cueSheetTrackId = const Value.absent(),
    this.startSample = const Value.absent(),
    this.endSample = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackAudioFileSegmentsCompanion.insert({
    required String segmentId,
    required String trackId,
    required String audioFileId,
    this.cueSheetTrackId = const Value.absent(),
    this.startSample = const Value.absent(),
    this.endSample = const Value.absent(),
    this.isActive = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : segmentId = Value(segmentId),
       trackId = Value(trackId),
       audioFileId = Value(audioFileId),
       createdAt = Value(createdAt);
  static Insertable<TrackAudioFileSegment> custom({
    Expression<String>? segmentId,
    Expression<String>? trackId,
    Expression<String>? audioFileId,
    Expression<String>? cueSheetTrackId,
    Expression<int>? startSample,
    Expression<int>? endSample,
    Expression<int>? isActive,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (segmentId != null) 'segment_id': segmentId,
      if (trackId != null) 'track_id': trackId,
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (cueSheetTrackId != null) 'cue_sheet_track_id': cueSheetTrackId,
      if (startSample != null) 'start_sample': startSample,
      if (endSample != null) 'end_sample': endSample,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackAudioFileSegmentsCompanion copyWith({
    Value<String>? segmentId,
    Value<String>? trackId,
    Value<String>? audioFileId,
    Value<String?>? cueSheetTrackId,
    Value<int?>? startSample,
    Value<int?>? endSample,
    Value<int>? isActive,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return TrackAudioFileSegmentsCompanion(
      segmentId: segmentId ?? this.segmentId,
      trackId: trackId ?? this.trackId,
      audioFileId: audioFileId ?? this.audioFileId,
      cueSheetTrackId: cueSheetTrackId ?? this.cueSheetTrackId,
      startSample: startSample ?? this.startSample,
      endSample: endSample ?? this.endSample,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (segmentId.present) {
      map['segment_id'] = Variable<String>(segmentId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
    }
    if (cueSheetTrackId.present) {
      map['cue_sheet_track_id'] = Variable<String>(cueSheetTrackId.value);
    }
    if (startSample.present) {
      map['start_sample'] = Variable<int>(startSample.value);
    }
    if (endSample.present) {
      map['end_sample'] = Variable<int>(endSample.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<int>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackAudioFileSegmentsCompanion(')
          ..write('segmentId: $segmentId, ')
          ..write('trackId: $trackId, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('cueSheetTrackId: $cueSheetTrackId, ')
          ..write('startSample: $startSample, ')
          ..write('endSample: $endSample, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrackMetadata extends Table
    with TableInfo<TrackMetadata, TrackMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackMetadata(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _titleOriginMeta = const VerificationMeta(
    'titleOrigin',
  );
  late final GeneratedColumn<String> titleOrigin = GeneratedColumn<String>(
    'title_origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _titleSourceSegmentIdMeta =
      const VerificationMeta('titleSourceSegmentId');
  late final GeneratedColumn<String> titleSourceSegmentId =
      GeneratedColumn<String>(
        'title_source_segment_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (year IS NULL OR year > 0)',
  );
  static const VerificationMeta _yearOriginMeta = const VerificationMeta(
    'yearOrigin',
  );
  late final GeneratedColumn<String> yearOrigin = GeneratedColumn<String>(
    'year_origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _yearSourceSegmentIdMeta =
      const VerificationMeta('yearSourceSegmentId');
  late final GeneratedColumn<String> yearSourceSegmentId =
      GeneratedColumn<String>(
        'year_source_segment_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _genreOriginMeta = const VerificationMeta(
    'genreOrigin',
  );
  late final GeneratedColumn<String> genreOrigin = GeneratedColumn<String>(
    'genre_origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _genreSourceSegmentIdMeta =
      const VerificationMeta('genreSourceSegmentId');
  late final GeneratedColumn<String> genreSourceSegmentId =
      GeneratedColumn<String>(
        'genre_source_segment_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _commentOriginMeta = const VerificationMeta(
    'commentOrigin',
  );
  late final GeneratedColumn<String> commentOrigin = GeneratedColumn<String>(
    'comment_origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _commentSourceSegmentIdMeta =
      const VerificationMeta('commentSourceSegmentId');
  late final GeneratedColumn<String> commentSourceSegmentId =
      GeneratedColumn<String>(
        'comment_source_segment_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _artworkAssetIdMeta = const VerificationMeta(
    'artworkAssetId',
  );
  late final GeneratedColumn<String> artworkAssetId = GeneratedColumn<String>(
    'artwork_asset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _artworkOriginMeta = const VerificationMeta(
    'artworkOrigin',
  );
  late final GeneratedColumn<String> artworkOrigin = GeneratedColumn<String>(
    'artwork_origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _artworkSourceSegmentIdMeta =
      const VerificationMeta('artworkSourceSegmentId');
  late final GeneratedColumn<String> artworkSourceSegmentId =
      GeneratedColumn<String>(
        'artwork_source_segment_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    trackId,
    title,
    titleOrigin,
    titleSourceSegmentId,
    year,
    yearOrigin,
    yearSourceSegmentId,
    genre,
    genreOrigin,
    genreSourceSegmentId,
    comment,
    commentOrigin,
    commentSourceSegmentId,
    artworkAssetId,
    artworkOrigin,
    artworkSourceSegmentId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('title_origin')) {
      context.handle(
        _titleOriginMeta,
        titleOrigin.isAcceptableOrUnknown(
          data['title_origin']!,
          _titleOriginMeta,
        ),
      );
    }
    if (data.containsKey('title_source_segment_id')) {
      context.handle(
        _titleSourceSegmentIdMeta,
        titleSourceSegmentId.isAcceptableOrUnknown(
          data['title_source_segment_id']!,
          _titleSourceSegmentIdMeta,
        ),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('year_origin')) {
      context.handle(
        _yearOriginMeta,
        yearOrigin.isAcceptableOrUnknown(data['year_origin']!, _yearOriginMeta),
      );
    }
    if (data.containsKey('year_source_segment_id')) {
      context.handle(
        _yearSourceSegmentIdMeta,
        yearSourceSegmentId.isAcceptableOrUnknown(
          data['year_source_segment_id']!,
          _yearSourceSegmentIdMeta,
        ),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    }
    if (data.containsKey('genre_origin')) {
      context.handle(
        _genreOriginMeta,
        genreOrigin.isAcceptableOrUnknown(
          data['genre_origin']!,
          _genreOriginMeta,
        ),
      );
    }
    if (data.containsKey('genre_source_segment_id')) {
      context.handle(
        _genreSourceSegmentIdMeta,
        genreSourceSegmentId.isAcceptableOrUnknown(
          data['genre_source_segment_id']!,
          _genreSourceSegmentIdMeta,
        ),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    if (data.containsKey('comment_origin')) {
      context.handle(
        _commentOriginMeta,
        commentOrigin.isAcceptableOrUnknown(
          data['comment_origin']!,
          _commentOriginMeta,
        ),
      );
    }
    if (data.containsKey('comment_source_segment_id')) {
      context.handle(
        _commentSourceSegmentIdMeta,
        commentSourceSegmentId.isAcceptableOrUnknown(
          data['comment_source_segment_id']!,
          _commentSourceSegmentIdMeta,
        ),
      );
    }
    if (data.containsKey('artwork_asset_id')) {
      context.handle(
        _artworkAssetIdMeta,
        artworkAssetId.isAcceptableOrUnknown(
          data['artwork_asset_id']!,
          _artworkAssetIdMeta,
        ),
      );
    }
    if (data.containsKey('artwork_origin')) {
      context.handle(
        _artworkOriginMeta,
        artworkOrigin.isAcceptableOrUnknown(
          data['artwork_origin']!,
          _artworkOriginMeta,
        ),
      );
    }
    if (data.containsKey('artwork_source_segment_id')) {
      context.handle(
        _artworkSourceSegmentIdMeta,
        artworkSourceSegmentId.isAcceptableOrUnknown(
          data['artwork_source_segment_id']!,
          _artworkSourceSegmentIdMeta,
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
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  TrackMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackMetadataData(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      titleOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_origin'],
      ),
      titleSourceSegmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_source_segment_id'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      yearOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}year_origin'],
      ),
      yearSourceSegmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}year_source_segment_id'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      ),
      genreOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre_origin'],
      ),
      genreSourceSegmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre_source_segment_id'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
      commentOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment_origin'],
      ),
      commentSourceSegmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment_source_segment_id'],
      ),
      artworkAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_asset_id'],
      ),
      artworkOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_origin'],
      ),
      artworkSourceSegmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_source_segment_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  TrackMetadata createAlias(String alias) {
    return TrackMetadata(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(artwork_asset_id)REFERENCES artwork_assets(artwork_asset_id)ON DELETE RESTRICT',
    'FOREIGN KEY(title_source_segment_id, track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
    'FOREIGN KEY(year_source_segment_id, track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
    'FOREIGN KEY(genre_source_segment_id, track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
    'FOREIGN KEY(comment_source_segment_id, track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
    'FOREIGN KEY(artwork_source_segment_id, track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
    'CHECK((title IS NULL AND title_origin IS NULL AND title_source_segment_id IS NULL)OR(title IS NOT NULL AND title_origin = \'user\' AND title_source_segment_id IS NULL)OR(title IS NOT NULL AND title_origin IN (\'embedded\', \'cue\') AND title_source_segment_id IS NOT NULL))',
    'CHECK((year IS NULL AND year_origin IS NULL AND year_source_segment_id IS NULL)OR(year IS NOT NULL AND year_origin = \'user\' AND year_source_segment_id IS NULL)OR(year IS NOT NULL AND year_origin IN (\'embedded\', \'cue\') AND year_source_segment_id IS NOT NULL))',
    'CHECK((genre IS NULL AND genre_origin IS NULL AND genre_source_segment_id IS NULL)OR(genre IS NOT NULL AND genre_origin = \'user\' AND genre_source_segment_id IS NULL)OR(genre IS NOT NULL AND genre_origin IN (\'embedded\', \'cue\') AND genre_source_segment_id IS NOT NULL))',
    'CHECK((comment IS NULL AND comment_origin IS NULL AND comment_source_segment_id IS NULL)OR(comment IS NOT NULL AND comment_origin = \'user\' AND comment_source_segment_id IS NULL)OR(comment IS NOT NULL AND comment_origin IN (\'embedded\', \'cue\') AND comment_source_segment_id IS NOT NULL))',
    'CHECK((artwork_asset_id IS NULL AND artwork_origin IS NULL AND artwork_source_segment_id IS NULL)OR(artwork_asset_id IS NOT NULL AND artwork_origin = \'user\' AND artwork_source_segment_id IS NULL)OR(artwork_asset_id IS NOT NULL AND artwork_origin = \'embedded\' AND artwork_source_segment_id IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackMetadataData extends DataClass
    implements Insertable<TrackMetadataData> {
  final String trackId;
  final String? title;
  final String? titleOrigin;
  final String? titleSourceSegmentId;
  final int? year;
  final String? yearOrigin;
  final String? yearSourceSegmentId;
  final String? genre;
  final String? genreOrigin;
  final String? genreSourceSegmentId;
  final String? comment;
  final String? commentOrigin;
  final String? commentSourceSegmentId;
  final String? artworkAssetId;
  final String? artworkOrigin;
  final String? artworkSourceSegmentId;
  final int updatedAt;
  const TrackMetadataData({
    required this.trackId,
    this.title,
    this.titleOrigin,
    this.titleSourceSegmentId,
    this.year,
    this.yearOrigin,
    this.yearSourceSegmentId,
    this.genre,
    this.genreOrigin,
    this.genreSourceSegmentId,
    this.comment,
    this.commentOrigin,
    this.commentSourceSegmentId,
    this.artworkAssetId,
    this.artworkOrigin,
    this.artworkSourceSegmentId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || titleOrigin != null) {
      map['title_origin'] = Variable<String>(titleOrigin);
    }
    if (!nullToAbsent || titleSourceSegmentId != null) {
      map['title_source_segment_id'] = Variable<String>(titleSourceSegmentId);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || yearOrigin != null) {
      map['year_origin'] = Variable<String>(yearOrigin);
    }
    if (!nullToAbsent || yearSourceSegmentId != null) {
      map['year_source_segment_id'] = Variable<String>(yearSourceSegmentId);
    }
    if (!nullToAbsent || genre != null) {
      map['genre'] = Variable<String>(genre);
    }
    if (!nullToAbsent || genreOrigin != null) {
      map['genre_origin'] = Variable<String>(genreOrigin);
    }
    if (!nullToAbsent || genreSourceSegmentId != null) {
      map['genre_source_segment_id'] = Variable<String>(genreSourceSegmentId);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    if (!nullToAbsent || commentOrigin != null) {
      map['comment_origin'] = Variable<String>(commentOrigin);
    }
    if (!nullToAbsent || commentSourceSegmentId != null) {
      map['comment_source_segment_id'] = Variable<String>(
        commentSourceSegmentId,
      );
    }
    if (!nullToAbsent || artworkAssetId != null) {
      map['artwork_asset_id'] = Variable<String>(artworkAssetId);
    }
    if (!nullToAbsent || artworkOrigin != null) {
      map['artwork_origin'] = Variable<String>(artworkOrigin);
    }
    if (!nullToAbsent || artworkSourceSegmentId != null) {
      map['artwork_source_segment_id'] = Variable<String>(
        artworkSourceSegmentId,
      );
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TrackMetadataCompanion toCompanion(bool nullToAbsent) {
    return TrackMetadataCompanion(
      trackId: Value(trackId),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      titleOrigin: titleOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(titleOrigin),
      titleSourceSegmentId: titleSourceSegmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(titleSourceSegmentId),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      yearOrigin: yearOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(yearOrigin),
      yearSourceSegmentId: yearSourceSegmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(yearSourceSegmentId),
      genre: genre == null && nullToAbsent
          ? const Value.absent()
          : Value(genre),
      genreOrigin: genreOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(genreOrigin),
      genreSourceSegmentId: genreSourceSegmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(genreSourceSegmentId),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      commentOrigin: commentOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(commentOrigin),
      commentSourceSegmentId: commentSourceSegmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(commentSourceSegmentId),
      artworkAssetId: artworkAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkAssetId),
      artworkOrigin: artworkOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkOrigin),
      artworkSourceSegmentId: artworkSourceSegmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkSourceSegmentId),
      updatedAt: Value(updatedAt),
    );
  }

  factory TrackMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackMetadataData(
      trackId: serializer.fromJson<String>(json['track_id']),
      title: serializer.fromJson<String?>(json['title']),
      titleOrigin: serializer.fromJson<String?>(json['title_origin']),
      titleSourceSegmentId: serializer.fromJson<String?>(
        json['title_source_segment_id'],
      ),
      year: serializer.fromJson<int?>(json['year']),
      yearOrigin: serializer.fromJson<String?>(json['year_origin']),
      yearSourceSegmentId: serializer.fromJson<String?>(
        json['year_source_segment_id'],
      ),
      genre: serializer.fromJson<String?>(json['genre']),
      genreOrigin: serializer.fromJson<String?>(json['genre_origin']),
      genreSourceSegmentId: serializer.fromJson<String?>(
        json['genre_source_segment_id'],
      ),
      comment: serializer.fromJson<String?>(json['comment']),
      commentOrigin: serializer.fromJson<String?>(json['comment_origin']),
      commentSourceSegmentId: serializer.fromJson<String?>(
        json['comment_source_segment_id'],
      ),
      artworkAssetId: serializer.fromJson<String?>(json['artwork_asset_id']),
      artworkOrigin: serializer.fromJson<String?>(json['artwork_origin']),
      artworkSourceSegmentId: serializer.fromJson<String?>(
        json['artwork_source_segment_id'],
      ),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'title': serializer.toJson<String?>(title),
      'title_origin': serializer.toJson<String?>(titleOrigin),
      'title_source_segment_id': serializer.toJson<String?>(
        titleSourceSegmentId,
      ),
      'year': serializer.toJson<int?>(year),
      'year_origin': serializer.toJson<String?>(yearOrigin),
      'year_source_segment_id': serializer.toJson<String?>(yearSourceSegmentId),
      'genre': serializer.toJson<String?>(genre),
      'genre_origin': serializer.toJson<String?>(genreOrigin),
      'genre_source_segment_id': serializer.toJson<String?>(
        genreSourceSegmentId,
      ),
      'comment': serializer.toJson<String?>(comment),
      'comment_origin': serializer.toJson<String?>(commentOrigin),
      'comment_source_segment_id': serializer.toJson<String?>(
        commentSourceSegmentId,
      ),
      'artwork_asset_id': serializer.toJson<String?>(artworkAssetId),
      'artwork_origin': serializer.toJson<String?>(artworkOrigin),
      'artwork_source_segment_id': serializer.toJson<String?>(
        artworkSourceSegmentId,
      ),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  TrackMetadataData copyWith({
    String? trackId,
    Value<String?> title = const Value.absent(),
    Value<String?> titleOrigin = const Value.absent(),
    Value<String?> titleSourceSegmentId = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<String?> yearOrigin = const Value.absent(),
    Value<String?> yearSourceSegmentId = const Value.absent(),
    Value<String?> genre = const Value.absent(),
    Value<String?> genreOrigin = const Value.absent(),
    Value<String?> genreSourceSegmentId = const Value.absent(),
    Value<String?> comment = const Value.absent(),
    Value<String?> commentOrigin = const Value.absent(),
    Value<String?> commentSourceSegmentId = const Value.absent(),
    Value<String?> artworkAssetId = const Value.absent(),
    Value<String?> artworkOrigin = const Value.absent(),
    Value<String?> artworkSourceSegmentId = const Value.absent(),
    int? updatedAt,
  }) => TrackMetadataData(
    trackId: trackId ?? this.trackId,
    title: title.present ? title.value : this.title,
    titleOrigin: titleOrigin.present ? titleOrigin.value : this.titleOrigin,
    titleSourceSegmentId: titleSourceSegmentId.present
        ? titleSourceSegmentId.value
        : this.titleSourceSegmentId,
    year: year.present ? year.value : this.year,
    yearOrigin: yearOrigin.present ? yearOrigin.value : this.yearOrigin,
    yearSourceSegmentId: yearSourceSegmentId.present
        ? yearSourceSegmentId.value
        : this.yearSourceSegmentId,
    genre: genre.present ? genre.value : this.genre,
    genreOrigin: genreOrigin.present ? genreOrigin.value : this.genreOrigin,
    genreSourceSegmentId: genreSourceSegmentId.present
        ? genreSourceSegmentId.value
        : this.genreSourceSegmentId,
    comment: comment.present ? comment.value : this.comment,
    commentOrigin: commentOrigin.present
        ? commentOrigin.value
        : this.commentOrigin,
    commentSourceSegmentId: commentSourceSegmentId.present
        ? commentSourceSegmentId.value
        : this.commentSourceSegmentId,
    artworkAssetId: artworkAssetId.present
        ? artworkAssetId.value
        : this.artworkAssetId,
    artworkOrigin: artworkOrigin.present
        ? artworkOrigin.value
        : this.artworkOrigin,
    artworkSourceSegmentId: artworkSourceSegmentId.present
        ? artworkSourceSegmentId.value
        : this.artworkSourceSegmentId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TrackMetadataData copyWithCompanion(TrackMetadataCompanion data) {
    return TrackMetadataData(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      title: data.title.present ? data.title.value : this.title,
      titleOrigin: data.titleOrigin.present
          ? data.titleOrigin.value
          : this.titleOrigin,
      titleSourceSegmentId: data.titleSourceSegmentId.present
          ? data.titleSourceSegmentId.value
          : this.titleSourceSegmentId,
      year: data.year.present ? data.year.value : this.year,
      yearOrigin: data.yearOrigin.present
          ? data.yearOrigin.value
          : this.yearOrigin,
      yearSourceSegmentId: data.yearSourceSegmentId.present
          ? data.yearSourceSegmentId.value
          : this.yearSourceSegmentId,
      genre: data.genre.present ? data.genre.value : this.genre,
      genreOrigin: data.genreOrigin.present
          ? data.genreOrigin.value
          : this.genreOrigin,
      genreSourceSegmentId: data.genreSourceSegmentId.present
          ? data.genreSourceSegmentId.value
          : this.genreSourceSegmentId,
      comment: data.comment.present ? data.comment.value : this.comment,
      commentOrigin: data.commentOrigin.present
          ? data.commentOrigin.value
          : this.commentOrigin,
      commentSourceSegmentId: data.commentSourceSegmentId.present
          ? data.commentSourceSegmentId.value
          : this.commentSourceSegmentId,
      artworkAssetId: data.artworkAssetId.present
          ? data.artworkAssetId.value
          : this.artworkAssetId,
      artworkOrigin: data.artworkOrigin.present
          ? data.artworkOrigin.value
          : this.artworkOrigin,
      artworkSourceSegmentId: data.artworkSourceSegmentId.present
          ? data.artworkSourceSegmentId.value
          : this.artworkSourceSegmentId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackMetadataData(')
          ..write('trackId: $trackId, ')
          ..write('title: $title, ')
          ..write('titleOrigin: $titleOrigin, ')
          ..write('titleSourceSegmentId: $titleSourceSegmentId, ')
          ..write('year: $year, ')
          ..write('yearOrigin: $yearOrigin, ')
          ..write('yearSourceSegmentId: $yearSourceSegmentId, ')
          ..write('genre: $genre, ')
          ..write('genreOrigin: $genreOrigin, ')
          ..write('genreSourceSegmentId: $genreSourceSegmentId, ')
          ..write('comment: $comment, ')
          ..write('commentOrigin: $commentOrigin, ')
          ..write('commentSourceSegmentId: $commentSourceSegmentId, ')
          ..write('artworkAssetId: $artworkAssetId, ')
          ..write('artworkOrigin: $artworkOrigin, ')
          ..write('artworkSourceSegmentId: $artworkSourceSegmentId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    trackId,
    title,
    titleOrigin,
    titleSourceSegmentId,
    year,
    yearOrigin,
    yearSourceSegmentId,
    genre,
    genreOrigin,
    genreSourceSegmentId,
    comment,
    commentOrigin,
    commentSourceSegmentId,
    artworkAssetId,
    artworkOrigin,
    artworkSourceSegmentId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackMetadataData &&
          other.trackId == this.trackId &&
          other.title == this.title &&
          other.titleOrigin == this.titleOrigin &&
          other.titleSourceSegmentId == this.titleSourceSegmentId &&
          other.year == this.year &&
          other.yearOrigin == this.yearOrigin &&
          other.yearSourceSegmentId == this.yearSourceSegmentId &&
          other.genre == this.genre &&
          other.genreOrigin == this.genreOrigin &&
          other.genreSourceSegmentId == this.genreSourceSegmentId &&
          other.comment == this.comment &&
          other.commentOrigin == this.commentOrigin &&
          other.commentSourceSegmentId == this.commentSourceSegmentId &&
          other.artworkAssetId == this.artworkAssetId &&
          other.artworkOrigin == this.artworkOrigin &&
          other.artworkSourceSegmentId == this.artworkSourceSegmentId &&
          other.updatedAt == this.updatedAt);
}

class TrackMetadataCompanion extends UpdateCompanion<TrackMetadataData> {
  final Value<String> trackId;
  final Value<String?> title;
  final Value<String?> titleOrigin;
  final Value<String?> titleSourceSegmentId;
  final Value<int?> year;
  final Value<String?> yearOrigin;
  final Value<String?> yearSourceSegmentId;
  final Value<String?> genre;
  final Value<String?> genreOrigin;
  final Value<String?> genreSourceSegmentId;
  final Value<String?> comment;
  final Value<String?> commentOrigin;
  final Value<String?> commentSourceSegmentId;
  final Value<String?> artworkAssetId;
  final Value<String?> artworkOrigin;
  final Value<String?> artworkSourceSegmentId;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const TrackMetadataCompanion({
    this.trackId = const Value.absent(),
    this.title = const Value.absent(),
    this.titleOrigin = const Value.absent(),
    this.titleSourceSegmentId = const Value.absent(),
    this.year = const Value.absent(),
    this.yearOrigin = const Value.absent(),
    this.yearSourceSegmentId = const Value.absent(),
    this.genre = const Value.absent(),
    this.genreOrigin = const Value.absent(),
    this.genreSourceSegmentId = const Value.absent(),
    this.comment = const Value.absent(),
    this.commentOrigin = const Value.absent(),
    this.commentSourceSegmentId = const Value.absent(),
    this.artworkAssetId = const Value.absent(),
    this.artworkOrigin = const Value.absent(),
    this.artworkSourceSegmentId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackMetadataCompanion.insert({
    required String trackId,
    this.title = const Value.absent(),
    this.titleOrigin = const Value.absent(),
    this.titleSourceSegmentId = const Value.absent(),
    this.year = const Value.absent(),
    this.yearOrigin = const Value.absent(),
    this.yearSourceSegmentId = const Value.absent(),
    this.genre = const Value.absent(),
    this.genreOrigin = const Value.absent(),
    this.genreSourceSegmentId = const Value.absent(),
    this.comment = const Value.absent(),
    this.commentOrigin = const Value.absent(),
    this.commentSourceSegmentId = const Value.absent(),
    this.artworkAssetId = const Value.absent(),
    this.artworkOrigin = const Value.absent(),
    this.artworkSourceSegmentId = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       updatedAt = Value(updatedAt);
  static Insertable<TrackMetadataData> custom({
    Expression<String>? trackId,
    Expression<String>? title,
    Expression<String>? titleOrigin,
    Expression<String>? titleSourceSegmentId,
    Expression<int>? year,
    Expression<String>? yearOrigin,
    Expression<String>? yearSourceSegmentId,
    Expression<String>? genre,
    Expression<String>? genreOrigin,
    Expression<String>? genreSourceSegmentId,
    Expression<String>? comment,
    Expression<String>? commentOrigin,
    Expression<String>? commentSourceSegmentId,
    Expression<String>? artworkAssetId,
    Expression<String>? artworkOrigin,
    Expression<String>? artworkSourceSegmentId,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (title != null) 'title': title,
      if (titleOrigin != null) 'title_origin': titleOrigin,
      if (titleSourceSegmentId != null)
        'title_source_segment_id': titleSourceSegmentId,
      if (year != null) 'year': year,
      if (yearOrigin != null) 'year_origin': yearOrigin,
      if (yearSourceSegmentId != null)
        'year_source_segment_id': yearSourceSegmentId,
      if (genre != null) 'genre': genre,
      if (genreOrigin != null) 'genre_origin': genreOrigin,
      if (genreSourceSegmentId != null)
        'genre_source_segment_id': genreSourceSegmentId,
      if (comment != null) 'comment': comment,
      if (commentOrigin != null) 'comment_origin': commentOrigin,
      if (commentSourceSegmentId != null)
        'comment_source_segment_id': commentSourceSegmentId,
      if (artworkAssetId != null) 'artwork_asset_id': artworkAssetId,
      if (artworkOrigin != null) 'artwork_origin': artworkOrigin,
      if (artworkSourceSegmentId != null)
        'artwork_source_segment_id': artworkSourceSegmentId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackMetadataCompanion copyWith({
    Value<String>? trackId,
    Value<String?>? title,
    Value<String?>? titleOrigin,
    Value<String?>? titleSourceSegmentId,
    Value<int?>? year,
    Value<String?>? yearOrigin,
    Value<String?>? yearSourceSegmentId,
    Value<String?>? genre,
    Value<String?>? genreOrigin,
    Value<String?>? genreSourceSegmentId,
    Value<String?>? comment,
    Value<String?>? commentOrigin,
    Value<String?>? commentSourceSegmentId,
    Value<String?>? artworkAssetId,
    Value<String?>? artworkOrigin,
    Value<String?>? artworkSourceSegmentId,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return TrackMetadataCompanion(
      trackId: trackId ?? this.trackId,
      title: title ?? this.title,
      titleOrigin: titleOrigin ?? this.titleOrigin,
      titleSourceSegmentId: titleSourceSegmentId ?? this.titleSourceSegmentId,
      year: year ?? this.year,
      yearOrigin: yearOrigin ?? this.yearOrigin,
      yearSourceSegmentId: yearSourceSegmentId ?? this.yearSourceSegmentId,
      genre: genre ?? this.genre,
      genreOrigin: genreOrigin ?? this.genreOrigin,
      genreSourceSegmentId: genreSourceSegmentId ?? this.genreSourceSegmentId,
      comment: comment ?? this.comment,
      commentOrigin: commentOrigin ?? this.commentOrigin,
      commentSourceSegmentId:
          commentSourceSegmentId ?? this.commentSourceSegmentId,
      artworkAssetId: artworkAssetId ?? this.artworkAssetId,
      artworkOrigin: artworkOrigin ?? this.artworkOrigin,
      artworkSourceSegmentId:
          artworkSourceSegmentId ?? this.artworkSourceSegmentId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (titleOrigin.present) {
      map['title_origin'] = Variable<String>(titleOrigin.value);
    }
    if (titleSourceSegmentId.present) {
      map['title_source_segment_id'] = Variable<String>(
        titleSourceSegmentId.value,
      );
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (yearOrigin.present) {
      map['year_origin'] = Variable<String>(yearOrigin.value);
    }
    if (yearSourceSegmentId.present) {
      map['year_source_segment_id'] = Variable<String>(
        yearSourceSegmentId.value,
      );
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (genreOrigin.present) {
      map['genre_origin'] = Variable<String>(genreOrigin.value);
    }
    if (genreSourceSegmentId.present) {
      map['genre_source_segment_id'] = Variable<String>(
        genreSourceSegmentId.value,
      );
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (commentOrigin.present) {
      map['comment_origin'] = Variable<String>(commentOrigin.value);
    }
    if (commentSourceSegmentId.present) {
      map['comment_source_segment_id'] = Variable<String>(
        commentSourceSegmentId.value,
      );
    }
    if (artworkAssetId.present) {
      map['artwork_asset_id'] = Variable<String>(artworkAssetId.value);
    }
    if (artworkOrigin.present) {
      map['artwork_origin'] = Variable<String>(artworkOrigin.value);
    }
    if (artworkSourceSegmentId.present) {
      map['artwork_source_segment_id'] = Variable<String>(
        artworkSourceSegmentId.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackMetadataCompanion(')
          ..write('trackId: $trackId, ')
          ..write('title: $title, ')
          ..write('titleOrigin: $titleOrigin, ')
          ..write('titleSourceSegmentId: $titleSourceSegmentId, ')
          ..write('year: $year, ')
          ..write('yearOrigin: $yearOrigin, ')
          ..write('yearSourceSegmentId: $yearSourceSegmentId, ')
          ..write('genre: $genre, ')
          ..write('genreOrigin: $genreOrigin, ')
          ..write('genreSourceSegmentId: $genreSourceSegmentId, ')
          ..write('comment: $comment, ')
          ..write('commentOrigin: $commentOrigin, ')
          ..write('commentSourceSegmentId: $commentSourceSegmentId, ')
          ..write('artworkAssetId: $artworkAssetId, ')
          ..write('artworkOrigin: $artworkOrigin, ')
          ..write('artworkSourceSegmentId: $artworkSourceSegmentId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Artists extends Table with TableInfo<Artists, Artist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Artists(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _artistIdMeta = const VerificationMeta(
    'artistId',
  );
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
    'artist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    artistId,
    name,
    normalizedName,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artists';
  @override
  VerificationContext validateIntegrity(
    Insertable<Artist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('artist_id')) {
      context.handle(
        _artistIdMeta,
        artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artistIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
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
  Set<GeneratedColumn> get $primaryKey => {artistId};
  @override
  Artist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Artist(
      artistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Artists createAlias(String alias) {
    return Artists(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Artist extends DataClass implements Insertable<Artist> {
  final String artistId;
  final String name;
  final String normalizedName;
  final int createdAt;
  final int updatedAt;
  const Artist({
    required this.artistId,
    required this.name,
    required this.normalizedName,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['artist_id'] = Variable<String>(artistId);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ArtistsCompanion toCompanion(bool nullToAbsent) {
    return ArtistsCompanion(
      artistId: Value(artistId),
      name: Value(name),
      normalizedName: Value(normalizedName),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Artist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Artist(
      artistId: serializer.fromJson<String>(json['artist_id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalized_name']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'artist_id': serializer.toJson<String>(artistId),
      'name': serializer.toJson<String>(name),
      'normalized_name': serializer.toJson<String>(normalizedName),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  Artist copyWith({
    String? artistId,
    String? name,
    String? normalizedName,
    int? createdAt,
    int? updatedAt,
  }) => Artist(
    artistId: artistId ?? this.artistId,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Artist copyWithCompanion(ArtistsCompanion data) {
    return Artist(
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Artist(')
          ..write('artistId: $artistId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(artistId, name, normalizedName, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Artist &&
          other.artistId == this.artistId &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ArtistsCompanion extends UpdateCompanion<Artist> {
  final Value<String> artistId;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ArtistsCompanion({
    this.artistId = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtistsCompanion.insert({
    required String artistId,
    required String name,
    required String normalizedName,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : artistId = Value(artistId),
       name = Value(name),
       normalizedName = Value(normalizedName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Artist> custom({
    Expression<String>? artistId,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (artistId != null) 'artist_id': artistId,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtistsCompanion copyWith({
    Value<String>? artistId,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ArtistsCompanion(
      artistId: artistId ?? this.artistId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtistsCompanion(')
          ..write('artistId: $artistId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrackArtists extends Table with TableInfo<TrackArtists, TrackArtist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackArtists(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _artistIdMeta = const VerificationMeta(
    'artistId',
  );
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
    'artist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (position >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (origin IN (\'embedded\', \'user\', \'cue\'))',
  );
  static const VerificationMeta _sourceSegmentIdMeta = const VerificationMeta(
    'sourceSegmentId',
  );
  late final GeneratedColumn<String> sourceSegmentId = GeneratedColumn<String>(
    'source_segment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    trackId,
    artistId,
    role,
    position,
    origin,
    sourceSegmentId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_artists';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackArtist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('artist_id')) {
      context.handle(
        _artistIdMeta,
        artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artistIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('source_segment_id')) {
      context.handle(
        _sourceSegmentIdMeta,
        sourceSegmentId.isAcceptableOrUnknown(
          data['source_segment_id']!,
          _sourceSegmentIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, artistId, role};
  @override
  TrackArtist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackArtist(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      artistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      sourceSegmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_segment_id'],
      ),
    );
  }

  @override
  TrackArtists createAlias(String alias) {
    return TrackArtists(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(track_id, artist_id, role)',
    'CHECK((origin = \'user\' AND source_segment_id IS NULL)OR(origin IN (\'embedded\', \'cue\') AND source_segment_id IS NOT NULL))',
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(artist_id)REFERENCES artists(artist_id)ON DELETE RESTRICT',
    'FOREIGN KEY(source_segment_id, track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackArtist extends DataClass implements Insertable<TrackArtist> {
  final String trackId;
  final String artistId;
  final String role;
  final int position;
  final String origin;
  final String? sourceSegmentId;
  const TrackArtist({
    required this.trackId,
    required this.artistId,
    required this.role,
    required this.position,
    required this.origin,
    this.sourceSegmentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['artist_id'] = Variable<String>(artistId);
    map['role'] = Variable<String>(role);
    map['position'] = Variable<int>(position);
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || sourceSegmentId != null) {
      map['source_segment_id'] = Variable<String>(sourceSegmentId);
    }
    return map;
  }

  TrackArtistsCompanion toCompanion(bool nullToAbsent) {
    return TrackArtistsCompanion(
      trackId: Value(trackId),
      artistId: Value(artistId),
      role: Value(role),
      position: Value(position),
      origin: Value(origin),
      sourceSegmentId: sourceSegmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceSegmentId),
    );
  }

  factory TrackArtist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackArtist(
      trackId: serializer.fromJson<String>(json['track_id']),
      artistId: serializer.fromJson<String>(json['artist_id']),
      role: serializer.fromJson<String>(json['role']),
      position: serializer.fromJson<int>(json['position']),
      origin: serializer.fromJson<String>(json['origin']),
      sourceSegmentId: serializer.fromJson<String?>(json['source_segment_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'artist_id': serializer.toJson<String>(artistId),
      'role': serializer.toJson<String>(role),
      'position': serializer.toJson<int>(position),
      'origin': serializer.toJson<String>(origin),
      'source_segment_id': serializer.toJson<String?>(sourceSegmentId),
    };
  }

  TrackArtist copyWith({
    String? trackId,
    String? artistId,
    String? role,
    int? position,
    String? origin,
    Value<String?> sourceSegmentId = const Value.absent(),
  }) => TrackArtist(
    trackId: trackId ?? this.trackId,
    artistId: artistId ?? this.artistId,
    role: role ?? this.role,
    position: position ?? this.position,
    origin: origin ?? this.origin,
    sourceSegmentId: sourceSegmentId.present
        ? sourceSegmentId.value
        : this.sourceSegmentId,
  );
  TrackArtist copyWithCompanion(TrackArtistsCompanion data) {
    return TrackArtist(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      role: data.role.present ? data.role.value : this.role,
      position: data.position.present ? data.position.value : this.position,
      origin: data.origin.present ? data.origin.value : this.origin,
      sourceSegmentId: data.sourceSegmentId.present
          ? data.sourceSegmentId.value
          : this.sourceSegmentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackArtist(')
          ..write('trackId: $trackId, ')
          ..write('artistId: $artistId, ')
          ..write('role: $role, ')
          ..write('position: $position, ')
          ..write('origin: $origin, ')
          ..write('sourceSegmentId: $sourceSegmentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(trackId, artistId, role, position, origin, sourceSegmentId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackArtist &&
          other.trackId == this.trackId &&
          other.artistId == this.artistId &&
          other.role == this.role &&
          other.position == this.position &&
          other.origin == this.origin &&
          other.sourceSegmentId == this.sourceSegmentId);
}

class TrackArtistsCompanion extends UpdateCompanion<TrackArtist> {
  final Value<String> trackId;
  final Value<String> artistId;
  final Value<String> role;
  final Value<int> position;
  final Value<String> origin;
  final Value<String?> sourceSegmentId;
  final Value<int> rowid;
  const TrackArtistsCompanion({
    this.trackId = const Value.absent(),
    this.artistId = const Value.absent(),
    this.role = const Value.absent(),
    this.position = const Value.absent(),
    this.origin = const Value.absent(),
    this.sourceSegmentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackArtistsCompanion.insert({
    required String trackId,
    required String artistId,
    required String role,
    this.position = const Value.absent(),
    required String origin,
    this.sourceSegmentId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       artistId = Value(artistId),
       role = Value(role),
       origin = Value(origin);
  static Insertable<TrackArtist> custom({
    Expression<String>? trackId,
    Expression<String>? artistId,
    Expression<String>? role,
    Expression<int>? position,
    Expression<String>? origin,
    Expression<String>? sourceSegmentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (artistId != null) 'artist_id': artistId,
      if (role != null) 'role': role,
      if (position != null) 'position': position,
      if (origin != null) 'origin': origin,
      if (sourceSegmentId != null) 'source_segment_id': sourceSegmentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackArtistsCompanion copyWith({
    Value<String>? trackId,
    Value<String>? artistId,
    Value<String>? role,
    Value<int>? position,
    Value<String>? origin,
    Value<String?>? sourceSegmentId,
    Value<int>? rowid,
  }) {
    return TrackArtistsCompanion(
      trackId: trackId ?? this.trackId,
      artistId: artistId ?? this.artistId,
      role: role ?? this.role,
      position: position ?? this.position,
      origin: origin ?? this.origin,
      sourceSegmentId: sourceSegmentId ?? this.sourceSegmentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (sourceSegmentId.present) {
      map['source_segment_id'] = Variable<String>(sourceSegmentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackArtistsCompanion(')
          ..write('trackId: $trackId, ')
          ..write('artistId: $artistId, ')
          ..write('role: $role, ')
          ..write('position: $position, ')
          ..write('origin: $origin, ')
          ..write('sourceSegmentId: $sourceSegmentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrackAlbums extends Table with TableInfo<TrackAlbums, TrackAlbum> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackAlbums(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackAlbumIdMeta = const VerificationMeta(
    'trackAlbumId',
  );
  late final GeneratedColumn<String> trackAlbumId = GeneratedColumn<String>(
    'track_album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _discNumberMeta = const VerificationMeta(
    'discNumber',
  );
  late final GeneratedColumn<int> discNumber = GeneratedColumn<int>(
    'disc_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (disc_number IS NULL OR disc_number > 0)',
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (track_number IS NULL OR track_number > 0)',
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (origin IN (\'embedded\', \'user\', \'cue\'))',
  );
  static const VerificationMeta _sourceSegmentIdMeta = const VerificationMeta(
    'sourceSegmentId',
  );
  late final GeneratedColumn<String> sourceSegmentId = GeneratedColumn<String>(
    'source_segment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    trackAlbumId,
    trackId,
    albumId,
    discNumber,
    trackNumber,
    origin,
    sourceSegmentId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_albums';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackAlbum> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_album_id')) {
      context.handle(
        _trackAlbumIdMeta,
        trackAlbumId.isAcceptableOrUnknown(
          data['track_album_id']!,
          _trackAlbumIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackAlbumIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('disc_number')) {
      context.handle(
        _discNumberMeta,
        discNumber.isAcceptableOrUnknown(data['disc_number']!, _discNumberMeta),
      );
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('source_segment_id')) {
      context.handle(
        _sourceSegmentIdMeta,
        sourceSegmentId.isAcceptableOrUnknown(
          data['source_segment_id']!,
          _sourceSegmentIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackAlbumId};
  @override
  TrackAlbum map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackAlbum(
      trackAlbumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_album_id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      )!,
      discNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}disc_number'],
      ),
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      ),
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      sourceSegmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_segment_id'],
      ),
    );
  }

  @override
  TrackAlbums createAlias(String alias) {
    return TrackAlbums(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK((origin = \'user\' AND source_segment_id IS NULL)OR(origin IN (\'embedded\', \'cue\') AND source_segment_id IS NOT NULL))',
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(album_id)REFERENCES albums(album_id)ON DELETE RESTRICT',
    'FOREIGN KEY(source_segment_id, track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackAlbum extends DataClass implements Insertable<TrackAlbum> {
  final String trackAlbumId;
  final String trackId;
  final String albumId;
  final int? discNumber;
  final int? trackNumber;
  final String origin;
  final String? sourceSegmentId;
  const TrackAlbum({
    required this.trackAlbumId,
    required this.trackId,
    required this.albumId,
    this.discNumber,
    this.trackNumber,
    required this.origin,
    this.sourceSegmentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_album_id'] = Variable<String>(trackAlbumId);
    map['track_id'] = Variable<String>(trackId);
    map['album_id'] = Variable<String>(albumId);
    if (!nullToAbsent || discNumber != null) {
      map['disc_number'] = Variable<int>(discNumber);
    }
    if (!nullToAbsent || trackNumber != null) {
      map['track_number'] = Variable<int>(trackNumber);
    }
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || sourceSegmentId != null) {
      map['source_segment_id'] = Variable<String>(sourceSegmentId);
    }
    return map;
  }

  TrackAlbumsCompanion toCompanion(bool nullToAbsent) {
    return TrackAlbumsCompanion(
      trackAlbumId: Value(trackAlbumId),
      trackId: Value(trackId),
      albumId: Value(albumId),
      discNumber: discNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(discNumber),
      trackNumber: trackNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNumber),
      origin: Value(origin),
      sourceSegmentId: sourceSegmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceSegmentId),
    );
  }

  factory TrackAlbum.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackAlbum(
      trackAlbumId: serializer.fromJson<String>(json['track_album_id']),
      trackId: serializer.fromJson<String>(json['track_id']),
      albumId: serializer.fromJson<String>(json['album_id']),
      discNumber: serializer.fromJson<int?>(json['disc_number']),
      trackNumber: serializer.fromJson<int?>(json['track_number']),
      origin: serializer.fromJson<String>(json['origin']),
      sourceSegmentId: serializer.fromJson<String?>(json['source_segment_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_album_id': serializer.toJson<String>(trackAlbumId),
      'track_id': serializer.toJson<String>(trackId),
      'album_id': serializer.toJson<String>(albumId),
      'disc_number': serializer.toJson<int?>(discNumber),
      'track_number': serializer.toJson<int?>(trackNumber),
      'origin': serializer.toJson<String>(origin),
      'source_segment_id': serializer.toJson<String?>(sourceSegmentId),
    };
  }

  TrackAlbum copyWith({
    String? trackAlbumId,
    String? trackId,
    String? albumId,
    Value<int?> discNumber = const Value.absent(),
    Value<int?> trackNumber = const Value.absent(),
    String? origin,
    Value<String?> sourceSegmentId = const Value.absent(),
  }) => TrackAlbum(
    trackAlbumId: trackAlbumId ?? this.trackAlbumId,
    trackId: trackId ?? this.trackId,
    albumId: albumId ?? this.albumId,
    discNumber: discNumber.present ? discNumber.value : this.discNumber,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    origin: origin ?? this.origin,
    sourceSegmentId: sourceSegmentId.present
        ? sourceSegmentId.value
        : this.sourceSegmentId,
  );
  TrackAlbum copyWithCompanion(TrackAlbumsCompanion data) {
    return TrackAlbum(
      trackAlbumId: data.trackAlbumId.present
          ? data.trackAlbumId.value
          : this.trackAlbumId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      discNumber: data.discNumber.present
          ? data.discNumber.value
          : this.discNumber,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      origin: data.origin.present ? data.origin.value : this.origin,
      sourceSegmentId: data.sourceSegmentId.present
          ? data.sourceSegmentId.value
          : this.sourceSegmentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackAlbum(')
          ..write('trackAlbumId: $trackAlbumId, ')
          ..write('trackId: $trackId, ')
          ..write('albumId: $albumId, ')
          ..write('discNumber: $discNumber, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('origin: $origin, ')
          ..write('sourceSegmentId: $sourceSegmentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    trackAlbumId,
    trackId,
    albumId,
    discNumber,
    trackNumber,
    origin,
    sourceSegmentId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackAlbum &&
          other.trackAlbumId == this.trackAlbumId &&
          other.trackId == this.trackId &&
          other.albumId == this.albumId &&
          other.discNumber == this.discNumber &&
          other.trackNumber == this.trackNumber &&
          other.origin == this.origin &&
          other.sourceSegmentId == this.sourceSegmentId);
}

class TrackAlbumsCompanion extends UpdateCompanion<TrackAlbum> {
  final Value<String> trackAlbumId;
  final Value<String> trackId;
  final Value<String> albumId;
  final Value<int?> discNumber;
  final Value<int?> trackNumber;
  final Value<String> origin;
  final Value<String?> sourceSegmentId;
  final Value<int> rowid;
  const TrackAlbumsCompanion({
    this.trackAlbumId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.albumId = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.origin = const Value.absent(),
    this.sourceSegmentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackAlbumsCompanion.insert({
    required String trackAlbumId,
    required String trackId,
    required String albumId,
    this.discNumber = const Value.absent(),
    this.trackNumber = const Value.absent(),
    required String origin,
    this.sourceSegmentId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackAlbumId = Value(trackAlbumId),
       trackId = Value(trackId),
       albumId = Value(albumId),
       origin = Value(origin);
  static Insertable<TrackAlbum> custom({
    Expression<String>? trackAlbumId,
    Expression<String>? trackId,
    Expression<String>? albumId,
    Expression<int>? discNumber,
    Expression<int>? trackNumber,
    Expression<String>? origin,
    Expression<String>? sourceSegmentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackAlbumId != null) 'track_album_id': trackAlbumId,
      if (trackId != null) 'track_id': trackId,
      if (albumId != null) 'album_id': albumId,
      if (discNumber != null) 'disc_number': discNumber,
      if (trackNumber != null) 'track_number': trackNumber,
      if (origin != null) 'origin': origin,
      if (sourceSegmentId != null) 'source_segment_id': sourceSegmentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackAlbumsCompanion copyWith({
    Value<String>? trackAlbumId,
    Value<String>? trackId,
    Value<String>? albumId,
    Value<int?>? discNumber,
    Value<int?>? trackNumber,
    Value<String>? origin,
    Value<String?>? sourceSegmentId,
    Value<int>? rowid,
  }) {
    return TrackAlbumsCompanion(
      trackAlbumId: trackAlbumId ?? this.trackAlbumId,
      trackId: trackId ?? this.trackId,
      albumId: albumId ?? this.albumId,
      discNumber: discNumber ?? this.discNumber,
      trackNumber: trackNumber ?? this.trackNumber,
      origin: origin ?? this.origin,
      sourceSegmentId: sourceSegmentId ?? this.sourceSegmentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackAlbumId.present) {
      map['track_album_id'] = Variable<String>(trackAlbumId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (discNumber.present) {
      map['disc_number'] = Variable<int>(discNumber.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (sourceSegmentId.present) {
      map['source_segment_id'] = Variable<String>(sourceSegmentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackAlbumsCompanion(')
          ..write('trackAlbumId: $trackAlbumId, ')
          ..write('trackId: $trackId, ')
          ..write('albumId: $albumId, ')
          ..write('discNumber: $discNumber, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('origin: $origin, ')
          ..write('sourceSegmentId: $sourceSegmentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AlbumArtists extends Table with TableInfo<AlbumArtists, AlbumArtist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AlbumArtists(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _artistIdMeta = const VerificationMeta(
    'artistId',
  );
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
    'artist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (position >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (origin IN (\'user\', \'cue\', \'legacy\'))',
  );
  static const VerificationMeta _sourceCueRevisionIdMeta =
      const VerificationMeta('sourceCueRevisionId');
  late final GeneratedColumn<String> sourceCueRevisionId =
      GeneratedColumn<String>(
        'source_cue_revision_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  @override
  List<GeneratedColumn> get $columns => [
    albumId,
    artistId,
    role,
    position,
    origin,
    sourceCueRevisionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'album_artists';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlbumArtist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('artist_id')) {
      context.handle(
        _artistIdMeta,
        artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artistIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
    }
    if (data.containsKey('source_cue_revision_id')) {
      context.handle(
        _sourceCueRevisionIdMeta,
        sourceCueRevisionId.isAcceptableOrUnknown(
          data['source_cue_revision_id']!,
          _sourceCueRevisionIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumId, artistId, role};
  @override
  AlbumArtist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumArtist(
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      )!,
      artistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      sourceCueRevisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_cue_revision_id'],
      ),
    );
  }

  @override
  AlbumArtists createAlias(String alias) {
    return AlbumArtists(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(album_id, artist_id, role)',
    'CHECK((origin = \'cue\' AND source_cue_revision_id IS NOT NULL)OR(origin IN (\'user\', \'legacy\') AND source_cue_revision_id IS NULL))',
    'FOREIGN KEY(album_id)REFERENCES albums(album_id)ON DELETE CASCADE',
    'FOREIGN KEY(artist_id)REFERENCES artists(artist_id)ON DELETE RESTRICT',
    'FOREIGN KEY(source_cue_revision_id)REFERENCES cue_sheet_revisions(revision_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AlbumArtist extends DataClass implements Insertable<AlbumArtist> {
  final String albumId;
  final String artistId;
  final String role;
  final int position;
  final String origin;
  final String? sourceCueRevisionId;
  const AlbumArtist({
    required this.albumId,
    required this.artistId,
    required this.role,
    required this.position,
    required this.origin,
    this.sourceCueRevisionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_id'] = Variable<String>(albumId);
    map['artist_id'] = Variable<String>(artistId);
    map['role'] = Variable<String>(role);
    map['position'] = Variable<int>(position);
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || sourceCueRevisionId != null) {
      map['source_cue_revision_id'] = Variable<String>(sourceCueRevisionId);
    }
    return map;
  }

  AlbumArtistsCompanion toCompanion(bool nullToAbsent) {
    return AlbumArtistsCompanion(
      albumId: Value(albumId),
      artistId: Value(artistId),
      role: Value(role),
      position: Value(position),
      origin: Value(origin),
      sourceCueRevisionId: sourceCueRevisionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceCueRevisionId),
    );
  }

  factory AlbumArtist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumArtist(
      albumId: serializer.fromJson<String>(json['album_id']),
      artistId: serializer.fromJson<String>(json['artist_id']),
      role: serializer.fromJson<String>(json['role']),
      position: serializer.fromJson<int>(json['position']),
      origin: serializer.fromJson<String>(json['origin']),
      sourceCueRevisionId: serializer.fromJson<String?>(
        json['source_cue_revision_id'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'album_id': serializer.toJson<String>(albumId),
      'artist_id': serializer.toJson<String>(artistId),
      'role': serializer.toJson<String>(role),
      'position': serializer.toJson<int>(position),
      'origin': serializer.toJson<String>(origin),
      'source_cue_revision_id': serializer.toJson<String?>(sourceCueRevisionId),
    };
  }

  AlbumArtist copyWith({
    String? albumId,
    String? artistId,
    String? role,
    int? position,
    String? origin,
    Value<String?> sourceCueRevisionId = const Value.absent(),
  }) => AlbumArtist(
    albumId: albumId ?? this.albumId,
    artistId: artistId ?? this.artistId,
    role: role ?? this.role,
    position: position ?? this.position,
    origin: origin ?? this.origin,
    sourceCueRevisionId: sourceCueRevisionId.present
        ? sourceCueRevisionId.value
        : this.sourceCueRevisionId,
  );
  AlbumArtist copyWithCompanion(AlbumArtistsCompanion data) {
    return AlbumArtist(
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      role: data.role.present ? data.role.value : this.role,
      position: data.position.present ? data.position.value : this.position,
      origin: data.origin.present ? data.origin.value : this.origin,
      sourceCueRevisionId: data.sourceCueRevisionId.present
          ? data.sourceCueRevisionId.value
          : this.sourceCueRevisionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumArtist(')
          ..write('albumId: $albumId, ')
          ..write('artistId: $artistId, ')
          ..write('role: $role, ')
          ..write('position: $position, ')
          ..write('origin: $origin, ')
          ..write('sourceCueRevisionId: $sourceCueRevisionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    albumId,
    artistId,
    role,
    position,
    origin,
    sourceCueRevisionId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumArtist &&
          other.albumId == this.albumId &&
          other.artistId == this.artistId &&
          other.role == this.role &&
          other.position == this.position &&
          other.origin == this.origin &&
          other.sourceCueRevisionId == this.sourceCueRevisionId);
}

class AlbumArtistsCompanion extends UpdateCompanion<AlbumArtist> {
  final Value<String> albumId;
  final Value<String> artistId;
  final Value<String> role;
  final Value<int> position;
  final Value<String> origin;
  final Value<String?> sourceCueRevisionId;
  final Value<int> rowid;
  const AlbumArtistsCompanion({
    this.albumId = const Value.absent(),
    this.artistId = const Value.absent(),
    this.role = const Value.absent(),
    this.position = const Value.absent(),
    this.origin = const Value.absent(),
    this.sourceCueRevisionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumArtistsCompanion.insert({
    required String albumId,
    required String artistId,
    required String role,
    this.position = const Value.absent(),
    required String origin,
    this.sourceCueRevisionId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId),
       artistId = Value(artistId),
       role = Value(role),
       origin = Value(origin);
  static Insertable<AlbumArtist> custom({
    Expression<String>? albumId,
    Expression<String>? artistId,
    Expression<String>? role,
    Expression<int>? position,
    Expression<String>? origin,
    Expression<String>? sourceCueRevisionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumId != null) 'album_id': albumId,
      if (artistId != null) 'artist_id': artistId,
      if (role != null) 'role': role,
      if (position != null) 'position': position,
      if (origin != null) 'origin': origin,
      if (sourceCueRevisionId != null)
        'source_cue_revision_id': sourceCueRevisionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumArtistsCompanion copyWith({
    Value<String>? albumId,
    Value<String>? artistId,
    Value<String>? role,
    Value<int>? position,
    Value<String>? origin,
    Value<String?>? sourceCueRevisionId,
    Value<int>? rowid,
  }) {
    return AlbumArtistsCompanion(
      albumId: albumId ?? this.albumId,
      artistId: artistId ?? this.artistId,
      role: role ?? this.role,
      position: position ?? this.position,
      origin: origin ?? this.origin,
      sourceCueRevisionId: sourceCueRevisionId ?? this.sourceCueRevisionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (sourceCueRevisionId.present) {
      map['source_cue_revision_id'] = Variable<String>(
        sourceCueRevisionId.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumArtistsCompanion(')
          ..write('albumId: $albumId, ')
          ..write('artistId: $artistId, ')
          ..write('role: $role, ')
          ..write('position: $position, ')
          ..write('origin: $origin, ')
          ..write('sourceCueRevisionId: $sourceCueRevisionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Playlists extends Table with TableInfo<Playlists, Playlist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Playlists(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  late final GeneratedColumn<int> isDeleted = GeneratedColumn<int>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    playlistId,
    name,
    description,
    createdAt,
    updatedAt,
    isDeleted,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<Playlist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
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
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playlistId};
  @override
  Playlist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Playlist(
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_deleted'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  Playlists createAlias(String alias) {
    return Playlists(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK((is_deleted = 0 AND deleted_at IS NULL)OR(is_deleted = 1 AND deleted_at IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Playlist extends DataClass implements Insertable<Playlist> {
  final String playlistId;
  final String name;
  final String? description;
  final int createdAt;
  final int updatedAt;
  final int isDeleted;
  final int? deletedAt;
  const Playlist({
    required this.playlistId,
    required this.name,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['playlist_id'] = Variable<String>(playlistId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['is_deleted'] = Variable<int>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  PlaylistsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistsCompanion(
      playlistId: Value(playlistId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Playlist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Playlist(
      playlistId: serializer.fromJson<String>(json['playlist_id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
      isDeleted: serializer.fromJson<int>(json['is_deleted']),
      deletedAt: serializer.fromJson<int?>(json['deleted_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playlist_id': serializer.toJson<String>(playlistId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
      'is_deleted': serializer.toJson<int>(isDeleted),
      'deleted_at': serializer.toJson<int?>(deletedAt),
    };
  }

  Playlist copyWith({
    String? playlistId,
    String? name,
    Value<String?> description = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    int? isDeleted,
    Value<int?> deletedAt = const Value.absent(),
  }) => Playlist(
    playlistId: playlistId ?? this.playlistId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isDeleted: isDeleted ?? this.isDeleted,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Playlist copyWithCompanion(PlaylistsCompanion data) {
    return Playlist(
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Playlist(')
          ..write('playlistId: $playlistId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    playlistId,
    name,
    description,
    createdAt,
    updatedAt,
    isDeleted,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Playlist &&
          other.playlistId == this.playlistId &&
          other.name == this.name &&
          other.description == this.description &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt);
}

class PlaylistsCompanion extends UpdateCompanion<Playlist> {
  final Value<String> playlistId;
  final Value<String> name;
  final Value<String?> description;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> isDeleted;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const PlaylistsCompanion({
    this.playlistId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistsCompanion.insert({
    required String playlistId,
    required String name,
    this.description = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : playlistId = Value(playlistId),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Playlist> custom({
    Expression<String>? playlistId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? isDeleted,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playlistId != null) 'playlist_id': playlistId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistsCompanion copyWith({
    Value<String>? playlistId,
    Value<String>? name,
    Value<String?>? description,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? isDeleted,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PlaylistsCompanion(
      playlistId: playlistId ?? this.playlistId,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<int>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistsCompanion(')
          ..write('playlistId: $playlistId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PlaylistItems extends Table with TableInfo<PlaylistItems, PlaylistItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PlaylistItems(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playlistItemIdMeta = const VerificationMeta(
    'playlistItemId',
  );
  late final GeneratedColumn<String> playlistItemId = GeneratedColumn<String>(
    'playlist_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (position >= 0)',
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    playlistItemId,
    playlistId,
    trackId,
    position,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('playlist_item_id')) {
      context.handle(
        _playlistItemIdMeta,
        playlistItemId.isAcceptableOrUnknown(
          data['playlist_item_id']!,
          _playlistItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_playlistItemIdMeta);
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playlistItemId};
  @override
  PlaylistItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistItem(
      playlistItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_item_id'],
      )!,
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  PlaylistItems createAlias(String alias) {
    return PlaylistItems(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(playlist_id)REFERENCES playlists(playlist_id)ON DELETE CASCADE',
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PlaylistItem extends DataClass implements Insertable<PlaylistItem> {
  final String playlistItemId;
  final String playlistId;
  final String trackId;
  final int position;
  final int addedAt;
  const PlaylistItem({
    required this.playlistItemId,
    required this.playlistId,
    required this.trackId,
    required this.position,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['playlist_item_id'] = Variable<String>(playlistItemId);
    map['playlist_id'] = Variable<String>(playlistId);
    map['track_id'] = Variable<String>(trackId);
    map['position'] = Variable<int>(position);
    map['added_at'] = Variable<int>(addedAt);
    return map;
  }

  PlaylistItemsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistItemsCompanion(
      playlistItemId: Value(playlistItemId),
      playlistId: Value(playlistId),
      trackId: Value(trackId),
      position: Value(position),
      addedAt: Value(addedAt),
    );
  }

  factory PlaylistItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistItem(
      playlistItemId: serializer.fromJson<String>(json['playlist_item_id']),
      playlistId: serializer.fromJson<String>(json['playlist_id']),
      trackId: serializer.fromJson<String>(json['track_id']),
      position: serializer.fromJson<int>(json['position']),
      addedAt: serializer.fromJson<int>(json['added_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playlist_item_id': serializer.toJson<String>(playlistItemId),
      'playlist_id': serializer.toJson<String>(playlistId),
      'track_id': serializer.toJson<String>(trackId),
      'position': serializer.toJson<int>(position),
      'added_at': serializer.toJson<int>(addedAt),
    };
  }

  PlaylistItem copyWith({
    String? playlistItemId,
    String? playlistId,
    String? trackId,
    int? position,
    int? addedAt,
  }) => PlaylistItem(
    playlistItemId: playlistItemId ?? this.playlistItemId,
    playlistId: playlistId ?? this.playlistId,
    trackId: trackId ?? this.trackId,
    position: position ?? this.position,
    addedAt: addedAt ?? this.addedAt,
  );
  PlaylistItem copyWithCompanion(PlaylistItemsCompanion data) {
    return PlaylistItem(
      playlistItemId: data.playlistItemId.present
          ? data.playlistItemId.value
          : this.playlistItemId,
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      position: data.position.present ? data.position.value : this.position,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItem(')
          ..write('playlistItemId: $playlistItemId, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackId: $trackId, ')
          ..write('position: $position, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(playlistItemId, playlistId, trackId, position, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistItem &&
          other.playlistItemId == this.playlistItemId &&
          other.playlistId == this.playlistId &&
          other.trackId == this.trackId &&
          other.position == this.position &&
          other.addedAt == this.addedAt);
}

class PlaylistItemsCompanion extends UpdateCompanion<PlaylistItem> {
  final Value<String> playlistItemId;
  final Value<String> playlistId;
  final Value<String> trackId;
  final Value<int> position;
  final Value<int> addedAt;
  final Value<int> rowid;
  const PlaylistItemsCompanion({
    this.playlistItemId = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.position = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistItemsCompanion.insert({
    required String playlistItemId,
    required String playlistId,
    required String trackId,
    required int position,
    required int addedAt,
    this.rowid = const Value.absent(),
  }) : playlistItemId = Value(playlistItemId),
       playlistId = Value(playlistId),
       trackId = Value(trackId),
       position = Value(position),
       addedAt = Value(addedAt);
  static Insertable<PlaylistItem> custom({
    Expression<String>? playlistItemId,
    Expression<String>? playlistId,
    Expression<String>? trackId,
    Expression<int>? position,
    Expression<int>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playlistItemId != null) 'playlist_item_id': playlistItemId,
      if (playlistId != null) 'playlist_id': playlistId,
      if (trackId != null) 'track_id': trackId,
      if (position != null) 'position': position,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistItemsCompanion copyWith({
    Value<String>? playlistItemId,
    Value<String>? playlistId,
    Value<String>? trackId,
    Value<int>? position,
    Value<int>? addedAt,
    Value<int>? rowid,
  }) {
    return PlaylistItemsCompanion(
      playlistItemId: playlistItemId ?? this.playlistItemId,
      playlistId: playlistId ?? this.playlistId,
      trackId: trackId ?? this.trackId,
      position: position ?? this.position,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playlistItemId.present) {
      map['playlist_item_id'] = Variable<String>(playlistItemId.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItemsCompanion(')
          ..write('playlistItemId: $playlistItemId, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackId: $trackId, ')
          ..write('position: $position, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Tags extends Table with TableInfo<Tags, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tags(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    tagId,
    name,
    normalizedName,
    color,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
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
  Set<GeneratedColumn> get $primaryKey => {tagId};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Tags createAlias(String alias) {
    return Tags(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Tag extends DataClass implements Insertable<Tag> {
  final String tagId;
  final String name;
  final String normalizedName;
  final String? color;
  final int createdAt;
  final int updatedAt;
  const Tag({
    required this.tagId,
    required this.name,
    required this.normalizedName,
    this.color,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tag_id'] = Variable<String>(tagId);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      tagId: Value(tagId),
      name: Value(name),
      normalizedName: Value(normalizedName),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      tagId: serializer.fromJson<String>(json['tag_id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalized_name']),
      color: serializer.fromJson<String?>(json['color']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tag_id': serializer.toJson<String>(tagId),
      'name': serializer.toJson<String>(name),
      'normalized_name': serializer.toJson<String>(normalizedName),
      'color': serializer.toJson<String?>(color),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  Tag copyWith({
    String? tagId,
    String? name,
    String? normalizedName,
    Value<String?> color = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => Tag(
    tagId: tagId ?? this.tagId,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    color: color.present ? color.value : this.color,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      color: data.color.present ? data.color.value : this.color,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('tagId: $tagId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('color: $color, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(tagId, name, normalizedName, color, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.tagId == this.tagId &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.color == this.color &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> tagId;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<String?> color;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const TagsCompanion({
    this.tagId = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.color = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String tagId,
    required String name,
    required String normalizedName,
    this.color = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : tagId = Value(tagId),
       name = Value(name),
       normalizedName = Value(normalizedName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Tag> custom({
    Expression<String>? tagId,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<String>? color,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tagId != null) 'tag_id': tagId,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (color != null) 'color': color,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? tagId,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<String?>? color,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      tagId: tagId ?? this.tagId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('tagId: $tagId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('color: $color, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrackTags extends Table with TableInfo<TrackTags, TrackTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackTags(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _assignedAtMeta = const VerificationMeta(
    'assignedAt',
  );
  late final GeneratedColumn<int> assignedAt = GeneratedColumn<int>(
    'assigned_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [trackId, tagId, assignedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    if (data.containsKey('assigned_at')) {
      context.handle(
        _assignedAtMeta,
        assignedAt.isAcceptableOrUnknown(data['assigned_at']!, _assignedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_assignedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId, tagId};
  @override
  TrackTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackTag(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
      assignedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assigned_at'],
      )!,
    );
  }

  @override
  TrackTags createAlias(String alias) {
    return TrackTags(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(track_id, tag_id)',
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(tag_id)REFERENCES tags(tag_id)ON DELETE CASCADE',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackTag extends DataClass implements Insertable<TrackTag> {
  final String trackId;
  final String tagId;
  final int assignedAt;
  const TrackTag({
    required this.trackId,
    required this.tagId,
    required this.assignedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['tag_id'] = Variable<String>(tagId);
    map['assigned_at'] = Variable<int>(assignedAt);
    return map;
  }

  TrackTagsCompanion toCompanion(bool nullToAbsent) {
    return TrackTagsCompanion(
      trackId: Value(trackId),
      tagId: Value(tagId),
      assignedAt: Value(assignedAt),
    );
  }

  factory TrackTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackTag(
      trackId: serializer.fromJson<String>(json['track_id']),
      tagId: serializer.fromJson<String>(json['tag_id']),
      assignedAt: serializer.fromJson<int>(json['assigned_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'tag_id': serializer.toJson<String>(tagId),
      'assigned_at': serializer.toJson<int>(assignedAt),
    };
  }

  TrackTag copyWith({String? trackId, String? tagId, int? assignedAt}) =>
      TrackTag(
        trackId: trackId ?? this.trackId,
        tagId: tagId ?? this.tagId,
        assignedAt: assignedAt ?? this.assignedAt,
      );
  TrackTag copyWithCompanion(TrackTagsCompanion data) {
    return TrackTag(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      assignedAt: data.assignedAt.present
          ? data.assignedAt.value
          : this.assignedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackTag(')
          ..write('trackId: $trackId, ')
          ..write('tagId: $tagId, ')
          ..write('assignedAt: $assignedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, tagId, assignedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackTag &&
          other.trackId == this.trackId &&
          other.tagId == this.tagId &&
          other.assignedAt == this.assignedAt);
}

class TrackTagsCompanion extends UpdateCompanion<TrackTag> {
  final Value<String> trackId;
  final Value<String> tagId;
  final Value<int> assignedAt;
  final Value<int> rowid;
  const TrackTagsCompanion({
    this.trackId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.assignedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackTagsCompanion.insert({
    required String trackId,
    required String tagId,
    required int assignedAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       tagId = Value(tagId),
       assignedAt = Value(assignedAt);
  static Insertable<TrackTag> custom({
    Expression<String>? trackId,
    Expression<String>? tagId,
    Expression<int>? assignedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (tagId != null) 'tag_id': tagId,
      if (assignedAt != null) 'assigned_at': assignedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackTagsCompanion copyWith({
    Value<String>? trackId,
    Value<String>? tagId,
    Value<int>? assignedAt,
    Value<int>? rowid,
  }) {
    return TrackTagsCompanion(
      trackId: trackId ?? this.trackId,
      tagId: tagId ?? this.tagId,
      assignedAt: assignedAt ?? this.assignedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (assignedAt.present) {
      map['assigned_at'] = Variable<int>(assignedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackTagsCompanion(')
          ..write('trackId: $trackId, ')
          ..write('tagId: $tagId, ')
          ..write('assignedAt: $assignedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrackSegmentPreferences extends Table
    with TableInfo<TrackSegmentPreferences, TrackSegmentPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackSegmentPreferences(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _segmentIdMeta = const VerificationMeta(
    'segmentId',
  );
  late final GeneratedColumn<String> segmentId = GeneratedColumn<String>(
    'segment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _selectedAtMeta = const VerificationMeta(
    'selectedAt',
  );
  late final GeneratedColumn<int> selectedAt = GeneratedColumn<int>(
    'selected_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [trackId, segmentId, selectedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_segment_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackSegmentPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('segment_id')) {
      context.handle(
        _segmentIdMeta,
        segmentId.isAcceptableOrUnknown(data['segment_id']!, _segmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_segmentIdMeta);
    }
    if (data.containsKey('selected_at')) {
      context.handle(
        _selectedAtMeta,
        selectedAt.isAcceptableOrUnknown(data['selected_at']!, _selectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_selectedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  TrackSegmentPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackSegmentPreference(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      segmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}segment_id'],
      )!,
      selectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selected_at'],
      )!,
    );
  }

  @override
  TrackSegmentPreferences createAlias(String alias) {
    return TrackSegmentPreferences(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(segment_id, track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackSegmentPreference extends DataClass
    implements Insertable<TrackSegmentPreference> {
  final String trackId;
  final String segmentId;
  final int selectedAt;
  const TrackSegmentPreference({
    required this.trackId,
    required this.segmentId,
    required this.selectedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['segment_id'] = Variable<String>(segmentId);
    map['selected_at'] = Variable<int>(selectedAt);
    return map;
  }

  TrackSegmentPreferencesCompanion toCompanion(bool nullToAbsent) {
    return TrackSegmentPreferencesCompanion(
      trackId: Value(trackId),
      segmentId: Value(segmentId),
      selectedAt: Value(selectedAt),
    );
  }

  factory TrackSegmentPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackSegmentPreference(
      trackId: serializer.fromJson<String>(json['track_id']),
      segmentId: serializer.fromJson<String>(json['segment_id']),
      selectedAt: serializer.fromJson<int>(json['selected_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'segment_id': serializer.toJson<String>(segmentId),
      'selected_at': serializer.toJson<int>(selectedAt),
    };
  }

  TrackSegmentPreference copyWith({
    String? trackId,
    String? segmentId,
    int? selectedAt,
  }) => TrackSegmentPreference(
    trackId: trackId ?? this.trackId,
    segmentId: segmentId ?? this.segmentId,
    selectedAt: selectedAt ?? this.selectedAt,
  );
  TrackSegmentPreference copyWithCompanion(
    TrackSegmentPreferencesCompanion data,
  ) {
    return TrackSegmentPreference(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      segmentId: data.segmentId.present ? data.segmentId.value : this.segmentId,
      selectedAt: data.selectedAt.present
          ? data.selectedAt.value
          : this.selectedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackSegmentPreference(')
          ..write('trackId: $trackId, ')
          ..write('segmentId: $segmentId, ')
          ..write('selectedAt: $selectedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, segmentId, selectedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackSegmentPreference &&
          other.trackId == this.trackId &&
          other.segmentId == this.segmentId &&
          other.selectedAt == this.selectedAt);
}

class TrackSegmentPreferencesCompanion
    extends UpdateCompanion<TrackSegmentPreference> {
  final Value<String> trackId;
  final Value<String> segmentId;
  final Value<int> selectedAt;
  final Value<int> rowid;
  const TrackSegmentPreferencesCompanion({
    this.trackId = const Value.absent(),
    this.segmentId = const Value.absent(),
    this.selectedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackSegmentPreferencesCompanion.insert({
    required String trackId,
    required String segmentId,
    required int selectedAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       segmentId = Value(segmentId),
       selectedAt = Value(selectedAt);
  static Insertable<TrackSegmentPreference> custom({
    Expression<String>? trackId,
    Expression<String>? segmentId,
    Expression<int>? selectedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (segmentId != null) 'segment_id': segmentId,
      if (selectedAt != null) 'selected_at': selectedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackSegmentPreferencesCompanion copyWith({
    Value<String>? trackId,
    Value<String>? segmentId,
    Value<int>? selectedAt,
    Value<int>? rowid,
  }) {
    return TrackSegmentPreferencesCompanion(
      trackId: trackId ?? this.trackId,
      segmentId: segmentId ?? this.segmentId,
      selectedAt: selectedAt ?? this.selectedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (segmentId.present) {
      map['segment_id'] = Variable<String>(segmentId.value);
    }
    if (selectedAt.present) {
      map['selected_at'] = Variable<int>(selectedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackSegmentPreferencesCompanion(')
          ..write('trackId: $trackId, ')
          ..write('segmentId: $segmentId, ')
          ..write('selectedAt: $selectedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AudioFileUsageStats extends Table
    with TableInfo<AudioFileUsageStats, AudioFileUsageStat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AudioFileUsageStats(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _audioFileIdMeta = const VerificationMeta(
    'audioFileId',
  );
  late final GeneratedColumn<String> audioFileId = GeneratedColumn<String>(
    'audio_file_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _playCountMeta = const VerificationMeta(
    'playCount',
  );
  late final GeneratedColumn<int> playCount = GeneratedColumn<int>(
    'play_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (play_count >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _totalPlayedMsMeta = const VerificationMeta(
    'totalPlayedMs',
  );
  late final GeneratedColumn<int> totalPlayedMs = GeneratedColumn<int>(
    'total_played_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (total_played_ms >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  late final GeneratedColumn<int> lastUsedAt = GeneratedColumn<int>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    audioFileId,
    playCount,
    totalPlayedMs,
    lastUsedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_file_usage_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioFileUsageStat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('audio_file_id')) {
      context.handle(
        _audioFileIdMeta,
        audioFileId.isAcceptableOrUnknown(
          data['audio_file_id']!,
          _audioFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_audioFileIdMeta);
    }
    if (data.containsKey('play_count')) {
      context.handle(
        _playCountMeta,
        playCount.isAcceptableOrUnknown(data['play_count']!, _playCountMeta),
      );
    }
    if (data.containsKey('total_played_ms')) {
      context.handle(
        _totalPlayedMsMeta,
        totalPlayedMs.isAcceptableOrUnknown(
          data['total_played_ms']!,
          _totalPlayedMsMeta,
        ),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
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
  Set<GeneratedColumn> get $primaryKey => {audioFileId};
  @override
  AudioFileUsageStat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioFileUsageStat(
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
      playCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}play_count'],
      )!,
      totalPlayedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_played_ms'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_used_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  AudioFileUsageStats createAlias(String alias) {
    return AudioFileUsageStats(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(audio_file_id)REFERENCES audio_files(audio_file_id)ON DELETE CASCADE',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AudioFileUsageStat extends DataClass
    implements Insertable<AudioFileUsageStat> {
  final String audioFileId;
  final int playCount;
  final int totalPlayedMs;
  final int? lastUsedAt;
  final int updatedAt;
  const AudioFileUsageStat({
    required this.audioFileId,
    required this.playCount,
    required this.totalPlayedMs,
    this.lastUsedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['audio_file_id'] = Variable<String>(audioFileId);
    map['play_count'] = Variable<int>(playCount);
    map['total_played_ms'] = Variable<int>(totalPlayedMs);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<int>(lastUsedAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AudioFileUsageStatsCompanion toCompanion(bool nullToAbsent) {
    return AudioFileUsageStatsCompanion(
      audioFileId: Value(audioFileId),
      playCount: Value(playCount),
      totalPlayedMs: Value(totalPlayedMs),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AudioFileUsageStat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioFileUsageStat(
      audioFileId: serializer.fromJson<String>(json['audio_file_id']),
      playCount: serializer.fromJson<int>(json['play_count']),
      totalPlayedMs: serializer.fromJson<int>(json['total_played_ms']),
      lastUsedAt: serializer.fromJson<int?>(json['last_used_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'audio_file_id': serializer.toJson<String>(audioFileId),
      'play_count': serializer.toJson<int>(playCount),
      'total_played_ms': serializer.toJson<int>(totalPlayedMs),
      'last_used_at': serializer.toJson<int?>(lastUsedAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  AudioFileUsageStat copyWith({
    String? audioFileId,
    int? playCount,
    int? totalPlayedMs,
    Value<int?> lastUsedAt = const Value.absent(),
    int? updatedAt,
  }) => AudioFileUsageStat(
    audioFileId: audioFileId ?? this.audioFileId,
    playCount: playCount ?? this.playCount,
    totalPlayedMs: totalPlayedMs ?? this.totalPlayedMs,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AudioFileUsageStat copyWithCompanion(AudioFileUsageStatsCompanion data) {
    return AudioFileUsageStat(
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
      playCount: data.playCount.present ? data.playCount.value : this.playCount,
      totalPlayedMs: data.totalPlayedMs.present
          ? data.totalPlayedMs.value
          : this.totalPlayedMs,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioFileUsageStat(')
          ..write('audioFileId: $audioFileId, ')
          ..write('playCount: $playCount, ')
          ..write('totalPlayedMs: $totalPlayedMs, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(audioFileId, playCount, totalPlayedMs, lastUsedAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioFileUsageStat &&
          other.audioFileId == this.audioFileId &&
          other.playCount == this.playCount &&
          other.totalPlayedMs == this.totalPlayedMs &&
          other.lastUsedAt == this.lastUsedAt &&
          other.updatedAt == this.updatedAt);
}

class AudioFileUsageStatsCompanion extends UpdateCompanion<AudioFileUsageStat> {
  final Value<String> audioFileId;
  final Value<int> playCount;
  final Value<int> totalPlayedMs;
  final Value<int?> lastUsedAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AudioFileUsageStatsCompanion({
    this.audioFileId = const Value.absent(),
    this.playCount = const Value.absent(),
    this.totalPlayedMs = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioFileUsageStatsCompanion.insert({
    required String audioFileId,
    this.playCount = const Value.absent(),
    this.totalPlayedMs = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : audioFileId = Value(audioFileId),
       updatedAt = Value(updatedAt);
  static Insertable<AudioFileUsageStat> custom({
    Expression<String>? audioFileId,
    Expression<int>? playCount,
    Expression<int>? totalPlayedMs,
    Expression<int>? lastUsedAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (playCount != null) 'play_count': playCount,
      if (totalPlayedMs != null) 'total_played_ms': totalPlayedMs,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioFileUsageStatsCompanion copyWith({
    Value<String>? audioFileId,
    Value<int>? playCount,
    Value<int>? totalPlayedMs,
    Value<int?>? lastUsedAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AudioFileUsageStatsCompanion(
      audioFileId: audioFileId ?? this.audioFileId,
      playCount: playCount ?? this.playCount,
      totalPlayedMs: totalPlayedMs ?? this.totalPlayedMs,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
    }
    if (playCount.present) {
      map['play_count'] = Variable<int>(playCount.value);
    }
    if (totalPlayedMs.present) {
      map['total_played_ms'] = Variable<int>(totalPlayedMs.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<int>(lastUsedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioFileUsageStatsCompanion(')
          ..write('audioFileId: $audioFileId, ')
          ..write('playCount: $playCount, ')
          ..write('totalPlayedMs: $totalPlayedMs, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Settings extends Table with TableInfo<Settings, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Settings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Settings createAlias(String alias) {
    return Settings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String valueJson;
  final int updatedAt;
  const Setting({
    required this.key,
    required this.valueJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      valueJson: Value(valueJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['value_json']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value_json': serializer.toJson<String>(valueJson),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  Setting copyWith({String? key, String? valueJson, int? updatedAt}) => Setting(
    key: key ?? this.key,
    valueJson: valueJson ?? this.valueJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.key == this.key &&
          other.valueJson == this.valueJson &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String valueJson,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson),
       updatedAt = Value(updatedAt);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PlaybackState extends Table
    with TableInfo<PlaybackState, PlaybackStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PlaybackState(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stateIdMeta = const VerificationMeta(
    'stateId',
  );
  late final GeneratedColumn<int> stateId = GeneratedColumn<int>(
    'state_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (state_id = 1)',
  );
  static const VerificationMeta _currentTrackIdMeta = const VerificationMeta(
    'currentTrackId',
  );
  late final GeneratedColumn<String> currentTrackId = GeneratedColumn<String>(
    'current_track_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _currentSegmentIdMeta = const VerificationMeta(
    'currentSegmentId',
  );
  late final GeneratedColumn<String> currentSegmentId = GeneratedColumn<String>(
    'current_segment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _positionMsMeta = const VerificationMeta(
    'positionMs',
  );
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>(
    'position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (position_ms >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  late final GeneratedColumn<double> volume = GeneratedColumn<double>(
    'volume',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 1.0 CHECK (volume >= 0.0 AND volume <= 1.0)',
    defaultValue: const CustomExpression('1.0'),
  );
  static const VerificationMeta _repeatModeMeta = const VerificationMeta(
    'repeatMode',
  );
  late final GeneratedColumn<String> repeatMode = GeneratedColumn<String>(
    'repeat_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'off\' CHECK (repeat_mode IN (\'off\', \'one\', \'all\'))',
    defaultValue: const CustomExpression('\'off\''),
  );
  static const VerificationMeta _shuffleEnabledMeta = const VerificationMeta(
    'shuffleEnabled',
  );
  late final GeneratedColumn<int> shuffleEnabled = GeneratedColumn<int>(
    'shuffle_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (shuffle_enabled IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _wasPlayingMeta = const VerificationMeta(
    'wasPlaying',
  );
  late final GeneratedColumn<int> wasPlaying = GeneratedColumn<int>(
    'was_playing',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (was_playing IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    stateId,
    currentTrackId,
    currentSegmentId,
    positionMs,
    volume,
    repeatMode,
    shuffleEnabled,
    wasPlaying,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playback_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaybackStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('state_id')) {
      context.handle(
        _stateIdMeta,
        stateId.isAcceptableOrUnknown(data['state_id']!, _stateIdMeta),
      );
    }
    if (data.containsKey('current_track_id')) {
      context.handle(
        _currentTrackIdMeta,
        currentTrackId.isAcceptableOrUnknown(
          data['current_track_id']!,
          _currentTrackIdMeta,
        ),
      );
    }
    if (data.containsKey('current_segment_id')) {
      context.handle(
        _currentSegmentIdMeta,
        currentSegmentId.isAcceptableOrUnknown(
          data['current_segment_id']!,
          _currentSegmentIdMeta,
        ),
      );
    }
    if (data.containsKey('position_ms')) {
      context.handle(
        _positionMsMeta,
        positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta),
      );
    }
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    }
    if (data.containsKey('repeat_mode')) {
      context.handle(
        _repeatModeMeta,
        repeatMode.isAcceptableOrUnknown(data['repeat_mode']!, _repeatModeMeta),
      );
    }
    if (data.containsKey('shuffle_enabled')) {
      context.handle(
        _shuffleEnabledMeta,
        shuffleEnabled.isAcceptableOrUnknown(
          data['shuffle_enabled']!,
          _shuffleEnabledMeta,
        ),
      );
    }
    if (data.containsKey('was_playing')) {
      context.handle(
        _wasPlayingMeta,
        wasPlaying.isAcceptableOrUnknown(data['was_playing']!, _wasPlayingMeta),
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
  Set<GeneratedColumn> get $primaryKey => {stateId};
  @override
  PlaybackStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaybackStateData(
      stateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}state_id'],
      )!,
      currentTrackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_track_id'],
      ),
      currentSegmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_segment_id'],
      ),
      positionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_ms'],
      )!,
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume'],
      )!,
      repeatMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_mode'],
      )!,
      shuffleEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shuffle_enabled'],
      )!,
      wasPlaying: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}was_playing'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  PlaybackState createAlias(String alias) {
    return PlaybackState(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(current_segment_id IS NULL OR current_track_id IS NOT NULL)',
    'FOREIGN KEY(current_track_id)REFERENCES tracks(track_id)ON DELETE SET NULL',
    'FOREIGN KEY(current_segment_id, current_track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PlaybackStateData extends DataClass
    implements Insertable<PlaybackStateData> {
  final int stateId;
  final String? currentTrackId;
  final String? currentSegmentId;
  final int positionMs;
  final double volume;
  final String repeatMode;
  final int shuffleEnabled;
  final int wasPlaying;
  final int updatedAt;
  const PlaybackStateData({
    required this.stateId,
    this.currentTrackId,
    this.currentSegmentId,
    required this.positionMs,
    required this.volume,
    required this.repeatMode,
    required this.shuffleEnabled,
    required this.wasPlaying,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['state_id'] = Variable<int>(stateId);
    if (!nullToAbsent || currentTrackId != null) {
      map['current_track_id'] = Variable<String>(currentTrackId);
    }
    if (!nullToAbsent || currentSegmentId != null) {
      map['current_segment_id'] = Variable<String>(currentSegmentId);
    }
    map['position_ms'] = Variable<int>(positionMs);
    map['volume'] = Variable<double>(volume);
    map['repeat_mode'] = Variable<String>(repeatMode);
    map['shuffle_enabled'] = Variable<int>(shuffleEnabled);
    map['was_playing'] = Variable<int>(wasPlaying);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PlaybackStateCompanion toCompanion(bool nullToAbsent) {
    return PlaybackStateCompanion(
      stateId: Value(stateId),
      currentTrackId: currentTrackId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentTrackId),
      currentSegmentId: currentSegmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentSegmentId),
      positionMs: Value(positionMs),
      volume: Value(volume),
      repeatMode: Value(repeatMode),
      shuffleEnabled: Value(shuffleEnabled),
      wasPlaying: Value(wasPlaying),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlaybackStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaybackStateData(
      stateId: serializer.fromJson<int>(json['state_id']),
      currentTrackId: serializer.fromJson<String?>(json['current_track_id']),
      currentSegmentId: serializer.fromJson<String?>(
        json['current_segment_id'],
      ),
      positionMs: serializer.fromJson<int>(json['position_ms']),
      volume: serializer.fromJson<double>(json['volume']),
      repeatMode: serializer.fromJson<String>(json['repeat_mode']),
      shuffleEnabled: serializer.fromJson<int>(json['shuffle_enabled']),
      wasPlaying: serializer.fromJson<int>(json['was_playing']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'state_id': serializer.toJson<int>(stateId),
      'current_track_id': serializer.toJson<String?>(currentTrackId),
      'current_segment_id': serializer.toJson<String?>(currentSegmentId),
      'position_ms': serializer.toJson<int>(positionMs),
      'volume': serializer.toJson<double>(volume),
      'repeat_mode': serializer.toJson<String>(repeatMode),
      'shuffle_enabled': serializer.toJson<int>(shuffleEnabled),
      'was_playing': serializer.toJson<int>(wasPlaying),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  PlaybackStateData copyWith({
    int? stateId,
    Value<String?> currentTrackId = const Value.absent(),
    Value<String?> currentSegmentId = const Value.absent(),
    int? positionMs,
    double? volume,
    String? repeatMode,
    int? shuffleEnabled,
    int? wasPlaying,
    int? updatedAt,
  }) => PlaybackStateData(
    stateId: stateId ?? this.stateId,
    currentTrackId: currentTrackId.present
        ? currentTrackId.value
        : this.currentTrackId,
    currentSegmentId: currentSegmentId.present
        ? currentSegmentId.value
        : this.currentSegmentId,
    positionMs: positionMs ?? this.positionMs,
    volume: volume ?? this.volume,
    repeatMode: repeatMode ?? this.repeatMode,
    shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
    wasPlaying: wasPlaying ?? this.wasPlaying,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlaybackStateData copyWithCompanion(PlaybackStateCompanion data) {
    return PlaybackStateData(
      stateId: data.stateId.present ? data.stateId.value : this.stateId,
      currentTrackId: data.currentTrackId.present
          ? data.currentTrackId.value
          : this.currentTrackId,
      currentSegmentId: data.currentSegmentId.present
          ? data.currentSegmentId.value
          : this.currentSegmentId,
      positionMs: data.positionMs.present
          ? data.positionMs.value
          : this.positionMs,
      volume: data.volume.present ? data.volume.value : this.volume,
      repeatMode: data.repeatMode.present
          ? data.repeatMode.value
          : this.repeatMode,
      shuffleEnabled: data.shuffleEnabled.present
          ? data.shuffleEnabled.value
          : this.shuffleEnabled,
      wasPlaying: data.wasPlaying.present
          ? data.wasPlaying.value
          : this.wasPlaying,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackStateData(')
          ..write('stateId: $stateId, ')
          ..write('currentTrackId: $currentTrackId, ')
          ..write('currentSegmentId: $currentSegmentId, ')
          ..write('positionMs: $positionMs, ')
          ..write('volume: $volume, ')
          ..write('repeatMode: $repeatMode, ')
          ..write('shuffleEnabled: $shuffleEnabled, ')
          ..write('wasPlaying: $wasPlaying, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    stateId,
    currentTrackId,
    currentSegmentId,
    positionMs,
    volume,
    repeatMode,
    shuffleEnabled,
    wasPlaying,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackStateData &&
          other.stateId == this.stateId &&
          other.currentTrackId == this.currentTrackId &&
          other.currentSegmentId == this.currentSegmentId &&
          other.positionMs == this.positionMs &&
          other.volume == this.volume &&
          other.repeatMode == this.repeatMode &&
          other.shuffleEnabled == this.shuffleEnabled &&
          other.wasPlaying == this.wasPlaying &&
          other.updatedAt == this.updatedAt);
}

class PlaybackStateCompanion extends UpdateCompanion<PlaybackStateData> {
  final Value<int> stateId;
  final Value<String?> currentTrackId;
  final Value<String?> currentSegmentId;
  final Value<int> positionMs;
  final Value<double> volume;
  final Value<String> repeatMode;
  final Value<int> shuffleEnabled;
  final Value<int> wasPlaying;
  final Value<int> updatedAt;
  const PlaybackStateCompanion({
    this.stateId = const Value.absent(),
    this.currentTrackId = const Value.absent(),
    this.currentSegmentId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.volume = const Value.absent(),
    this.repeatMode = const Value.absent(),
    this.shuffleEnabled = const Value.absent(),
    this.wasPlaying = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PlaybackStateCompanion.insert({
    this.stateId = const Value.absent(),
    this.currentTrackId = const Value.absent(),
    this.currentSegmentId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.volume = const Value.absent(),
    this.repeatMode = const Value.absent(),
    this.shuffleEnabled = const Value.absent(),
    this.wasPlaying = const Value.absent(),
    required int updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<PlaybackStateData> custom({
    Expression<int>? stateId,
    Expression<String>? currentTrackId,
    Expression<String>? currentSegmentId,
    Expression<int>? positionMs,
    Expression<double>? volume,
    Expression<String>? repeatMode,
    Expression<int>? shuffleEnabled,
    Expression<int>? wasPlaying,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (stateId != null) 'state_id': stateId,
      if (currentTrackId != null) 'current_track_id': currentTrackId,
      if (currentSegmentId != null) 'current_segment_id': currentSegmentId,
      if (positionMs != null) 'position_ms': positionMs,
      if (volume != null) 'volume': volume,
      if (repeatMode != null) 'repeat_mode': repeatMode,
      if (shuffleEnabled != null) 'shuffle_enabled': shuffleEnabled,
      if (wasPlaying != null) 'was_playing': wasPlaying,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PlaybackStateCompanion copyWith({
    Value<int>? stateId,
    Value<String?>? currentTrackId,
    Value<String?>? currentSegmentId,
    Value<int>? positionMs,
    Value<double>? volume,
    Value<String>? repeatMode,
    Value<int>? shuffleEnabled,
    Value<int>? wasPlaying,
    Value<int>? updatedAt,
  }) {
    return PlaybackStateCompanion(
      stateId: stateId ?? this.stateId,
      currentTrackId: currentTrackId ?? this.currentTrackId,
      currentSegmentId: currentSegmentId ?? this.currentSegmentId,
      positionMs: positionMs ?? this.positionMs,
      volume: volume ?? this.volume,
      repeatMode: repeatMode ?? this.repeatMode,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      wasPlaying: wasPlaying ?? this.wasPlaying,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stateId.present) {
      map['state_id'] = Variable<int>(stateId.value);
    }
    if (currentTrackId.present) {
      map['current_track_id'] = Variable<String>(currentTrackId.value);
    }
    if (currentSegmentId.present) {
      map['current_segment_id'] = Variable<String>(currentSegmentId.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (volume.present) {
      map['volume'] = Variable<double>(volume.value);
    }
    if (repeatMode.present) {
      map['repeat_mode'] = Variable<String>(repeatMode.value);
    }
    if (shuffleEnabled.present) {
      map['shuffle_enabled'] = Variable<int>(shuffleEnabled.value);
    }
    if (wasPlaying.present) {
      map['was_playing'] = Variable<int>(wasPlaying.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackStateCompanion(')
          ..write('stateId: $stateId, ')
          ..write('currentTrackId: $currentTrackId, ')
          ..write('currentSegmentId: $currentSegmentId, ')
          ..write('positionMs: $positionMs, ')
          ..write('volume: $volume, ')
          ..write('repeatMode: $repeatMode, ')
          ..write('shuffleEnabled: $shuffleEnabled, ')
          ..write('wasPlaying: $wasPlaying, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class PlaybackQueueItems extends Table
    with TableInfo<PlaybackQueueItems, PlaybackQueueItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PlaybackQueueItems(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _queueItemIdMeta = const VerificationMeta(
    'queueItemId',
  );
  late final GeneratedColumn<String> queueItemId = GeneratedColumn<String>(
    'queue_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _preferredSegmentIdMeta =
      const VerificationMeta('preferredSegmentId');
  late final GeneratedColumn<String> preferredSegmentId =
      GeneratedColumn<String>(
        'preferred_segment_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (position >= 0)',
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    queueItemId,
    trackId,
    preferredSegmentId,
    position,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playback_queue_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaybackQueueItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('queue_item_id')) {
      context.handle(
        _queueItemIdMeta,
        queueItemId.isAcceptableOrUnknown(
          data['queue_item_id']!,
          _queueItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_queueItemIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('preferred_segment_id')) {
      context.handle(
        _preferredSegmentIdMeta,
        preferredSegmentId.isAcceptableOrUnknown(
          data['preferred_segment_id']!,
          _preferredSegmentIdMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {queueItemId};
  @override
  PlaybackQueueItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaybackQueueItem(
      queueItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}queue_item_id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      preferredSegmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_segment_id'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  PlaybackQueueItems createAlias(String alias) {
    return PlaybackQueueItems(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(preferred_segment_id, track_id)REFERENCES track_audio_file_segments(segment_id, track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PlaybackQueueItem extends DataClass
    implements Insertable<PlaybackQueueItem> {
  final String queueItemId;
  final String trackId;
  final String? preferredSegmentId;
  final int position;
  final int addedAt;
  const PlaybackQueueItem({
    required this.queueItemId,
    required this.trackId,
    this.preferredSegmentId,
    required this.position,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['queue_item_id'] = Variable<String>(queueItemId);
    map['track_id'] = Variable<String>(trackId);
    if (!nullToAbsent || preferredSegmentId != null) {
      map['preferred_segment_id'] = Variable<String>(preferredSegmentId);
    }
    map['position'] = Variable<int>(position);
    map['added_at'] = Variable<int>(addedAt);
    return map;
  }

  PlaybackQueueItemsCompanion toCompanion(bool nullToAbsent) {
    return PlaybackQueueItemsCompanion(
      queueItemId: Value(queueItemId),
      trackId: Value(trackId),
      preferredSegmentId: preferredSegmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredSegmentId),
      position: Value(position),
      addedAt: Value(addedAt),
    );
  }

  factory PlaybackQueueItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaybackQueueItem(
      queueItemId: serializer.fromJson<String>(json['queue_item_id']),
      trackId: serializer.fromJson<String>(json['track_id']),
      preferredSegmentId: serializer.fromJson<String?>(
        json['preferred_segment_id'],
      ),
      position: serializer.fromJson<int>(json['position']),
      addedAt: serializer.fromJson<int>(json['added_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'queue_item_id': serializer.toJson<String>(queueItemId),
      'track_id': serializer.toJson<String>(trackId),
      'preferred_segment_id': serializer.toJson<String?>(preferredSegmentId),
      'position': serializer.toJson<int>(position),
      'added_at': serializer.toJson<int>(addedAt),
    };
  }

  PlaybackQueueItem copyWith({
    String? queueItemId,
    String? trackId,
    Value<String?> preferredSegmentId = const Value.absent(),
    int? position,
    int? addedAt,
  }) => PlaybackQueueItem(
    queueItemId: queueItemId ?? this.queueItemId,
    trackId: trackId ?? this.trackId,
    preferredSegmentId: preferredSegmentId.present
        ? preferredSegmentId.value
        : this.preferredSegmentId,
    position: position ?? this.position,
    addedAt: addedAt ?? this.addedAt,
  );
  PlaybackQueueItem copyWithCompanion(PlaybackQueueItemsCompanion data) {
    return PlaybackQueueItem(
      queueItemId: data.queueItemId.present
          ? data.queueItemId.value
          : this.queueItemId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      preferredSegmentId: data.preferredSegmentId.present
          ? data.preferredSegmentId.value
          : this.preferredSegmentId,
      position: data.position.present ? data.position.value : this.position,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackQueueItem(')
          ..write('queueItemId: $queueItemId, ')
          ..write('trackId: $trackId, ')
          ..write('preferredSegmentId: $preferredSegmentId, ')
          ..write('position: $position, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(queueItemId, trackId, preferredSegmentId, position, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackQueueItem &&
          other.queueItemId == this.queueItemId &&
          other.trackId == this.trackId &&
          other.preferredSegmentId == this.preferredSegmentId &&
          other.position == this.position &&
          other.addedAt == this.addedAt);
}

class PlaybackQueueItemsCompanion extends UpdateCompanion<PlaybackQueueItem> {
  final Value<String> queueItemId;
  final Value<String> trackId;
  final Value<String?> preferredSegmentId;
  final Value<int> position;
  final Value<int> addedAt;
  final Value<int> rowid;
  const PlaybackQueueItemsCompanion({
    this.queueItemId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.preferredSegmentId = const Value.absent(),
    this.position = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaybackQueueItemsCompanion.insert({
    required String queueItemId,
    required String trackId,
    this.preferredSegmentId = const Value.absent(),
    required int position,
    required int addedAt,
    this.rowid = const Value.absent(),
  }) : queueItemId = Value(queueItemId),
       trackId = Value(trackId),
       position = Value(position),
       addedAt = Value(addedAt);
  static Insertable<PlaybackQueueItem> custom({
    Expression<String>? queueItemId,
    Expression<String>? trackId,
    Expression<String>? preferredSegmentId,
    Expression<int>? position,
    Expression<int>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (queueItemId != null) 'queue_item_id': queueItemId,
      if (trackId != null) 'track_id': trackId,
      if (preferredSegmentId != null)
        'preferred_segment_id': preferredSegmentId,
      if (position != null) 'position': position,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaybackQueueItemsCompanion copyWith({
    Value<String>? queueItemId,
    Value<String>? trackId,
    Value<String?>? preferredSegmentId,
    Value<int>? position,
    Value<int>? addedAt,
    Value<int>? rowid,
  }) {
    return PlaybackQueueItemsCompanion(
      queueItemId: queueItemId ?? this.queueItemId,
      trackId: trackId ?? this.trackId,
      preferredSegmentId: preferredSegmentId ?? this.preferredSegmentId,
      position: position ?? this.position,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (queueItemId.present) {
      map['queue_item_id'] = Variable<String>(queueItemId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (preferredSegmentId.present) {
      map['preferred_segment_id'] = Variable<String>(preferredSegmentId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackQueueItemsCompanion(')
          ..write('queueItemId: $queueItemId, ')
          ..write('trackId: $trackId, ')
          ..write('preferredSegmentId: $preferredSegmentId, ')
          ..write('position: $position, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrackRedirects extends Table
    with TableInfo<TrackRedirects, TrackRedirect> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackRedirects(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _oldTrackIdMeta = const VerificationMeta(
    'oldTrackId',
  );
  late final GeneratedColumn<String> oldTrackId = GeneratedColumn<String>(
    'old_track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _canonicalTrackIdMeta = const VerificationMeta(
    'canonicalTrackId',
  );
  late final GeneratedColumn<String> canonicalTrackId = GeneratedColumn<String>(
    'canonical_track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _mergedAtMeta = const VerificationMeta(
    'mergedAt',
  );
  late final GeneratedColumn<int> mergedAt = GeneratedColumn<int>(
    'merged_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    oldTrackId,
    canonicalTrackId,
    mergedAt,
    reason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_redirects';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackRedirect> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('old_track_id')) {
      context.handle(
        _oldTrackIdMeta,
        oldTrackId.isAcceptableOrUnknown(
          data['old_track_id']!,
          _oldTrackIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_oldTrackIdMeta);
    }
    if (data.containsKey('canonical_track_id')) {
      context.handle(
        _canonicalTrackIdMeta,
        canonicalTrackId.isAcceptableOrUnknown(
          data['canonical_track_id']!,
          _canonicalTrackIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalTrackIdMeta);
    }
    if (data.containsKey('merged_at')) {
      context.handle(
        _mergedAtMeta,
        mergedAt.isAcceptableOrUnknown(data['merged_at']!, _mergedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_mergedAtMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {oldTrackId};
  @override
  TrackRedirect map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackRedirect(
      oldTrackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}old_track_id'],
      )!,
      canonicalTrackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_track_id'],
      )!,
      mergedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}merged_at'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
    );
  }

  @override
  TrackRedirects createAlias(String alias) {
    return TrackRedirects(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK(old_track_id <> canonical_track_id)',
    'FOREIGN KEY(old_track_id)REFERENCES tracks(track_id)ON DELETE RESTRICT',
    'FOREIGN KEY(canonical_track_id)REFERENCES tracks(track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackRedirect extends DataClass implements Insertable<TrackRedirect> {
  final String oldTrackId;
  final String canonicalTrackId;
  final int mergedAt;
  final String? reason;
  const TrackRedirect({
    required this.oldTrackId,
    required this.canonicalTrackId,
    required this.mergedAt,
    this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['old_track_id'] = Variable<String>(oldTrackId);
    map['canonical_track_id'] = Variable<String>(canonicalTrackId);
    map['merged_at'] = Variable<int>(mergedAt);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    return map;
  }

  TrackRedirectsCompanion toCompanion(bool nullToAbsent) {
    return TrackRedirectsCompanion(
      oldTrackId: Value(oldTrackId),
      canonicalTrackId: Value(canonicalTrackId),
      mergedAt: Value(mergedAt),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
    );
  }

  factory TrackRedirect.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackRedirect(
      oldTrackId: serializer.fromJson<String>(json['old_track_id']),
      canonicalTrackId: serializer.fromJson<String>(json['canonical_track_id']),
      mergedAt: serializer.fromJson<int>(json['merged_at']),
      reason: serializer.fromJson<String?>(json['reason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'old_track_id': serializer.toJson<String>(oldTrackId),
      'canonical_track_id': serializer.toJson<String>(canonicalTrackId),
      'merged_at': serializer.toJson<int>(mergedAt),
      'reason': serializer.toJson<String?>(reason),
    };
  }

  TrackRedirect copyWith({
    String? oldTrackId,
    String? canonicalTrackId,
    int? mergedAt,
    Value<String?> reason = const Value.absent(),
  }) => TrackRedirect(
    oldTrackId: oldTrackId ?? this.oldTrackId,
    canonicalTrackId: canonicalTrackId ?? this.canonicalTrackId,
    mergedAt: mergedAt ?? this.mergedAt,
    reason: reason.present ? reason.value : this.reason,
  );
  TrackRedirect copyWithCompanion(TrackRedirectsCompanion data) {
    return TrackRedirect(
      oldTrackId: data.oldTrackId.present
          ? data.oldTrackId.value
          : this.oldTrackId,
      canonicalTrackId: data.canonicalTrackId.present
          ? data.canonicalTrackId.value
          : this.canonicalTrackId,
      mergedAt: data.mergedAt.present ? data.mergedAt.value : this.mergedAt,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackRedirect(')
          ..write('oldTrackId: $oldTrackId, ')
          ..write('canonicalTrackId: $canonicalTrackId, ')
          ..write('mergedAt: $mergedAt, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(oldTrackId, canonicalTrackId, mergedAt, reason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackRedirect &&
          other.oldTrackId == this.oldTrackId &&
          other.canonicalTrackId == this.canonicalTrackId &&
          other.mergedAt == this.mergedAt &&
          other.reason == this.reason);
}

class TrackRedirectsCompanion extends UpdateCompanion<TrackRedirect> {
  final Value<String> oldTrackId;
  final Value<String> canonicalTrackId;
  final Value<int> mergedAt;
  final Value<String?> reason;
  final Value<int> rowid;
  const TrackRedirectsCompanion({
    this.oldTrackId = const Value.absent(),
    this.canonicalTrackId = const Value.absent(),
    this.mergedAt = const Value.absent(),
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackRedirectsCompanion.insert({
    required String oldTrackId,
    required String canonicalTrackId,
    required int mergedAt,
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : oldTrackId = Value(oldTrackId),
       canonicalTrackId = Value(canonicalTrackId),
       mergedAt = Value(mergedAt);
  static Insertable<TrackRedirect> custom({
    Expression<String>? oldTrackId,
    Expression<String>? canonicalTrackId,
    Expression<int>? mergedAt,
    Expression<String>? reason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (oldTrackId != null) 'old_track_id': oldTrackId,
      if (canonicalTrackId != null) 'canonical_track_id': canonicalTrackId,
      if (mergedAt != null) 'merged_at': mergedAt,
      if (reason != null) 'reason': reason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackRedirectsCompanion copyWith({
    Value<String>? oldTrackId,
    Value<String>? canonicalTrackId,
    Value<int>? mergedAt,
    Value<String?>? reason,
    Value<int>? rowid,
  }) {
    return TrackRedirectsCompanion(
      oldTrackId: oldTrackId ?? this.oldTrackId,
      canonicalTrackId: canonicalTrackId ?? this.canonicalTrackId,
      mergedAt: mergedAt ?? this.mergedAt,
      reason: reason ?? this.reason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (oldTrackId.present) {
      map['old_track_id'] = Variable<String>(oldTrackId.value);
    }
    if (canonicalTrackId.present) {
      map['canonical_track_id'] = Variable<String>(canonicalTrackId.value);
    }
    if (mergedAt.present) {
      map['merged_at'] = Variable<int>(mergedAt.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackRedirectsCompanion(')
          ..write('oldTrackId: $oldTrackId, ')
          ..write('canonicalTrackId: $canonicalTrackId, ')
          ..write('mergedAt: $mergedAt, ')
          ..write('reason: $reason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SourceCueSheets extends Table
    with TableInfo<SourceCueSheets, SourceCueSheet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SourceCueSheets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _cueSheetIdMeta = const VerificationMeta(
    'cueSheetId',
  );
  late final GeneratedColumn<String> cueSheetId = GeneratedColumn<String>(
    'cue_sheet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _cueRelativePathMeta = const VerificationMeta(
    'cueRelativePath',
  );
  late final GeneratedColumn<String> cueRelativePath = GeneratedColumn<String>(
    'cue_relative_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _firstSeenAtMeta = const VerificationMeta(
    'firstSeenAt',
  );
  late final GeneratedColumn<int> firstSeenAt = GeneratedColumn<int>(
    'first_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  late final GeneratedColumn<int> lastSeenAt = GeneratedColumn<int>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lastScanIdMeta = const VerificationMeta(
    'lastScanId',
  );
  late final GeneratedColumn<String> lastScanId = GeneratedColumn<String>(
    'last_scan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _presenceStatusMeta = const VerificationMeta(
    'presenceStatus',
  );
  late final GeneratedColumn<String> presenceStatus = GeneratedColumn<String>(
    'presence_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (presence_status IN (\'present\', \'not_seen\', \'unknown\'))',
  );
  static const VerificationMeta _lastResolutionStatusMeta =
      const VerificationMeta('lastResolutionStatus');
  late final GeneratedColumn<String> lastResolutionStatus =
      GeneratedColumn<String>(
        'last_resolution_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL CHECK (last_resolution_status IN (\'eligible\', \'incomplete\', \'ambiguous\', \'conflict\', \'failed\', \'unresolved\'))',
      );
  static const VerificationMeta _lastEvaluatedRevisionIdMeta =
      const VerificationMeta('lastEvaluatedRevisionId');
  late final GeneratedColumn<String> lastEvaluatedRevisionId =
      GeneratedColumn<String>(
        'last_evaluated_revision_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _lastDiagnosticsJsonMeta =
      const VerificationMeta('lastDiagnosticsJson');
  late final GeneratedColumn<String> lastDiagnosticsJson =
      GeneratedColumn<String>(
        'last_diagnostics_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    cueSheetId,
    cueRelativePath,
    firstSeenAt,
    lastSeenAt,
    lastScanId,
    presenceStatus,
    lastResolutionStatus,
    lastEvaluatedRevisionId,
    lastDiagnosticsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_cue_sheets';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceCueSheet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('cue_sheet_id')) {
      context.handle(
        _cueSheetIdMeta,
        cueSheetId.isAcceptableOrUnknown(
          data['cue_sheet_id']!,
          _cueSheetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cueSheetIdMeta);
    }
    if (data.containsKey('cue_relative_path')) {
      context.handle(
        _cueRelativePathMeta,
        cueRelativePath.isAcceptableOrUnknown(
          data['cue_relative_path']!,
          _cueRelativePathMeta,
        ),
      );
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
        _firstSeenAtMeta,
        firstSeenAt.isAcceptableOrUnknown(
          data['first_seen_at']!,
          _firstSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstSeenAtMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    if (data.containsKey('last_scan_id')) {
      context.handle(
        _lastScanIdMeta,
        lastScanId.isAcceptableOrUnknown(
          data['last_scan_id']!,
          _lastScanIdMeta,
        ),
      );
    }
    if (data.containsKey('presence_status')) {
      context.handle(
        _presenceStatusMeta,
        presenceStatus.isAcceptableOrUnknown(
          data['presence_status']!,
          _presenceStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presenceStatusMeta);
    }
    if (data.containsKey('last_resolution_status')) {
      context.handle(
        _lastResolutionStatusMeta,
        lastResolutionStatus.isAcceptableOrUnknown(
          data['last_resolution_status']!,
          _lastResolutionStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastResolutionStatusMeta);
    }
    if (data.containsKey('last_evaluated_revision_id')) {
      context.handle(
        _lastEvaluatedRevisionIdMeta,
        lastEvaluatedRevisionId.isAcceptableOrUnknown(
          data['last_evaluated_revision_id']!,
          _lastEvaluatedRevisionIdMeta,
        ),
      );
    }
    if (data.containsKey('last_diagnostics_json')) {
      context.handle(
        _lastDiagnosticsJsonMeta,
        lastDiagnosticsJson.isAcceptableOrUnknown(
          data['last_diagnostics_json']!,
          _lastDiagnosticsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, cueSheetId};
  @override
  SourceCueSheet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceCueSheet(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      cueSheetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cue_sheet_id'],
      )!,
      cueRelativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cue_relative_path'],
      ),
      firstSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_seen_at'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen_at'],
      )!,
      lastScanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_scan_id'],
      ),
      presenceStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presence_status'],
      )!,
      lastResolutionStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_resolution_status'],
      )!,
      lastEvaluatedRevisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_evaluated_revision_id'],
      ),
      lastDiagnosticsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_diagnostics_json'],
      ),
    );
  }

  @override
  SourceCueSheets createAlias(String alias) {
    return SourceCueSheets(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(source_id, cue_sheet_id)',
    'CHECK(first_seen_at <= last_seen_at)',
    'CHECK((last_resolution_status = \'unresolved\' AND last_evaluated_revision_id IS NULL)OR(last_resolution_status <> \'unresolved\' AND last_evaluated_revision_id IS NOT NULL))',
    'FOREIGN KEY(source_id)REFERENCES music_sources(source_id)ON DELETE RESTRICT',
    'FOREIGN KEY(cue_sheet_id)REFERENCES cue_sheets(cue_sheet_id)ON DELETE RESTRICT',
    'FOREIGN KEY(last_scan_id, source_id)REFERENCES source_scan_runs(scan_id, source_id)ON DELETE RESTRICT',
    'FOREIGN KEY(cue_sheet_id, last_evaluated_revision_id)REFERENCES cue_sheet_revisions(cue_sheet_id, revision_id)ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SourceCueSheet extends DataClass implements Insertable<SourceCueSheet> {
  final String sourceId;
  final String cueSheetId;
  final String? cueRelativePath;
  final int firstSeenAt;
  final int lastSeenAt;
  final String? lastScanId;
  final String presenceStatus;
  final String lastResolutionStatus;
  final String? lastEvaluatedRevisionId;
  final String? lastDiagnosticsJson;
  const SourceCueSheet({
    required this.sourceId,
    required this.cueSheetId,
    this.cueRelativePath,
    required this.firstSeenAt,
    required this.lastSeenAt,
    this.lastScanId,
    required this.presenceStatus,
    required this.lastResolutionStatus,
    this.lastEvaluatedRevisionId,
    this.lastDiagnosticsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['cue_sheet_id'] = Variable<String>(cueSheetId);
    if (!nullToAbsent || cueRelativePath != null) {
      map['cue_relative_path'] = Variable<String>(cueRelativePath);
    }
    map['first_seen_at'] = Variable<int>(firstSeenAt);
    map['last_seen_at'] = Variable<int>(lastSeenAt);
    if (!nullToAbsent || lastScanId != null) {
      map['last_scan_id'] = Variable<String>(lastScanId);
    }
    map['presence_status'] = Variable<String>(presenceStatus);
    map['last_resolution_status'] = Variable<String>(lastResolutionStatus);
    if (!nullToAbsent || lastEvaluatedRevisionId != null) {
      map['last_evaluated_revision_id'] = Variable<String>(
        lastEvaluatedRevisionId,
      );
    }
    if (!nullToAbsent || lastDiagnosticsJson != null) {
      map['last_diagnostics_json'] = Variable<String>(lastDiagnosticsJson);
    }
    return map;
  }

  SourceCueSheetsCompanion toCompanion(bool nullToAbsent) {
    return SourceCueSheetsCompanion(
      sourceId: Value(sourceId),
      cueSheetId: Value(cueSheetId),
      cueRelativePath: cueRelativePath == null && nullToAbsent
          ? const Value.absent()
          : Value(cueRelativePath),
      firstSeenAt: Value(firstSeenAt),
      lastSeenAt: Value(lastSeenAt),
      lastScanId: lastScanId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScanId),
      presenceStatus: Value(presenceStatus),
      lastResolutionStatus: Value(lastResolutionStatus),
      lastEvaluatedRevisionId: lastEvaluatedRevisionId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastEvaluatedRevisionId),
      lastDiagnosticsJson: lastDiagnosticsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(lastDiagnosticsJson),
    );
  }

  factory SourceCueSheet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceCueSheet(
      sourceId: serializer.fromJson<String>(json['source_id']),
      cueSheetId: serializer.fromJson<String>(json['cue_sheet_id']),
      cueRelativePath: serializer.fromJson<String?>(json['cue_relative_path']),
      firstSeenAt: serializer.fromJson<int>(json['first_seen_at']),
      lastSeenAt: serializer.fromJson<int>(json['last_seen_at']),
      lastScanId: serializer.fromJson<String?>(json['last_scan_id']),
      presenceStatus: serializer.fromJson<String>(json['presence_status']),
      lastResolutionStatus: serializer.fromJson<String>(
        json['last_resolution_status'],
      ),
      lastEvaluatedRevisionId: serializer.fromJson<String?>(
        json['last_evaluated_revision_id'],
      ),
      lastDiagnosticsJson: serializer.fromJson<String?>(
        json['last_diagnostics_json'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source_id': serializer.toJson<String>(sourceId),
      'cue_sheet_id': serializer.toJson<String>(cueSheetId),
      'cue_relative_path': serializer.toJson<String?>(cueRelativePath),
      'first_seen_at': serializer.toJson<int>(firstSeenAt),
      'last_seen_at': serializer.toJson<int>(lastSeenAt),
      'last_scan_id': serializer.toJson<String?>(lastScanId),
      'presence_status': serializer.toJson<String>(presenceStatus),
      'last_resolution_status': serializer.toJson<String>(lastResolutionStatus),
      'last_evaluated_revision_id': serializer.toJson<String?>(
        lastEvaluatedRevisionId,
      ),
      'last_diagnostics_json': serializer.toJson<String?>(lastDiagnosticsJson),
    };
  }

  SourceCueSheet copyWith({
    String? sourceId,
    String? cueSheetId,
    Value<String?> cueRelativePath = const Value.absent(),
    int? firstSeenAt,
    int? lastSeenAt,
    Value<String?> lastScanId = const Value.absent(),
    String? presenceStatus,
    String? lastResolutionStatus,
    Value<String?> lastEvaluatedRevisionId = const Value.absent(),
    Value<String?> lastDiagnosticsJson = const Value.absent(),
  }) => SourceCueSheet(
    sourceId: sourceId ?? this.sourceId,
    cueSheetId: cueSheetId ?? this.cueSheetId,
    cueRelativePath: cueRelativePath.present
        ? cueRelativePath.value
        : this.cueRelativePath,
    firstSeenAt: firstSeenAt ?? this.firstSeenAt,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    lastScanId: lastScanId.present ? lastScanId.value : this.lastScanId,
    presenceStatus: presenceStatus ?? this.presenceStatus,
    lastResolutionStatus: lastResolutionStatus ?? this.lastResolutionStatus,
    lastEvaluatedRevisionId: lastEvaluatedRevisionId.present
        ? lastEvaluatedRevisionId.value
        : this.lastEvaluatedRevisionId,
    lastDiagnosticsJson: lastDiagnosticsJson.present
        ? lastDiagnosticsJson.value
        : this.lastDiagnosticsJson,
  );
  SourceCueSheet copyWithCompanion(SourceCueSheetsCompanion data) {
    return SourceCueSheet(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      cueSheetId: data.cueSheetId.present
          ? data.cueSheetId.value
          : this.cueSheetId,
      cueRelativePath: data.cueRelativePath.present
          ? data.cueRelativePath.value
          : this.cueRelativePath,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
      lastScanId: data.lastScanId.present
          ? data.lastScanId.value
          : this.lastScanId,
      presenceStatus: data.presenceStatus.present
          ? data.presenceStatus.value
          : this.presenceStatus,
      lastResolutionStatus: data.lastResolutionStatus.present
          ? data.lastResolutionStatus.value
          : this.lastResolutionStatus,
      lastEvaluatedRevisionId: data.lastEvaluatedRevisionId.present
          ? data.lastEvaluatedRevisionId.value
          : this.lastEvaluatedRevisionId,
      lastDiagnosticsJson: data.lastDiagnosticsJson.present
          ? data.lastDiagnosticsJson.value
          : this.lastDiagnosticsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceCueSheet(')
          ..write('sourceId: $sourceId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('cueRelativePath: $cueRelativePath, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('lastScanId: $lastScanId, ')
          ..write('presenceStatus: $presenceStatus, ')
          ..write('lastResolutionStatus: $lastResolutionStatus, ')
          ..write('lastEvaluatedRevisionId: $lastEvaluatedRevisionId, ')
          ..write('lastDiagnosticsJson: $lastDiagnosticsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    cueSheetId,
    cueRelativePath,
    firstSeenAt,
    lastSeenAt,
    lastScanId,
    presenceStatus,
    lastResolutionStatus,
    lastEvaluatedRevisionId,
    lastDiagnosticsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceCueSheet &&
          other.sourceId == this.sourceId &&
          other.cueSheetId == this.cueSheetId &&
          other.cueRelativePath == this.cueRelativePath &&
          other.firstSeenAt == this.firstSeenAt &&
          other.lastSeenAt == this.lastSeenAt &&
          other.lastScanId == this.lastScanId &&
          other.presenceStatus == this.presenceStatus &&
          other.lastResolutionStatus == this.lastResolutionStatus &&
          other.lastEvaluatedRevisionId == this.lastEvaluatedRevisionId &&
          other.lastDiagnosticsJson == this.lastDiagnosticsJson);
}

class SourceCueSheetsCompanion extends UpdateCompanion<SourceCueSheet> {
  final Value<String> sourceId;
  final Value<String> cueSheetId;
  final Value<String?> cueRelativePath;
  final Value<int> firstSeenAt;
  final Value<int> lastSeenAt;
  final Value<String?> lastScanId;
  final Value<String> presenceStatus;
  final Value<String> lastResolutionStatus;
  final Value<String?> lastEvaluatedRevisionId;
  final Value<String?> lastDiagnosticsJson;
  final Value<int> rowid;
  const SourceCueSheetsCompanion({
    this.sourceId = const Value.absent(),
    this.cueSheetId = const Value.absent(),
    this.cueRelativePath = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.lastScanId = const Value.absent(),
    this.presenceStatus = const Value.absent(),
    this.lastResolutionStatus = const Value.absent(),
    this.lastEvaluatedRevisionId = const Value.absent(),
    this.lastDiagnosticsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceCueSheetsCompanion.insert({
    required String sourceId,
    required String cueSheetId,
    this.cueRelativePath = const Value.absent(),
    required int firstSeenAt,
    required int lastSeenAt,
    this.lastScanId = const Value.absent(),
    required String presenceStatus,
    required String lastResolutionStatus,
    this.lastEvaluatedRevisionId = const Value.absent(),
    this.lastDiagnosticsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       cueSheetId = Value(cueSheetId),
       firstSeenAt = Value(firstSeenAt),
       lastSeenAt = Value(lastSeenAt),
       presenceStatus = Value(presenceStatus),
       lastResolutionStatus = Value(lastResolutionStatus);
  static Insertable<SourceCueSheet> custom({
    Expression<String>? sourceId,
    Expression<String>? cueSheetId,
    Expression<String>? cueRelativePath,
    Expression<int>? firstSeenAt,
    Expression<int>? lastSeenAt,
    Expression<String>? lastScanId,
    Expression<String>? presenceStatus,
    Expression<String>? lastResolutionStatus,
    Expression<String>? lastEvaluatedRevisionId,
    Expression<String>? lastDiagnosticsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (cueSheetId != null) 'cue_sheet_id': cueSheetId,
      if (cueRelativePath != null) 'cue_relative_path': cueRelativePath,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (lastScanId != null) 'last_scan_id': lastScanId,
      if (presenceStatus != null) 'presence_status': presenceStatus,
      if (lastResolutionStatus != null)
        'last_resolution_status': lastResolutionStatus,
      if (lastEvaluatedRevisionId != null)
        'last_evaluated_revision_id': lastEvaluatedRevisionId,
      if (lastDiagnosticsJson != null)
        'last_diagnostics_json': lastDiagnosticsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceCueSheetsCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? cueSheetId,
    Value<String?>? cueRelativePath,
    Value<int>? firstSeenAt,
    Value<int>? lastSeenAt,
    Value<String?>? lastScanId,
    Value<String>? presenceStatus,
    Value<String>? lastResolutionStatus,
    Value<String?>? lastEvaluatedRevisionId,
    Value<String?>? lastDiagnosticsJson,
    Value<int>? rowid,
  }) {
    return SourceCueSheetsCompanion(
      sourceId: sourceId ?? this.sourceId,
      cueSheetId: cueSheetId ?? this.cueSheetId,
      cueRelativePath: cueRelativePath ?? this.cueRelativePath,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      lastScanId: lastScanId ?? this.lastScanId,
      presenceStatus: presenceStatus ?? this.presenceStatus,
      lastResolutionStatus: lastResolutionStatus ?? this.lastResolutionStatus,
      lastEvaluatedRevisionId:
          lastEvaluatedRevisionId ?? this.lastEvaluatedRevisionId,
      lastDiagnosticsJson: lastDiagnosticsJson ?? this.lastDiagnosticsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (cueSheetId.present) {
      map['cue_sheet_id'] = Variable<String>(cueSheetId.value);
    }
    if (cueRelativePath.present) {
      map['cue_relative_path'] = Variable<String>(cueRelativePath.value);
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<int>(firstSeenAt.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<int>(lastSeenAt.value);
    }
    if (lastScanId.present) {
      map['last_scan_id'] = Variable<String>(lastScanId.value);
    }
    if (presenceStatus.present) {
      map['presence_status'] = Variable<String>(presenceStatus.value);
    }
    if (lastResolutionStatus.present) {
      map['last_resolution_status'] = Variable<String>(
        lastResolutionStatus.value,
      );
    }
    if (lastEvaluatedRevisionId.present) {
      map['last_evaluated_revision_id'] = Variable<String>(
        lastEvaluatedRevisionId.value,
      );
    }
    if (lastDiagnosticsJson.present) {
      map['last_diagnostics_json'] = Variable<String>(
        lastDiagnosticsJson.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceCueSheetsCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('cueRelativePath: $cueRelativePath, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('lastScanId: $lastScanId, ')
          ..write('presenceStatus: $presenceStatus, ')
          ..write('lastResolutionStatus: $lastResolutionStatus, ')
          ..write('lastEvaluatedRevisionId: $lastEvaluatedRevisionId, ')
          ..write('lastDiagnosticsJson: $lastDiagnosticsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CueSheetAudioFiles extends Table
    with TableInfo<CueSheetAudioFiles, CueSheetAudioFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CueSheetAudioFiles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _cueSheetIdMeta = const VerificationMeta(
    'cueSheetId',
  );
  late final GeneratedColumn<String> cueSheetId = GeneratedColumn<String>(
    'cue_sheet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _revisionIdMeta = const VerificationMeta(
    'revisionId',
  );
  late final GeneratedColumn<String> revisionId = GeneratedColumn<String>(
    'revision_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _audioFileIdMeta = const VerificationMeta(
    'audioFileId',
  );
  late final GeneratedColumn<String> audioFileId = GeneratedColumn<String>(
    'audio_file_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    membershipId,
    sourceId,
    cueSheetId,
    revisionId,
    audioFileId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cue_sheet_audio_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<CueSheetAudioFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('cue_sheet_id')) {
      context.handle(
        _cueSheetIdMeta,
        cueSheetId.isAcceptableOrUnknown(
          data['cue_sheet_id']!,
          _cueSheetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cueSheetIdMeta);
    }
    if (data.containsKey('revision_id')) {
      context.handle(
        _revisionIdMeta,
        revisionId.isAcceptableOrUnknown(data['revision_id']!, _revisionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionIdMeta);
    }
    if (data.containsKey('audio_file_id')) {
      context.handle(
        _audioFileIdMeta,
        audioFileId.isAcceptableOrUnknown(
          data['audio_file_id']!,
          _audioFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_audioFileIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {membershipId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, cueSheetId, revisionId, audioFileId},
    {membershipId, cueSheetId, revisionId, audioFileId},
  ];
  @override
  CueSheetAudioFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CueSheetAudioFile(
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      cueSheetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cue_sheet_id'],
      )!,
      revisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision_id'],
      )!,
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
    );
  }

  @override
  CueSheetAudioFiles createAlias(String alias) {
    return CueSheetAudioFiles(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(source_id, cue_sheet_id, revision_id, audio_file_id)',
    'UNIQUE(membership_id, cue_sheet_id, revision_id, audio_file_id)',
    'FOREIGN KEY(cue_sheet_id, revision_id)REFERENCES cue_sheet_revisions(cue_sheet_id, revision_id)ON DELETE RESTRICT',
    'FOREIGN KEY(audio_file_id)REFERENCES audio_files(audio_file_id)ON DELETE RESTRICT',
    'FOREIGN KEY(source_id, cue_sheet_id)REFERENCES source_cue_sheets(source_id, cue_sheet_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CueSheetAudioFile extends DataClass
    implements Insertable<CueSheetAudioFile> {
  final String membershipId;
  final String? sourceId;
  final String cueSheetId;
  final String revisionId;
  final String audioFileId;
  const CueSheetAudioFile({
    required this.membershipId,
    this.sourceId,
    required this.cueSheetId,
    required this.revisionId,
    required this.audioFileId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['membership_id'] = Variable<String>(membershipId);
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    map['cue_sheet_id'] = Variable<String>(cueSheetId);
    map['revision_id'] = Variable<String>(revisionId);
    map['audio_file_id'] = Variable<String>(audioFileId);
    return map;
  }

  CueSheetAudioFilesCompanion toCompanion(bool nullToAbsent) {
    return CueSheetAudioFilesCompanion(
      membershipId: Value(membershipId),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      cueSheetId: Value(cueSheetId),
      revisionId: Value(revisionId),
      audioFileId: Value(audioFileId),
    );
  }

  factory CueSheetAudioFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CueSheetAudioFile(
      membershipId: serializer.fromJson<String>(json['membership_id']),
      sourceId: serializer.fromJson<String?>(json['source_id']),
      cueSheetId: serializer.fromJson<String>(json['cue_sheet_id']),
      revisionId: serializer.fromJson<String>(json['revision_id']),
      audioFileId: serializer.fromJson<String>(json['audio_file_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'membership_id': serializer.toJson<String>(membershipId),
      'source_id': serializer.toJson<String?>(sourceId),
      'cue_sheet_id': serializer.toJson<String>(cueSheetId),
      'revision_id': serializer.toJson<String>(revisionId),
      'audio_file_id': serializer.toJson<String>(audioFileId),
    };
  }

  CueSheetAudioFile copyWith({
    String? membershipId,
    Value<String?> sourceId = const Value.absent(),
    String? cueSheetId,
    String? revisionId,
    String? audioFileId,
  }) => CueSheetAudioFile(
    membershipId: membershipId ?? this.membershipId,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    cueSheetId: cueSheetId ?? this.cueSheetId,
    revisionId: revisionId ?? this.revisionId,
    audioFileId: audioFileId ?? this.audioFileId,
  );
  CueSheetAudioFile copyWithCompanion(CueSheetAudioFilesCompanion data) {
    return CueSheetAudioFile(
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      cueSheetId: data.cueSheetId.present
          ? data.cueSheetId.value
          : this.cueSheetId,
      revisionId: data.revisionId.present
          ? data.revisionId.value
          : this.revisionId,
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CueSheetAudioFile(')
          ..write('membershipId: $membershipId, ')
          ..write('sourceId: $sourceId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('revisionId: $revisionId, ')
          ..write('audioFileId: $audioFileId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(membershipId, sourceId, cueSheetId, revisionId, audioFileId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CueSheetAudioFile &&
          other.membershipId == this.membershipId &&
          other.sourceId == this.sourceId &&
          other.cueSheetId == this.cueSheetId &&
          other.revisionId == this.revisionId &&
          other.audioFileId == this.audioFileId);
}

class CueSheetAudioFilesCompanion extends UpdateCompanion<CueSheetAudioFile> {
  final Value<String> membershipId;
  final Value<String?> sourceId;
  final Value<String> cueSheetId;
  final Value<String> revisionId;
  final Value<String> audioFileId;
  final Value<int> rowid;
  const CueSheetAudioFilesCompanion({
    this.membershipId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.cueSheetId = const Value.absent(),
    this.revisionId = const Value.absent(),
    this.audioFileId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CueSheetAudioFilesCompanion.insert({
    required String membershipId,
    this.sourceId = const Value.absent(),
    required String cueSheetId,
    required String revisionId,
    required String audioFileId,
    this.rowid = const Value.absent(),
  }) : membershipId = Value(membershipId),
       cueSheetId = Value(cueSheetId),
       revisionId = Value(revisionId),
       audioFileId = Value(audioFileId);
  static Insertable<CueSheetAudioFile> custom({
    Expression<String>? membershipId,
    Expression<String>? sourceId,
    Expression<String>? cueSheetId,
    Expression<String>? revisionId,
    Expression<String>? audioFileId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (membershipId != null) 'membership_id': membershipId,
      if (sourceId != null) 'source_id': sourceId,
      if (cueSheetId != null) 'cue_sheet_id': cueSheetId,
      if (revisionId != null) 'revision_id': revisionId,
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CueSheetAudioFilesCompanion copyWith({
    Value<String>? membershipId,
    Value<String?>? sourceId,
    Value<String>? cueSheetId,
    Value<String>? revisionId,
    Value<String>? audioFileId,
    Value<int>? rowid,
  }) {
    return CueSheetAudioFilesCompanion(
      membershipId: membershipId ?? this.membershipId,
      sourceId: sourceId ?? this.sourceId,
      cueSheetId: cueSheetId ?? this.cueSheetId,
      revisionId: revisionId ?? this.revisionId,
      audioFileId: audioFileId ?? this.audioFileId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (cueSheetId.present) {
      map['cue_sheet_id'] = Variable<String>(cueSheetId.value);
    }
    if (revisionId.present) {
      map['revision_id'] = Variable<String>(revisionId.value);
    }
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CueSheetAudioFilesCompanion(')
          ..write('membershipId: $membershipId, ')
          ..write('sourceId: $sourceId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('revisionId: $revisionId, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SourceCueSheetFileResolutions extends Table
    with
        TableInfo<SourceCueSheetFileResolutions, SourceCueSheetFileResolution> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SourceCueSheetFileResolutions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _cueSheetIdMeta = const VerificationMeta(
    'cueSheetId',
  );
  late final GeneratedColumn<String> cueSheetId = GeneratedColumn<String>(
    'cue_sheet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _revisionIdMeta = const VerificationMeta(
    'revisionId',
  );
  late final GeneratedColumn<String> revisionId = GeneratedColumn<String>(
    'revision_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fileReferenceIdMeta = const VerificationMeta(
    'fileReferenceId',
  );
  late final GeneratedColumn<String> fileReferenceId = GeneratedColumn<String>(
    'file_reference_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _resolutionStatusMeta = const VerificationMeta(
    'resolutionStatus',
  );
  late final GeneratedColumn<String> resolutionStatus = GeneratedColumn<String>(
    'resolution_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (resolution_status IN (\'resolved\', \'missing\', \'outside_source\', \'ambiguous\', \'unsupported\', \'failed\'))',
  );
  static const VerificationMeta _audioFileIdMeta = const VerificationMeta(
    'audioFileId',
  );
  late final GeneratedColumn<String> audioFileId = GeneratedColumn<String>(
    'audio_file_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _diagnosticsJsonMeta = const VerificationMeta(
    'diagnosticsJson',
  );
  late final GeneratedColumn<String> diagnosticsJson = GeneratedColumn<String>(
    'diagnostics_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    cueSheetId,
    revisionId,
    fileReferenceId,
    resolutionStatus,
    audioFileId,
    locationId,
    checkedAt,
    diagnosticsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_cue_sheet_file_resolutions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceCueSheetFileResolution> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('cue_sheet_id')) {
      context.handle(
        _cueSheetIdMeta,
        cueSheetId.isAcceptableOrUnknown(
          data['cue_sheet_id']!,
          _cueSheetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cueSheetIdMeta);
    }
    if (data.containsKey('revision_id')) {
      context.handle(
        _revisionIdMeta,
        revisionId.isAcceptableOrUnknown(data['revision_id']!, _revisionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionIdMeta);
    }
    if (data.containsKey('file_reference_id')) {
      context.handle(
        _fileReferenceIdMeta,
        fileReferenceId.isAcceptableOrUnknown(
          data['file_reference_id']!,
          _fileReferenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileReferenceIdMeta);
    }
    if (data.containsKey('resolution_status')) {
      context.handle(
        _resolutionStatusMeta,
        resolutionStatus.isAcceptableOrUnknown(
          data['resolution_status']!,
          _resolutionStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resolutionStatusMeta);
    }
    if (data.containsKey('audio_file_id')) {
      context.handle(
        _audioFileIdMeta,
        audioFileId.isAcceptableOrUnknown(
          data['audio_file_id']!,
          _audioFileIdMeta,
        ),
      );
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    if (data.containsKey('diagnostics_json')) {
      context.handle(
        _diagnosticsJsonMeta,
        diagnosticsJson.isAcceptableOrUnknown(
          data['diagnostics_json']!,
          _diagnosticsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    sourceId,
    cueSheetId,
    revisionId,
    fileReferenceId,
  };
  @override
  SourceCueSheetFileResolution map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceCueSheetFileResolution(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      cueSheetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cue_sheet_id'],
      )!,
      revisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision_id'],
      )!,
      fileReferenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_reference_id'],
      )!,
      resolutionStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolution_status'],
      )!,
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      ),
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      ),
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_at'],
      )!,
      diagnosticsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagnostics_json'],
      ),
    );
  }

  @override
  SourceCueSheetFileResolutions createAlias(String alias) {
    return SourceCueSheetFileResolutions(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(source_id, cue_sheet_id, revision_id, file_reference_id)',
    'CHECK((resolution_status = \'resolved\' AND audio_file_id IS NOT NULL AND location_id IS NOT NULL)OR(resolution_status <> \'resolved\' AND audio_file_id IS NULL AND location_id IS NULL))',
    'FOREIGN KEY(source_id, cue_sheet_id)REFERENCES source_cue_sheets(source_id, cue_sheet_id)ON DELETE RESTRICT',
    'FOREIGN KEY(cue_sheet_id, revision_id)REFERENCES cue_sheet_revisions(cue_sheet_id, revision_id)ON DELETE RESTRICT',
    'FOREIGN KEY(revision_id, file_reference_id)REFERENCES cue_sheet_file_references(revision_id, file_reference_id)ON DELETE RESTRICT',
    'FOREIGN KEY(source_id, location_id)REFERENCES source_audio_files(source_id, location_id)ON DELETE RESTRICT',
    'FOREIGN KEY(location_id, audio_file_id)REFERENCES audio_file_locations(location_id, audio_file_id)ON DELETE RESTRICT',
    'FOREIGN KEY(source_id, cue_sheet_id, revision_id, audio_file_id)REFERENCES cue_sheet_audio_files(source_id, cue_sheet_id, revision_id, audio_file_id)DEFERRABLE INITIALLY DEFERRED',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SourceCueSheetFileResolution extends DataClass
    implements Insertable<SourceCueSheetFileResolution> {
  final String sourceId;
  final String cueSheetId;
  final String revisionId;
  final String fileReferenceId;
  final String resolutionStatus;
  final String? audioFileId;
  final String? locationId;
  final int checkedAt;
  final String? diagnosticsJson;
  const SourceCueSheetFileResolution({
    required this.sourceId,
    required this.cueSheetId,
    required this.revisionId,
    required this.fileReferenceId,
    required this.resolutionStatus,
    this.audioFileId,
    this.locationId,
    required this.checkedAt,
    this.diagnosticsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['cue_sheet_id'] = Variable<String>(cueSheetId);
    map['revision_id'] = Variable<String>(revisionId);
    map['file_reference_id'] = Variable<String>(fileReferenceId);
    map['resolution_status'] = Variable<String>(resolutionStatus);
    if (!nullToAbsent || audioFileId != null) {
      map['audio_file_id'] = Variable<String>(audioFileId);
    }
    if (!nullToAbsent || locationId != null) {
      map['location_id'] = Variable<String>(locationId);
    }
    map['checked_at'] = Variable<int>(checkedAt);
    if (!nullToAbsent || diagnosticsJson != null) {
      map['diagnostics_json'] = Variable<String>(diagnosticsJson);
    }
    return map;
  }

  SourceCueSheetFileResolutionsCompanion toCompanion(bool nullToAbsent) {
    return SourceCueSheetFileResolutionsCompanion(
      sourceId: Value(sourceId),
      cueSheetId: Value(cueSheetId),
      revisionId: Value(revisionId),
      fileReferenceId: Value(fileReferenceId),
      resolutionStatus: Value(resolutionStatus),
      audioFileId: audioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(audioFileId),
      locationId: locationId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationId),
      checkedAt: Value(checkedAt),
      diagnosticsJson: diagnosticsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(diagnosticsJson),
    );
  }

  factory SourceCueSheetFileResolution.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceCueSheetFileResolution(
      sourceId: serializer.fromJson<String>(json['source_id']),
      cueSheetId: serializer.fromJson<String>(json['cue_sheet_id']),
      revisionId: serializer.fromJson<String>(json['revision_id']),
      fileReferenceId: serializer.fromJson<String>(json['file_reference_id']),
      resolutionStatus: serializer.fromJson<String>(json['resolution_status']),
      audioFileId: serializer.fromJson<String?>(json['audio_file_id']),
      locationId: serializer.fromJson<String?>(json['location_id']),
      checkedAt: serializer.fromJson<int>(json['checked_at']),
      diagnosticsJson: serializer.fromJson<String?>(json['diagnostics_json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source_id': serializer.toJson<String>(sourceId),
      'cue_sheet_id': serializer.toJson<String>(cueSheetId),
      'revision_id': serializer.toJson<String>(revisionId),
      'file_reference_id': serializer.toJson<String>(fileReferenceId),
      'resolution_status': serializer.toJson<String>(resolutionStatus),
      'audio_file_id': serializer.toJson<String?>(audioFileId),
      'location_id': serializer.toJson<String?>(locationId),
      'checked_at': serializer.toJson<int>(checkedAt),
      'diagnostics_json': serializer.toJson<String?>(diagnosticsJson),
    };
  }

  SourceCueSheetFileResolution copyWith({
    String? sourceId,
    String? cueSheetId,
    String? revisionId,
    String? fileReferenceId,
    String? resolutionStatus,
    Value<String?> audioFileId = const Value.absent(),
    Value<String?> locationId = const Value.absent(),
    int? checkedAt,
    Value<String?> diagnosticsJson = const Value.absent(),
  }) => SourceCueSheetFileResolution(
    sourceId: sourceId ?? this.sourceId,
    cueSheetId: cueSheetId ?? this.cueSheetId,
    revisionId: revisionId ?? this.revisionId,
    fileReferenceId: fileReferenceId ?? this.fileReferenceId,
    resolutionStatus: resolutionStatus ?? this.resolutionStatus,
    audioFileId: audioFileId.present ? audioFileId.value : this.audioFileId,
    locationId: locationId.present ? locationId.value : this.locationId,
    checkedAt: checkedAt ?? this.checkedAt,
    diagnosticsJson: diagnosticsJson.present
        ? diagnosticsJson.value
        : this.diagnosticsJson,
  );
  SourceCueSheetFileResolution copyWithCompanion(
    SourceCueSheetFileResolutionsCompanion data,
  ) {
    return SourceCueSheetFileResolution(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      cueSheetId: data.cueSheetId.present
          ? data.cueSheetId.value
          : this.cueSheetId,
      revisionId: data.revisionId.present
          ? data.revisionId.value
          : this.revisionId,
      fileReferenceId: data.fileReferenceId.present
          ? data.fileReferenceId.value
          : this.fileReferenceId,
      resolutionStatus: data.resolutionStatus.present
          ? data.resolutionStatus.value
          : this.resolutionStatus,
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      diagnosticsJson: data.diagnosticsJson.present
          ? data.diagnosticsJson.value
          : this.diagnosticsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceCueSheetFileResolution(')
          ..write('sourceId: $sourceId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('revisionId: $revisionId, ')
          ..write('fileReferenceId: $fileReferenceId, ')
          ..write('resolutionStatus: $resolutionStatus, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('locationId: $locationId, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('diagnosticsJson: $diagnosticsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    cueSheetId,
    revisionId,
    fileReferenceId,
    resolutionStatus,
    audioFileId,
    locationId,
    checkedAt,
    diagnosticsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceCueSheetFileResolution &&
          other.sourceId == this.sourceId &&
          other.cueSheetId == this.cueSheetId &&
          other.revisionId == this.revisionId &&
          other.fileReferenceId == this.fileReferenceId &&
          other.resolutionStatus == this.resolutionStatus &&
          other.audioFileId == this.audioFileId &&
          other.locationId == this.locationId &&
          other.checkedAt == this.checkedAt &&
          other.diagnosticsJson == this.diagnosticsJson);
}

class SourceCueSheetFileResolutionsCompanion
    extends UpdateCompanion<SourceCueSheetFileResolution> {
  final Value<String> sourceId;
  final Value<String> cueSheetId;
  final Value<String> revisionId;
  final Value<String> fileReferenceId;
  final Value<String> resolutionStatus;
  final Value<String?> audioFileId;
  final Value<String?> locationId;
  final Value<int> checkedAt;
  final Value<String?> diagnosticsJson;
  final Value<int> rowid;
  const SourceCueSheetFileResolutionsCompanion({
    this.sourceId = const Value.absent(),
    this.cueSheetId = const Value.absent(),
    this.revisionId = const Value.absent(),
    this.fileReferenceId = const Value.absent(),
    this.resolutionStatus = const Value.absent(),
    this.audioFileId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.diagnosticsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceCueSheetFileResolutionsCompanion.insert({
    required String sourceId,
    required String cueSheetId,
    required String revisionId,
    required String fileReferenceId,
    required String resolutionStatus,
    this.audioFileId = const Value.absent(),
    this.locationId = const Value.absent(),
    required int checkedAt,
    this.diagnosticsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       cueSheetId = Value(cueSheetId),
       revisionId = Value(revisionId),
       fileReferenceId = Value(fileReferenceId),
       resolutionStatus = Value(resolutionStatus),
       checkedAt = Value(checkedAt);
  static Insertable<SourceCueSheetFileResolution> custom({
    Expression<String>? sourceId,
    Expression<String>? cueSheetId,
    Expression<String>? revisionId,
    Expression<String>? fileReferenceId,
    Expression<String>? resolutionStatus,
    Expression<String>? audioFileId,
    Expression<String>? locationId,
    Expression<int>? checkedAt,
    Expression<String>? diagnosticsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (cueSheetId != null) 'cue_sheet_id': cueSheetId,
      if (revisionId != null) 'revision_id': revisionId,
      if (fileReferenceId != null) 'file_reference_id': fileReferenceId,
      if (resolutionStatus != null) 'resolution_status': resolutionStatus,
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (locationId != null) 'location_id': locationId,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (diagnosticsJson != null) 'diagnostics_json': diagnosticsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceCueSheetFileResolutionsCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? cueSheetId,
    Value<String>? revisionId,
    Value<String>? fileReferenceId,
    Value<String>? resolutionStatus,
    Value<String?>? audioFileId,
    Value<String?>? locationId,
    Value<int>? checkedAt,
    Value<String?>? diagnosticsJson,
    Value<int>? rowid,
  }) {
    return SourceCueSheetFileResolutionsCompanion(
      sourceId: sourceId ?? this.sourceId,
      cueSheetId: cueSheetId ?? this.cueSheetId,
      revisionId: revisionId ?? this.revisionId,
      fileReferenceId: fileReferenceId ?? this.fileReferenceId,
      resolutionStatus: resolutionStatus ?? this.resolutionStatus,
      audioFileId: audioFileId ?? this.audioFileId,
      locationId: locationId ?? this.locationId,
      checkedAt: checkedAt ?? this.checkedAt,
      diagnosticsJson: diagnosticsJson ?? this.diagnosticsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (cueSheetId.present) {
      map['cue_sheet_id'] = Variable<String>(cueSheetId.value);
    }
    if (revisionId.present) {
      map['revision_id'] = Variable<String>(revisionId.value);
    }
    if (fileReferenceId.present) {
      map['file_reference_id'] = Variable<String>(fileReferenceId.value);
    }
    if (resolutionStatus.present) {
      map['resolution_status'] = Variable<String>(resolutionStatus.value);
    }
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    if (diagnosticsJson.present) {
      map['diagnostics_json'] = Variable<String>(diagnosticsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceCueSheetFileResolutionsCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('revisionId: $revisionId, ')
          ..write('fileReferenceId: $fileReferenceId, ')
          ..write('resolutionStatus: $resolutionStatus, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('locationId: $locationId, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('diagnosticsJson: $diagnosticsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ActiveCueSheetAudioFiles extends Table
    with TableInfo<ActiveCueSheetAudioFiles, ActiveCueSheetAudioFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ActiveCueSheetAudioFiles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _audioFileIdMeta = const VerificationMeta(
    'audioFileId',
  );
  late final GeneratedColumn<String> audioFileId = GeneratedColumn<String>(
    'audio_file_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _cueSheetIdMeta = const VerificationMeta(
    'cueSheetId',
  );
  late final GeneratedColumn<String> cueSheetId = GeneratedColumn<String>(
    'cue_sheet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _revisionIdMeta = const VerificationMeta(
    'revisionId',
  );
  late final GeneratedColumn<String> revisionId = GeneratedColumn<String>(
    'revision_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    audioFileId,
    membershipId,
    cueSheetId,
    revisionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'active_cue_sheet_audio_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActiveCueSheetAudioFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('audio_file_id')) {
      context.handle(
        _audioFileIdMeta,
        audioFileId.isAcceptableOrUnknown(
          data['audio_file_id']!,
          _audioFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_audioFileIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('cue_sheet_id')) {
      context.handle(
        _cueSheetIdMeta,
        cueSheetId.isAcceptableOrUnknown(
          data['cue_sheet_id']!,
          _cueSheetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cueSheetIdMeta);
    }
    if (data.containsKey('revision_id')) {
      context.handle(
        _revisionIdMeta,
        revisionId.isAcceptableOrUnknown(data['revision_id']!, _revisionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {audioFileId};
  @override
  ActiveCueSheetAudioFile map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActiveCueSheetAudioFile(
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      cueSheetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cue_sheet_id'],
      )!,
      revisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision_id'],
      )!,
    );
  }

  @override
  ActiveCueSheetAudioFiles createAlias(String alias) {
    return ActiveCueSheetAudioFiles(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(membership_id, cue_sheet_id, revision_id, audio_file_id)REFERENCES cue_sheet_audio_files(membership_id, cue_sheet_id, revision_id, audio_file_id)ON DELETE RESTRICT',
    'FOREIGN KEY(cue_sheet_id, revision_id)REFERENCES cue_sheets(cue_sheet_id, last_applied_revision_id)DEFERRABLE INITIALLY DEFERRED',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ActiveCueSheetAudioFile extends DataClass
    implements Insertable<ActiveCueSheetAudioFile> {
  final String audioFileId;
  final String membershipId;
  final String cueSheetId;
  final String revisionId;
  const ActiveCueSheetAudioFile({
    required this.audioFileId,
    required this.membershipId,
    required this.cueSheetId,
    required this.revisionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['audio_file_id'] = Variable<String>(audioFileId);
    map['membership_id'] = Variable<String>(membershipId);
    map['cue_sheet_id'] = Variable<String>(cueSheetId);
    map['revision_id'] = Variable<String>(revisionId);
    return map;
  }

  ActiveCueSheetAudioFilesCompanion toCompanion(bool nullToAbsent) {
    return ActiveCueSheetAudioFilesCompanion(
      audioFileId: Value(audioFileId),
      membershipId: Value(membershipId),
      cueSheetId: Value(cueSheetId),
      revisionId: Value(revisionId),
    );
  }

  factory ActiveCueSheetAudioFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActiveCueSheetAudioFile(
      audioFileId: serializer.fromJson<String>(json['audio_file_id']),
      membershipId: serializer.fromJson<String>(json['membership_id']),
      cueSheetId: serializer.fromJson<String>(json['cue_sheet_id']),
      revisionId: serializer.fromJson<String>(json['revision_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'audio_file_id': serializer.toJson<String>(audioFileId),
      'membership_id': serializer.toJson<String>(membershipId),
      'cue_sheet_id': serializer.toJson<String>(cueSheetId),
      'revision_id': serializer.toJson<String>(revisionId),
    };
  }

  ActiveCueSheetAudioFile copyWith({
    String? audioFileId,
    String? membershipId,
    String? cueSheetId,
    String? revisionId,
  }) => ActiveCueSheetAudioFile(
    audioFileId: audioFileId ?? this.audioFileId,
    membershipId: membershipId ?? this.membershipId,
    cueSheetId: cueSheetId ?? this.cueSheetId,
    revisionId: revisionId ?? this.revisionId,
  );
  ActiveCueSheetAudioFile copyWithCompanion(
    ActiveCueSheetAudioFilesCompanion data,
  ) {
    return ActiveCueSheetAudioFile(
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      cueSheetId: data.cueSheetId.present
          ? data.cueSheetId.value
          : this.cueSheetId,
      revisionId: data.revisionId.present
          ? data.revisionId.value
          : this.revisionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActiveCueSheetAudioFile(')
          ..write('audioFileId: $audioFileId, ')
          ..write('membershipId: $membershipId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('revisionId: $revisionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(audioFileId, membershipId, cueSheetId, revisionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActiveCueSheetAudioFile &&
          other.audioFileId == this.audioFileId &&
          other.membershipId == this.membershipId &&
          other.cueSheetId == this.cueSheetId &&
          other.revisionId == this.revisionId);
}

class ActiveCueSheetAudioFilesCompanion
    extends UpdateCompanion<ActiveCueSheetAudioFile> {
  final Value<String> audioFileId;
  final Value<String> membershipId;
  final Value<String> cueSheetId;
  final Value<String> revisionId;
  final Value<int> rowid;
  const ActiveCueSheetAudioFilesCompanion({
    this.audioFileId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.cueSheetId = const Value.absent(),
    this.revisionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ActiveCueSheetAudioFilesCompanion.insert({
    required String audioFileId,
    required String membershipId,
    required String cueSheetId,
    required String revisionId,
    this.rowid = const Value.absent(),
  }) : audioFileId = Value(audioFileId),
       membershipId = Value(membershipId),
       cueSheetId = Value(cueSheetId),
       revisionId = Value(revisionId);
  static Insertable<ActiveCueSheetAudioFile> custom({
    Expression<String>? audioFileId,
    Expression<String>? membershipId,
    Expression<String>? cueSheetId,
    Expression<String>? revisionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (membershipId != null) 'membership_id': membershipId,
      if (cueSheetId != null) 'cue_sheet_id': cueSheetId,
      if (revisionId != null) 'revision_id': revisionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ActiveCueSheetAudioFilesCompanion copyWith({
    Value<String>? audioFileId,
    Value<String>? membershipId,
    Value<String>? cueSheetId,
    Value<String>? revisionId,
    Value<int>? rowid,
  }) {
    return ActiveCueSheetAudioFilesCompanion(
      audioFileId: audioFileId ?? this.audioFileId,
      membershipId: membershipId ?? this.membershipId,
      cueSheetId: cueSheetId ?? this.cueSheetId,
      revisionId: revisionId ?? this.revisionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (cueSheetId.present) {
      map['cue_sheet_id'] = Variable<String>(cueSheetId.value);
    }
    if (revisionId.present) {
      map['revision_id'] = Variable<String>(revisionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActiveCueSheetAudioFilesCompanion(')
          ..write('audioFileId: $audioFileId, ')
          ..write('membershipId: $membershipId, ')
          ..write('cueSheetId: $cueSheetId, ')
          ..write('revisionId: $revisionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$SchemaV6Database extends GeneratedDatabase {
  _$SchemaV6Database(QueryExecutor e) : super(e);
  $SchemaV6DatabaseManager get managers => $SchemaV6DatabaseManager(this);
  late final MusicSources musicSources = MusicSources(this);
  late final Index musicSourcesActiveUriUq = Index(
    'music_sources_active_uri_uq',
    'CREATE UNIQUE INDEX music_sources_active_uri_uq ON music_sources (normalized_source_uri) WHERE deleted_at IS NULL',
  );
  late final SourceScanRuns sourceScanRuns = SourceScanRuns(this);
  late final Index sourceScanRunsSourceStartedIdx = Index(
    'source_scan_runs_source_started_idx',
    'CREATE INDEX source_scan_runs_source_started_idx ON source_scan_runs (source_id, started_at)',
  );
  late final SourceScanState sourceScanState = SourceScanState(this);
  late final Tracks tracks = Tracks(this);
  late final AudioFiles audioFiles = AudioFiles(this);
  late final Index audioFilesFingerprintIdx = Index(
    'audio_files_fingerprint_idx',
    'CREATE INDEX audio_files_fingerprint_idx ON audio_files (fingerprint_algorithm, fingerprint_version, fingerprint_value)',
  );
  late final AudioFileLocations audioFileLocations = AudioFileLocations(this);
  late final Index audioFileLocationsCurrentUriUq = Index(
    'audio_file_locations_current_uri_uq',
    'CREATE UNIQUE INDEX audio_file_locations_current_uri_uq ON audio_file_locations (normalized_uri) WHERE is_current = 1',
  );
  late final Index audioFileLocationsOneCurrentPerFileUq = Index(
    'audio_file_locations_one_current_per_file_uq',
    'CREATE UNIQUE INDEX audio_file_locations_one_current_per_file_uq ON audio_file_locations (audio_file_id) WHERE is_current = 1',
  );
  late final Index audioFileLocationsFileCurrentIdx = Index(
    'audio_file_locations_file_current_idx',
    'CREATE INDEX audio_file_locations_file_current_idx ON audio_file_locations (audio_file_id, is_current)',
  );
  late final SourceAudioFiles sourceAudioFiles = SourceAudioFiles(this);
  late final Index sourceAudioFilesAudioFileIdx = Index(
    'source_audio_files_audio_file_idx',
    'CREATE INDEX source_audio_files_audio_file_idx ON source_audio_files (audio_file_id)',
  );
  late final Index sourceAudioFilesLocationIdx = Index(
    'source_audio_files_location_idx',
    'CREATE INDEX source_audio_files_location_idx ON source_audio_files (location_id)',
  );
  late final Index sourceAudioFilesSourcePresenceIdx = Index(
    'source_audio_files_source_presence_idx',
    'CREATE INDEX source_audio_files_source_presence_idx ON source_audio_files (source_id, presence_status)',
  );
  late final ArtworkAssets artworkAssets = ArtworkAssets(this);
  late final Index artworkAssetsContentHashIdx = Index(
    'artwork_assets_content_hash_idx',
    'CREATE INDEX artwork_assets_content_hash_idx ON artwork_assets (content_hash)',
  );
  late final AudioFileMetadata audioFileMetadata = AudioFileMetadata(this);
  late final Index audioFileMetadataArtworkIdx = Index(
    'audio_file_metadata_artwork_idx',
    'CREATE INDEX audio_file_metadata_artwork_idx ON audio_file_metadata (artwork_asset_id)',
  );
  late final Albums albums = Albums(this);
  late final CueSheets cueSheets = CueSheets(this);
  late final CueSheetRevisions cueSheetRevisions = CueSheetRevisions(this);
  late final CueSheetFileReferences cueSheetFileReferences =
      CueSheetFileReferences(this);
  late final CueSheetTracks cueSheetTracks = CueSheetTracks(this);
  late final TrackAudioFileSegments trackAudioFileSegments =
      TrackAudioFileSegments(this);
  late final TrackMetadata trackMetadata = TrackMetadata(this);
  late final Index trackMetadataTitleIdx = Index(
    'track_metadata_title_idx',
    'CREATE INDEX track_metadata_title_idx ON track_metadata (title)',
  );
  late final Index trackMetadataArtworkIdx = Index(
    'track_metadata_artwork_idx',
    'CREATE INDEX track_metadata_artwork_idx ON track_metadata (artwork_asset_id)',
  );
  late final Artists artists = Artists(this);
  late final Index artistsNormalizedNameIdx = Index(
    'artists_normalized_name_idx',
    'CREATE INDEX artists_normalized_name_idx ON artists (normalized_name)',
  );
  late final Index albumsNormalizedTitleIdx = Index(
    'albums_normalized_title_idx',
    'CREATE INDEX albums_normalized_title_idx ON albums (normalized_title)',
  );
  late final TrackArtists trackArtists = TrackArtists(this);
  late final Index trackArtistsArtistIdx = Index(
    'track_artists_artist_idx',
    'CREATE INDEX track_artists_artist_idx ON track_artists (artist_id)',
  );
  late final Index trackArtistsTrackPositionIdx = Index(
    'track_artists_track_position_idx',
    'CREATE INDEX track_artists_track_position_idx ON track_artists (track_id, position)',
  );
  late final TrackAlbums trackAlbums = TrackAlbums(this);
  late final Index trackAlbumsPositionUq = Index(
    'track_albums_position_uq',
    'CREATE UNIQUE INDEX track_albums_position_uq ON track_albums (album_id, disc_number, track_number) WHERE disc_number IS NOT NULL AND track_number IS NOT NULL',
  );
  late final Index trackAlbumsTrackIdx = Index(
    'track_albums_track_idx',
    'CREATE INDEX track_albums_track_idx ON track_albums (track_id)',
  );
  late final Index trackAlbumsAlbumIdx = Index(
    'track_albums_album_idx',
    'CREATE INDEX track_albums_album_idx ON track_albums (album_id)',
  );
  late final AlbumArtists albumArtists = AlbumArtists(this);
  late final Index albumArtistsArtistIdx = Index(
    'album_artists_artist_idx',
    'CREATE INDEX album_artists_artist_idx ON album_artists (artist_id)',
  );
  late final Index albumArtistsAlbumPositionIdx = Index(
    'album_artists_album_position_idx',
    'CREATE INDEX album_artists_album_position_idx ON album_artists (album_id, position)',
  );
  late final Playlists playlists = Playlists(this);
  late final Index playlistsActiveUpdatedIdx = Index(
    'playlists_active_updated_idx',
    'CREATE INDEX playlists_active_updated_idx ON playlists (is_deleted, updated_at)',
  );
  late final PlaylistItems playlistItems = PlaylistItems(this);
  late final Index playlistItemsPositionUq = Index(
    'playlist_items_position_uq',
    'CREATE UNIQUE INDEX playlist_items_position_uq ON playlist_items (playlist_id, position)',
  );
  late final Index playlistItemsTrackIdx = Index(
    'playlist_items_track_idx',
    'CREATE INDEX playlist_items_track_idx ON playlist_items (track_id)',
  );
  late final Tags tags = Tags(this);
  late final Index tagsNormalizedNameUq = Index(
    'tags_normalized_name_uq',
    'CREATE UNIQUE INDEX tags_normalized_name_uq ON tags (normalized_name)',
  );
  late final TrackTags trackTags = TrackTags(this);
  late final Index trackTagsTagIdx = Index(
    'track_tags_tag_idx',
    'CREATE INDEX track_tags_tag_idx ON track_tags (tag_id)',
  );
  late final TrackSegmentPreferences trackSegmentPreferences =
      TrackSegmentPreferences(this);
  late final AudioFileUsageStats audioFileUsageStats = AudioFileUsageStats(
    this,
  );
  late final Settings settings = Settings(this);
  late final PlaybackState playbackState = PlaybackState(this);
  late final PlaybackQueueItems playbackQueueItems = PlaybackQueueItems(this);
  late final Index playbackQueueItemsPositionUq = Index(
    'playback_queue_items_position_uq',
    'CREATE UNIQUE INDEX playback_queue_items_position_uq ON playback_queue_items (position)',
  );
  late final Index playbackQueueItemsTrackIdx = Index(
    'playback_queue_items_track_idx',
    'CREATE INDEX playback_queue_items_track_idx ON playback_queue_items (track_id)',
  );
  late final TrackRedirects trackRedirects = TrackRedirects(this);
  late final Index trackRedirectsCanonicalIdx = Index(
    'track_redirects_canonical_idx',
    'CREATE INDEX track_redirects_canonical_idx ON track_redirects (canonical_track_id)',
  );
  late final SourceCueSheets sourceCueSheets = SourceCueSheets(this);
  late final CueSheetAudioFiles cueSheetAudioFiles = CueSheetAudioFiles(this);
  late final SourceCueSheetFileResolutions sourceCueSheetFileResolutions =
      SourceCueSheetFileResolutions(this);
  late final ActiveCueSheetAudioFiles activeCueSheetAudioFiles =
      ActiveCueSheetAudioFiles(this);
  late final Index cueSheetsExternalLocatorUq = Index(
    'cue_sheets_external_locator_uq',
    'CREATE UNIQUE INDEX cue_sheets_external_locator_uq ON cue_sheets (normalized_source_locator) WHERE source_kind = \'external\'',
  );
  late final Index cueSheetsEmbeddedAudioUq = Index(
    'cue_sheets_embedded_audio_uq',
    'CREATE UNIQUE INDEX cue_sheets_embedded_audio_uq ON cue_sheets (embedded_audio_file_id) WHERE source_kind = \'embedded\'',
  );
  late final Index cueSheetAudioFilesEmbeddedUq = Index(
    'cue_sheet_audio_files_embedded_uq',
    'CREATE UNIQUE INDEX cue_sheet_audio_files_embedded_uq ON cue_sheet_audio_files (cue_sheet_id, revision_id, audio_file_id) WHERE source_id IS NULL',
  );
  late final Index sourceCueSheetsCuePresenceIdx = Index(
    'source_cue_sheets_cue_presence_idx',
    'CREATE INDEX source_cue_sheets_cue_presence_idx ON source_cue_sheets (cue_sheet_id, presence_status)',
  );
  late final Index cueSheetAudioFilesRevisionIdx = Index(
    'cue_sheet_audio_files_revision_idx',
    'CREATE INDEX cue_sheet_audio_files_revision_idx ON cue_sheet_audio_files (cue_sheet_id, revision_id, source_id)',
  );
  late final Index sourceCueSheetFileResolutionsRevisionFileIdx = Index(
    'source_cue_sheet_file_resolutions_revision_file_idx',
    'CREATE INDEX source_cue_sheet_file_resolutions_revision_file_idx ON source_cue_sheet_file_resolutions (cue_sheet_id, revision_id, file_reference_id, source_id)',
  );
  late final Index sourceCueSheetFileResolutionsAudioFileIdx = Index(
    'source_cue_sheet_file_resolutions_audio_file_idx',
    'CREATE INDEX source_cue_sheet_file_resolutions_audio_file_idx ON source_cue_sheet_file_resolutions (audio_file_id, location_id) WHERE resolution_status = \'resolved\'',
  );
  late final Index trackAudioFileSegmentsTrackActiveIdx = Index(
    'track_audio_file_segments_track_active_idx',
    'CREATE INDEX track_audio_file_segments_track_active_idx ON track_audio_file_segments (track_id, is_active)',
  );
  late final Index trackAudioFileSegmentsAudioActiveIdx = Index(
    'track_audio_file_segments_audio_active_idx',
    'CREATE INDEX track_audio_file_segments_audio_active_idx ON track_audio_file_segments (audio_file_id, is_active)',
  );
  late final Index trackAudioFileSegmentsActiveWholeFileUq = Index(
    'track_audio_file_segments_active_whole_file_uq',
    'CREATE UNIQUE INDEX track_audio_file_segments_active_whole_file_uq ON track_audio_file_segments (audio_file_id) WHERE is_active = 1 AND cue_sheet_track_id IS NULL',
  );
  late final Index audioFileLocationsDisplayNameIdx = Index(
    'audio_file_locations_display_name_idx',
    'CREATE INDEX audio_file_locations_display_name_idx ON audio_file_locations (audio_file_id, valid_from DESC) WHERE display_name IS NOT NULL',
  );
  late final Index cueSheetTracksRevisionIsrcIdx = Index(
    'cue_sheet_tracks_revision_isrc_idx',
    'CREATE INDEX cue_sheet_tracks_revision_isrc_idx ON cue_sheet_tracks (revision_id, isrc) WHERE isrc IS NOT NULL',
  );
  late final Index cueSheetTracksRevisionFileIndex01Idx = Index(
    'cue_sheet_tracks_revision_file_index01_idx',
    'CREATE INDEX cue_sheet_tracks_revision_file_index01_idx ON cue_sheet_tracks (revision_id, file_reference_id, index01_value)',
  );
  late final Index trackSegmentPreferencesSegmentIdx = Index(
    'track_segment_preferences_segment_idx',
    'CREATE INDEX track_segment_preferences_segment_idx ON track_segment_preferences (segment_id)',
  );
  late final Index playbackQueueItemsPreferredSegmentIdx = Index(
    'playback_queue_items_preferred_segment_idx',
    'CREATE INDEX playback_queue_items_preferred_segment_idx ON playback_queue_items (preferred_segment_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    musicSources,
    musicSourcesActiveUriUq,
    sourceScanRuns,
    sourceScanRunsSourceStartedIdx,
    sourceScanState,
    tracks,
    audioFiles,
    audioFilesFingerprintIdx,
    audioFileLocations,
    audioFileLocationsCurrentUriUq,
    audioFileLocationsOneCurrentPerFileUq,
    audioFileLocationsFileCurrentIdx,
    sourceAudioFiles,
    sourceAudioFilesAudioFileIdx,
    sourceAudioFilesLocationIdx,
    sourceAudioFilesSourcePresenceIdx,
    artworkAssets,
    artworkAssetsContentHashIdx,
    audioFileMetadata,
    audioFileMetadataArtworkIdx,
    albums,
    cueSheets,
    cueSheetRevisions,
    cueSheetFileReferences,
    cueSheetTracks,
    trackAudioFileSegments,
    trackMetadata,
    trackMetadataTitleIdx,
    trackMetadataArtworkIdx,
    artists,
    artistsNormalizedNameIdx,
    albumsNormalizedTitleIdx,
    trackArtists,
    trackArtistsArtistIdx,
    trackArtistsTrackPositionIdx,
    trackAlbums,
    trackAlbumsPositionUq,
    trackAlbumsTrackIdx,
    trackAlbumsAlbumIdx,
    albumArtists,
    albumArtistsArtistIdx,
    albumArtistsAlbumPositionIdx,
    playlists,
    playlistsActiveUpdatedIdx,
    playlistItems,
    playlistItemsPositionUq,
    playlistItemsTrackIdx,
    tags,
    tagsNormalizedNameUq,
    trackTags,
    trackTagsTagIdx,
    trackSegmentPreferences,
    audioFileUsageStats,
    settings,
    playbackState,
    playbackQueueItems,
    playbackQueueItemsPositionUq,
    playbackQueueItemsTrackIdx,
    trackRedirects,
    trackRedirectsCanonicalIdx,
    sourceCueSheets,
    cueSheetAudioFiles,
    sourceCueSheetFileResolutions,
    activeCueSheetAudioFiles,
    cueSheetsExternalLocatorUq,
    cueSheetsEmbeddedAudioUq,
    cueSheetAudioFilesEmbeddedUq,
    sourceCueSheetsCuePresenceIdx,
    cueSheetAudioFilesRevisionIdx,
    sourceCueSheetFileResolutionsRevisionFileIdx,
    sourceCueSheetFileResolutionsAudioFileIdx,
    trackAudioFileSegmentsTrackActiveIdx,
    trackAudioFileSegmentsAudioActiveIdx,
    trackAudioFileSegmentsActiveWholeFileUq,
    audioFileLocationsDisplayNameIdx,
    cueSheetTracksRevisionIsrcIdx,
    cueSheetTracksRevisionFileIndex01Idx,
    trackSegmentPreferencesSegmentIdx,
    playbackQueueItemsPreferredSegmentIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'music_sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('source_scan_state', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'audio_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('audio_file_locations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'audio_file_locations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('source_audio_files', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'audio_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('audio_file_metadata', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('track_audio_file_segments', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'audio_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('track_audio_file_segments', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_metadata', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_artists', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_albums', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'albums',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('album_artists', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'playlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('track_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('track_segment_preferences', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'audio_files',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('audio_file_usage_stats', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playback_state', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playback_queue_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $MusicSourcesCreateCompanionBuilder = MusicSourcesCompanion Function({
  required String sourceId,
  required String sourceUri,
  required String normalizedSourceUri,
  required String displayName,
  required String sourceType,
  required String accessStatus,
  Value<int> isEnabled,
  Value<String?> platformAccessDataJson,
  required int addedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $MusicSourcesUpdateCompanionBuilder = MusicSourcesCompanion Function({
  Value<String> sourceId,
  Value<String> sourceUri,
  Value<String> normalizedSourceUri,
  Value<String> displayName,
  Value<String> sourceType,
  Value<String> accessStatus,
  Value<int> isEnabled,
  Value<String?> platformAccessDataJson,
  Value<int> addedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $MusicSourcesFilterComposer
    extends Composer<_$SchemaV6Database, MusicSources> {
  $MusicSourcesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUri => $composableBuilder(
    column: $table.sourceUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedSourceUri => $composableBuilder(
    column: $table.normalizedSourceUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platformAccessDataJson => $composableBuilder(
    column: $table.platformAccessDataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $MusicSourcesOrderingComposer
    extends Composer<_$SchemaV6Database, MusicSources> {
  $MusicSourcesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUri => $composableBuilder(
    column: $table.sourceUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedSourceUri => $composableBuilder(
    column: $table.normalizedSourceUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platformAccessDataJson => $composableBuilder(
    column: $table.platformAccessDataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MusicSourcesAnnotationComposer
    extends Composer<_$SchemaV6Database, MusicSources> {
  $MusicSourcesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get sourceUri =>
      $composableBuilder(column: $table.sourceUri, builder: (column) => column);

  GeneratedColumn<String> get normalizedSourceUri => $composableBuilder(
    column: $table.normalizedSourceUri,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<String> get platformAccessDataJson => $composableBuilder(
    column: $table.platformAccessDataJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $MusicSourcesTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          MusicSources,
          MusicSource,
          $MusicSourcesFilterComposer,
          $MusicSourcesOrderingComposer,
          $MusicSourcesAnnotationComposer,
          $MusicSourcesCreateCompanionBuilder,
          $MusicSourcesUpdateCompanionBuilder,
          (
            MusicSource,
            BaseReferences<_$SchemaV6Database, MusicSources, MusicSource>,
          ),
          MusicSource,
          PrefetchHooks Function()
        > {
  $MusicSourcesTableManager(_$SchemaV6Database db, MusicSources table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MusicSourcesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MusicSourcesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MusicSourcesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> sourceUri = const Value.absent(),
                Value<String> normalizedSourceUri = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> accessStatus = const Value.absent(),
                Value<int> isEnabled = const Value.absent(),
                Value<String?> platformAccessDataJson = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MusicSourcesCompanion(
                sourceId: sourceId,
                sourceUri: sourceUri,
                normalizedSourceUri: normalizedSourceUri,
                displayName: displayName,
                sourceType: sourceType,
                accessStatus: accessStatus,
                isEnabled: isEnabled,
                platformAccessDataJson: platformAccessDataJson,
                addedAt: addedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String sourceUri,
                required String normalizedSourceUri,
                required String displayName,
                required String sourceType,
                required String accessStatus,
                Value<int> isEnabled = const Value.absent(),
                Value<String?> platformAccessDataJson = const Value.absent(),
                required int addedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MusicSourcesCompanion.insert(
                sourceId: sourceId,
                sourceUri: sourceUri,
                normalizedSourceUri: normalizedSourceUri,
                displayName: displayName,
                sourceType: sourceType,
                accessStatus: accessStatus,
                isEnabled: isEnabled,
                platformAccessDataJson: platformAccessDataJson,
                addedAt: addedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MusicSources, MusicSource>(table),
                  BaseReferences<_$SchemaV6Database, MusicSources, MusicSource>(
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

typedef $MusicSourcesProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      MusicSources,
      MusicSource,
      $MusicSourcesFilterComposer,
      $MusicSourcesOrderingComposer,
      $MusicSourcesAnnotationComposer,
      $MusicSourcesCreateCompanionBuilder,
      $MusicSourcesUpdateCompanionBuilder,
      (
        MusicSource,
        BaseReferences<_$SchemaV6Database, MusicSources, MusicSource>,
      ),
      MusicSource,
      PrefetchHooks Function()
    >;
typedef $SourceScanRunsCreateCompanionBuilder =
    SourceScanRunsCompanion Function({
      required String scanId,
      required String sourceId,
      required String scanType,
      required String status,
      Value<int?> startedAt,
      required int updatedAt,
      Value<int?> finishedAt,
      Value<int> filesDiscovered,
      Value<int> filesNew,
      Value<int> filesChanged,
      Value<int> errorCount,
      Value<int> rowid,
    });
typedef $SourceScanRunsUpdateCompanionBuilder =
    SourceScanRunsCompanion Function({
      Value<String> scanId,
      Value<String> sourceId,
      Value<String> scanType,
      Value<String> status,
      Value<int?> startedAt,
      Value<int> updatedAt,
      Value<int?> finishedAt,
      Value<int> filesDiscovered,
      Value<int> filesNew,
      Value<int> filesChanged,
      Value<int> errorCount,
      Value<int> rowid,
    });

class $SourceScanRunsFilterComposer
    extends Composer<_$SchemaV6Database, SourceScanRuns> {
  $SourceScanRunsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scanId => $composableBuilder(
    column: $table.scanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scanType => $composableBuilder(
    column: $table.scanType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get filesDiscovered => $composableBuilder(
    column: $table.filesDiscovered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get filesNew => $composableBuilder(
    column: $table.filesNew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get filesChanged => $composableBuilder(
    column: $table.filesChanged,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get errorCount => $composableBuilder(
    column: $table.errorCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $SourceScanRunsOrderingComposer
    extends Composer<_$SchemaV6Database, SourceScanRuns> {
  $SourceScanRunsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scanId => $composableBuilder(
    column: $table.scanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scanType => $composableBuilder(
    column: $table.scanType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get filesDiscovered => $composableBuilder(
    column: $table.filesDiscovered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get filesNew => $composableBuilder(
    column: $table.filesNew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get filesChanged => $composableBuilder(
    column: $table.filesChanged,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get errorCount => $composableBuilder(
    column: $table.errorCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SourceScanRunsAnnotationComposer
    extends Composer<_$SchemaV6Database, SourceScanRuns> {
  $SourceScanRunsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scanId =>
      $composableBuilder(column: $table.scanId, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get scanType =>
      $composableBuilder(column: $table.scanType, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get filesDiscovered => $composableBuilder(
    column: $table.filesDiscovered,
    builder: (column) => column,
  );

  GeneratedColumn<int> get filesNew =>
      $composableBuilder(column: $table.filesNew, builder: (column) => column);

  GeneratedColumn<int> get filesChanged => $composableBuilder(
    column: $table.filesChanged,
    builder: (column) => column,
  );

  GeneratedColumn<int> get errorCount => $composableBuilder(
    column: $table.errorCount,
    builder: (column) => column,
  );
}

class $SourceScanRunsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          SourceScanRuns,
          SourceScanRun,
          $SourceScanRunsFilterComposer,
          $SourceScanRunsOrderingComposer,
          $SourceScanRunsAnnotationComposer,
          $SourceScanRunsCreateCompanionBuilder,
          $SourceScanRunsUpdateCompanionBuilder,
          (
            SourceScanRun,
            BaseReferences<_$SchemaV6Database, SourceScanRuns, SourceScanRun>,
          ),
          SourceScanRun,
          PrefetchHooks Function()
        > {
  $SourceScanRunsTableManager(_$SchemaV6Database db, SourceScanRuns table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SourceScanRunsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SourceScanRunsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SourceScanRunsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scanId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> scanType = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> startedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> finishedAt = const Value.absent(),
                Value<int> filesDiscovered = const Value.absent(),
                Value<int> filesNew = const Value.absent(),
                Value<int> filesChanged = const Value.absent(),
                Value<int> errorCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceScanRunsCompanion(
                scanId: scanId,
                sourceId: sourceId,
                scanType: scanType,
                status: status,
                startedAt: startedAt,
                updatedAt: updatedAt,
                finishedAt: finishedAt,
                filesDiscovered: filesDiscovered,
                filesNew: filesNew,
                filesChanged: filesChanged,
                errorCount: errorCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scanId,
                required String sourceId,
                required String scanType,
                required String status,
                Value<int?> startedAt = const Value.absent(),
                required int updatedAt,
                Value<int?> finishedAt = const Value.absent(),
                Value<int> filesDiscovered = const Value.absent(),
                Value<int> filesNew = const Value.absent(),
                Value<int> filesChanged = const Value.absent(),
                Value<int> errorCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceScanRunsCompanion.insert(
                scanId: scanId,
                sourceId: sourceId,
                scanType: scanType,
                status: status,
                startedAt: startedAt,
                updatedAt: updatedAt,
                finishedAt: finishedAt,
                filesDiscovered: filesDiscovered,
                filesNew: filesNew,
                filesChanged: filesChanged,
                errorCount: errorCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SourceScanRuns, SourceScanRun>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    SourceScanRuns,
                    SourceScanRun
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SourceScanRunsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      SourceScanRuns,
      SourceScanRun,
      $SourceScanRunsFilterComposer,
      $SourceScanRunsOrderingComposer,
      $SourceScanRunsAnnotationComposer,
      $SourceScanRunsCreateCompanionBuilder,
      $SourceScanRunsUpdateCompanionBuilder,
      (
        SourceScanRun,
        BaseReferences<_$SchemaV6Database, SourceScanRuns, SourceScanRun>,
      ),
      SourceScanRun,
      PrefetchHooks Function()
    >;
typedef $SourceScanStateCreateCompanionBuilder =
    SourceScanStateCompanion Function({
      required String sourceId,
      Value<int?> lastLightCheckAt,
      Value<int?> lastSuccessfulScanAt,
      Value<int?> lastFullScanAt,
      Value<String?> lastScanId,
      Value<String?> resumeCheckpoint,
      Value<int> rowid,
    });
typedef $SourceScanStateUpdateCompanionBuilder =
    SourceScanStateCompanion Function({
      Value<String> sourceId,
      Value<int?> lastLightCheckAt,
      Value<int?> lastSuccessfulScanAt,
      Value<int?> lastFullScanAt,
      Value<String?> lastScanId,
      Value<String?> resumeCheckpoint,
      Value<int> rowid,
    });

class $SourceScanStateFilterComposer
    extends Composer<_$SchemaV6Database, SourceScanState> {
  $SourceScanStateFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastLightCheckAt => $composableBuilder(
    column: $table.lastLightCheckAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSuccessfulScanAt => $composableBuilder(
    column: $table.lastSuccessfulScanAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastFullScanAt => $composableBuilder(
    column: $table.lastFullScanAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastScanId => $composableBuilder(
    column: $table.lastScanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resumeCheckpoint => $composableBuilder(
    column: $table.resumeCheckpoint,
    builder: (column) => ColumnFilters(column),
  );
}

class $SourceScanStateOrderingComposer
    extends Composer<_$SchemaV6Database, SourceScanState> {
  $SourceScanStateOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastLightCheckAt => $composableBuilder(
    column: $table.lastLightCheckAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSuccessfulScanAt => $composableBuilder(
    column: $table.lastSuccessfulScanAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastFullScanAt => $composableBuilder(
    column: $table.lastFullScanAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastScanId => $composableBuilder(
    column: $table.lastScanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resumeCheckpoint => $composableBuilder(
    column: $table.resumeCheckpoint,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SourceScanStateAnnotationComposer
    extends Composer<_$SchemaV6Database, SourceScanState> {
  $SourceScanStateAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<int> get lastLightCheckAt => $composableBuilder(
    column: $table.lastLightCheckAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSuccessfulScanAt => $composableBuilder(
    column: $table.lastSuccessfulScanAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastFullScanAt => $composableBuilder(
    column: $table.lastFullScanAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastScanId => $composableBuilder(
    column: $table.lastScanId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resumeCheckpoint => $composableBuilder(
    column: $table.resumeCheckpoint,
    builder: (column) => column,
  );
}

class $SourceScanStateTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          SourceScanState,
          SourceScanStateData,
          $SourceScanStateFilterComposer,
          $SourceScanStateOrderingComposer,
          $SourceScanStateAnnotationComposer,
          $SourceScanStateCreateCompanionBuilder,
          $SourceScanStateUpdateCompanionBuilder,
          (
            SourceScanStateData,
            BaseReferences<
              _$SchemaV6Database,
              SourceScanState,
              SourceScanStateData
            >,
          ),
          SourceScanStateData,
          PrefetchHooks Function()
        > {
  $SourceScanStateTableManager(_$SchemaV6Database db, SourceScanState table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SourceScanStateFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SourceScanStateOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SourceScanStateAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<int?> lastLightCheckAt = const Value.absent(),
                Value<int?> lastSuccessfulScanAt = const Value.absent(),
                Value<int?> lastFullScanAt = const Value.absent(),
                Value<String?> lastScanId = const Value.absent(),
                Value<String?> resumeCheckpoint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceScanStateCompanion(
                sourceId: sourceId,
                lastLightCheckAt: lastLightCheckAt,
                lastSuccessfulScanAt: lastSuccessfulScanAt,
                lastFullScanAt: lastFullScanAt,
                lastScanId: lastScanId,
                resumeCheckpoint: resumeCheckpoint,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                Value<int?> lastLightCheckAt = const Value.absent(),
                Value<int?> lastSuccessfulScanAt = const Value.absent(),
                Value<int?> lastFullScanAt = const Value.absent(),
                Value<String?> lastScanId = const Value.absent(),
                Value<String?> resumeCheckpoint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceScanStateCompanion.insert(
                sourceId: sourceId,
                lastLightCheckAt: lastLightCheckAt,
                lastSuccessfulScanAt: lastSuccessfulScanAt,
                lastFullScanAt: lastFullScanAt,
                lastScanId: lastScanId,
                resumeCheckpoint: resumeCheckpoint,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SourceScanState, SourceScanStateData>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    SourceScanState,
                    SourceScanStateData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SourceScanStateProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      SourceScanState,
      SourceScanStateData,
      $SourceScanStateFilterComposer,
      $SourceScanStateOrderingComposer,
      $SourceScanStateAnnotationComposer,
      $SourceScanStateCreateCompanionBuilder,
      $SourceScanStateUpdateCompanionBuilder,
      (
        SourceScanStateData,
        BaseReferences<
          _$SchemaV6Database,
          SourceScanState,
          SourceScanStateData
        >,
      ),
      SourceScanStateData,
      PrefetchHooks Function()
    >;
typedef $TracksCreateCompanionBuilder = TracksCompanion Function({
  required String trackId,
  required int createdAt,
  required int updatedAt,
  Value<String> recordStatus,
  Value<int> rowid,
});
typedef $TracksUpdateCompanionBuilder = TracksCompanion Function({
  Value<String> trackId,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<String> recordStatus,
  Value<int> rowid,
});

class $TracksFilterComposer extends Composer<_$SchemaV6Database, Tracks> {
  $TracksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordStatus => $composableBuilder(
    column: $table.recordStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $TracksOrderingComposer extends Composer<_$SchemaV6Database, Tracks> {
  $TracksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordStatus => $composableBuilder(
    column: $table.recordStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TracksAnnotationComposer extends Composer<_$SchemaV6Database, Tracks> {
  $TracksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get recordStatus => $composableBuilder(
    column: $table.recordStatus,
    builder: (column) => column,
  );
}

class $TracksTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          Tracks,
          Track,
          $TracksFilterComposer,
          $TracksOrderingComposer,
          $TracksAnnotationComposer,
          $TracksCreateCompanionBuilder,
          $TracksUpdateCompanionBuilder,
          (Track, BaseReferences<_$SchemaV6Database, Tracks, Track>),
          Track,
          PrefetchHooks Function()
        > {
  $TracksTableManager(_$SchemaV6Database db, Tracks table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TracksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TracksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TracksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> recordStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion(
                trackId: trackId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                recordStatus: recordStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required int createdAt,
                required int updatedAt,
                Value<String> recordStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion.insert(
                trackId: trackId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                recordStatus: recordStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Tracks, Track>(table),
                  BaseReferences<_$SchemaV6Database, Tracks, Track>(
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

typedef $TracksProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      Tracks,
      Track,
      $TracksFilterComposer,
      $TracksOrderingComposer,
      $TracksAnnotationComposer,
      $TracksCreateCompanionBuilder,
      $TracksUpdateCompanionBuilder,
      (Track, BaseReferences<_$SchemaV6Database, Tracks, Track>),
      Track,
      PrefetchHooks Function()
    >;
typedef $AudioFilesCreateCompanionBuilder = AudioFilesCompanion Function({
  required String audioFileId,
  Value<int?> fileSize,
  Value<int?> modifiedAt,
  Value<String?> format,
  Value<String?> codec,
  Value<int?> durationMs,
  Value<int?> bitrate,
  Value<int?> sampleRate,
  Value<int?> totalSamples,
  Value<int?> channels,
  Value<int?> bitDepth,
  Value<String?> fingerprintValue,
  Value<String?> fingerprintAlgorithm,
  Value<String?> fingerprintVersion,
  Value<int?> fingerprintedAt,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $AudioFilesUpdateCompanionBuilder = AudioFilesCompanion Function({
  Value<String> audioFileId,
  Value<int?> fileSize,
  Value<int?> modifiedAt,
  Value<String?> format,
  Value<String?> codec,
  Value<int?> durationMs,
  Value<int?> bitrate,
  Value<int?> sampleRate,
  Value<int?> totalSamples,
  Value<int?> channels,
  Value<int?> bitDepth,
  Value<String?> fingerprintValue,
  Value<String?> fingerprintAlgorithm,
  Value<String?> fingerprintVersion,
  Value<int?> fingerprintedAt,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $AudioFilesFilterComposer
    extends Composer<_$SchemaV6Database, AudioFiles> {
  $AudioFilesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codec => $composableBuilder(
    column: $table.codec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitrate => $composableBuilder(
    column: $table.bitrate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSamples => $composableBuilder(
    column: $table.totalSamples,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get channels => $composableBuilder(
    column: $table.channels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitDepth => $composableBuilder(
    column: $table.bitDepth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprintValue => $composableBuilder(
    column: $table.fingerprintValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprintAlgorithm => $composableBuilder(
    column: $table.fingerprintAlgorithm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprintVersion => $composableBuilder(
    column: $table.fingerprintVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fingerprintedAt => $composableBuilder(
    column: $table.fingerprintedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $AudioFilesOrderingComposer
    extends Composer<_$SchemaV6Database, AudioFiles> {
  $AudioFilesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codec => $composableBuilder(
    column: $table.codec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitrate => $composableBuilder(
    column: $table.bitrate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSamples => $composableBuilder(
    column: $table.totalSamples,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get channels => $composableBuilder(
    column: $table.channels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitDepth => $composableBuilder(
    column: $table.bitDepth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprintValue => $composableBuilder(
    column: $table.fingerprintValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprintAlgorithm => $composableBuilder(
    column: $table.fingerprintAlgorithm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprintVersion => $composableBuilder(
    column: $table.fingerprintVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fingerprintedAt => $composableBuilder(
    column: $table.fingerprintedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AudioFilesAnnotationComposer
    extends Composer<_$SchemaV6Database, AudioFiles> {
  $AudioFilesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get codec =>
      $composableBuilder(column: $table.codec, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bitrate =>
      $composableBuilder(column: $table.bitrate, builder: (column) => column);

  GeneratedColumn<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSamples => $composableBuilder(
    column: $table.totalSamples,
    builder: (column) => column,
  );

  GeneratedColumn<int> get channels =>
      $composableBuilder(column: $table.channels, builder: (column) => column);

  GeneratedColumn<int> get bitDepth =>
      $composableBuilder(column: $table.bitDepth, builder: (column) => column);

  GeneratedColumn<String> get fingerprintValue => $composableBuilder(
    column: $table.fingerprintValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprintAlgorithm => $composableBuilder(
    column: $table.fingerprintAlgorithm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprintVersion => $composableBuilder(
    column: $table.fingerprintVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fingerprintedAt => $composableBuilder(
    column: $table.fingerprintedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $AudioFilesTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          AudioFiles,
          AudioFile,
          $AudioFilesFilterComposer,
          $AudioFilesOrderingComposer,
          $AudioFilesAnnotationComposer,
          $AudioFilesCreateCompanionBuilder,
          $AudioFilesUpdateCompanionBuilder,
          (
            AudioFile,
            BaseReferences<_$SchemaV6Database, AudioFiles, AudioFile>,
          ),
          AudioFile,
          PrefetchHooks Function()
        > {
  $AudioFilesTableManager(_$SchemaV6Database db, AudioFiles table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AudioFilesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AudioFilesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AudioFilesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> audioFileId = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<int?> modifiedAt = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String?> codec = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<int?> totalSamples = const Value.absent(),
                Value<int?> channels = const Value.absent(),
                Value<int?> bitDepth = const Value.absent(),
                Value<String?> fingerprintValue = const Value.absent(),
                Value<String?> fingerprintAlgorithm = const Value.absent(),
                Value<String?> fingerprintVersion = const Value.absent(),
                Value<int?> fingerprintedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioFilesCompanion(
                audioFileId: audioFileId,
                fileSize: fileSize,
                modifiedAt: modifiedAt,
                format: format,
                codec: codec,
                durationMs: durationMs,
                bitrate: bitrate,
                sampleRate: sampleRate,
                totalSamples: totalSamples,
                channels: channels,
                bitDepth: bitDepth,
                fingerprintValue: fingerprintValue,
                fingerprintAlgorithm: fingerprintAlgorithm,
                fingerprintVersion: fingerprintVersion,
                fingerprintedAt: fingerprintedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String audioFileId,
                Value<int?> fileSize = const Value.absent(),
                Value<int?> modifiedAt = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String?> codec = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<int?> totalSamples = const Value.absent(),
                Value<int?> channels = const Value.absent(),
                Value<int?> bitDepth = const Value.absent(),
                Value<String?> fingerprintValue = const Value.absent(),
                Value<String?> fingerprintAlgorithm = const Value.absent(),
                Value<String?> fingerprintVersion = const Value.absent(),
                Value<int?> fingerprintedAt = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AudioFilesCompanion.insert(
                audioFileId: audioFileId,
                fileSize: fileSize,
                modifiedAt: modifiedAt,
                format: format,
                codec: codec,
                durationMs: durationMs,
                bitrate: bitrate,
                sampleRate: sampleRate,
                totalSamples: totalSamples,
                channels: channels,
                bitDepth: bitDepth,
                fingerprintValue: fingerprintValue,
                fingerprintAlgorithm: fingerprintAlgorithm,
                fingerprintVersion: fingerprintVersion,
                fingerprintedAt: fingerprintedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AudioFiles, AudioFile>(table),
                  BaseReferences<_$SchemaV6Database, AudioFiles, AudioFile>(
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

typedef $AudioFilesProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      AudioFiles,
      AudioFile,
      $AudioFilesFilterComposer,
      $AudioFilesOrderingComposer,
      $AudioFilesAnnotationComposer,
      $AudioFilesCreateCompanionBuilder,
      $AudioFilesUpdateCompanionBuilder,
      (AudioFile, BaseReferences<_$SchemaV6Database, AudioFiles, AudioFile>),
      AudioFile,
      PrefetchHooks Function()
    >;
typedef $AudioFileLocationsCreateCompanionBuilder =
    AudioFileLocationsCompanion Function({
      required String locationId,
      required String audioFileId,
      required String locationUri,
      required String normalizedUri,
      Value<String?> displayName,
      required int isCurrent,
      required int validFrom,
      Value<int?> validTo,
      Value<int> rowid,
    });
typedef $AudioFileLocationsUpdateCompanionBuilder =
    AudioFileLocationsCompanion Function({
      Value<String> locationId,
      Value<String> audioFileId,
      Value<String> locationUri,
      Value<String> normalizedUri,
      Value<String?> displayName,
      Value<int> isCurrent,
      Value<int> validFrom,
      Value<int?> validTo,
      Value<int> rowid,
    });

class $AudioFileLocationsFilterComposer
    extends Composer<_$SchemaV6Database, AudioFileLocations> {
  $AudioFileLocationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationUri => $composableBuilder(
    column: $table.locationUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedUri => $composableBuilder(
    column: $table.normalizedUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validFrom => $composableBuilder(
    column: $table.validFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validTo => $composableBuilder(
    column: $table.validTo,
    builder: (column) => ColumnFilters(column),
  );
}

class $AudioFileLocationsOrderingComposer
    extends Composer<_$SchemaV6Database, AudioFileLocations> {
  $AudioFileLocationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationUri => $composableBuilder(
    column: $table.locationUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedUri => $composableBuilder(
    column: $table.normalizedUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validFrom => $composableBuilder(
    column: $table.validFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validTo => $composableBuilder(
    column: $table.validTo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AudioFileLocationsAnnotationComposer
    extends Composer<_$SchemaV6Database, AudioFileLocations> {
  $AudioFileLocationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationUri => $composableBuilder(
    column: $table.locationUri,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedUri => $composableBuilder(
    column: $table.normalizedUri,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isCurrent =>
      $composableBuilder(column: $table.isCurrent, builder: (column) => column);

  GeneratedColumn<int> get validFrom =>
      $composableBuilder(column: $table.validFrom, builder: (column) => column);

  GeneratedColumn<int> get validTo =>
      $composableBuilder(column: $table.validTo, builder: (column) => column);
}

class $AudioFileLocationsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          AudioFileLocations,
          AudioFileLocation,
          $AudioFileLocationsFilterComposer,
          $AudioFileLocationsOrderingComposer,
          $AudioFileLocationsAnnotationComposer,
          $AudioFileLocationsCreateCompanionBuilder,
          $AudioFileLocationsUpdateCompanionBuilder,
          (
            AudioFileLocation,
            BaseReferences<
              _$SchemaV6Database,
              AudioFileLocations,
              AudioFileLocation
            >,
          ),
          AudioFileLocation,
          PrefetchHooks Function()
        > {
  $AudioFileLocationsTableManager(
    _$SchemaV6Database db,
    AudioFileLocations table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AudioFileLocationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AudioFileLocationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AudioFileLocationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> locationId = const Value.absent(),
                Value<String> audioFileId = const Value.absent(),
                Value<String> locationUri = const Value.absent(),
                Value<String> normalizedUri = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<int> isCurrent = const Value.absent(),
                Value<int> validFrom = const Value.absent(),
                Value<int?> validTo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioFileLocationsCompanion(
                locationId: locationId,
                audioFileId: audioFileId,
                locationUri: locationUri,
                normalizedUri: normalizedUri,
                displayName: displayName,
                isCurrent: isCurrent,
                validFrom: validFrom,
                validTo: validTo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String locationId,
                required String audioFileId,
                required String locationUri,
                required String normalizedUri,
                Value<String?> displayName = const Value.absent(),
                required int isCurrent,
                required int validFrom,
                Value<int?> validTo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioFileLocationsCompanion.insert(
                locationId: locationId,
                audioFileId: audioFileId,
                locationUri: locationUri,
                normalizedUri: normalizedUri,
                displayName: displayName,
                isCurrent: isCurrent,
                validFrom: validFrom,
                validTo: validTo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AudioFileLocations, AudioFileLocation>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    AudioFileLocations,
                    AudioFileLocation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AudioFileLocationsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      AudioFileLocations,
      AudioFileLocation,
      $AudioFileLocationsFilterComposer,
      $AudioFileLocationsOrderingComposer,
      $AudioFileLocationsAnnotationComposer,
      $AudioFileLocationsCreateCompanionBuilder,
      $AudioFileLocationsUpdateCompanionBuilder,
      (
        AudioFileLocation,
        BaseReferences<
          _$SchemaV6Database,
          AudioFileLocations,
          AudioFileLocation
        >,
      ),
      AudioFileLocation,
      PrefetchHooks Function()
    >;
typedef $SourceAudioFilesCreateCompanionBuilder =
    SourceAudioFilesCompanion Function({
      required String sourceId,
      required String audioFileId,
      required String locationId,
      Value<String?> relativePath,
      required int firstSeenAt,
      required int lastSeenAt,
      Value<String?> lastScanId,
      required String presenceStatus,
      Value<int> rowid,
    });
typedef $SourceAudioFilesUpdateCompanionBuilder =
    SourceAudioFilesCompanion Function({
      Value<String> sourceId,
      Value<String> audioFileId,
      Value<String> locationId,
      Value<String?> relativePath,
      Value<int> firstSeenAt,
      Value<int> lastSeenAt,
      Value<String?> lastScanId,
      Value<String> presenceStatus,
      Value<int> rowid,
    });

class $SourceAudioFilesFilterComposer
    extends Composer<_$SchemaV6Database, SourceAudioFiles> {
  $SourceAudioFilesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastScanId => $composableBuilder(
    column: $table.lastScanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presenceStatus => $composableBuilder(
    column: $table.presenceStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $SourceAudioFilesOrderingComposer
    extends Composer<_$SchemaV6Database, SourceAudioFiles> {
  $SourceAudioFilesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastScanId => $composableBuilder(
    column: $table.lastScanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presenceStatus => $composableBuilder(
    column: $table.presenceStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SourceAudioFilesAnnotationComposer
    extends Composer<_$SchemaV6Database, SourceAudioFiles> {
  $SourceAudioFilesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastScanId => $composableBuilder(
    column: $table.lastScanId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get presenceStatus => $composableBuilder(
    column: $table.presenceStatus,
    builder: (column) => column,
  );
}

class $SourceAudioFilesTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          SourceAudioFiles,
          SourceAudioFile,
          $SourceAudioFilesFilterComposer,
          $SourceAudioFilesOrderingComposer,
          $SourceAudioFilesAnnotationComposer,
          $SourceAudioFilesCreateCompanionBuilder,
          $SourceAudioFilesUpdateCompanionBuilder,
          (
            SourceAudioFile,
            BaseReferences<
              _$SchemaV6Database,
              SourceAudioFiles,
              SourceAudioFile
            >,
          ),
          SourceAudioFile,
          PrefetchHooks Function()
        > {
  $SourceAudioFilesTableManager(_$SchemaV6Database db, SourceAudioFiles table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SourceAudioFilesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SourceAudioFilesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SourceAudioFilesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> audioFileId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String?> relativePath = const Value.absent(),
                Value<int> firstSeenAt = const Value.absent(),
                Value<int> lastSeenAt = const Value.absent(),
                Value<String?> lastScanId = const Value.absent(),
                Value<String> presenceStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceAudioFilesCompanion(
                sourceId: sourceId,
                audioFileId: audioFileId,
                locationId: locationId,
                relativePath: relativePath,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
                lastScanId: lastScanId,
                presenceStatus: presenceStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String audioFileId,
                required String locationId,
                Value<String?> relativePath = const Value.absent(),
                required int firstSeenAt,
                required int lastSeenAt,
                Value<String?> lastScanId = const Value.absent(),
                required String presenceStatus,
                Value<int> rowid = const Value.absent(),
              }) => SourceAudioFilesCompanion.insert(
                sourceId: sourceId,
                audioFileId: audioFileId,
                locationId: locationId,
                relativePath: relativePath,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
                lastScanId: lastScanId,
                presenceStatus: presenceStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SourceAudioFiles, SourceAudioFile>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    SourceAudioFiles,
                    SourceAudioFile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SourceAudioFilesProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      SourceAudioFiles,
      SourceAudioFile,
      $SourceAudioFilesFilterComposer,
      $SourceAudioFilesOrderingComposer,
      $SourceAudioFilesAnnotationComposer,
      $SourceAudioFilesCreateCompanionBuilder,
      $SourceAudioFilesUpdateCompanionBuilder,
      (
        SourceAudioFile,
        BaseReferences<_$SchemaV6Database, SourceAudioFiles, SourceAudioFile>,
      ),
      SourceAudioFile,
      PrefetchHooks Function()
    >;
typedef $ArtworkAssetsCreateCompanionBuilder = ArtworkAssetsCompanion Function({
  required String artworkAssetId,
  required String storagePath,
  required String mimeType,
  Value<int?> fileSize,
  Value<int?> width,
  Value<int?> height,
  Value<String?> contentHash,
  required int createdAt,
  Value<int> rowid,
});
typedef $ArtworkAssetsUpdateCompanionBuilder = ArtworkAssetsCompanion Function({
  Value<String> artworkAssetId,
  Value<String> storagePath,
  Value<String> mimeType,
  Value<int?> fileSize,
  Value<int?> width,
  Value<int?> height,
  Value<String?> contentHash,
  Value<int> createdAt,
  Value<int> rowid,
});

class $ArtworkAssetsFilterComposer
    extends Composer<_$SchemaV6Database, ArtworkAssets> {
  $ArtworkAssetsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get artworkAssetId => $composableBuilder(
    column: $table.artworkAssetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storagePath => $composableBuilder(
    column: $table.storagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $ArtworkAssetsOrderingComposer
    extends Composer<_$SchemaV6Database, ArtworkAssets> {
  $ArtworkAssetsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get artworkAssetId => $composableBuilder(
    column: $table.artworkAssetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storagePath => $composableBuilder(
    column: $table.storagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ArtworkAssetsAnnotationComposer
    extends Composer<_$SchemaV6Database, ArtworkAssets> {
  $ArtworkAssetsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get artworkAssetId => $composableBuilder(
    column: $table.artworkAssetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get storagePath => $composableBuilder(
    column: $table.storagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $ArtworkAssetsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          ArtworkAssets,
          ArtworkAsset,
          $ArtworkAssetsFilterComposer,
          $ArtworkAssetsOrderingComposer,
          $ArtworkAssetsAnnotationComposer,
          $ArtworkAssetsCreateCompanionBuilder,
          $ArtworkAssetsUpdateCompanionBuilder,
          (
            ArtworkAsset,
            BaseReferences<_$SchemaV6Database, ArtworkAssets, ArtworkAsset>,
          ),
          ArtworkAsset,
          PrefetchHooks Function()
        > {
  $ArtworkAssetsTableManager(_$SchemaV6Database db, ArtworkAssets table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ArtworkAssetsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ArtworkAssetsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ArtworkAssetsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> artworkAssetId = const Value.absent(),
                Value<String> storagePath = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtworkAssetsCompanion(
                artworkAssetId: artworkAssetId,
                storagePath: storagePath,
                mimeType: mimeType,
                fileSize: fileSize,
                width: width,
                height: height,
                contentHash: contentHash,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String artworkAssetId,
                required String storagePath,
                required String mimeType,
                Value<int?> fileSize = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ArtworkAssetsCompanion.insert(
                artworkAssetId: artworkAssetId,
                storagePath: storagePath,
                mimeType: mimeType,
                fileSize: fileSize,
                width: width,
                height: height,
                contentHash: contentHash,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ArtworkAssets, ArtworkAsset>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    ArtworkAssets,
                    ArtworkAsset
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ArtworkAssetsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      ArtworkAssets,
      ArtworkAsset,
      $ArtworkAssetsFilterComposer,
      $ArtworkAssetsOrderingComposer,
      $ArtworkAssetsAnnotationComposer,
      $ArtworkAssetsCreateCompanionBuilder,
      $ArtworkAssetsUpdateCompanionBuilder,
      (
        ArtworkAsset,
        BaseReferences<_$SchemaV6Database, ArtworkAssets, ArtworkAsset>,
      ),
      ArtworkAsset,
      PrefetchHooks Function()
    >;
typedef $AudioFileMetadataCreateCompanionBuilder =
    AudioFileMetadataCompanion Function({
      required String audioFileId,
      Value<String?> title,
      Value<String?> artist,
      Value<String?> album,
      Value<int?> trackNumber,
      Value<int?> trackTotal,
      Value<int?> year,
      Value<String?> artworkAssetId,
      Value<String?> coverMimeType,
      Value<String?> coverType,
      Value<String?> extraMetadataJson,
      required int readAt,
      Value<int> rowid,
    });
typedef $AudioFileMetadataUpdateCompanionBuilder =
    AudioFileMetadataCompanion Function({
      Value<String> audioFileId,
      Value<String?> title,
      Value<String?> artist,
      Value<String?> album,
      Value<int?> trackNumber,
      Value<int?> trackTotal,
      Value<int?> year,
      Value<String?> artworkAssetId,
      Value<String?> coverMimeType,
      Value<String?> coverType,
      Value<String?> extraMetadataJson,
      Value<int> readAt,
      Value<int> rowid,
    });

class $AudioFileMetadataFilterComposer
    extends Composer<_$SchemaV6Database, AudioFileMetadata> {
  $AudioFileMetadataFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackTotal => $composableBuilder(
    column: $table.trackTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artworkAssetId => $composableBuilder(
    column: $table.artworkAssetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverMimeType => $composableBuilder(
    column: $table.coverMimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverType => $composableBuilder(
    column: $table.coverType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraMetadataJson => $composableBuilder(
    column: $table.extraMetadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $AudioFileMetadataOrderingComposer
    extends Composer<_$SchemaV6Database, AudioFileMetadata> {
  $AudioFileMetadataOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackTotal => $composableBuilder(
    column: $table.trackTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artworkAssetId => $composableBuilder(
    column: $table.artworkAssetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverMimeType => $composableBuilder(
    column: $table.coverMimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverType => $composableBuilder(
    column: $table.coverType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraMetadataJson => $composableBuilder(
    column: $table.extraMetadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AudioFileMetadataAnnotationComposer
    extends Composer<_$SchemaV6Database, AudioFileMetadata> {
  $AudioFileMetadataAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trackTotal => $composableBuilder(
    column: $table.trackTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get artworkAssetId => $composableBuilder(
    column: $table.artworkAssetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverMimeType => $composableBuilder(
    column: $table.coverMimeType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverType =>
      $composableBuilder(column: $table.coverType, builder: (column) => column);

  GeneratedColumn<String> get extraMetadataJson => $composableBuilder(
    column: $table.extraMetadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);
}

class $AudioFileMetadataTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          AudioFileMetadata,
          AudioFileMetadataData,
          $AudioFileMetadataFilterComposer,
          $AudioFileMetadataOrderingComposer,
          $AudioFileMetadataAnnotationComposer,
          $AudioFileMetadataCreateCompanionBuilder,
          $AudioFileMetadataUpdateCompanionBuilder,
          (
            AudioFileMetadataData,
            BaseReferences<
              _$SchemaV6Database,
              AudioFileMetadata,
              AudioFileMetadataData
            >,
          ),
          AudioFileMetadataData,
          PrefetchHooks Function()
        > {
  $AudioFileMetadataTableManager(_$SchemaV6Database db, AudioFileMetadata table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AudioFileMetadataFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AudioFileMetadataOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AudioFileMetadataAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> audioFileId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> trackTotal = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> artworkAssetId = const Value.absent(),
                Value<String?> coverMimeType = const Value.absent(),
                Value<String?> coverType = const Value.absent(),
                Value<String?> extraMetadataJson = const Value.absent(),
                Value<int> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioFileMetadataCompanion(
                audioFileId: audioFileId,
                title: title,
                artist: artist,
                album: album,
                trackNumber: trackNumber,
                trackTotal: trackTotal,
                year: year,
                artworkAssetId: artworkAssetId,
                coverMimeType: coverMimeType,
                coverType: coverType,
                extraMetadataJson: extraMetadataJson,
                readAt: readAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String audioFileId,
                Value<String?> title = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> trackTotal = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> artworkAssetId = const Value.absent(),
                Value<String?> coverMimeType = const Value.absent(),
                Value<String?> coverType = const Value.absent(),
                Value<String?> extraMetadataJson = const Value.absent(),
                required int readAt,
                Value<int> rowid = const Value.absent(),
              }) => AudioFileMetadataCompanion.insert(
                audioFileId: audioFileId,
                title: title,
                artist: artist,
                album: album,
                trackNumber: trackNumber,
                trackTotal: trackTotal,
                year: year,
                artworkAssetId: artworkAssetId,
                coverMimeType: coverMimeType,
                coverType: coverType,
                extraMetadataJson: extraMetadataJson,
                readAt: readAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AudioFileMetadata, AudioFileMetadataData>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    AudioFileMetadata,
                    AudioFileMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AudioFileMetadataProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      AudioFileMetadata,
      AudioFileMetadataData,
      $AudioFileMetadataFilterComposer,
      $AudioFileMetadataOrderingComposer,
      $AudioFileMetadataAnnotationComposer,
      $AudioFileMetadataCreateCompanionBuilder,
      $AudioFileMetadataUpdateCompanionBuilder,
      (
        AudioFileMetadataData,
        BaseReferences<
          _$SchemaV6Database,
          AudioFileMetadata,
          AudioFileMetadataData
        >,
      ),
      AudioFileMetadataData,
      PrefetchHooks Function()
    >;
typedef $AlbumsCreateCompanionBuilder = AlbumsCompanion Function({
  required String albumId,
  required String title,
  required String normalizedTitle,
  required String titleOrigin,
  Value<String?> titleSourceCueRevisionId,
  Value<int?> releaseYear,
  Value<String?> releaseDate,
  Value<String?> albumType,
  Value<String?> edition,
  Value<String?> label,
  Value<String?> catalogNumber,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $AlbumsUpdateCompanionBuilder = AlbumsCompanion Function({
  Value<String> albumId,
  Value<String> title,
  Value<String> normalizedTitle,
  Value<String> titleOrigin,
  Value<String?> titleSourceCueRevisionId,
  Value<int?> releaseYear,
  Value<String?> releaseDate,
  Value<String?> albumType,
  Value<String?> edition,
  Value<String?> label,
  Value<String?> catalogNumber,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $AlbumsFilterComposer extends Composer<_$SchemaV6Database, Albums> {
  $AlbumsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleOrigin => $composableBuilder(
    column: $table.titleOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleSourceCueRevisionId => $composableBuilder(
    column: $table.titleSourceCueRevisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get releaseYear => $composableBuilder(
    column: $table.releaseYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get releaseDate => $composableBuilder(
    column: $table.releaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumType => $composableBuilder(
    column: $table.albumType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catalogNumber => $composableBuilder(
    column: $table.catalogNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $AlbumsOrderingComposer extends Composer<_$SchemaV6Database, Albums> {
  $AlbumsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleOrigin => $composableBuilder(
    column: $table.titleOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleSourceCueRevisionId => $composableBuilder(
    column: $table.titleSourceCueRevisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get releaseYear => $composableBuilder(
    column: $table.releaseYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get releaseDate => $composableBuilder(
    column: $table.releaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumType => $composableBuilder(
    column: $table.albumType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catalogNumber => $composableBuilder(
    column: $table.catalogNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AlbumsAnnotationComposer extends Composer<_$SchemaV6Database, Albums> {
  $AlbumsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get albumId =>
      $composableBuilder(column: $table.albumId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleOrigin => $composableBuilder(
    column: $table.titleOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleSourceCueRevisionId => $composableBuilder(
    column: $table.titleSourceCueRevisionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get releaseYear => $composableBuilder(
    column: $table.releaseYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get releaseDate => $composableBuilder(
    column: $table.releaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get albumType =>
      $composableBuilder(column: $table.albumType, builder: (column) => column);

  GeneratedColumn<String> get edition =>
      $composableBuilder(column: $table.edition, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get catalogNumber => $composableBuilder(
    column: $table.catalogNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $AlbumsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          Albums,
          Album,
          $AlbumsFilterComposer,
          $AlbumsOrderingComposer,
          $AlbumsAnnotationComposer,
          $AlbumsCreateCompanionBuilder,
          $AlbumsUpdateCompanionBuilder,
          (Album, BaseReferences<_$SchemaV6Database, Albums, Album>),
          Album,
          PrefetchHooks Function()
        > {
  $AlbumsTableManager(_$SchemaV6Database db, Albums table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AlbumsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AlbumsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AlbumsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> albumId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> normalizedTitle = const Value.absent(),
                Value<String> titleOrigin = const Value.absent(),
                Value<String?> titleSourceCueRevisionId = const Value.absent(),
                Value<int?> releaseYear = const Value.absent(),
                Value<String?> releaseDate = const Value.absent(),
                Value<String?> albumType = const Value.absent(),
                Value<String?> edition = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> catalogNumber = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion(
                albumId: albumId,
                title: title,
                normalizedTitle: normalizedTitle,
                titleOrigin: titleOrigin,
                titleSourceCueRevisionId: titleSourceCueRevisionId,
                releaseYear: releaseYear,
                releaseDate: releaseDate,
                albumType: albumType,
                edition: edition,
                label: label,
                catalogNumber: catalogNumber,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String albumId,
                required String title,
                required String normalizedTitle,
                required String titleOrigin,
                Value<String?> titleSourceCueRevisionId = const Value.absent(),
                Value<int?> releaseYear = const Value.absent(),
                Value<String?> releaseDate = const Value.absent(),
                Value<String?> albumType = const Value.absent(),
                Value<String?> edition = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> catalogNumber = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion.insert(
                albumId: albumId,
                title: title,
                normalizedTitle: normalizedTitle,
                titleOrigin: titleOrigin,
                titleSourceCueRevisionId: titleSourceCueRevisionId,
                releaseYear: releaseYear,
                releaseDate: releaseDate,
                albumType: albumType,
                edition: edition,
                label: label,
                catalogNumber: catalogNumber,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Albums, Album>(table),
                  BaseReferences<_$SchemaV6Database, Albums, Album>(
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

typedef $AlbumsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      Albums,
      Album,
      $AlbumsFilterComposer,
      $AlbumsOrderingComposer,
      $AlbumsAnnotationComposer,
      $AlbumsCreateCompanionBuilder,
      $AlbumsUpdateCompanionBuilder,
      (Album, BaseReferences<_$SchemaV6Database, Albums, Album>),
      Album,
      PrefetchHooks Function()
    >;
typedef $CueSheetsCreateCompanionBuilder = CueSheetsCompanion Function({
  required String cueSheetId,
  Value<String?> albumId,
  required String sourceKind,
  Value<String?> sourceLocator,
  Value<String?> normalizedSourceLocator,
  Value<String?> embeddedAudioFileId,
  Value<String?> lastAppliedRevisionId,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $CueSheetsUpdateCompanionBuilder = CueSheetsCompanion Function({
  Value<String> cueSheetId,
  Value<String?> albumId,
  Value<String> sourceKind,
  Value<String?> sourceLocator,
  Value<String?> normalizedSourceLocator,
  Value<String?> embeddedAudioFileId,
  Value<String?> lastAppliedRevisionId,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $CueSheetsFilterComposer extends Composer<_$SchemaV6Database, CueSheets> {
  $CueSheetsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceLocator => $composableBuilder(
    column: $table.sourceLocator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedSourceLocator => $composableBuilder(
    column: $table.normalizedSourceLocator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get embeddedAudioFileId => $composableBuilder(
    column: $table.embeddedAudioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastAppliedRevisionId => $composableBuilder(
    column: $table.lastAppliedRevisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $CueSheetsOrderingComposer
    extends Composer<_$SchemaV6Database, CueSheets> {
  $CueSheetsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLocator => $composableBuilder(
    column: $table.sourceLocator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedSourceLocator => $composableBuilder(
    column: $table.normalizedSourceLocator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get embeddedAudioFileId => $composableBuilder(
    column: $table.embeddedAudioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastAppliedRevisionId => $composableBuilder(
    column: $table.lastAppliedRevisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CueSheetsAnnotationComposer
    extends Composer<_$SchemaV6Database, CueSheets> {
  $CueSheetsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get albumId =>
      $composableBuilder(column: $table.albumId, builder: (column) => column);

  GeneratedColumn<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceLocator => $composableBuilder(
    column: $table.sourceLocator,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedSourceLocator => $composableBuilder(
    column: $table.normalizedSourceLocator,
    builder: (column) => column,
  );

  GeneratedColumn<String> get embeddedAudioFileId => $composableBuilder(
    column: $table.embeddedAudioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastAppliedRevisionId => $composableBuilder(
    column: $table.lastAppliedRevisionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $CueSheetsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          CueSheets,
          CueSheet,
          $CueSheetsFilterComposer,
          $CueSheetsOrderingComposer,
          $CueSheetsAnnotationComposer,
          $CueSheetsCreateCompanionBuilder,
          $CueSheetsUpdateCompanionBuilder,
          (CueSheet, BaseReferences<_$SchemaV6Database, CueSheets, CueSheet>),
          CueSheet,
          PrefetchHooks Function()
        > {
  $CueSheetsTableManager(_$SchemaV6Database db, CueSheets table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CueSheetsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CueSheetsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CueSheetsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cueSheetId = const Value.absent(),
                Value<String?> albumId = const Value.absent(),
                Value<String> sourceKind = const Value.absent(),
                Value<String?> sourceLocator = const Value.absent(),
                Value<String?> normalizedSourceLocator = const Value.absent(),
                Value<String?> embeddedAudioFileId = const Value.absent(),
                Value<String?> lastAppliedRevisionId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CueSheetsCompanion(
                cueSheetId: cueSheetId,
                albumId: albumId,
                sourceKind: sourceKind,
                sourceLocator: sourceLocator,
                normalizedSourceLocator: normalizedSourceLocator,
                embeddedAudioFileId: embeddedAudioFileId,
                lastAppliedRevisionId: lastAppliedRevisionId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cueSheetId,
                Value<String?> albumId = const Value.absent(),
                required String sourceKind,
                Value<String?> sourceLocator = const Value.absent(),
                Value<String?> normalizedSourceLocator = const Value.absent(),
                Value<String?> embeddedAudioFileId = const Value.absent(),
                Value<String?> lastAppliedRevisionId = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CueSheetsCompanion.insert(
                cueSheetId: cueSheetId,
                albumId: albumId,
                sourceKind: sourceKind,
                sourceLocator: sourceLocator,
                normalizedSourceLocator: normalizedSourceLocator,
                embeddedAudioFileId: embeddedAudioFileId,
                lastAppliedRevisionId: lastAppliedRevisionId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CueSheets, CueSheet>(table),
                  BaseReferences<_$SchemaV6Database, CueSheets, CueSheet>(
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

typedef $CueSheetsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      CueSheets,
      CueSheet,
      $CueSheetsFilterComposer,
      $CueSheetsOrderingComposer,
      $CueSheetsAnnotationComposer,
      $CueSheetsCreateCompanionBuilder,
      $CueSheetsUpdateCompanionBuilder,
      (CueSheet, BaseReferences<_$SchemaV6Database, CueSheets, CueSheet>),
      CueSheet,
      PrefetchHooks Function()
    >;
typedef $CueSheetRevisionsCreateCompanionBuilder =
    CueSheetRevisionsCompanion Function({
      required String revisionId,
      required String cueSheetId,
      required String contentHash,
      required String parserVersion,
      required String status,
      required String diagnosticsJson,
      required int parsedAt,
      required Uint8List rawContent,
      required String sourceTimeUnit,
      Value<String?> sourceEncoding,
      Value<int?> leadOutValue,
      Value<String?> albumMetadataJson,
      Value<int> rowid,
    });
typedef $CueSheetRevisionsUpdateCompanionBuilder =
    CueSheetRevisionsCompanion Function({
      Value<String> revisionId,
      Value<String> cueSheetId,
      Value<String> contentHash,
      Value<String> parserVersion,
      Value<String> status,
      Value<String> diagnosticsJson,
      Value<int> parsedAt,
      Value<Uint8List> rawContent,
      Value<String> sourceTimeUnit,
      Value<String?> sourceEncoding,
      Value<int?> leadOutValue,
      Value<String?> albumMetadataJson,
      Value<int> rowid,
    });

class $CueSheetRevisionsFilterComposer
    extends Composer<_$SchemaV6Database, CueSheetRevisions> {
  $CueSheetRevisionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagnosticsJson => $composableBuilder(
    column: $table.diagnosticsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parsedAt => $composableBuilder(
    column: $table.parsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get rawContent => $composableBuilder(
    column: $table.rawContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceTimeUnit => $composableBuilder(
    column: $table.sourceTimeUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEncoding => $composableBuilder(
    column: $table.sourceEncoding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leadOutValue => $composableBuilder(
    column: $table.leadOutValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumMetadataJson => $composableBuilder(
    column: $table.albumMetadataJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $CueSheetRevisionsOrderingComposer
    extends Composer<_$SchemaV6Database, CueSheetRevisions> {
  $CueSheetRevisionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagnosticsJson => $composableBuilder(
    column: $table.diagnosticsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parsedAt => $composableBuilder(
    column: $table.parsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get rawContent => $composableBuilder(
    column: $table.rawContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceTimeUnit => $composableBuilder(
    column: $table.sourceTimeUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEncoding => $composableBuilder(
    column: $table.sourceEncoding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leadOutValue => $composableBuilder(
    column: $table.leadOutValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumMetadataJson => $composableBuilder(
    column: $table.albumMetadataJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CueSheetRevisionsAnnotationComposer
    extends Composer<_$SchemaV6Database, CueSheetRevisions> {
  $CueSheetRevisionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parserVersion => $composableBuilder(
    column: $table.parserVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get diagnosticsJson => $composableBuilder(
    column: $table.diagnosticsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get parsedAt =>
      $composableBuilder(column: $table.parsedAt, builder: (column) => column);

  GeneratedColumn<Uint8List> get rawContent => $composableBuilder(
    column: $table.rawContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceTimeUnit => $composableBuilder(
    column: $table.sourceTimeUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceEncoding => $composableBuilder(
    column: $table.sourceEncoding,
    builder: (column) => column,
  );

  GeneratedColumn<int> get leadOutValue => $composableBuilder(
    column: $table.leadOutValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get albumMetadataJson => $composableBuilder(
    column: $table.albumMetadataJson,
    builder: (column) => column,
  );
}

class $CueSheetRevisionsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          CueSheetRevisions,
          CueSheetRevision,
          $CueSheetRevisionsFilterComposer,
          $CueSheetRevisionsOrderingComposer,
          $CueSheetRevisionsAnnotationComposer,
          $CueSheetRevisionsCreateCompanionBuilder,
          $CueSheetRevisionsUpdateCompanionBuilder,
          (
            CueSheetRevision,
            BaseReferences<
              _$SchemaV6Database,
              CueSheetRevisions,
              CueSheetRevision
            >,
          ),
          CueSheetRevision,
          PrefetchHooks Function()
        > {
  $CueSheetRevisionsTableManager(_$SchemaV6Database db, CueSheetRevisions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CueSheetRevisionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CueSheetRevisionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CueSheetRevisionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> revisionId = const Value.absent(),
                Value<String> cueSheetId = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> parserVersion = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> diagnosticsJson = const Value.absent(),
                Value<int> parsedAt = const Value.absent(),
                Value<Uint8List> rawContent = const Value.absent(),
                Value<String> sourceTimeUnit = const Value.absent(),
                Value<String?> sourceEncoding = const Value.absent(),
                Value<int?> leadOutValue = const Value.absent(),
                Value<String?> albumMetadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CueSheetRevisionsCompanion(
                revisionId: revisionId,
                cueSheetId: cueSheetId,
                contentHash: contentHash,
                parserVersion: parserVersion,
                status: status,
                diagnosticsJson: diagnosticsJson,
                parsedAt: parsedAt,
                rawContent: rawContent,
                sourceTimeUnit: sourceTimeUnit,
                sourceEncoding: sourceEncoding,
                leadOutValue: leadOutValue,
                albumMetadataJson: albumMetadataJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String revisionId,
                required String cueSheetId,
                required String contentHash,
                required String parserVersion,
                required String status,
                required String diagnosticsJson,
                required int parsedAt,
                required Uint8List rawContent,
                required String sourceTimeUnit,
                Value<String?> sourceEncoding = const Value.absent(),
                Value<int?> leadOutValue = const Value.absent(),
                Value<String?> albumMetadataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CueSheetRevisionsCompanion.insert(
                revisionId: revisionId,
                cueSheetId: cueSheetId,
                contentHash: contentHash,
                parserVersion: parserVersion,
                status: status,
                diagnosticsJson: diagnosticsJson,
                parsedAt: parsedAt,
                rawContent: rawContent,
                sourceTimeUnit: sourceTimeUnit,
                sourceEncoding: sourceEncoding,
                leadOutValue: leadOutValue,
                albumMetadataJson: albumMetadataJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CueSheetRevisions, CueSheetRevision>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    CueSheetRevisions,
                    CueSheetRevision
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $CueSheetRevisionsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      CueSheetRevisions,
      CueSheetRevision,
      $CueSheetRevisionsFilterComposer,
      $CueSheetRevisionsOrderingComposer,
      $CueSheetRevisionsAnnotationComposer,
      $CueSheetRevisionsCreateCompanionBuilder,
      $CueSheetRevisionsUpdateCompanionBuilder,
      (
        CueSheetRevision,
        BaseReferences<_$SchemaV6Database, CueSheetRevisions, CueSheetRevision>,
      ),
      CueSheetRevision,
      PrefetchHooks Function()
    >;
typedef $CueSheetFileReferencesCreateCompanionBuilder =
    CueSheetFileReferencesCompanion Function({
      required String fileReferenceId,
      required String revisionId,
      required int fileOrdinal,
      required String declaredFileName,
      required String fileType,
      Value<int> rowid,
    });
typedef $CueSheetFileReferencesUpdateCompanionBuilder =
    CueSheetFileReferencesCompanion Function({
      Value<String> fileReferenceId,
      Value<String> revisionId,
      Value<int> fileOrdinal,
      Value<String> declaredFileName,
      Value<String> fileType,
      Value<int> rowid,
    });

class $CueSheetFileReferencesFilterComposer
    extends Composer<_$SchemaV6Database, CueSheetFileReferences> {
  $CueSheetFileReferencesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fileReferenceId => $composableBuilder(
    column: $table.fileReferenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileOrdinal => $composableBuilder(
    column: $table.fileOrdinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get declaredFileName => $composableBuilder(
    column: $table.declaredFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnFilters(column),
  );
}

class $CueSheetFileReferencesOrderingComposer
    extends Composer<_$SchemaV6Database, CueSheetFileReferences> {
  $CueSheetFileReferencesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fileReferenceId => $composableBuilder(
    column: $table.fileReferenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileOrdinal => $composableBuilder(
    column: $table.fileOrdinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get declaredFileName => $composableBuilder(
    column: $table.declaredFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CueSheetFileReferencesAnnotationComposer
    extends Composer<_$SchemaV6Database, CueSheetFileReferences> {
  $CueSheetFileReferencesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fileReferenceId => $composableBuilder(
    column: $table.fileReferenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileOrdinal => $composableBuilder(
    column: $table.fileOrdinal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get declaredFileName => $composableBuilder(
    column: $table.declaredFileName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileType =>
      $composableBuilder(column: $table.fileType, builder: (column) => column);
}

class $CueSheetFileReferencesTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          CueSheetFileReferences,
          CueSheetFileReference,
          $CueSheetFileReferencesFilterComposer,
          $CueSheetFileReferencesOrderingComposer,
          $CueSheetFileReferencesAnnotationComposer,
          $CueSheetFileReferencesCreateCompanionBuilder,
          $CueSheetFileReferencesUpdateCompanionBuilder,
          (
            CueSheetFileReference,
            BaseReferences<
              _$SchemaV6Database,
              CueSheetFileReferences,
              CueSheetFileReference
            >,
          ),
          CueSheetFileReference,
          PrefetchHooks Function()
        > {
  $CueSheetFileReferencesTableManager(
    _$SchemaV6Database db,
    CueSheetFileReferences table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CueSheetFileReferencesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CueSheetFileReferencesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CueSheetFileReferencesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fileReferenceId = const Value.absent(),
                Value<String> revisionId = const Value.absent(),
                Value<int> fileOrdinal = const Value.absent(),
                Value<String> declaredFileName = const Value.absent(),
                Value<String> fileType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CueSheetFileReferencesCompanion(
                fileReferenceId: fileReferenceId,
                revisionId: revisionId,
                fileOrdinal: fileOrdinal,
                declaredFileName: declaredFileName,
                fileType: fileType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fileReferenceId,
                required String revisionId,
                required int fileOrdinal,
                required String declaredFileName,
                required String fileType,
                Value<int> rowid = const Value.absent(),
              }) => CueSheetFileReferencesCompanion.insert(
                fileReferenceId: fileReferenceId,
                revisionId: revisionId,
                fileOrdinal: fileOrdinal,
                declaredFileName: declaredFileName,
                fileType: fileType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CueSheetFileReferences, CueSheetFileReference>(
                    table,
                  ),
                  BaseReferences<
                    _$SchemaV6Database,
                    CueSheetFileReferences,
                    CueSheetFileReference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $CueSheetFileReferencesProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      CueSheetFileReferences,
      CueSheetFileReference,
      $CueSheetFileReferencesFilterComposer,
      $CueSheetFileReferencesOrderingComposer,
      $CueSheetFileReferencesAnnotationComposer,
      $CueSheetFileReferencesCreateCompanionBuilder,
      $CueSheetFileReferencesUpdateCompanionBuilder,
      (
        CueSheetFileReference,
        BaseReferences<
          _$SchemaV6Database,
          CueSheetFileReferences,
          CueSheetFileReference
        >,
      ),
      CueSheetFileReference,
      PrefetchHooks Function()
    >;
typedef $CueSheetTracksCreateCompanionBuilder =
    CueSheetTracksCompanion Function({
      required String cueSheetTrackId,
      required String revisionId,
      Value<String?> fileReferenceId,
      required int trackNumber,
      required String trackType,
      Value<int?> index00Value,
      required int index01Value,
      required String indexPositionsJson,
      Value<int?> pregapValue,
      Value<int?> postgapValue,
      Value<String?> title,
      Value<String?> performer,
      Value<String?> songwriter,
      Value<String?> isrc,
      Value<String?> flagsJson,
      Value<String?> remJson,
      Value<String?> diagnosticsJson,
      Value<int> rowid,
    });
typedef $CueSheetTracksUpdateCompanionBuilder =
    CueSheetTracksCompanion Function({
      Value<String> cueSheetTrackId,
      Value<String> revisionId,
      Value<String?> fileReferenceId,
      Value<int> trackNumber,
      Value<String> trackType,
      Value<int?> index00Value,
      Value<int> index01Value,
      Value<String> indexPositionsJson,
      Value<int?> pregapValue,
      Value<int?> postgapValue,
      Value<String?> title,
      Value<String?> performer,
      Value<String?> songwriter,
      Value<String?> isrc,
      Value<String?> flagsJson,
      Value<String?> remJson,
      Value<String?> diagnosticsJson,
      Value<int> rowid,
    });

class $CueSheetTracksFilterComposer
    extends Composer<_$SchemaV6Database, CueSheetTracks> {
  $CueSheetTracksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cueSheetTrackId => $composableBuilder(
    column: $table.cueSheetTrackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileReferenceId => $composableBuilder(
    column: $table.fileReferenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackType => $composableBuilder(
    column: $table.trackType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get index00Value => $composableBuilder(
    column: $table.index00Value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get index01Value => $composableBuilder(
    column: $table.index01Value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get indexPositionsJson => $composableBuilder(
    column: $table.indexPositionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pregapValue => $composableBuilder(
    column: $table.pregapValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get postgapValue => $composableBuilder(
    column: $table.postgapValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get performer => $composableBuilder(
    column: $table.performer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songwriter => $composableBuilder(
    column: $table.songwriter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get isrc => $composableBuilder(
    column: $table.isrc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flagsJson => $composableBuilder(
    column: $table.flagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remJson => $composableBuilder(
    column: $table.remJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagnosticsJson => $composableBuilder(
    column: $table.diagnosticsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $CueSheetTracksOrderingComposer
    extends Composer<_$SchemaV6Database, CueSheetTracks> {
  $CueSheetTracksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cueSheetTrackId => $composableBuilder(
    column: $table.cueSheetTrackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileReferenceId => $composableBuilder(
    column: $table.fileReferenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackType => $composableBuilder(
    column: $table.trackType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get index00Value => $composableBuilder(
    column: $table.index00Value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get index01Value => $composableBuilder(
    column: $table.index01Value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get indexPositionsJson => $composableBuilder(
    column: $table.indexPositionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pregapValue => $composableBuilder(
    column: $table.pregapValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get postgapValue => $composableBuilder(
    column: $table.postgapValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get performer => $composableBuilder(
    column: $table.performer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songwriter => $composableBuilder(
    column: $table.songwriter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get isrc => $composableBuilder(
    column: $table.isrc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flagsJson => $composableBuilder(
    column: $table.flagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remJson => $composableBuilder(
    column: $table.remJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagnosticsJson => $composableBuilder(
    column: $table.diagnosticsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CueSheetTracksAnnotationComposer
    extends Composer<_$SchemaV6Database, CueSheetTracks> {
  $CueSheetTracksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cueSheetTrackId => $composableBuilder(
    column: $table.cueSheetTrackId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileReferenceId => $composableBuilder(
    column: $table.fileReferenceId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackType =>
      $composableBuilder(column: $table.trackType, builder: (column) => column);

  GeneratedColumn<int> get index00Value => $composableBuilder(
    column: $table.index00Value,
    builder: (column) => column,
  );

  GeneratedColumn<int> get index01Value => $composableBuilder(
    column: $table.index01Value,
    builder: (column) => column,
  );

  GeneratedColumn<String> get indexPositionsJson => $composableBuilder(
    column: $table.indexPositionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pregapValue => $composableBuilder(
    column: $table.pregapValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get postgapValue => $composableBuilder(
    column: $table.postgapValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get performer =>
      $composableBuilder(column: $table.performer, builder: (column) => column);

  GeneratedColumn<String> get songwriter => $composableBuilder(
    column: $table.songwriter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get isrc =>
      $composableBuilder(column: $table.isrc, builder: (column) => column);

  GeneratedColumn<String> get flagsJson =>
      $composableBuilder(column: $table.flagsJson, builder: (column) => column);

  GeneratedColumn<String> get remJson =>
      $composableBuilder(column: $table.remJson, builder: (column) => column);

  GeneratedColumn<String> get diagnosticsJson => $composableBuilder(
    column: $table.diagnosticsJson,
    builder: (column) => column,
  );
}

class $CueSheetTracksTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          CueSheetTracks,
          CueSheetTrack,
          $CueSheetTracksFilterComposer,
          $CueSheetTracksOrderingComposer,
          $CueSheetTracksAnnotationComposer,
          $CueSheetTracksCreateCompanionBuilder,
          $CueSheetTracksUpdateCompanionBuilder,
          (
            CueSheetTrack,
            BaseReferences<_$SchemaV6Database, CueSheetTracks, CueSheetTrack>,
          ),
          CueSheetTrack,
          PrefetchHooks Function()
        > {
  $CueSheetTracksTableManager(_$SchemaV6Database db, CueSheetTracks table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CueSheetTracksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CueSheetTracksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CueSheetTracksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cueSheetTrackId = const Value.absent(),
                Value<String> revisionId = const Value.absent(),
                Value<String?> fileReferenceId = const Value.absent(),
                Value<int> trackNumber = const Value.absent(),
                Value<String> trackType = const Value.absent(),
                Value<int?> index00Value = const Value.absent(),
                Value<int> index01Value = const Value.absent(),
                Value<String> indexPositionsJson = const Value.absent(),
                Value<int?> pregapValue = const Value.absent(),
                Value<int?> postgapValue = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> performer = const Value.absent(),
                Value<String?> songwriter = const Value.absent(),
                Value<String?> isrc = const Value.absent(),
                Value<String?> flagsJson = const Value.absent(),
                Value<String?> remJson = const Value.absent(),
                Value<String?> diagnosticsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CueSheetTracksCompanion(
                cueSheetTrackId: cueSheetTrackId,
                revisionId: revisionId,
                fileReferenceId: fileReferenceId,
                trackNumber: trackNumber,
                trackType: trackType,
                index00Value: index00Value,
                index01Value: index01Value,
                indexPositionsJson: indexPositionsJson,
                pregapValue: pregapValue,
                postgapValue: postgapValue,
                title: title,
                performer: performer,
                songwriter: songwriter,
                isrc: isrc,
                flagsJson: flagsJson,
                remJson: remJson,
                diagnosticsJson: diagnosticsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cueSheetTrackId,
                required String revisionId,
                Value<String?> fileReferenceId = const Value.absent(),
                required int trackNumber,
                required String trackType,
                Value<int?> index00Value = const Value.absent(),
                required int index01Value,
                required String indexPositionsJson,
                Value<int?> pregapValue = const Value.absent(),
                Value<int?> postgapValue = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> performer = const Value.absent(),
                Value<String?> songwriter = const Value.absent(),
                Value<String?> isrc = const Value.absent(),
                Value<String?> flagsJson = const Value.absent(),
                Value<String?> remJson = const Value.absent(),
                Value<String?> diagnosticsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CueSheetTracksCompanion.insert(
                cueSheetTrackId: cueSheetTrackId,
                revisionId: revisionId,
                fileReferenceId: fileReferenceId,
                trackNumber: trackNumber,
                trackType: trackType,
                index00Value: index00Value,
                index01Value: index01Value,
                indexPositionsJson: indexPositionsJson,
                pregapValue: pregapValue,
                postgapValue: postgapValue,
                title: title,
                performer: performer,
                songwriter: songwriter,
                isrc: isrc,
                flagsJson: flagsJson,
                remJson: remJson,
                diagnosticsJson: diagnosticsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CueSheetTracks, CueSheetTrack>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    CueSheetTracks,
                    CueSheetTrack
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $CueSheetTracksProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      CueSheetTracks,
      CueSheetTrack,
      $CueSheetTracksFilterComposer,
      $CueSheetTracksOrderingComposer,
      $CueSheetTracksAnnotationComposer,
      $CueSheetTracksCreateCompanionBuilder,
      $CueSheetTracksUpdateCompanionBuilder,
      (
        CueSheetTrack,
        BaseReferences<_$SchemaV6Database, CueSheetTracks, CueSheetTrack>,
      ),
      CueSheetTrack,
      PrefetchHooks Function()
    >;
typedef $TrackAudioFileSegmentsCreateCompanionBuilder =
    TrackAudioFileSegmentsCompanion Function({
      required String segmentId,
      required String trackId,
      required String audioFileId,
      Value<String?> cueSheetTrackId,
      Value<int?> startSample,
      Value<int?> endSample,
      Value<int> isActive,
      required int createdAt,
      Value<int> rowid,
    });
typedef $TrackAudioFileSegmentsUpdateCompanionBuilder =
    TrackAudioFileSegmentsCompanion Function({
      Value<String> segmentId,
      Value<String> trackId,
      Value<String> audioFileId,
      Value<String?> cueSheetTrackId,
      Value<int?> startSample,
      Value<int?> endSample,
      Value<int> isActive,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $TrackAudioFileSegmentsFilterComposer
    extends Composer<_$SchemaV6Database, TrackAudioFileSegments> {
  $TrackAudioFileSegmentsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get segmentId => $composableBuilder(
    column: $table.segmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cueSheetTrackId => $composableBuilder(
    column: $table.cueSheetTrackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startSample => $composableBuilder(
    column: $table.startSample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endSample => $composableBuilder(
    column: $table.endSample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackAudioFileSegmentsOrderingComposer
    extends Composer<_$SchemaV6Database, TrackAudioFileSegments> {
  $TrackAudioFileSegmentsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get segmentId => $composableBuilder(
    column: $table.segmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cueSheetTrackId => $composableBuilder(
    column: $table.cueSheetTrackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startSample => $composableBuilder(
    column: $table.startSample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endSample => $composableBuilder(
    column: $table.endSample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackAudioFileSegmentsAnnotationComposer
    extends Composer<_$SchemaV6Database, TrackAudioFileSegments> {
  $TrackAudioFileSegmentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get segmentId =>
      $composableBuilder(column: $table.segmentId, builder: (column) => column);

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cueSheetTrackId => $composableBuilder(
    column: $table.cueSheetTrackId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startSample => $composableBuilder(
    column: $table.startSample,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endSample =>
      $composableBuilder(column: $table.endSample, builder: (column) => column);

  GeneratedColumn<int> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $TrackAudioFileSegmentsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          TrackAudioFileSegments,
          TrackAudioFileSegment,
          $TrackAudioFileSegmentsFilterComposer,
          $TrackAudioFileSegmentsOrderingComposer,
          $TrackAudioFileSegmentsAnnotationComposer,
          $TrackAudioFileSegmentsCreateCompanionBuilder,
          $TrackAudioFileSegmentsUpdateCompanionBuilder,
          (
            TrackAudioFileSegment,
            BaseReferences<
              _$SchemaV6Database,
              TrackAudioFileSegments,
              TrackAudioFileSegment
            >,
          ),
          TrackAudioFileSegment,
          PrefetchHooks Function()
        > {
  $TrackAudioFileSegmentsTableManager(
    _$SchemaV6Database db,
    TrackAudioFileSegments table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackAudioFileSegmentsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackAudioFileSegmentsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrackAudioFileSegmentsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> segmentId = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<String> audioFileId = const Value.absent(),
                Value<String?> cueSheetTrackId = const Value.absent(),
                Value<int?> startSample = const Value.absent(),
                Value<int?> endSample = const Value.absent(),
                Value<int> isActive = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackAudioFileSegmentsCompanion(
                segmentId: segmentId,
                trackId: trackId,
                audioFileId: audioFileId,
                cueSheetTrackId: cueSheetTrackId,
                startSample: startSample,
                endSample: endSample,
                isActive: isActive,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String segmentId,
                required String trackId,
                required String audioFileId,
                Value<String?> cueSheetTrackId = const Value.absent(),
                Value<int?> startSample = const Value.absent(),
                Value<int?> endSample = const Value.absent(),
                Value<int> isActive = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TrackAudioFileSegmentsCompanion.insert(
                segmentId: segmentId,
                trackId: trackId,
                audioFileId: audioFileId,
                cueSheetTrackId: cueSheetTrackId,
                startSample: startSample,
                endSample: endSample,
                isActive: isActive,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackAudioFileSegments, TrackAudioFileSegment>(
                    table,
                  ),
                  BaseReferences<
                    _$SchemaV6Database,
                    TrackAudioFileSegments,
                    TrackAudioFileSegment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TrackAudioFileSegmentsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      TrackAudioFileSegments,
      TrackAudioFileSegment,
      $TrackAudioFileSegmentsFilterComposer,
      $TrackAudioFileSegmentsOrderingComposer,
      $TrackAudioFileSegmentsAnnotationComposer,
      $TrackAudioFileSegmentsCreateCompanionBuilder,
      $TrackAudioFileSegmentsUpdateCompanionBuilder,
      (
        TrackAudioFileSegment,
        BaseReferences<
          _$SchemaV6Database,
          TrackAudioFileSegments,
          TrackAudioFileSegment
        >,
      ),
      TrackAudioFileSegment,
      PrefetchHooks Function()
    >;
typedef $TrackMetadataCreateCompanionBuilder = TrackMetadataCompanion Function({
  required String trackId,
  Value<String?> title,
  Value<String?> titleOrigin,
  Value<String?> titleSourceSegmentId,
  Value<int?> year,
  Value<String?> yearOrigin,
  Value<String?> yearSourceSegmentId,
  Value<String?> genre,
  Value<String?> genreOrigin,
  Value<String?> genreSourceSegmentId,
  Value<String?> comment,
  Value<String?> commentOrigin,
  Value<String?> commentSourceSegmentId,
  Value<String?> artworkAssetId,
  Value<String?> artworkOrigin,
  Value<String?> artworkSourceSegmentId,
  required int updatedAt,
  Value<int> rowid,
});
typedef $TrackMetadataUpdateCompanionBuilder = TrackMetadataCompanion Function({
  Value<String> trackId,
  Value<String?> title,
  Value<String?> titleOrigin,
  Value<String?> titleSourceSegmentId,
  Value<int?> year,
  Value<String?> yearOrigin,
  Value<String?> yearSourceSegmentId,
  Value<String?> genre,
  Value<String?> genreOrigin,
  Value<String?> genreSourceSegmentId,
  Value<String?> comment,
  Value<String?> commentOrigin,
  Value<String?> commentSourceSegmentId,
  Value<String?> artworkAssetId,
  Value<String?> artworkOrigin,
  Value<String?> artworkSourceSegmentId,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $TrackMetadataFilterComposer
    extends Composer<_$SchemaV6Database, TrackMetadata> {
  $TrackMetadataFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleOrigin => $composableBuilder(
    column: $table.titleOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleSourceSegmentId => $composableBuilder(
    column: $table.titleSourceSegmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get yearOrigin => $composableBuilder(
    column: $table.yearOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get yearSourceSegmentId => $composableBuilder(
    column: $table.yearSourceSegmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genreOrigin => $composableBuilder(
    column: $table.genreOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genreSourceSegmentId => $composableBuilder(
    column: $table.genreSourceSegmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commentOrigin => $composableBuilder(
    column: $table.commentOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commentSourceSegmentId => $composableBuilder(
    column: $table.commentSourceSegmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artworkAssetId => $composableBuilder(
    column: $table.artworkAssetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artworkOrigin => $composableBuilder(
    column: $table.artworkOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artworkSourceSegmentId => $composableBuilder(
    column: $table.artworkSourceSegmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackMetadataOrderingComposer
    extends Composer<_$SchemaV6Database, TrackMetadata> {
  $TrackMetadataOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleOrigin => $composableBuilder(
    column: $table.titleOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleSourceSegmentId => $composableBuilder(
    column: $table.titleSourceSegmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yearOrigin => $composableBuilder(
    column: $table.yearOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yearSourceSegmentId => $composableBuilder(
    column: $table.yearSourceSegmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genreOrigin => $composableBuilder(
    column: $table.genreOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genreSourceSegmentId => $composableBuilder(
    column: $table.genreSourceSegmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commentOrigin => $composableBuilder(
    column: $table.commentOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commentSourceSegmentId => $composableBuilder(
    column: $table.commentSourceSegmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artworkAssetId => $composableBuilder(
    column: $table.artworkAssetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artworkOrigin => $composableBuilder(
    column: $table.artworkOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artworkSourceSegmentId => $composableBuilder(
    column: $table.artworkSourceSegmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackMetadataAnnotationComposer
    extends Composer<_$SchemaV6Database, TrackMetadata> {
  $TrackMetadataAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get titleOrigin => $composableBuilder(
    column: $table.titleOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleSourceSegmentId => $composableBuilder(
    column: $table.titleSourceSegmentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get yearOrigin => $composableBuilder(
    column: $table.yearOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get yearSourceSegmentId => $composableBuilder(
    column: $table.yearSourceSegmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get genreOrigin => $composableBuilder(
    column: $table.genreOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genreSourceSegmentId => $composableBuilder(
    column: $table.genreSourceSegmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);

  GeneratedColumn<String> get commentOrigin => $composableBuilder(
    column: $table.commentOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get commentSourceSegmentId => $composableBuilder(
    column: $table.commentSourceSegmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artworkAssetId => $composableBuilder(
    column: $table.artworkAssetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artworkOrigin => $composableBuilder(
    column: $table.artworkOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artworkSourceSegmentId => $composableBuilder(
    column: $table.artworkSourceSegmentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $TrackMetadataTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          TrackMetadata,
          TrackMetadataData,
          $TrackMetadataFilterComposer,
          $TrackMetadataOrderingComposer,
          $TrackMetadataAnnotationComposer,
          $TrackMetadataCreateCompanionBuilder,
          $TrackMetadataUpdateCompanionBuilder,
          (
            TrackMetadataData,
            BaseReferences<
              _$SchemaV6Database,
              TrackMetadata,
              TrackMetadataData
            >,
          ),
          TrackMetadataData,
          PrefetchHooks Function()
        > {
  $TrackMetadataTableManager(_$SchemaV6Database db, TrackMetadata table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackMetadataFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackMetadataOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrackMetadataAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> titleOrigin = const Value.absent(),
                Value<String?> titleSourceSegmentId = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> yearOrigin = const Value.absent(),
                Value<String?> yearSourceSegmentId = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<String?> genreOrigin = const Value.absent(),
                Value<String?> genreSourceSegmentId = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<String?> commentOrigin = const Value.absent(),
                Value<String?> commentSourceSegmentId = const Value.absent(),
                Value<String?> artworkAssetId = const Value.absent(),
                Value<String?> artworkOrigin = const Value.absent(),
                Value<String?> artworkSourceSegmentId = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackMetadataCompanion(
                trackId: trackId,
                title: title,
                titleOrigin: titleOrigin,
                titleSourceSegmentId: titleSourceSegmentId,
                year: year,
                yearOrigin: yearOrigin,
                yearSourceSegmentId: yearSourceSegmentId,
                genre: genre,
                genreOrigin: genreOrigin,
                genreSourceSegmentId: genreSourceSegmentId,
                comment: comment,
                commentOrigin: commentOrigin,
                commentSourceSegmentId: commentSourceSegmentId,
                artworkAssetId: artworkAssetId,
                artworkOrigin: artworkOrigin,
                artworkSourceSegmentId: artworkSourceSegmentId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                Value<String?> title = const Value.absent(),
                Value<String?> titleOrigin = const Value.absent(),
                Value<String?> titleSourceSegmentId = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> yearOrigin = const Value.absent(),
                Value<String?> yearSourceSegmentId = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<String?> genreOrigin = const Value.absent(),
                Value<String?> genreSourceSegmentId = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<String?> commentOrigin = const Value.absent(),
                Value<String?> commentSourceSegmentId = const Value.absent(),
                Value<String?> artworkAssetId = const Value.absent(),
                Value<String?> artworkOrigin = const Value.absent(),
                Value<String?> artworkSourceSegmentId = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TrackMetadataCompanion.insert(
                trackId: trackId,
                title: title,
                titleOrigin: titleOrigin,
                titleSourceSegmentId: titleSourceSegmentId,
                year: year,
                yearOrigin: yearOrigin,
                yearSourceSegmentId: yearSourceSegmentId,
                genre: genre,
                genreOrigin: genreOrigin,
                genreSourceSegmentId: genreSourceSegmentId,
                comment: comment,
                commentOrigin: commentOrigin,
                commentSourceSegmentId: commentSourceSegmentId,
                artworkAssetId: artworkAssetId,
                artworkOrigin: artworkOrigin,
                artworkSourceSegmentId: artworkSourceSegmentId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackMetadata, TrackMetadataData>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    TrackMetadata,
                    TrackMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TrackMetadataProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      TrackMetadata,
      TrackMetadataData,
      $TrackMetadataFilterComposer,
      $TrackMetadataOrderingComposer,
      $TrackMetadataAnnotationComposer,
      $TrackMetadataCreateCompanionBuilder,
      $TrackMetadataUpdateCompanionBuilder,
      (
        TrackMetadataData,
        BaseReferences<_$SchemaV6Database, TrackMetadata, TrackMetadataData>,
      ),
      TrackMetadataData,
      PrefetchHooks Function()
    >;
typedef $ArtistsCreateCompanionBuilder = ArtistsCompanion Function({
  required String artistId,
  required String name,
  required String normalizedName,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $ArtistsUpdateCompanionBuilder = ArtistsCompanion Function({
  Value<String> artistId,
  Value<String> name,
  Value<String> normalizedName,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $ArtistsFilterComposer extends Composer<_$SchemaV6Database, Artists> {
  $ArtistsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get artistId => $composableBuilder(
    column: $table.artistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $ArtistsOrderingComposer extends Composer<_$SchemaV6Database, Artists> {
  $ArtistsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get artistId => $composableBuilder(
    column: $table.artistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ArtistsAnnotationComposer extends Composer<_$SchemaV6Database, Artists> {
  $ArtistsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get artistId =>
      $composableBuilder(column: $table.artistId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $ArtistsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          Artists,
          Artist,
          $ArtistsFilterComposer,
          $ArtistsOrderingComposer,
          $ArtistsAnnotationComposer,
          $ArtistsCreateCompanionBuilder,
          $ArtistsUpdateCompanionBuilder,
          (Artist, BaseReferences<_$SchemaV6Database, Artists, Artist>),
          Artist,
          PrefetchHooks Function()
        > {
  $ArtistsTableManager(_$SchemaV6Database db, Artists table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ArtistsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ArtistsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ArtistsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> artistId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtistsCompanion(
                artistId: artistId,
                name: name,
                normalizedName: normalizedName,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String artistId,
                required String name,
                required String normalizedName,
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ArtistsCompanion.insert(
                artistId: artistId,
                name: name,
                normalizedName: normalizedName,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Artists, Artist>(table),
                  BaseReferences<_$SchemaV6Database, Artists, Artist>(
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

typedef $ArtistsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      Artists,
      Artist,
      $ArtistsFilterComposer,
      $ArtistsOrderingComposer,
      $ArtistsAnnotationComposer,
      $ArtistsCreateCompanionBuilder,
      $ArtistsUpdateCompanionBuilder,
      (Artist, BaseReferences<_$SchemaV6Database, Artists, Artist>),
      Artist,
      PrefetchHooks Function()
    >;
typedef $TrackArtistsCreateCompanionBuilder = TrackArtistsCompanion Function({
  required String trackId,
  required String artistId,
  required String role,
  Value<int> position,
  required String origin,
  Value<String?> sourceSegmentId,
  Value<int> rowid,
});
typedef $TrackArtistsUpdateCompanionBuilder = TrackArtistsCompanion Function({
  Value<String> trackId,
  Value<String> artistId,
  Value<String> role,
  Value<int> position,
  Value<String> origin,
  Value<String?> sourceSegmentId,
  Value<int> rowid,
});

class $TrackArtistsFilterComposer
    extends Composer<_$SchemaV6Database, TrackArtists> {
  $TrackArtistsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artistId => $composableBuilder(
    column: $table.artistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceSegmentId => $composableBuilder(
    column: $table.sourceSegmentId,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackArtistsOrderingComposer
    extends Composer<_$SchemaV6Database, TrackArtists> {
  $TrackArtistsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artistId => $composableBuilder(
    column: $table.artistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceSegmentId => $composableBuilder(
    column: $table.sourceSegmentId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackArtistsAnnotationComposer
    extends Composer<_$SchemaV6Database, TrackArtists> {
  $TrackArtistsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get artistId =>
      $composableBuilder(column: $table.artistId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get sourceSegmentId => $composableBuilder(
    column: $table.sourceSegmentId,
    builder: (column) => column,
  );
}

class $TrackArtistsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          TrackArtists,
          TrackArtist,
          $TrackArtistsFilterComposer,
          $TrackArtistsOrderingComposer,
          $TrackArtistsAnnotationComposer,
          $TrackArtistsCreateCompanionBuilder,
          $TrackArtistsUpdateCompanionBuilder,
          (
            TrackArtist,
            BaseReferences<_$SchemaV6Database, TrackArtists, TrackArtist>,
          ),
          TrackArtist,
          PrefetchHooks Function()
        > {
  $TrackArtistsTableManager(_$SchemaV6Database db, TrackArtists table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackArtistsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackArtistsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrackArtistsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> artistId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> sourceSegmentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackArtistsCompanion(
                trackId: trackId,
                artistId: artistId,
                role: role,
                position: position,
                origin: origin,
                sourceSegmentId: sourceSegmentId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String artistId,
                required String role,
                Value<int> position = const Value.absent(),
                required String origin,
                Value<String?> sourceSegmentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackArtistsCompanion.insert(
                trackId: trackId,
                artistId: artistId,
                role: role,
                position: position,
                origin: origin,
                sourceSegmentId: sourceSegmentId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackArtists, TrackArtist>(table),
                  BaseReferences<_$SchemaV6Database, TrackArtists, TrackArtist>(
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

typedef $TrackArtistsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      TrackArtists,
      TrackArtist,
      $TrackArtistsFilterComposer,
      $TrackArtistsOrderingComposer,
      $TrackArtistsAnnotationComposer,
      $TrackArtistsCreateCompanionBuilder,
      $TrackArtistsUpdateCompanionBuilder,
      (
        TrackArtist,
        BaseReferences<_$SchemaV6Database, TrackArtists, TrackArtist>,
      ),
      TrackArtist,
      PrefetchHooks Function()
    >;
typedef $TrackAlbumsCreateCompanionBuilder = TrackAlbumsCompanion Function({
  required String trackAlbumId,
  required String trackId,
  required String albumId,
  Value<int?> discNumber,
  Value<int?> trackNumber,
  required String origin,
  Value<String?> sourceSegmentId,
  Value<int> rowid,
});
typedef $TrackAlbumsUpdateCompanionBuilder = TrackAlbumsCompanion Function({
  Value<String> trackAlbumId,
  Value<String> trackId,
  Value<String> albumId,
  Value<int?> discNumber,
  Value<int?> trackNumber,
  Value<String> origin,
  Value<String?> sourceSegmentId,
  Value<int> rowid,
});

class $TrackAlbumsFilterComposer
    extends Composer<_$SchemaV6Database, TrackAlbums> {
  $TrackAlbumsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackAlbumId => $composableBuilder(
    column: $table.trackAlbumId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceSegmentId => $composableBuilder(
    column: $table.sourceSegmentId,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackAlbumsOrderingComposer
    extends Composer<_$SchemaV6Database, TrackAlbums> {
  $TrackAlbumsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackAlbumId => $composableBuilder(
    column: $table.trackAlbumId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceSegmentId => $composableBuilder(
    column: $table.sourceSegmentId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackAlbumsAnnotationComposer
    extends Composer<_$SchemaV6Database, TrackAlbums> {
  $TrackAlbumsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackAlbumId => $composableBuilder(
    column: $table.trackAlbumId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get albumId =>
      $composableBuilder(column: $table.albumId, builder: (column) => column);

  GeneratedColumn<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get sourceSegmentId => $composableBuilder(
    column: $table.sourceSegmentId,
    builder: (column) => column,
  );
}

class $TrackAlbumsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          TrackAlbums,
          TrackAlbum,
          $TrackAlbumsFilterComposer,
          $TrackAlbumsOrderingComposer,
          $TrackAlbumsAnnotationComposer,
          $TrackAlbumsCreateCompanionBuilder,
          $TrackAlbumsUpdateCompanionBuilder,
          (
            TrackAlbum,
            BaseReferences<_$SchemaV6Database, TrackAlbums, TrackAlbum>,
          ),
          TrackAlbum,
          PrefetchHooks Function()
        > {
  $TrackAlbumsTableManager(_$SchemaV6Database db, TrackAlbums table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackAlbumsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackAlbumsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrackAlbumsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackAlbumId = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<String> albumId = const Value.absent(),
                Value<int?> discNumber = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> sourceSegmentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackAlbumsCompanion(
                trackAlbumId: trackAlbumId,
                trackId: trackId,
                albumId: albumId,
                discNumber: discNumber,
                trackNumber: trackNumber,
                origin: origin,
                sourceSegmentId: sourceSegmentId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackAlbumId,
                required String trackId,
                required String albumId,
                Value<int?> discNumber = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                required String origin,
                Value<String?> sourceSegmentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackAlbumsCompanion.insert(
                trackAlbumId: trackAlbumId,
                trackId: trackId,
                albumId: albumId,
                discNumber: discNumber,
                trackNumber: trackNumber,
                origin: origin,
                sourceSegmentId: sourceSegmentId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackAlbums, TrackAlbum>(table),
                  BaseReferences<_$SchemaV6Database, TrackAlbums, TrackAlbum>(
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

typedef $TrackAlbumsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      TrackAlbums,
      TrackAlbum,
      $TrackAlbumsFilterComposer,
      $TrackAlbumsOrderingComposer,
      $TrackAlbumsAnnotationComposer,
      $TrackAlbumsCreateCompanionBuilder,
      $TrackAlbumsUpdateCompanionBuilder,
      (TrackAlbum, BaseReferences<_$SchemaV6Database, TrackAlbums, TrackAlbum>),
      TrackAlbum,
      PrefetchHooks Function()
    >;
typedef $AlbumArtistsCreateCompanionBuilder = AlbumArtistsCompanion Function({
  required String albumId,
  required String artistId,
  required String role,
  Value<int> position,
  required String origin,
  Value<String?> sourceCueRevisionId,
  Value<int> rowid,
});
typedef $AlbumArtistsUpdateCompanionBuilder = AlbumArtistsCompanion Function({
  Value<String> albumId,
  Value<String> artistId,
  Value<String> role,
  Value<int> position,
  Value<String> origin,
  Value<String?> sourceCueRevisionId,
  Value<int> rowid,
});

class $AlbumArtistsFilterComposer
    extends Composer<_$SchemaV6Database, AlbumArtists> {
  $AlbumArtistsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artistId => $composableBuilder(
    column: $table.artistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceCueRevisionId => $composableBuilder(
    column: $table.sourceCueRevisionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $AlbumArtistsOrderingComposer
    extends Composer<_$SchemaV6Database, AlbumArtists> {
  $AlbumArtistsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artistId => $composableBuilder(
    column: $table.artistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceCueRevisionId => $composableBuilder(
    column: $table.sourceCueRevisionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AlbumArtistsAnnotationComposer
    extends Composer<_$SchemaV6Database, AlbumArtists> {
  $AlbumArtistsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get albumId =>
      $composableBuilder(column: $table.albumId, builder: (column) => column);

  GeneratedColumn<String> get artistId =>
      $composableBuilder(column: $table.artistId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get sourceCueRevisionId => $composableBuilder(
    column: $table.sourceCueRevisionId,
    builder: (column) => column,
  );
}

class $AlbumArtistsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          AlbumArtists,
          AlbumArtist,
          $AlbumArtistsFilterComposer,
          $AlbumArtistsOrderingComposer,
          $AlbumArtistsAnnotationComposer,
          $AlbumArtistsCreateCompanionBuilder,
          $AlbumArtistsUpdateCompanionBuilder,
          (
            AlbumArtist,
            BaseReferences<_$SchemaV6Database, AlbumArtists, AlbumArtist>,
          ),
          AlbumArtist,
          PrefetchHooks Function()
        > {
  $AlbumArtistsTableManager(_$SchemaV6Database db, AlbumArtists table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AlbumArtistsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AlbumArtistsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AlbumArtistsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> albumId = const Value.absent(),
                Value<String> artistId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> origin = const Value.absent(),
                Value<String?> sourceCueRevisionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumArtistsCompanion(
                albumId: albumId,
                artistId: artistId,
                role: role,
                position: position,
                origin: origin,
                sourceCueRevisionId: sourceCueRevisionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String albumId,
                required String artistId,
                required String role,
                Value<int> position = const Value.absent(),
                required String origin,
                Value<String?> sourceCueRevisionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumArtistsCompanion.insert(
                albumId: albumId,
                artistId: artistId,
                role: role,
                position: position,
                origin: origin,
                sourceCueRevisionId: sourceCueRevisionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AlbumArtists, AlbumArtist>(table),
                  BaseReferences<_$SchemaV6Database, AlbumArtists, AlbumArtist>(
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

typedef $AlbumArtistsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      AlbumArtists,
      AlbumArtist,
      $AlbumArtistsFilterComposer,
      $AlbumArtistsOrderingComposer,
      $AlbumArtistsAnnotationComposer,
      $AlbumArtistsCreateCompanionBuilder,
      $AlbumArtistsUpdateCompanionBuilder,
      (
        AlbumArtist,
        BaseReferences<_$SchemaV6Database, AlbumArtists, AlbumArtist>,
      ),
      AlbumArtist,
      PrefetchHooks Function()
    >;
typedef $PlaylistsCreateCompanionBuilder = PlaylistsCompanion Function({
  required String playlistId,
  required String name,
  Value<String?> description,
  required int createdAt,
  required int updatedAt,
  Value<int> isDeleted,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $PlaylistsUpdateCompanionBuilder = PlaylistsCompanion Function({
  Value<String> playlistId,
  Value<String> name,
  Value<String?> description,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> isDeleted,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $PlaylistsFilterComposer extends Composer<_$SchemaV6Database, Playlists> {
  $PlaylistsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $PlaylistsOrderingComposer
    extends Composer<_$SchemaV6Database, Playlists> {
  $PlaylistsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PlaylistsAnnotationComposer
    extends Composer<_$SchemaV6Database, Playlists> {
  $PlaylistsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $PlaylistsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          Playlists,
          Playlist,
          $PlaylistsFilterComposer,
          $PlaylistsOrderingComposer,
          $PlaylistsAnnotationComposer,
          $PlaylistsCreateCompanionBuilder,
          $PlaylistsUpdateCompanionBuilder,
          (Playlist, BaseReferences<_$SchemaV6Database, Playlists, Playlist>),
          Playlist,
          PrefetchHooks Function()
        > {
  $PlaylistsTableManager(_$SchemaV6Database db, Playlists table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PlaylistsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PlaylistsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PlaylistsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> playlistId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> isDeleted = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistsCompanion(
                playlistId: playlistId,
                name: name,
                description: description,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String playlistId,
                required String name,
                Value<String?> description = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> isDeleted = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistsCompanion.insert(
                playlistId: playlistId,
                name: name,
                description: description,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Playlists, Playlist>(table),
                  BaseReferences<_$SchemaV6Database, Playlists, Playlist>(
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

typedef $PlaylistsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      Playlists,
      Playlist,
      $PlaylistsFilterComposer,
      $PlaylistsOrderingComposer,
      $PlaylistsAnnotationComposer,
      $PlaylistsCreateCompanionBuilder,
      $PlaylistsUpdateCompanionBuilder,
      (Playlist, BaseReferences<_$SchemaV6Database, Playlists, Playlist>),
      Playlist,
      PrefetchHooks Function()
    >;
typedef $PlaylistItemsCreateCompanionBuilder = PlaylistItemsCompanion Function({
  required String playlistItemId,
  required String playlistId,
  required String trackId,
  required int position,
  required int addedAt,
  Value<int> rowid,
});
typedef $PlaylistItemsUpdateCompanionBuilder = PlaylistItemsCompanion Function({
  Value<String> playlistItemId,
  Value<String> playlistId,
  Value<String> trackId,
  Value<int> position,
  Value<int> addedAt,
  Value<int> rowid,
});

class $PlaylistItemsFilterComposer
    extends Composer<_$SchemaV6Database, PlaylistItems> {
  $PlaylistItemsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get playlistItemId => $composableBuilder(
    column: $table.playlistItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $PlaylistItemsOrderingComposer
    extends Composer<_$SchemaV6Database, PlaylistItems> {
  $PlaylistItemsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get playlistItemId => $composableBuilder(
    column: $table.playlistItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PlaylistItemsAnnotationComposer
    extends Composer<_$SchemaV6Database, PlaylistItems> {
  $PlaylistItemsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get playlistItemId => $composableBuilder(
    column: $table.playlistItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $PlaylistItemsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          PlaylistItems,
          PlaylistItem,
          $PlaylistItemsFilterComposer,
          $PlaylistItemsOrderingComposer,
          $PlaylistItemsAnnotationComposer,
          $PlaylistItemsCreateCompanionBuilder,
          $PlaylistItemsUpdateCompanionBuilder,
          (
            PlaylistItem,
            BaseReferences<_$SchemaV6Database, PlaylistItems, PlaylistItem>,
          ),
          PlaylistItem,
          PrefetchHooks Function()
        > {
  $PlaylistItemsTableManager(_$SchemaV6Database db, PlaylistItems table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PlaylistItemsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PlaylistItemsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PlaylistItemsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> playlistItemId = const Value.absent(),
                Value<String> playlistId = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistItemsCompanion(
                playlistItemId: playlistItemId,
                playlistId: playlistId,
                trackId: trackId,
                position: position,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String playlistItemId,
                required String playlistId,
                required String trackId,
                required int position,
                required int addedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlaylistItemsCompanion.insert(
                playlistItemId: playlistItemId,
                playlistId: playlistId,
                trackId: trackId,
                position: position,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PlaylistItems, PlaylistItem>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    PlaylistItems,
                    PlaylistItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PlaylistItemsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      PlaylistItems,
      PlaylistItem,
      $PlaylistItemsFilterComposer,
      $PlaylistItemsOrderingComposer,
      $PlaylistItemsAnnotationComposer,
      $PlaylistItemsCreateCompanionBuilder,
      $PlaylistItemsUpdateCompanionBuilder,
      (
        PlaylistItem,
        BaseReferences<_$SchemaV6Database, PlaylistItems, PlaylistItem>,
      ),
      PlaylistItem,
      PrefetchHooks Function()
    >;
typedef $TagsCreateCompanionBuilder = TagsCompanion Function({
  required String tagId,
  required String name,
  required String normalizedName,
  Value<String?> color,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $TagsUpdateCompanionBuilder = TagsCompanion Function({
  Value<String> tagId,
  Value<String> name,
  Value<String> normalizedName,
  Value<String?> color,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $TagsFilterComposer extends Composer<_$SchemaV6Database, Tags> {
  $TagsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TagsOrderingComposer extends Composer<_$SchemaV6Database, Tags> {
  $TagsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TagsAnnotationComposer extends Composer<_$SchemaV6Database, Tags> {
  $TagsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $TagsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          Tags,
          Tag,
          $TagsFilterComposer,
          $TagsOrderingComposer,
          $TagsAnnotationComposer,
          $TagsCreateCompanionBuilder,
          $TagsUpdateCompanionBuilder,
          (Tag, BaseReferences<_$SchemaV6Database, Tags, Tag>),
          Tag,
          PrefetchHooks Function()
        > {
  $TagsTableManager(_$SchemaV6Database db, Tags table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TagsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TagsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TagsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tagId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                tagId: tagId,
                name: name,
                normalizedName: normalizedName,
                color: color,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tagId,
                required String name,
                required String normalizedName,
                Value<String?> color = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                tagId: tagId,
                name: name,
                normalizedName: normalizedName,
                color: color,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Tags, Tag>(table),
                  BaseReferences<_$SchemaV6Database, Tags, Tag>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TagsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      Tags,
      Tag,
      $TagsFilterComposer,
      $TagsOrderingComposer,
      $TagsAnnotationComposer,
      $TagsCreateCompanionBuilder,
      $TagsUpdateCompanionBuilder,
      (Tag, BaseReferences<_$SchemaV6Database, Tags, Tag>),
      Tag,
      PrefetchHooks Function()
    >;
typedef $TrackTagsCreateCompanionBuilder = TrackTagsCompanion Function({
  required String trackId,
  required String tagId,
  required int assignedAt,
  Value<int> rowid,
});
typedef $TrackTagsUpdateCompanionBuilder = TrackTagsCompanion Function({
  Value<String> trackId,
  Value<String> tagId,
  Value<int> assignedAt,
  Value<int> rowid,
});

class $TrackTagsFilterComposer extends Composer<_$SchemaV6Database, TrackTags> {
  $TrackTagsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get assignedAt => $composableBuilder(
    column: $table.assignedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackTagsOrderingComposer
    extends Composer<_$SchemaV6Database, TrackTags> {
  $TrackTagsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get assignedAt => $composableBuilder(
    column: $table.assignedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackTagsAnnotationComposer
    extends Composer<_$SchemaV6Database, TrackTags> {
  $TrackTagsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);

  GeneratedColumn<int> get assignedAt => $composableBuilder(
    column: $table.assignedAt,
    builder: (column) => column,
  );
}

class $TrackTagsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          TrackTags,
          TrackTag,
          $TrackTagsFilterComposer,
          $TrackTagsOrderingComposer,
          $TrackTagsAnnotationComposer,
          $TrackTagsCreateCompanionBuilder,
          $TrackTagsUpdateCompanionBuilder,
          (TrackTag, BaseReferences<_$SchemaV6Database, TrackTags, TrackTag>),
          TrackTag,
          PrefetchHooks Function()
        > {
  $TrackTagsTableManager(_$SchemaV6Database db, TrackTags table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackTagsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackTagsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrackTagsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> assignedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackTagsCompanion(
                trackId: trackId,
                tagId: tagId,
                assignedAt: assignedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String tagId,
                required int assignedAt,
                Value<int> rowid = const Value.absent(),
              }) => TrackTagsCompanion.insert(
                trackId: trackId,
                tagId: tagId,
                assignedAt: assignedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackTags, TrackTag>(table),
                  BaseReferences<_$SchemaV6Database, TrackTags, TrackTag>(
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

typedef $TrackTagsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      TrackTags,
      TrackTag,
      $TrackTagsFilterComposer,
      $TrackTagsOrderingComposer,
      $TrackTagsAnnotationComposer,
      $TrackTagsCreateCompanionBuilder,
      $TrackTagsUpdateCompanionBuilder,
      (TrackTag, BaseReferences<_$SchemaV6Database, TrackTags, TrackTag>),
      TrackTag,
      PrefetchHooks Function()
    >;
typedef $TrackSegmentPreferencesCreateCompanionBuilder =
    TrackSegmentPreferencesCompanion Function({
      required String trackId,
      required String segmentId,
      required int selectedAt,
      Value<int> rowid,
    });
typedef $TrackSegmentPreferencesUpdateCompanionBuilder =
    TrackSegmentPreferencesCompanion Function({
      Value<String> trackId,
      Value<String> segmentId,
      Value<int> selectedAt,
      Value<int> rowid,
    });

class $TrackSegmentPreferencesFilterComposer
    extends Composer<_$SchemaV6Database, TrackSegmentPreferences> {
  $TrackSegmentPreferencesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get segmentId => $composableBuilder(
    column: $table.segmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackSegmentPreferencesOrderingComposer
    extends Composer<_$SchemaV6Database, TrackSegmentPreferences> {
  $TrackSegmentPreferencesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get segmentId => $composableBuilder(
    column: $table.segmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackSegmentPreferencesAnnotationComposer
    extends Composer<_$SchemaV6Database, TrackSegmentPreferences> {
  $TrackSegmentPreferencesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get segmentId =>
      $composableBuilder(column: $table.segmentId, builder: (column) => column);

  GeneratedColumn<int> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => column,
  );
}

class $TrackSegmentPreferencesTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          TrackSegmentPreferences,
          TrackSegmentPreference,
          $TrackSegmentPreferencesFilterComposer,
          $TrackSegmentPreferencesOrderingComposer,
          $TrackSegmentPreferencesAnnotationComposer,
          $TrackSegmentPreferencesCreateCompanionBuilder,
          $TrackSegmentPreferencesUpdateCompanionBuilder,
          (
            TrackSegmentPreference,
            BaseReferences<
              _$SchemaV6Database,
              TrackSegmentPreferences,
              TrackSegmentPreference
            >,
          ),
          TrackSegmentPreference,
          PrefetchHooks Function()
        > {
  $TrackSegmentPreferencesTableManager(
    _$SchemaV6Database db,
    TrackSegmentPreferences table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackSegmentPreferencesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackSegmentPreferencesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrackSegmentPreferencesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> segmentId = const Value.absent(),
                Value<int> selectedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackSegmentPreferencesCompanion(
                trackId: trackId,
                segmentId: segmentId,
                selectedAt: selectedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String segmentId,
                required int selectedAt,
                Value<int> rowid = const Value.absent(),
              }) => TrackSegmentPreferencesCompanion.insert(
                trackId: trackId,
                segmentId: segmentId,
                selectedAt: selectedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackSegmentPreferences, TrackSegmentPreference>(
                    table,
                  ),
                  BaseReferences<
                    _$SchemaV6Database,
                    TrackSegmentPreferences,
                    TrackSegmentPreference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TrackSegmentPreferencesProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      TrackSegmentPreferences,
      TrackSegmentPreference,
      $TrackSegmentPreferencesFilterComposer,
      $TrackSegmentPreferencesOrderingComposer,
      $TrackSegmentPreferencesAnnotationComposer,
      $TrackSegmentPreferencesCreateCompanionBuilder,
      $TrackSegmentPreferencesUpdateCompanionBuilder,
      (
        TrackSegmentPreference,
        BaseReferences<
          _$SchemaV6Database,
          TrackSegmentPreferences,
          TrackSegmentPreference
        >,
      ),
      TrackSegmentPreference,
      PrefetchHooks Function()
    >;
typedef $AudioFileUsageStatsCreateCompanionBuilder =
    AudioFileUsageStatsCompanion Function({
      required String audioFileId,
      Value<int> playCount,
      Value<int> totalPlayedMs,
      Value<int?> lastUsedAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $AudioFileUsageStatsUpdateCompanionBuilder =
    AudioFileUsageStatsCompanion Function({
      Value<String> audioFileId,
      Value<int> playCount,
      Value<int> totalPlayedMs,
      Value<int?> lastUsedAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $AudioFileUsageStatsFilterComposer
    extends Composer<_$SchemaV6Database, AudioFileUsageStats> {
  $AudioFileUsageStatsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playCount => $composableBuilder(
    column: $table.playCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPlayedMs => $composableBuilder(
    column: $table.totalPlayedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $AudioFileUsageStatsOrderingComposer
    extends Composer<_$SchemaV6Database, AudioFileUsageStats> {
  $AudioFileUsageStatsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playCount => $composableBuilder(
    column: $table.playCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPlayedMs => $composableBuilder(
    column: $table.totalPlayedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AudioFileUsageStatsAnnotationComposer
    extends Composer<_$SchemaV6Database, AudioFileUsageStats> {
  $AudioFileUsageStatsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get playCount =>
      $composableBuilder(column: $table.playCount, builder: (column) => column);

  GeneratedColumn<int> get totalPlayedMs => $composableBuilder(
    column: $table.totalPlayedMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $AudioFileUsageStatsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          AudioFileUsageStats,
          AudioFileUsageStat,
          $AudioFileUsageStatsFilterComposer,
          $AudioFileUsageStatsOrderingComposer,
          $AudioFileUsageStatsAnnotationComposer,
          $AudioFileUsageStatsCreateCompanionBuilder,
          $AudioFileUsageStatsUpdateCompanionBuilder,
          (
            AudioFileUsageStat,
            BaseReferences<
              _$SchemaV6Database,
              AudioFileUsageStats,
              AudioFileUsageStat
            >,
          ),
          AudioFileUsageStat,
          PrefetchHooks Function()
        > {
  $AudioFileUsageStatsTableManager(
    _$SchemaV6Database db,
    AudioFileUsageStats table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AudioFileUsageStatsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AudioFileUsageStatsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AudioFileUsageStatsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> audioFileId = const Value.absent(),
                Value<int> playCount = const Value.absent(),
                Value<int> totalPlayedMs = const Value.absent(),
                Value<int?> lastUsedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioFileUsageStatsCompanion(
                audioFileId: audioFileId,
                playCount: playCount,
                totalPlayedMs: totalPlayedMs,
                lastUsedAt: lastUsedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String audioFileId,
                Value<int> playCount = const Value.absent(),
                Value<int> totalPlayedMs = const Value.absent(),
                Value<int?> lastUsedAt = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AudioFileUsageStatsCompanion.insert(
                audioFileId: audioFileId,
                playCount: playCount,
                totalPlayedMs: totalPlayedMs,
                lastUsedAt: lastUsedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AudioFileUsageStats, AudioFileUsageStat>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    AudioFileUsageStats,
                    AudioFileUsageStat
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AudioFileUsageStatsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      AudioFileUsageStats,
      AudioFileUsageStat,
      $AudioFileUsageStatsFilterComposer,
      $AudioFileUsageStatsOrderingComposer,
      $AudioFileUsageStatsAnnotationComposer,
      $AudioFileUsageStatsCreateCompanionBuilder,
      $AudioFileUsageStatsUpdateCompanionBuilder,
      (
        AudioFileUsageStat,
        BaseReferences<
          _$SchemaV6Database,
          AudioFileUsageStats,
          AudioFileUsageStat
        >,
      ),
      AudioFileUsageStat,
      PrefetchHooks Function()
    >;
typedef $SettingsCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String valueJson,
  required int updatedAt,
  Value<int> rowid,
});
typedef $SettingsUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> valueJson,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $SettingsFilterComposer extends Composer<_$SchemaV6Database, Settings> {
  $SettingsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $SettingsOrderingComposer extends Composer<_$SchemaV6Database, Settings> {
  $SettingsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SettingsAnnotationComposer
    extends Composer<_$SchemaV6Database, Settings> {
  $SettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $SettingsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          Settings,
          Setting,
          $SettingsFilterComposer,
          $SettingsOrderingComposer,
          $SettingsAnnotationComposer,
          $SettingsCreateCompanionBuilder,
          $SettingsUpdateCompanionBuilder,
          (Setting, BaseReferences<_$SchemaV6Database, Settings, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $SettingsTableManager(_$SchemaV6Database db, Settings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Settings, Setting>(table),
                  BaseReferences<_$SchemaV6Database, Settings, Setting>(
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

typedef $SettingsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      Settings,
      Setting,
      $SettingsFilterComposer,
      $SettingsOrderingComposer,
      $SettingsAnnotationComposer,
      $SettingsCreateCompanionBuilder,
      $SettingsUpdateCompanionBuilder,
      (Setting, BaseReferences<_$SchemaV6Database, Settings, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $PlaybackStateCreateCompanionBuilder = PlaybackStateCompanion Function({
  Value<int> stateId,
  Value<String?> currentTrackId,
  Value<String?> currentSegmentId,
  Value<int> positionMs,
  Value<double> volume,
  Value<String> repeatMode,
  Value<int> shuffleEnabled,
  Value<int> wasPlaying,
  required int updatedAt,
});
typedef $PlaybackStateUpdateCompanionBuilder = PlaybackStateCompanion Function({
  Value<int> stateId,
  Value<String?> currentTrackId,
  Value<String?> currentSegmentId,
  Value<int> positionMs,
  Value<double> volume,
  Value<String> repeatMode,
  Value<int> shuffleEnabled,
  Value<int> wasPlaying,
  Value<int> updatedAt,
});

class $PlaybackStateFilterComposer
    extends Composer<_$SchemaV6Database, PlaybackState> {
  $PlaybackStateFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get stateId => $composableBuilder(
    column: $table.stateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentTrackId => $composableBuilder(
    column: $table.currentTrackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentSegmentId => $composableBuilder(
    column: $table.currentSegmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatMode => $composableBuilder(
    column: $table.repeatMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shuffleEnabled => $composableBuilder(
    column: $table.shuffleEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wasPlaying => $composableBuilder(
    column: $table.wasPlaying,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $PlaybackStateOrderingComposer
    extends Composer<_$SchemaV6Database, PlaybackState> {
  $PlaybackStateOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get stateId => $composableBuilder(
    column: $table.stateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentTrackId => $composableBuilder(
    column: $table.currentTrackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentSegmentId => $composableBuilder(
    column: $table.currentSegmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatMode => $composableBuilder(
    column: $table.repeatMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shuffleEnabled => $composableBuilder(
    column: $table.shuffleEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wasPlaying => $composableBuilder(
    column: $table.wasPlaying,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PlaybackStateAnnotationComposer
    extends Composer<_$SchemaV6Database, PlaybackState> {
  $PlaybackStateAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get stateId =>
      $composableBuilder(column: $table.stateId, builder: (column) => column);

  GeneratedColumn<String> get currentTrackId => $composableBuilder(
    column: $table.currentTrackId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentSegmentId => $composableBuilder(
    column: $table.currentSegmentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => column,
  );

  GeneratedColumn<double> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<String> get repeatMode => $composableBuilder(
    column: $table.repeatMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shuffleEnabled => $composableBuilder(
    column: $table.shuffleEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wasPlaying => $composableBuilder(
    column: $table.wasPlaying,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $PlaybackStateTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          PlaybackState,
          PlaybackStateData,
          $PlaybackStateFilterComposer,
          $PlaybackStateOrderingComposer,
          $PlaybackStateAnnotationComposer,
          $PlaybackStateCreateCompanionBuilder,
          $PlaybackStateUpdateCompanionBuilder,
          (
            PlaybackStateData,
            BaseReferences<
              _$SchemaV6Database,
              PlaybackState,
              PlaybackStateData
            >,
          ),
          PlaybackStateData,
          PrefetchHooks Function()
        > {
  $PlaybackStateTableManager(_$SchemaV6Database db, PlaybackState table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PlaybackStateFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PlaybackStateOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PlaybackStateAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> stateId = const Value.absent(),
                Value<String?> currentTrackId = const Value.absent(),
                Value<String?> currentSegmentId = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<String> repeatMode = const Value.absent(),
                Value<int> shuffleEnabled = const Value.absent(),
                Value<int> wasPlaying = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => PlaybackStateCompanion(
                stateId: stateId,
                currentTrackId: currentTrackId,
                currentSegmentId: currentSegmentId,
                positionMs: positionMs,
                volume: volume,
                repeatMode: repeatMode,
                shuffleEnabled: shuffleEnabled,
                wasPlaying: wasPlaying,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> stateId = const Value.absent(),
                Value<String?> currentTrackId = const Value.absent(),
                Value<String?> currentSegmentId = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<String> repeatMode = const Value.absent(),
                Value<int> shuffleEnabled = const Value.absent(),
                Value<int> wasPlaying = const Value.absent(),
                required int updatedAt,
              }) => PlaybackStateCompanion.insert(
                stateId: stateId,
                currentTrackId: currentTrackId,
                currentSegmentId: currentSegmentId,
                positionMs: positionMs,
                volume: volume,
                repeatMode: repeatMode,
                shuffleEnabled: shuffleEnabled,
                wasPlaying: wasPlaying,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PlaybackState, PlaybackStateData>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    PlaybackState,
                    PlaybackStateData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PlaybackStateProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      PlaybackState,
      PlaybackStateData,
      $PlaybackStateFilterComposer,
      $PlaybackStateOrderingComposer,
      $PlaybackStateAnnotationComposer,
      $PlaybackStateCreateCompanionBuilder,
      $PlaybackStateUpdateCompanionBuilder,
      (
        PlaybackStateData,
        BaseReferences<_$SchemaV6Database, PlaybackState, PlaybackStateData>,
      ),
      PlaybackStateData,
      PrefetchHooks Function()
    >;
typedef $PlaybackQueueItemsCreateCompanionBuilder =
    PlaybackQueueItemsCompanion Function({
      required String queueItemId,
      required String trackId,
      Value<String?> preferredSegmentId,
      required int position,
      required int addedAt,
      Value<int> rowid,
    });
typedef $PlaybackQueueItemsUpdateCompanionBuilder =
    PlaybackQueueItemsCompanion Function({
      Value<String> queueItemId,
      Value<String> trackId,
      Value<String?> preferredSegmentId,
      Value<int> position,
      Value<int> addedAt,
      Value<int> rowid,
    });

class $PlaybackQueueItemsFilterComposer
    extends Composer<_$SchemaV6Database, PlaybackQueueItems> {
  $PlaybackQueueItemsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get queueItemId => $composableBuilder(
    column: $table.queueItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredSegmentId => $composableBuilder(
    column: $table.preferredSegmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $PlaybackQueueItemsOrderingComposer
    extends Composer<_$SchemaV6Database, PlaybackQueueItems> {
  $PlaybackQueueItemsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get queueItemId => $composableBuilder(
    column: $table.queueItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredSegmentId => $composableBuilder(
    column: $table.preferredSegmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PlaybackQueueItemsAnnotationComposer
    extends Composer<_$SchemaV6Database, PlaybackQueueItems> {
  $PlaybackQueueItemsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get queueItemId => $composableBuilder(
    column: $table.queueItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get preferredSegmentId => $composableBuilder(
    column: $table.preferredSegmentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $PlaybackQueueItemsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          PlaybackQueueItems,
          PlaybackQueueItem,
          $PlaybackQueueItemsFilterComposer,
          $PlaybackQueueItemsOrderingComposer,
          $PlaybackQueueItemsAnnotationComposer,
          $PlaybackQueueItemsCreateCompanionBuilder,
          $PlaybackQueueItemsUpdateCompanionBuilder,
          (
            PlaybackQueueItem,
            BaseReferences<
              _$SchemaV6Database,
              PlaybackQueueItems,
              PlaybackQueueItem
            >,
          ),
          PlaybackQueueItem,
          PrefetchHooks Function()
        > {
  $PlaybackQueueItemsTableManager(
    _$SchemaV6Database db,
    PlaybackQueueItems table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PlaybackQueueItemsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PlaybackQueueItemsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PlaybackQueueItemsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> queueItemId = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<String?> preferredSegmentId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackQueueItemsCompanion(
                queueItemId: queueItemId,
                trackId: trackId,
                preferredSegmentId: preferredSegmentId,
                position: position,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String queueItemId,
                required String trackId,
                Value<String?> preferredSegmentId = const Value.absent(),
                required int position,
                required int addedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlaybackQueueItemsCompanion.insert(
                queueItemId: queueItemId,
                trackId: trackId,
                preferredSegmentId: preferredSegmentId,
                position: position,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PlaybackQueueItems, PlaybackQueueItem>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    PlaybackQueueItems,
                    PlaybackQueueItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PlaybackQueueItemsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      PlaybackQueueItems,
      PlaybackQueueItem,
      $PlaybackQueueItemsFilterComposer,
      $PlaybackQueueItemsOrderingComposer,
      $PlaybackQueueItemsAnnotationComposer,
      $PlaybackQueueItemsCreateCompanionBuilder,
      $PlaybackQueueItemsUpdateCompanionBuilder,
      (
        PlaybackQueueItem,
        BaseReferences<
          _$SchemaV6Database,
          PlaybackQueueItems,
          PlaybackQueueItem
        >,
      ),
      PlaybackQueueItem,
      PrefetchHooks Function()
    >;
typedef $TrackRedirectsCreateCompanionBuilder =
    TrackRedirectsCompanion Function({
      required String oldTrackId,
      required String canonicalTrackId,
      required int mergedAt,
      Value<String?> reason,
      Value<int> rowid,
    });
typedef $TrackRedirectsUpdateCompanionBuilder =
    TrackRedirectsCompanion Function({
      Value<String> oldTrackId,
      Value<String> canonicalTrackId,
      Value<int> mergedAt,
      Value<String?> reason,
      Value<int> rowid,
    });

class $TrackRedirectsFilterComposer
    extends Composer<_$SchemaV6Database, TrackRedirects> {
  $TrackRedirectsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get oldTrackId => $composableBuilder(
    column: $table.oldTrackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalTrackId => $composableBuilder(
    column: $table.canonicalTrackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mergedAt => $composableBuilder(
    column: $table.mergedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackRedirectsOrderingComposer
    extends Composer<_$SchemaV6Database, TrackRedirects> {
  $TrackRedirectsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get oldTrackId => $composableBuilder(
    column: $table.oldTrackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalTrackId => $composableBuilder(
    column: $table.canonicalTrackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mergedAt => $composableBuilder(
    column: $table.mergedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackRedirectsAnnotationComposer
    extends Composer<_$SchemaV6Database, TrackRedirects> {
  $TrackRedirectsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get oldTrackId => $composableBuilder(
    column: $table.oldTrackId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get canonicalTrackId => $composableBuilder(
    column: $table.canonicalTrackId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mergedAt =>
      $composableBuilder(column: $table.mergedAt, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);
}

class $TrackRedirectsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          TrackRedirects,
          TrackRedirect,
          $TrackRedirectsFilterComposer,
          $TrackRedirectsOrderingComposer,
          $TrackRedirectsAnnotationComposer,
          $TrackRedirectsCreateCompanionBuilder,
          $TrackRedirectsUpdateCompanionBuilder,
          (
            TrackRedirect,
            BaseReferences<_$SchemaV6Database, TrackRedirects, TrackRedirect>,
          ),
          TrackRedirect,
          PrefetchHooks Function()
        > {
  $TrackRedirectsTableManager(_$SchemaV6Database db, TrackRedirects table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackRedirectsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackRedirectsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrackRedirectsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> oldTrackId = const Value.absent(),
                Value<String> canonicalTrackId = const Value.absent(),
                Value<int> mergedAt = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackRedirectsCompanion(
                oldTrackId: oldTrackId,
                canonicalTrackId: canonicalTrackId,
                mergedAt: mergedAt,
                reason: reason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String oldTrackId,
                required String canonicalTrackId,
                required int mergedAt,
                Value<String?> reason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackRedirectsCompanion.insert(
                oldTrackId: oldTrackId,
                canonicalTrackId: canonicalTrackId,
                mergedAt: mergedAt,
                reason: reason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackRedirects, TrackRedirect>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    TrackRedirects,
                    TrackRedirect
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TrackRedirectsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      TrackRedirects,
      TrackRedirect,
      $TrackRedirectsFilterComposer,
      $TrackRedirectsOrderingComposer,
      $TrackRedirectsAnnotationComposer,
      $TrackRedirectsCreateCompanionBuilder,
      $TrackRedirectsUpdateCompanionBuilder,
      (
        TrackRedirect,
        BaseReferences<_$SchemaV6Database, TrackRedirects, TrackRedirect>,
      ),
      TrackRedirect,
      PrefetchHooks Function()
    >;
typedef $SourceCueSheetsCreateCompanionBuilder =
    SourceCueSheetsCompanion Function({
      required String sourceId,
      required String cueSheetId,
      Value<String?> cueRelativePath,
      required int firstSeenAt,
      required int lastSeenAt,
      Value<String?> lastScanId,
      required String presenceStatus,
      required String lastResolutionStatus,
      Value<String?> lastEvaluatedRevisionId,
      Value<String?> lastDiagnosticsJson,
      Value<int> rowid,
    });
typedef $SourceCueSheetsUpdateCompanionBuilder =
    SourceCueSheetsCompanion Function({
      Value<String> sourceId,
      Value<String> cueSheetId,
      Value<String?> cueRelativePath,
      Value<int> firstSeenAt,
      Value<int> lastSeenAt,
      Value<String?> lastScanId,
      Value<String> presenceStatus,
      Value<String> lastResolutionStatus,
      Value<String?> lastEvaluatedRevisionId,
      Value<String?> lastDiagnosticsJson,
      Value<int> rowid,
    });

class $SourceCueSheetsFilterComposer
    extends Composer<_$SchemaV6Database, SourceCueSheets> {
  $SourceCueSheetsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cueRelativePath => $composableBuilder(
    column: $table.cueRelativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastScanId => $composableBuilder(
    column: $table.lastScanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presenceStatus => $composableBuilder(
    column: $table.presenceStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastResolutionStatus => $composableBuilder(
    column: $table.lastResolutionStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastEvaluatedRevisionId => $composableBuilder(
    column: $table.lastEvaluatedRevisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastDiagnosticsJson => $composableBuilder(
    column: $table.lastDiagnosticsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $SourceCueSheetsOrderingComposer
    extends Composer<_$SchemaV6Database, SourceCueSheets> {
  $SourceCueSheetsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cueRelativePath => $composableBuilder(
    column: $table.cueRelativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastScanId => $composableBuilder(
    column: $table.lastScanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presenceStatus => $composableBuilder(
    column: $table.presenceStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastResolutionStatus => $composableBuilder(
    column: $table.lastResolutionStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastEvaluatedRevisionId => $composableBuilder(
    column: $table.lastEvaluatedRevisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastDiagnosticsJson => $composableBuilder(
    column: $table.lastDiagnosticsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SourceCueSheetsAnnotationComposer
    extends Composer<_$SchemaV6Database, SourceCueSheets> {
  $SourceCueSheetsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cueRelativePath => $composableBuilder(
    column: $table.cueRelativePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastScanId => $composableBuilder(
    column: $table.lastScanId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get presenceStatus => $composableBuilder(
    column: $table.presenceStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastResolutionStatus => $composableBuilder(
    column: $table.lastResolutionStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastEvaluatedRevisionId => $composableBuilder(
    column: $table.lastEvaluatedRevisionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastDiagnosticsJson => $composableBuilder(
    column: $table.lastDiagnosticsJson,
    builder: (column) => column,
  );
}

class $SourceCueSheetsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          SourceCueSheets,
          SourceCueSheet,
          $SourceCueSheetsFilterComposer,
          $SourceCueSheetsOrderingComposer,
          $SourceCueSheetsAnnotationComposer,
          $SourceCueSheetsCreateCompanionBuilder,
          $SourceCueSheetsUpdateCompanionBuilder,
          (
            SourceCueSheet,
            BaseReferences<_$SchemaV6Database, SourceCueSheets, SourceCueSheet>,
          ),
          SourceCueSheet,
          PrefetchHooks Function()
        > {
  $SourceCueSheetsTableManager(_$SchemaV6Database db, SourceCueSheets table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SourceCueSheetsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SourceCueSheetsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SourceCueSheetsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> cueSheetId = const Value.absent(),
                Value<String?> cueRelativePath = const Value.absent(),
                Value<int> firstSeenAt = const Value.absent(),
                Value<int> lastSeenAt = const Value.absent(),
                Value<String?> lastScanId = const Value.absent(),
                Value<String> presenceStatus = const Value.absent(),
                Value<String> lastResolutionStatus = const Value.absent(),
                Value<String?> lastEvaluatedRevisionId = const Value.absent(),
                Value<String?> lastDiagnosticsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceCueSheetsCompanion(
                sourceId: sourceId,
                cueSheetId: cueSheetId,
                cueRelativePath: cueRelativePath,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
                lastScanId: lastScanId,
                presenceStatus: presenceStatus,
                lastResolutionStatus: lastResolutionStatus,
                lastEvaluatedRevisionId: lastEvaluatedRevisionId,
                lastDiagnosticsJson: lastDiagnosticsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String cueSheetId,
                Value<String?> cueRelativePath = const Value.absent(),
                required int firstSeenAt,
                required int lastSeenAt,
                Value<String?> lastScanId = const Value.absent(),
                required String presenceStatus,
                required String lastResolutionStatus,
                Value<String?> lastEvaluatedRevisionId = const Value.absent(),
                Value<String?> lastDiagnosticsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceCueSheetsCompanion.insert(
                sourceId: sourceId,
                cueSheetId: cueSheetId,
                cueRelativePath: cueRelativePath,
                firstSeenAt: firstSeenAt,
                lastSeenAt: lastSeenAt,
                lastScanId: lastScanId,
                presenceStatus: presenceStatus,
                lastResolutionStatus: lastResolutionStatus,
                lastEvaluatedRevisionId: lastEvaluatedRevisionId,
                lastDiagnosticsJson: lastDiagnosticsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<SourceCueSheets, SourceCueSheet>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    SourceCueSheets,
                    SourceCueSheet
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SourceCueSheetsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      SourceCueSheets,
      SourceCueSheet,
      $SourceCueSheetsFilterComposer,
      $SourceCueSheetsOrderingComposer,
      $SourceCueSheetsAnnotationComposer,
      $SourceCueSheetsCreateCompanionBuilder,
      $SourceCueSheetsUpdateCompanionBuilder,
      (
        SourceCueSheet,
        BaseReferences<_$SchemaV6Database, SourceCueSheets, SourceCueSheet>,
      ),
      SourceCueSheet,
      PrefetchHooks Function()
    >;
typedef $CueSheetAudioFilesCreateCompanionBuilder =
    CueSheetAudioFilesCompanion Function({
      required String membershipId,
      Value<String?> sourceId,
      required String cueSheetId,
      required String revisionId,
      required String audioFileId,
      Value<int> rowid,
    });
typedef $CueSheetAudioFilesUpdateCompanionBuilder =
    CueSheetAudioFilesCompanion Function({
      Value<String> membershipId,
      Value<String?> sourceId,
      Value<String> cueSheetId,
      Value<String> revisionId,
      Value<String> audioFileId,
      Value<int> rowid,
    });

class $CueSheetAudioFilesFilterComposer
    extends Composer<_$SchemaV6Database, CueSheetAudioFiles> {
  $CueSheetAudioFilesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );
}

class $CueSheetAudioFilesOrderingComposer
    extends Composer<_$SchemaV6Database, CueSheetAudioFiles> {
  $CueSheetAudioFilesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CueSheetAudioFilesAnnotationComposer
    extends Composer<_$SchemaV6Database, CueSheetAudioFiles> {
  $CueSheetAudioFilesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );
}

class $CueSheetAudioFilesTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          CueSheetAudioFiles,
          CueSheetAudioFile,
          $CueSheetAudioFilesFilterComposer,
          $CueSheetAudioFilesOrderingComposer,
          $CueSheetAudioFilesAnnotationComposer,
          $CueSheetAudioFilesCreateCompanionBuilder,
          $CueSheetAudioFilesUpdateCompanionBuilder,
          (
            CueSheetAudioFile,
            BaseReferences<
              _$SchemaV6Database,
              CueSheetAudioFiles,
              CueSheetAudioFile
            >,
          ),
          CueSheetAudioFile,
          PrefetchHooks Function()
        > {
  $CueSheetAudioFilesTableManager(
    _$SchemaV6Database db,
    CueSheetAudioFiles table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CueSheetAudioFilesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CueSheetAudioFilesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CueSheetAudioFilesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> membershipId = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String> cueSheetId = const Value.absent(),
                Value<String> revisionId = const Value.absent(),
                Value<String> audioFileId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CueSheetAudioFilesCompanion(
                membershipId: membershipId,
                sourceId: sourceId,
                cueSheetId: cueSheetId,
                revisionId: revisionId,
                audioFileId: audioFileId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String membershipId,
                Value<String?> sourceId = const Value.absent(),
                required String cueSheetId,
                required String revisionId,
                required String audioFileId,
                Value<int> rowid = const Value.absent(),
              }) => CueSheetAudioFilesCompanion.insert(
                membershipId: membershipId,
                sourceId: sourceId,
                cueSheetId: cueSheetId,
                revisionId: revisionId,
                audioFileId: audioFileId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CueSheetAudioFiles, CueSheetAudioFile>(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    CueSheetAudioFiles,
                    CueSheetAudioFile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $CueSheetAudioFilesProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      CueSheetAudioFiles,
      CueSheetAudioFile,
      $CueSheetAudioFilesFilterComposer,
      $CueSheetAudioFilesOrderingComposer,
      $CueSheetAudioFilesAnnotationComposer,
      $CueSheetAudioFilesCreateCompanionBuilder,
      $CueSheetAudioFilesUpdateCompanionBuilder,
      (
        CueSheetAudioFile,
        BaseReferences<
          _$SchemaV6Database,
          CueSheetAudioFiles,
          CueSheetAudioFile
        >,
      ),
      CueSheetAudioFile,
      PrefetchHooks Function()
    >;
typedef $SourceCueSheetFileResolutionsCreateCompanionBuilder =
    SourceCueSheetFileResolutionsCompanion Function({
      required String sourceId,
      required String cueSheetId,
      required String revisionId,
      required String fileReferenceId,
      required String resolutionStatus,
      Value<String?> audioFileId,
      Value<String?> locationId,
      required int checkedAt,
      Value<String?> diagnosticsJson,
      Value<int> rowid,
    });
typedef $SourceCueSheetFileResolutionsUpdateCompanionBuilder =
    SourceCueSheetFileResolutionsCompanion Function({
      Value<String> sourceId,
      Value<String> cueSheetId,
      Value<String> revisionId,
      Value<String> fileReferenceId,
      Value<String> resolutionStatus,
      Value<String?> audioFileId,
      Value<String?> locationId,
      Value<int> checkedAt,
      Value<String?> diagnosticsJson,
      Value<int> rowid,
    });

class $SourceCueSheetFileResolutionsFilterComposer
    extends Composer<_$SchemaV6Database, SourceCueSheetFileResolutions> {
  $SourceCueSheetFileResolutionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileReferenceId => $composableBuilder(
    column: $table.fileReferenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolutionStatus => $composableBuilder(
    column: $table.resolutionStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagnosticsJson => $composableBuilder(
    column: $table.diagnosticsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $SourceCueSheetFileResolutionsOrderingComposer
    extends Composer<_$SchemaV6Database, SourceCueSheetFileResolutions> {
  $SourceCueSheetFileResolutionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileReferenceId => $composableBuilder(
    column: $table.fileReferenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolutionStatus => $composableBuilder(
    column: $table.resolutionStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagnosticsJson => $composableBuilder(
    column: $table.diagnosticsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SourceCueSheetFileResolutionsAnnotationComposer
    extends Composer<_$SchemaV6Database, SourceCueSheetFileResolutions> {
  $SourceCueSheetFileResolutionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileReferenceId => $composableBuilder(
    column: $table.fileReferenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resolutionStatus => $composableBuilder(
    column: $table.resolutionStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<String> get diagnosticsJson => $composableBuilder(
    column: $table.diagnosticsJson,
    builder: (column) => column,
  );
}

class $SourceCueSheetFileResolutionsTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          SourceCueSheetFileResolutions,
          SourceCueSheetFileResolution,
          $SourceCueSheetFileResolutionsFilterComposer,
          $SourceCueSheetFileResolutionsOrderingComposer,
          $SourceCueSheetFileResolutionsAnnotationComposer,
          $SourceCueSheetFileResolutionsCreateCompanionBuilder,
          $SourceCueSheetFileResolutionsUpdateCompanionBuilder,
          (
            SourceCueSheetFileResolution,
            BaseReferences<
              _$SchemaV6Database,
              SourceCueSheetFileResolutions,
              SourceCueSheetFileResolution
            >,
          ),
          SourceCueSheetFileResolution,
          PrefetchHooks Function()
        > {
  $SourceCueSheetFileResolutionsTableManager(
    _$SchemaV6Database db,
    SourceCueSheetFileResolutions table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SourceCueSheetFileResolutionsFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $SourceCueSheetFileResolutionsOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $SourceCueSheetFileResolutionsAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> cueSheetId = const Value.absent(),
                Value<String> revisionId = const Value.absent(),
                Value<String> fileReferenceId = const Value.absent(),
                Value<String> resolutionStatus = const Value.absent(),
                Value<String?> audioFileId = const Value.absent(),
                Value<String?> locationId = const Value.absent(),
                Value<int> checkedAt = const Value.absent(),
                Value<String?> diagnosticsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceCueSheetFileResolutionsCompanion(
                sourceId: sourceId,
                cueSheetId: cueSheetId,
                revisionId: revisionId,
                fileReferenceId: fileReferenceId,
                resolutionStatus: resolutionStatus,
                audioFileId: audioFileId,
                locationId: locationId,
                checkedAt: checkedAt,
                diagnosticsJson: diagnosticsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String cueSheetId,
                required String revisionId,
                required String fileReferenceId,
                required String resolutionStatus,
                Value<String?> audioFileId = const Value.absent(),
                Value<String?> locationId = const Value.absent(),
                required int checkedAt,
                Value<String?> diagnosticsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceCueSheetFileResolutionsCompanion.insert(
                sourceId: sourceId,
                cueSheetId: cueSheetId,
                revisionId: revisionId,
                fileReferenceId: fileReferenceId,
                resolutionStatus: resolutionStatus,
                audioFileId: audioFileId,
                locationId: locationId,
                checkedAt: checkedAt,
                diagnosticsJson: diagnosticsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    SourceCueSheetFileResolutions,
                    SourceCueSheetFileResolution
                  >(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    SourceCueSheetFileResolutions,
                    SourceCueSheetFileResolution
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SourceCueSheetFileResolutionsProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      SourceCueSheetFileResolutions,
      SourceCueSheetFileResolution,
      $SourceCueSheetFileResolutionsFilterComposer,
      $SourceCueSheetFileResolutionsOrderingComposer,
      $SourceCueSheetFileResolutionsAnnotationComposer,
      $SourceCueSheetFileResolutionsCreateCompanionBuilder,
      $SourceCueSheetFileResolutionsUpdateCompanionBuilder,
      (
        SourceCueSheetFileResolution,
        BaseReferences<
          _$SchemaV6Database,
          SourceCueSheetFileResolutions,
          SourceCueSheetFileResolution
        >,
      ),
      SourceCueSheetFileResolution,
      PrefetchHooks Function()
    >;
typedef $ActiveCueSheetAudioFilesCreateCompanionBuilder =
    ActiveCueSheetAudioFilesCompanion Function({
      required String audioFileId,
      required String membershipId,
      required String cueSheetId,
      required String revisionId,
      Value<int> rowid,
    });
typedef $ActiveCueSheetAudioFilesUpdateCompanionBuilder =
    ActiveCueSheetAudioFilesCompanion Function({
      Value<String> audioFileId,
      Value<String> membershipId,
      Value<String> cueSheetId,
      Value<String> revisionId,
      Value<int> rowid,
    });

class $ActiveCueSheetAudioFilesFilterComposer
    extends Composer<_$SchemaV6Database, ActiveCueSheetAudioFiles> {
  $ActiveCueSheetAudioFilesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnFilters(column),
  );
}

class $ActiveCueSheetAudioFilesOrderingComposer
    extends Composer<_$SchemaV6Database, ActiveCueSheetAudioFiles> {
  $ActiveCueSheetAudioFilesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ActiveCueSheetAudioFilesAnnotationComposer
    extends Composer<_$SchemaV6Database, ActiveCueSheetAudioFiles> {
  $ActiveCueSheetAudioFilesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cueSheetId => $composableBuilder(
    column: $table.cueSheetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => column,
  );
}

class $ActiveCueSheetAudioFilesTableManager
    extends
        RootTableManager<
          _$SchemaV6Database,
          ActiveCueSheetAudioFiles,
          ActiveCueSheetAudioFile,
          $ActiveCueSheetAudioFilesFilterComposer,
          $ActiveCueSheetAudioFilesOrderingComposer,
          $ActiveCueSheetAudioFilesAnnotationComposer,
          $ActiveCueSheetAudioFilesCreateCompanionBuilder,
          $ActiveCueSheetAudioFilesUpdateCompanionBuilder,
          (
            ActiveCueSheetAudioFile,
            BaseReferences<
              _$SchemaV6Database,
              ActiveCueSheetAudioFiles,
              ActiveCueSheetAudioFile
            >,
          ),
          ActiveCueSheetAudioFile,
          PrefetchHooks Function()
        > {
  $ActiveCueSheetAudioFilesTableManager(
    _$SchemaV6Database db,
    ActiveCueSheetAudioFiles table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ActiveCueSheetAudioFilesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ActiveCueSheetAudioFilesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ActiveCueSheetAudioFilesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> audioFileId = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String> cueSheetId = const Value.absent(),
                Value<String> revisionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ActiveCueSheetAudioFilesCompanion(
                audioFileId: audioFileId,
                membershipId: membershipId,
                cueSheetId: cueSheetId,
                revisionId: revisionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String audioFileId,
                required String membershipId,
                required String cueSheetId,
                required String revisionId,
                Value<int> rowid = const Value.absent(),
              }) => ActiveCueSheetAudioFilesCompanion.insert(
                audioFileId: audioFileId,
                membershipId: membershipId,
                cueSheetId: cueSheetId,
                revisionId: revisionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    ActiveCueSheetAudioFiles,
                    ActiveCueSheetAudioFile
                  >(table),
                  BaseReferences<
                    _$SchemaV6Database,
                    ActiveCueSheetAudioFiles,
                    ActiveCueSheetAudioFile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ActiveCueSheetAudioFilesProcessedTableManager =
    ProcessedTableManager<
      _$SchemaV6Database,
      ActiveCueSheetAudioFiles,
      ActiveCueSheetAudioFile,
      $ActiveCueSheetAudioFilesFilterComposer,
      $ActiveCueSheetAudioFilesOrderingComposer,
      $ActiveCueSheetAudioFilesAnnotationComposer,
      $ActiveCueSheetAudioFilesCreateCompanionBuilder,
      $ActiveCueSheetAudioFilesUpdateCompanionBuilder,
      (
        ActiveCueSheetAudioFile,
        BaseReferences<
          _$SchemaV6Database,
          ActiveCueSheetAudioFiles,
          ActiveCueSheetAudioFile
        >,
      ),
      ActiveCueSheetAudioFile,
      PrefetchHooks Function()
    >;

class $SchemaV6DatabaseManager {
  final _$SchemaV6Database _db;
  $SchemaV6DatabaseManager(this._db);
  $MusicSourcesTableManager get musicSources =>
      $MusicSourcesTableManager(_db, _db.musicSources);
  $SourceScanRunsTableManager get sourceScanRuns =>
      $SourceScanRunsTableManager(_db, _db.sourceScanRuns);
  $SourceScanStateTableManager get sourceScanState =>
      $SourceScanStateTableManager(_db, _db.sourceScanState);
  $TracksTableManager get tracks => $TracksTableManager(_db, _db.tracks);
  $AudioFilesTableManager get audioFiles =>
      $AudioFilesTableManager(_db, _db.audioFiles);
  $AudioFileLocationsTableManager get audioFileLocations =>
      $AudioFileLocationsTableManager(_db, _db.audioFileLocations);
  $SourceAudioFilesTableManager get sourceAudioFiles =>
      $SourceAudioFilesTableManager(_db, _db.sourceAudioFiles);
  $ArtworkAssetsTableManager get artworkAssets =>
      $ArtworkAssetsTableManager(_db, _db.artworkAssets);
  $AudioFileMetadataTableManager get audioFileMetadata =>
      $AudioFileMetadataTableManager(_db, _db.audioFileMetadata);
  $AlbumsTableManager get albums => $AlbumsTableManager(_db, _db.albums);
  $CueSheetsTableManager get cueSheets =>
      $CueSheetsTableManager(_db, _db.cueSheets);
  $CueSheetRevisionsTableManager get cueSheetRevisions =>
      $CueSheetRevisionsTableManager(_db, _db.cueSheetRevisions);
  $CueSheetFileReferencesTableManager get cueSheetFileReferences =>
      $CueSheetFileReferencesTableManager(_db, _db.cueSheetFileReferences);
  $CueSheetTracksTableManager get cueSheetTracks =>
      $CueSheetTracksTableManager(_db, _db.cueSheetTracks);
  $TrackAudioFileSegmentsTableManager get trackAudioFileSegments =>
      $TrackAudioFileSegmentsTableManager(_db, _db.trackAudioFileSegments);
  $TrackMetadataTableManager get trackMetadata =>
      $TrackMetadataTableManager(_db, _db.trackMetadata);
  $ArtistsTableManager get artists => $ArtistsTableManager(_db, _db.artists);
  $TrackArtistsTableManager get trackArtists =>
      $TrackArtistsTableManager(_db, _db.trackArtists);
  $TrackAlbumsTableManager get trackAlbums =>
      $TrackAlbumsTableManager(_db, _db.trackAlbums);
  $AlbumArtistsTableManager get albumArtists =>
      $AlbumArtistsTableManager(_db, _db.albumArtists);
  $PlaylistsTableManager get playlists =>
      $PlaylistsTableManager(_db, _db.playlists);
  $PlaylistItemsTableManager get playlistItems =>
      $PlaylistItemsTableManager(_db, _db.playlistItems);
  $TagsTableManager get tags => $TagsTableManager(_db, _db.tags);
  $TrackTagsTableManager get trackTags =>
      $TrackTagsTableManager(_db, _db.trackTags);
  $TrackSegmentPreferencesTableManager get trackSegmentPreferences =>
      $TrackSegmentPreferencesTableManager(_db, _db.trackSegmentPreferences);
  $AudioFileUsageStatsTableManager get audioFileUsageStats =>
      $AudioFileUsageStatsTableManager(_db, _db.audioFileUsageStats);
  $SettingsTableManager get settings =>
      $SettingsTableManager(_db, _db.settings);
  $PlaybackStateTableManager get playbackState =>
      $PlaybackStateTableManager(_db, _db.playbackState);
  $PlaybackQueueItemsTableManager get playbackQueueItems =>
      $PlaybackQueueItemsTableManager(_db, _db.playbackQueueItems);
  $TrackRedirectsTableManager get trackRedirects =>
      $TrackRedirectsTableManager(_db, _db.trackRedirects);
  $SourceCueSheetsTableManager get sourceCueSheets =>
      $SourceCueSheetsTableManager(_db, _db.sourceCueSheets);
  $CueSheetAudioFilesTableManager get cueSheetAudioFiles =>
      $CueSheetAudioFilesTableManager(_db, _db.cueSheetAudioFiles);
  $SourceCueSheetFileResolutionsTableManager
  get sourceCueSheetFileResolutions =>
      $SourceCueSheetFileResolutionsTableManager(
        _db,
        _db.sourceCueSheetFileResolutions,
      );
  $ActiveCueSheetAudioFilesTableManager get activeCueSheetAudioFiles =>
      $ActiveCueSheetAudioFilesTableManager(_db, _db.activeCueSheetAudioFiles);
}
