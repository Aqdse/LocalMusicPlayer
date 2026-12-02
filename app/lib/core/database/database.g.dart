// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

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
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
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
    trackId,
    fileSize,
    modifiedAt,
    format,
    codec,
    durationMs,
    bitrate,
    sampleRate,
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
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {audioFileId, trackId},
  ];
  @override
  AudioFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioFile(
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      ),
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
    'UNIQUE(audio_file_id, track_id)',
    'CHECK((fingerprint_value IS NULL AND fingerprint_algorithm IS NULL AND fingerprint_version IS NULL AND fingerprinted_at IS NULL)OR(fingerprint_value IS NOT NULL AND fingerprint_algorithm IS NOT NULL AND fingerprint_version IS NOT NULL AND fingerprinted_at IS NOT NULL))',
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AudioFile extends DataClass implements Insertable<AudioFile> {
  final String audioFileId;
  final String? trackId;
  final int? fileSize;
  final int? modifiedAt;
  final String? format;
  final String? codec;
  final int? durationMs;
  final int? bitrate;
  final int? sampleRate;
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
    this.trackId,
    this.fileSize,
    this.modifiedAt,
    this.format,
    this.codec,
    this.durationMs,
    this.bitrate,
    this.sampleRate,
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
    if (!nullToAbsent || trackId != null) {
      map['track_id'] = Variable<String>(trackId);
    }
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
      trackId: trackId == null && nullToAbsent
          ? const Value.absent()
          : Value(trackId),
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
      trackId: serializer.fromJson<String?>(json['track_id']),
      fileSize: serializer.fromJson<int?>(json['file_size']),
      modifiedAt: serializer.fromJson<int?>(json['modified_at']),
      format: serializer.fromJson<String?>(json['format']),
      codec: serializer.fromJson<String?>(json['codec']),
      durationMs: serializer.fromJson<int?>(json['duration_ms']),
      bitrate: serializer.fromJson<int?>(json['bitrate']),
      sampleRate: serializer.fromJson<int?>(json['sample_rate']),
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
      'track_id': serializer.toJson<String?>(trackId),
      'file_size': serializer.toJson<int?>(fileSize),
      'modified_at': serializer.toJson<int?>(modifiedAt),
      'format': serializer.toJson<String?>(format),
      'codec': serializer.toJson<String?>(codec),
      'duration_ms': serializer.toJson<int?>(durationMs),
      'bitrate': serializer.toJson<int?>(bitrate),
      'sample_rate': serializer.toJson<int?>(sampleRate),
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
    Value<String?> trackId = const Value.absent(),
    Value<int?> fileSize = const Value.absent(),
    Value<int?> modifiedAt = const Value.absent(),
    Value<String?> format = const Value.absent(),
    Value<String?> codec = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> bitrate = const Value.absent(),
    Value<int?> sampleRate = const Value.absent(),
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
    trackId: trackId.present ? trackId.value : this.trackId,
    fileSize: fileSize.present ? fileSize.value : this.fileSize,
    modifiedAt: modifiedAt.present ? modifiedAt.value : this.modifiedAt,
    format: format.present ? format.value : this.format,
    codec: codec.present ? codec.value : this.codec,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    bitrate: bitrate.present ? bitrate.value : this.bitrate,
    sampleRate: sampleRate.present ? sampleRate.value : this.sampleRate,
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
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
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
          ..write('trackId: $trackId, ')
          ..write('fileSize: $fileSize, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('format: $format, ')
          ..write('codec: $codec, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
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
    trackId,
    fileSize,
    modifiedAt,
    format,
    codec,
    durationMs,
    bitrate,
    sampleRate,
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
          other.trackId == this.trackId &&
          other.fileSize == this.fileSize &&
          other.modifiedAt == this.modifiedAt &&
          other.format == this.format &&
          other.codec == this.codec &&
          other.durationMs == this.durationMs &&
          other.bitrate == this.bitrate &&
          other.sampleRate == this.sampleRate &&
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
  final Value<String?> trackId;
  final Value<int?> fileSize;
  final Value<int?> modifiedAt;
  final Value<String?> format;
  final Value<String?> codec;
  final Value<int?> durationMs;
  final Value<int?> bitrate;
  final Value<int?> sampleRate;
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
    this.trackId = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.format = const Value.absent(),
    this.codec = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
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
    this.trackId = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.format = const Value.absent(),
    this.codec = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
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
    Expression<String>? trackId,
    Expression<int>? fileSize,
    Expression<int>? modifiedAt,
    Expression<String>? format,
    Expression<String>? codec,
    Expression<int>? durationMs,
    Expression<int>? bitrate,
    Expression<int>? sampleRate,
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
      if (trackId != null) 'track_id': trackId,
      if (fileSize != null) 'file_size': fileSize,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (format != null) 'format': format,
      if (codec != null) 'codec': codec,
      if (durationMs != null) 'duration_ms': durationMs,
      if (bitrate != null) 'bitrate': bitrate,
      if (sampleRate != null) 'sample_rate': sampleRate,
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
    Value<String?>? trackId,
    Value<int?>? fileSize,
    Value<int?>? modifiedAt,
    Value<String?>? format,
    Value<String?>? codec,
    Value<int?>? durationMs,
    Value<int?>? bitrate,
    Value<int?>? sampleRate,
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
      trackId: trackId ?? this.trackId,
      fileSize: fileSize ?? this.fileSize,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      format: format ?? this.format,
      codec: codec ?? this.codec,
      durationMs: durationMs ?? this.durationMs,
      bitrate: bitrate ?? this.bitrate,
      sampleRate: sampleRate ?? this.sampleRate,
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
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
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
          ..write('trackId: $trackId, ')
          ..write('fileSize: $fileSize, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('format: $format, ')
          ..write('codec: $codec, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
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
  final int isCurrent;
  final int validFrom;
  final int? validTo;
  const AudioFileLocation({
    required this.locationId,
    required this.audioFileId,
    required this.locationUri,
    required this.normalizedUri,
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
    int? isCurrent,
    int? validFrom,
    Value<int?> validTo = const Value.absent(),
  }) => AudioFileLocation(
    locationId: locationId ?? this.locationId,
    audioFileId: audioFileId ?? this.audioFileId,
    locationUri: locationUri ?? this.locationUri,
    normalizedUri: normalizedUri ?? this.normalizedUri,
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
          other.isCurrent == this.isCurrent &&
          other.validFrom == this.validFrom &&
          other.validTo == this.validTo);
}

class AudioFileLocationsCompanion extends UpdateCompanion<AudioFileLocation> {
  final Value<String> locationId;
  final Value<String> audioFileId;
  final Value<String> locationUri;
  final Value<String> normalizedUri;
  final Value<int> isCurrent;
  final Value<int> validFrom;
  final Value<int?> validTo;
  final Value<int> rowid;
  const AudioFileLocationsCompanion({
    this.locationId = const Value.absent(),
    this.audioFileId = const Value.absent(),
    this.locationUri = const Value.absent(),
    this.normalizedUri = const Value.absent(),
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
  static const VerificationMeta _titleSourceAudioFileIdMeta =
      const VerificationMeta('titleSourceAudioFileId');
  late final GeneratedColumn<String> titleSourceAudioFileId =
      GeneratedColumn<String>(
        'title_source_audio_file_id',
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
  static const VerificationMeta _yearSourceAudioFileIdMeta =
      const VerificationMeta('yearSourceAudioFileId');
  late final GeneratedColumn<String> yearSourceAudioFileId =
      GeneratedColumn<String>(
        'year_source_audio_file_id',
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
  static const VerificationMeta _genreSourceAudioFileIdMeta =
      const VerificationMeta('genreSourceAudioFileId');
  late final GeneratedColumn<String> genreSourceAudioFileId =
      GeneratedColumn<String>(
        'genre_source_audio_file_id',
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
  static const VerificationMeta _commentSourceAudioFileIdMeta =
      const VerificationMeta('commentSourceAudioFileId');
  late final GeneratedColumn<String> commentSourceAudioFileId =
      GeneratedColumn<String>(
        'comment_source_audio_file_id',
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
  static const VerificationMeta _artworkSourceAudioFileIdMeta =
      const VerificationMeta('artworkSourceAudioFileId');
  late final GeneratedColumn<String> artworkSourceAudioFileId =
      GeneratedColumn<String>(
        'artwork_source_audio_file_id',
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
    titleSourceAudioFileId,
    year,
    yearOrigin,
    yearSourceAudioFileId,
    genre,
    genreOrigin,
    genreSourceAudioFileId,
    comment,
    commentOrigin,
    commentSourceAudioFileId,
    artworkAssetId,
    artworkOrigin,
    artworkSourceAudioFileId,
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
    if (data.containsKey('title_source_audio_file_id')) {
      context.handle(
        _titleSourceAudioFileIdMeta,
        titleSourceAudioFileId.isAcceptableOrUnknown(
          data['title_source_audio_file_id']!,
          _titleSourceAudioFileIdMeta,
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
    if (data.containsKey('year_source_audio_file_id')) {
      context.handle(
        _yearSourceAudioFileIdMeta,
        yearSourceAudioFileId.isAcceptableOrUnknown(
          data['year_source_audio_file_id']!,
          _yearSourceAudioFileIdMeta,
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
    if (data.containsKey('genre_source_audio_file_id')) {
      context.handle(
        _genreSourceAudioFileIdMeta,
        genreSourceAudioFileId.isAcceptableOrUnknown(
          data['genre_source_audio_file_id']!,
          _genreSourceAudioFileIdMeta,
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
    if (data.containsKey('comment_source_audio_file_id')) {
      context.handle(
        _commentSourceAudioFileIdMeta,
        commentSourceAudioFileId.isAcceptableOrUnknown(
          data['comment_source_audio_file_id']!,
          _commentSourceAudioFileIdMeta,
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
    if (data.containsKey('artwork_source_audio_file_id')) {
      context.handle(
        _artworkSourceAudioFileIdMeta,
        artworkSourceAudioFileId.isAcceptableOrUnknown(
          data['artwork_source_audio_file_id']!,
          _artworkSourceAudioFileIdMeta,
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
      titleSourceAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_source_audio_file_id'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      yearOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}year_origin'],
      ),
      yearSourceAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}year_source_audio_file_id'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      ),
      genreOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre_origin'],
      ),
      genreSourceAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre_source_audio_file_id'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
      commentOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment_origin'],
      ),
      commentSourceAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment_source_audio_file_id'],
      ),
      artworkAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_asset_id'],
      ),
      artworkOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_origin'],
      ),
      artworkSourceAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_source_audio_file_id'],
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
    'FOREIGN KEY(title_source_audio_file_id, track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
    'FOREIGN KEY(year_source_audio_file_id, track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
    'FOREIGN KEY(genre_source_audio_file_id, track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
    'FOREIGN KEY(comment_source_audio_file_id, track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
    'FOREIGN KEY(artwork_source_audio_file_id, track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
    'CHECK((title IS NULL AND title_origin IS NULL AND title_source_audio_file_id IS NULL)OR(title IS NOT NULL AND title_origin = \'user\' AND title_source_audio_file_id IS NULL)OR(title IS NOT NULL AND title_origin = \'embedded\' AND title_source_audio_file_id IS NOT NULL))',
    'CHECK((year IS NULL AND year_origin IS NULL AND year_source_audio_file_id IS NULL)OR(year IS NOT NULL AND year_origin = \'user\' AND year_source_audio_file_id IS NULL)OR(year IS NOT NULL AND year_origin = \'embedded\' AND year_source_audio_file_id IS NOT NULL))',
    'CHECK((genre IS NULL AND genre_origin IS NULL AND genre_source_audio_file_id IS NULL)OR(genre IS NOT NULL AND genre_origin = \'user\' AND genre_source_audio_file_id IS NULL)OR(genre IS NOT NULL AND genre_origin = \'embedded\' AND genre_source_audio_file_id IS NOT NULL))',
    'CHECK((comment IS NULL AND comment_origin IS NULL AND comment_source_audio_file_id IS NULL)OR(comment IS NOT NULL AND comment_origin = \'user\' AND comment_source_audio_file_id IS NULL)OR(comment IS NOT NULL AND comment_origin = \'embedded\' AND comment_source_audio_file_id IS NOT NULL))',
    'CHECK((artwork_asset_id IS NULL AND artwork_origin IS NULL AND artwork_source_audio_file_id IS NULL)OR(artwork_asset_id IS NOT NULL AND artwork_origin = \'user\' AND artwork_source_audio_file_id IS NULL)OR(artwork_asset_id IS NOT NULL AND artwork_origin = \'embedded\' AND artwork_source_audio_file_id IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackMetadataData extends DataClass
    implements Insertable<TrackMetadataData> {
  final String trackId;
  final String? title;
  final String? titleOrigin;
  final String? titleSourceAudioFileId;
  final int? year;
  final String? yearOrigin;
  final String? yearSourceAudioFileId;
  final String? genre;
  final String? genreOrigin;
  final String? genreSourceAudioFileId;
  final String? comment;
  final String? commentOrigin;
  final String? commentSourceAudioFileId;
  final String? artworkAssetId;
  final String? artworkOrigin;
  final String? artworkSourceAudioFileId;
  final int updatedAt;
  const TrackMetadataData({
    required this.trackId,
    this.title,
    this.titleOrigin,
    this.titleSourceAudioFileId,
    this.year,
    this.yearOrigin,
    this.yearSourceAudioFileId,
    this.genre,
    this.genreOrigin,
    this.genreSourceAudioFileId,
    this.comment,
    this.commentOrigin,
    this.commentSourceAudioFileId,
    this.artworkAssetId,
    this.artworkOrigin,
    this.artworkSourceAudioFileId,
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
    if (!nullToAbsent || titleSourceAudioFileId != null) {
      map['title_source_audio_file_id'] = Variable<String>(
        titleSourceAudioFileId,
      );
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || yearOrigin != null) {
      map['year_origin'] = Variable<String>(yearOrigin);
    }
    if (!nullToAbsent || yearSourceAudioFileId != null) {
      map['year_source_audio_file_id'] = Variable<String>(
        yearSourceAudioFileId,
      );
    }
    if (!nullToAbsent || genre != null) {
      map['genre'] = Variable<String>(genre);
    }
    if (!nullToAbsent || genreOrigin != null) {
      map['genre_origin'] = Variable<String>(genreOrigin);
    }
    if (!nullToAbsent || genreSourceAudioFileId != null) {
      map['genre_source_audio_file_id'] = Variable<String>(
        genreSourceAudioFileId,
      );
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    if (!nullToAbsent || commentOrigin != null) {
      map['comment_origin'] = Variable<String>(commentOrigin);
    }
    if (!nullToAbsent || commentSourceAudioFileId != null) {
      map['comment_source_audio_file_id'] = Variable<String>(
        commentSourceAudioFileId,
      );
    }
    if (!nullToAbsent || artworkAssetId != null) {
      map['artwork_asset_id'] = Variable<String>(artworkAssetId);
    }
    if (!nullToAbsent || artworkOrigin != null) {
      map['artwork_origin'] = Variable<String>(artworkOrigin);
    }
    if (!nullToAbsent || artworkSourceAudioFileId != null) {
      map['artwork_source_audio_file_id'] = Variable<String>(
        artworkSourceAudioFileId,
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
      titleSourceAudioFileId: titleSourceAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(titleSourceAudioFileId),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      yearOrigin: yearOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(yearOrigin),
      yearSourceAudioFileId: yearSourceAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(yearSourceAudioFileId),
      genre: genre == null && nullToAbsent
          ? const Value.absent()
          : Value(genre),
      genreOrigin: genreOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(genreOrigin),
      genreSourceAudioFileId: genreSourceAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(genreSourceAudioFileId),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      commentOrigin: commentOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(commentOrigin),
      commentSourceAudioFileId: commentSourceAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(commentSourceAudioFileId),
      artworkAssetId: artworkAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkAssetId),
      artworkOrigin: artworkOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkOrigin),
      artworkSourceAudioFileId: artworkSourceAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkSourceAudioFileId),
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
      titleSourceAudioFileId: serializer.fromJson<String?>(
        json['title_source_audio_file_id'],
      ),
      year: serializer.fromJson<int?>(json['year']),
      yearOrigin: serializer.fromJson<String?>(json['year_origin']),
      yearSourceAudioFileId: serializer.fromJson<String?>(
        json['year_source_audio_file_id'],
      ),
      genre: serializer.fromJson<String?>(json['genre']),
      genreOrigin: serializer.fromJson<String?>(json['genre_origin']),
      genreSourceAudioFileId: serializer.fromJson<String?>(
        json['genre_source_audio_file_id'],
      ),
      comment: serializer.fromJson<String?>(json['comment']),
      commentOrigin: serializer.fromJson<String?>(json['comment_origin']),
      commentSourceAudioFileId: serializer.fromJson<String?>(
        json['comment_source_audio_file_id'],
      ),
      artworkAssetId: serializer.fromJson<String?>(json['artwork_asset_id']),
      artworkOrigin: serializer.fromJson<String?>(json['artwork_origin']),
      artworkSourceAudioFileId: serializer.fromJson<String?>(
        json['artwork_source_audio_file_id'],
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
      'title_source_audio_file_id': serializer.toJson<String?>(
        titleSourceAudioFileId,
      ),
      'year': serializer.toJson<int?>(year),
      'year_origin': serializer.toJson<String?>(yearOrigin),
      'year_source_audio_file_id': serializer.toJson<String?>(
        yearSourceAudioFileId,
      ),
      'genre': serializer.toJson<String?>(genre),
      'genre_origin': serializer.toJson<String?>(genreOrigin),
      'genre_source_audio_file_id': serializer.toJson<String?>(
        genreSourceAudioFileId,
      ),
      'comment': serializer.toJson<String?>(comment),
      'comment_origin': serializer.toJson<String?>(commentOrigin),
      'comment_source_audio_file_id': serializer.toJson<String?>(
        commentSourceAudioFileId,
      ),
      'artwork_asset_id': serializer.toJson<String?>(artworkAssetId),
      'artwork_origin': serializer.toJson<String?>(artworkOrigin),
      'artwork_source_audio_file_id': serializer.toJson<String?>(
        artworkSourceAudioFileId,
      ),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  TrackMetadataData copyWith({
    String? trackId,
    Value<String?> title = const Value.absent(),
    Value<String?> titleOrigin = const Value.absent(),
    Value<String?> titleSourceAudioFileId = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<String?> yearOrigin = const Value.absent(),
    Value<String?> yearSourceAudioFileId = const Value.absent(),
    Value<String?> genre = const Value.absent(),
    Value<String?> genreOrigin = const Value.absent(),
    Value<String?> genreSourceAudioFileId = const Value.absent(),
    Value<String?> comment = const Value.absent(),
    Value<String?> commentOrigin = const Value.absent(),
    Value<String?> commentSourceAudioFileId = const Value.absent(),
    Value<String?> artworkAssetId = const Value.absent(),
    Value<String?> artworkOrigin = const Value.absent(),
    Value<String?> artworkSourceAudioFileId = const Value.absent(),
    int? updatedAt,
  }) => TrackMetadataData(
    trackId: trackId ?? this.trackId,
    title: title.present ? title.value : this.title,
    titleOrigin: titleOrigin.present ? titleOrigin.value : this.titleOrigin,
    titleSourceAudioFileId: titleSourceAudioFileId.present
        ? titleSourceAudioFileId.value
        : this.titleSourceAudioFileId,
    year: year.present ? year.value : this.year,
    yearOrigin: yearOrigin.present ? yearOrigin.value : this.yearOrigin,
    yearSourceAudioFileId: yearSourceAudioFileId.present
        ? yearSourceAudioFileId.value
        : this.yearSourceAudioFileId,
    genre: genre.present ? genre.value : this.genre,
    genreOrigin: genreOrigin.present ? genreOrigin.value : this.genreOrigin,
    genreSourceAudioFileId: genreSourceAudioFileId.present
        ? genreSourceAudioFileId.value
        : this.genreSourceAudioFileId,
    comment: comment.present ? comment.value : this.comment,
    commentOrigin: commentOrigin.present
        ? commentOrigin.value
        : this.commentOrigin,
    commentSourceAudioFileId: commentSourceAudioFileId.present
        ? commentSourceAudioFileId.value
        : this.commentSourceAudioFileId,
    artworkAssetId: artworkAssetId.present
        ? artworkAssetId.value
        : this.artworkAssetId,
    artworkOrigin: artworkOrigin.present
        ? artworkOrigin.value
        : this.artworkOrigin,
    artworkSourceAudioFileId: artworkSourceAudioFileId.present
        ? artworkSourceAudioFileId.value
        : this.artworkSourceAudioFileId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TrackMetadataData copyWithCompanion(TrackMetadataCompanion data) {
    return TrackMetadataData(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      title: data.title.present ? data.title.value : this.title,
      titleOrigin: data.titleOrigin.present
          ? data.titleOrigin.value
          : this.titleOrigin,
      titleSourceAudioFileId: data.titleSourceAudioFileId.present
          ? data.titleSourceAudioFileId.value
          : this.titleSourceAudioFileId,
      year: data.year.present ? data.year.value : this.year,
      yearOrigin: data.yearOrigin.present
          ? data.yearOrigin.value
          : this.yearOrigin,
      yearSourceAudioFileId: data.yearSourceAudioFileId.present
          ? data.yearSourceAudioFileId.value
          : this.yearSourceAudioFileId,
      genre: data.genre.present ? data.genre.value : this.genre,
      genreOrigin: data.genreOrigin.present
          ? data.genreOrigin.value
          : this.genreOrigin,
      genreSourceAudioFileId: data.genreSourceAudioFileId.present
          ? data.genreSourceAudioFileId.value
          : this.genreSourceAudioFileId,
      comment: data.comment.present ? data.comment.value : this.comment,
      commentOrigin: data.commentOrigin.present
          ? data.commentOrigin.value
          : this.commentOrigin,
      commentSourceAudioFileId: data.commentSourceAudioFileId.present
          ? data.commentSourceAudioFileId.value
          : this.commentSourceAudioFileId,
      artworkAssetId: data.artworkAssetId.present
          ? data.artworkAssetId.value
          : this.artworkAssetId,
      artworkOrigin: data.artworkOrigin.present
          ? data.artworkOrigin.value
          : this.artworkOrigin,
      artworkSourceAudioFileId: data.artworkSourceAudioFileId.present
          ? data.artworkSourceAudioFileId.value
          : this.artworkSourceAudioFileId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackMetadataData(')
          ..write('trackId: $trackId, ')
          ..write('title: $title, ')
          ..write('titleOrigin: $titleOrigin, ')
          ..write('titleSourceAudioFileId: $titleSourceAudioFileId, ')
          ..write('year: $year, ')
          ..write('yearOrigin: $yearOrigin, ')
          ..write('yearSourceAudioFileId: $yearSourceAudioFileId, ')
          ..write('genre: $genre, ')
          ..write('genreOrigin: $genreOrigin, ')
          ..write('genreSourceAudioFileId: $genreSourceAudioFileId, ')
          ..write('comment: $comment, ')
          ..write('commentOrigin: $commentOrigin, ')
          ..write('commentSourceAudioFileId: $commentSourceAudioFileId, ')
          ..write('artworkAssetId: $artworkAssetId, ')
          ..write('artworkOrigin: $artworkOrigin, ')
          ..write('artworkSourceAudioFileId: $artworkSourceAudioFileId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    trackId,
    title,
    titleOrigin,
    titleSourceAudioFileId,
    year,
    yearOrigin,
    yearSourceAudioFileId,
    genre,
    genreOrigin,
    genreSourceAudioFileId,
    comment,
    commentOrigin,
    commentSourceAudioFileId,
    artworkAssetId,
    artworkOrigin,
    artworkSourceAudioFileId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackMetadataData &&
          other.trackId == this.trackId &&
          other.title == this.title &&
          other.titleOrigin == this.titleOrigin &&
          other.titleSourceAudioFileId == this.titleSourceAudioFileId &&
          other.year == this.year &&
          other.yearOrigin == this.yearOrigin &&
          other.yearSourceAudioFileId == this.yearSourceAudioFileId &&
          other.genre == this.genre &&
          other.genreOrigin == this.genreOrigin &&
          other.genreSourceAudioFileId == this.genreSourceAudioFileId &&
          other.comment == this.comment &&
          other.commentOrigin == this.commentOrigin &&
          other.commentSourceAudioFileId == this.commentSourceAudioFileId &&
          other.artworkAssetId == this.artworkAssetId &&
          other.artworkOrigin == this.artworkOrigin &&
          other.artworkSourceAudioFileId == this.artworkSourceAudioFileId &&
          other.updatedAt == this.updatedAt);
}

class TrackMetadataCompanion extends UpdateCompanion<TrackMetadataData> {
  final Value<String> trackId;
  final Value<String?> title;
  final Value<String?> titleOrigin;
  final Value<String?> titleSourceAudioFileId;
  final Value<int?> year;
  final Value<String?> yearOrigin;
  final Value<String?> yearSourceAudioFileId;
  final Value<String?> genre;
  final Value<String?> genreOrigin;
  final Value<String?> genreSourceAudioFileId;
  final Value<String?> comment;
  final Value<String?> commentOrigin;
  final Value<String?> commentSourceAudioFileId;
  final Value<String?> artworkAssetId;
  final Value<String?> artworkOrigin;
  final Value<String?> artworkSourceAudioFileId;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const TrackMetadataCompanion({
    this.trackId = const Value.absent(),
    this.title = const Value.absent(),
    this.titleOrigin = const Value.absent(),
    this.titleSourceAudioFileId = const Value.absent(),
    this.year = const Value.absent(),
    this.yearOrigin = const Value.absent(),
    this.yearSourceAudioFileId = const Value.absent(),
    this.genre = const Value.absent(),
    this.genreOrigin = const Value.absent(),
    this.genreSourceAudioFileId = const Value.absent(),
    this.comment = const Value.absent(),
    this.commentOrigin = const Value.absent(),
    this.commentSourceAudioFileId = const Value.absent(),
    this.artworkAssetId = const Value.absent(),
    this.artworkOrigin = const Value.absent(),
    this.artworkSourceAudioFileId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackMetadataCompanion.insert({
    required String trackId,
    this.title = const Value.absent(),
    this.titleOrigin = const Value.absent(),
    this.titleSourceAudioFileId = const Value.absent(),
    this.year = const Value.absent(),
    this.yearOrigin = const Value.absent(),
    this.yearSourceAudioFileId = const Value.absent(),
    this.genre = const Value.absent(),
    this.genreOrigin = const Value.absent(),
    this.genreSourceAudioFileId = const Value.absent(),
    this.comment = const Value.absent(),
    this.commentOrigin = const Value.absent(),
    this.commentSourceAudioFileId = const Value.absent(),
    this.artworkAssetId = const Value.absent(),
    this.artworkOrigin = const Value.absent(),
    this.artworkSourceAudioFileId = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       updatedAt = Value(updatedAt);
  static Insertable<TrackMetadataData> custom({
    Expression<String>? trackId,
    Expression<String>? title,
    Expression<String>? titleOrigin,
    Expression<String>? titleSourceAudioFileId,
    Expression<int>? year,
    Expression<String>? yearOrigin,
    Expression<String>? yearSourceAudioFileId,
    Expression<String>? genre,
    Expression<String>? genreOrigin,
    Expression<String>? genreSourceAudioFileId,
    Expression<String>? comment,
    Expression<String>? commentOrigin,
    Expression<String>? commentSourceAudioFileId,
    Expression<String>? artworkAssetId,
    Expression<String>? artworkOrigin,
    Expression<String>? artworkSourceAudioFileId,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (title != null) 'title': title,
      if (titleOrigin != null) 'title_origin': titleOrigin,
      if (titleSourceAudioFileId != null)
        'title_source_audio_file_id': titleSourceAudioFileId,
      if (year != null) 'year': year,
      if (yearOrigin != null) 'year_origin': yearOrigin,
      if (yearSourceAudioFileId != null)
        'year_source_audio_file_id': yearSourceAudioFileId,
      if (genre != null) 'genre': genre,
      if (genreOrigin != null) 'genre_origin': genreOrigin,
      if (genreSourceAudioFileId != null)
        'genre_source_audio_file_id': genreSourceAudioFileId,
      if (comment != null) 'comment': comment,
      if (commentOrigin != null) 'comment_origin': commentOrigin,
      if (commentSourceAudioFileId != null)
        'comment_source_audio_file_id': commentSourceAudioFileId,
      if (artworkAssetId != null) 'artwork_asset_id': artworkAssetId,
      if (artworkOrigin != null) 'artwork_origin': artworkOrigin,
      if (artworkSourceAudioFileId != null)
        'artwork_source_audio_file_id': artworkSourceAudioFileId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackMetadataCompanion copyWith({
    Value<String>? trackId,
    Value<String?>? title,
    Value<String?>? titleOrigin,
    Value<String?>? titleSourceAudioFileId,
    Value<int?>? year,
    Value<String?>? yearOrigin,
    Value<String?>? yearSourceAudioFileId,
    Value<String?>? genre,
    Value<String?>? genreOrigin,
    Value<String?>? genreSourceAudioFileId,
    Value<String?>? comment,
    Value<String?>? commentOrigin,
    Value<String?>? commentSourceAudioFileId,
    Value<String?>? artworkAssetId,
    Value<String?>? artworkOrigin,
    Value<String?>? artworkSourceAudioFileId,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return TrackMetadataCompanion(
      trackId: trackId ?? this.trackId,
      title: title ?? this.title,
      titleOrigin: titleOrigin ?? this.titleOrigin,
      titleSourceAudioFileId:
          titleSourceAudioFileId ?? this.titleSourceAudioFileId,
      year: year ?? this.year,
      yearOrigin: yearOrigin ?? this.yearOrigin,
      yearSourceAudioFileId:
          yearSourceAudioFileId ?? this.yearSourceAudioFileId,
      genre: genre ?? this.genre,
      genreOrigin: genreOrigin ?? this.genreOrigin,
      genreSourceAudioFileId:
          genreSourceAudioFileId ?? this.genreSourceAudioFileId,
      comment: comment ?? this.comment,
      commentOrigin: commentOrigin ?? this.commentOrigin,
      commentSourceAudioFileId:
          commentSourceAudioFileId ?? this.commentSourceAudioFileId,
      artworkAssetId: artworkAssetId ?? this.artworkAssetId,
      artworkOrigin: artworkOrigin ?? this.artworkOrigin,
      artworkSourceAudioFileId:
          artworkSourceAudioFileId ?? this.artworkSourceAudioFileId,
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
    if (titleSourceAudioFileId.present) {
      map['title_source_audio_file_id'] = Variable<String>(
        titleSourceAudioFileId.value,
      );
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (yearOrigin.present) {
      map['year_origin'] = Variable<String>(yearOrigin.value);
    }
    if (yearSourceAudioFileId.present) {
      map['year_source_audio_file_id'] = Variable<String>(
        yearSourceAudioFileId.value,
      );
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (genreOrigin.present) {
      map['genre_origin'] = Variable<String>(genreOrigin.value);
    }
    if (genreSourceAudioFileId.present) {
      map['genre_source_audio_file_id'] = Variable<String>(
        genreSourceAudioFileId.value,
      );
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (commentOrigin.present) {
      map['comment_origin'] = Variable<String>(commentOrigin.value);
    }
    if (commentSourceAudioFileId.present) {
      map['comment_source_audio_file_id'] = Variable<String>(
        commentSourceAudioFileId.value,
      );
    }
    if (artworkAssetId.present) {
      map['artwork_asset_id'] = Variable<String>(artworkAssetId.value);
    }
    if (artworkOrigin.present) {
      map['artwork_origin'] = Variable<String>(artworkOrigin.value);
    }
    if (artworkSourceAudioFileId.present) {
      map['artwork_source_audio_file_id'] = Variable<String>(
        artworkSourceAudioFileId.value,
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
          ..write('titleSourceAudioFileId: $titleSourceAudioFileId, ')
          ..write('year: $year, ')
          ..write('yearOrigin: $yearOrigin, ')
          ..write('yearSourceAudioFileId: $yearSourceAudioFileId, ')
          ..write('genre: $genre, ')
          ..write('genreOrigin: $genreOrigin, ')
          ..write('genreSourceAudioFileId: $genreSourceAudioFileId, ')
          ..write('comment: $comment, ')
          ..write('commentOrigin: $commentOrigin, ')
          ..write('commentSourceAudioFileId: $commentSourceAudioFileId, ')
          ..write('artworkAssetId: $artworkAssetId, ')
          ..write('artworkOrigin: $artworkOrigin, ')
          ..write('artworkSourceAudioFileId: $artworkSourceAudioFileId, ')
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
  bool get dontWriteConstraints => true;
}

class Album extends DataClass implements Insertable<Album> {
  final String albumId;
  final String title;
  final String normalizedTitle;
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
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Album> custom({
    Expression<String>? albumId,
    Expression<String>? title,
    Expression<String>? normalizedTitle,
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
    $customConstraints: 'NOT NULL CHECK (origin IN (\'embedded\', \'user\'))',
  );
  static const VerificationMeta _sourceAudioFileIdMeta = const VerificationMeta(
    'sourceAudioFileId',
  );
  late final GeneratedColumn<String> sourceAudioFileId =
      GeneratedColumn<String>(
        'source_audio_file_id',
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
    sourceAudioFileId,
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
    if (data.containsKey('source_audio_file_id')) {
      context.handle(
        _sourceAudioFileIdMeta,
        sourceAudioFileId.isAcceptableOrUnknown(
          data['source_audio_file_id']!,
          _sourceAudioFileIdMeta,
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
      sourceAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_audio_file_id'],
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
    'CHECK((origin = \'user\' AND source_audio_file_id IS NULL)OR(origin = \'embedded\' AND source_audio_file_id IS NOT NULL))',
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(artist_id)REFERENCES artists(artist_id)ON DELETE RESTRICT',
    'FOREIGN KEY(source_audio_file_id, track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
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
  final String? sourceAudioFileId;
  const TrackArtist({
    required this.trackId,
    required this.artistId,
    required this.role,
    required this.position,
    required this.origin,
    this.sourceAudioFileId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['artist_id'] = Variable<String>(artistId);
    map['role'] = Variable<String>(role);
    map['position'] = Variable<int>(position);
    map['origin'] = Variable<String>(origin);
    if (!nullToAbsent || sourceAudioFileId != null) {
      map['source_audio_file_id'] = Variable<String>(sourceAudioFileId);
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
      sourceAudioFileId: sourceAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceAudioFileId),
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
      sourceAudioFileId: serializer.fromJson<String?>(
        json['source_audio_file_id'],
      ),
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
      'source_audio_file_id': serializer.toJson<String?>(sourceAudioFileId),
    };
  }

  TrackArtist copyWith({
    String? trackId,
    String? artistId,
    String? role,
    int? position,
    String? origin,
    Value<String?> sourceAudioFileId = const Value.absent(),
  }) => TrackArtist(
    trackId: trackId ?? this.trackId,
    artistId: artistId ?? this.artistId,
    role: role ?? this.role,
    position: position ?? this.position,
    origin: origin ?? this.origin,
    sourceAudioFileId: sourceAudioFileId.present
        ? sourceAudioFileId.value
        : this.sourceAudioFileId,
  );
  TrackArtist copyWithCompanion(TrackArtistsCompanion data) {
    return TrackArtist(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      role: data.role.present ? data.role.value : this.role,
      position: data.position.present ? data.position.value : this.position,
      origin: data.origin.present ? data.origin.value : this.origin,
      sourceAudioFileId: data.sourceAudioFileId.present
          ? data.sourceAudioFileId.value
          : this.sourceAudioFileId,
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
          ..write('sourceAudioFileId: $sourceAudioFileId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(trackId, artistId, role, position, origin, sourceAudioFileId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackArtist &&
          other.trackId == this.trackId &&
          other.artistId == this.artistId &&
          other.role == this.role &&
          other.position == this.position &&
          other.origin == this.origin &&
          other.sourceAudioFileId == this.sourceAudioFileId);
}

class TrackArtistsCompanion extends UpdateCompanion<TrackArtist> {
  final Value<String> trackId;
  final Value<String> artistId;
  final Value<String> role;
  final Value<int> position;
  final Value<String> origin;
  final Value<String?> sourceAudioFileId;
  final Value<int> rowid;
  const TrackArtistsCompanion({
    this.trackId = const Value.absent(),
    this.artistId = const Value.absent(),
    this.role = const Value.absent(),
    this.position = const Value.absent(),
    this.origin = const Value.absent(),
    this.sourceAudioFileId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackArtistsCompanion.insert({
    required String trackId,
    required String artistId,
    required String role,
    this.position = const Value.absent(),
    required String origin,
    this.sourceAudioFileId = const Value.absent(),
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
    Expression<String>? sourceAudioFileId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (artistId != null) 'artist_id': artistId,
      if (role != null) 'role': role,
      if (position != null) 'position': position,
      if (origin != null) 'origin': origin,
      if (sourceAudioFileId != null) 'source_audio_file_id': sourceAudioFileId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackArtistsCompanion copyWith({
    Value<String>? trackId,
    Value<String>? artistId,
    Value<String>? role,
    Value<int>? position,
    Value<String>? origin,
    Value<String?>? sourceAudioFileId,
    Value<int>? rowid,
  }) {
    return TrackArtistsCompanion(
      trackId: trackId ?? this.trackId,
      artistId: artistId ?? this.artistId,
      role: role ?? this.role,
      position: position ?? this.position,
      origin: origin ?? this.origin,
      sourceAudioFileId: sourceAudioFileId ?? this.sourceAudioFileId,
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
    if (sourceAudioFileId.present) {
      map['source_audio_file_id'] = Variable<String>(sourceAudioFileId.value);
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
          ..write('sourceAudioFileId: $sourceAudioFileId, ')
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
    $customConstraints: 'NOT NULL CHECK (origin IN (\'embedded\', \'user\'))',
  );
  static const VerificationMeta _sourceAudioFileIdMeta = const VerificationMeta(
    'sourceAudioFileId',
  );
  late final GeneratedColumn<String> sourceAudioFileId =
      GeneratedColumn<String>(
        'source_audio_file_id',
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
    sourceAudioFileId,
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
    if (data.containsKey('source_audio_file_id')) {
      context.handle(
        _sourceAudioFileIdMeta,
        sourceAudioFileId.isAcceptableOrUnknown(
          data['source_audio_file_id']!,
          _sourceAudioFileIdMeta,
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
      sourceAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_audio_file_id'],
      ),
    );
  }

  @override
  TrackAlbums createAlias(String alias) {
    return TrackAlbums(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'CHECK((origin = \'user\' AND source_audio_file_id IS NULL)OR(origin = \'embedded\' AND source_audio_file_id IS NOT NULL))',
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(album_id)REFERENCES albums(album_id)ON DELETE RESTRICT',
    'FOREIGN KEY(source_audio_file_id, track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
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
  final String? sourceAudioFileId;
  const TrackAlbum({
    required this.trackAlbumId,
    required this.trackId,
    required this.albumId,
    this.discNumber,
    this.trackNumber,
    required this.origin,
    this.sourceAudioFileId,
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
    if (!nullToAbsent || sourceAudioFileId != null) {
      map['source_audio_file_id'] = Variable<String>(sourceAudioFileId);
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
      sourceAudioFileId: sourceAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceAudioFileId),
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
      sourceAudioFileId: serializer.fromJson<String?>(
        json['source_audio_file_id'],
      ),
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
      'source_audio_file_id': serializer.toJson<String?>(sourceAudioFileId),
    };
  }

  TrackAlbum copyWith({
    String? trackAlbumId,
    String? trackId,
    String? albumId,
    Value<int?> discNumber = const Value.absent(),
    Value<int?> trackNumber = const Value.absent(),
    String? origin,
    Value<String?> sourceAudioFileId = const Value.absent(),
  }) => TrackAlbum(
    trackAlbumId: trackAlbumId ?? this.trackAlbumId,
    trackId: trackId ?? this.trackId,
    albumId: albumId ?? this.albumId,
    discNumber: discNumber.present ? discNumber.value : this.discNumber,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    origin: origin ?? this.origin,
    sourceAudioFileId: sourceAudioFileId.present
        ? sourceAudioFileId.value
        : this.sourceAudioFileId,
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
      sourceAudioFileId: data.sourceAudioFileId.present
          ? data.sourceAudioFileId.value
          : this.sourceAudioFileId,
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
          ..write('sourceAudioFileId: $sourceAudioFileId')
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
    sourceAudioFileId,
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
          other.sourceAudioFileId == this.sourceAudioFileId);
}

class TrackAlbumsCompanion extends UpdateCompanion<TrackAlbum> {
  final Value<String> trackAlbumId;
  final Value<String> trackId;
  final Value<String> albumId;
  final Value<int?> discNumber;
  final Value<int?> trackNumber;
  final Value<String> origin;
  final Value<String?> sourceAudioFileId;
  final Value<int> rowid;
  const TrackAlbumsCompanion({
    this.trackAlbumId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.albumId = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.origin = const Value.absent(),
    this.sourceAudioFileId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackAlbumsCompanion.insert({
    required String trackAlbumId,
    required String trackId,
    required String albumId,
    this.discNumber = const Value.absent(),
    this.trackNumber = const Value.absent(),
    required String origin,
    this.sourceAudioFileId = const Value.absent(),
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
    Expression<String>? sourceAudioFileId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackAlbumId != null) 'track_album_id': trackAlbumId,
      if (trackId != null) 'track_id': trackId,
      if (albumId != null) 'album_id': albumId,
      if (discNumber != null) 'disc_number': discNumber,
      if (trackNumber != null) 'track_number': trackNumber,
      if (origin != null) 'origin': origin,
      if (sourceAudioFileId != null) 'source_audio_file_id': sourceAudioFileId,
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
    Value<String?>? sourceAudioFileId,
    Value<int>? rowid,
  }) {
    return TrackAlbumsCompanion(
      trackAlbumId: trackAlbumId ?? this.trackAlbumId,
      trackId: trackId ?? this.trackId,
      albumId: albumId ?? this.albumId,
      discNumber: discNumber ?? this.discNumber,
      trackNumber: trackNumber ?? this.trackNumber,
      origin: origin ?? this.origin,
      sourceAudioFileId: sourceAudioFileId ?? this.sourceAudioFileId,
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
    if (sourceAudioFileId.present) {
      map['source_audio_file_id'] = Variable<String>(sourceAudioFileId.value);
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
          ..write('sourceAudioFileId: $sourceAudioFileId, ')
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
  @override
  List<GeneratedColumn> get $columns => [albumId, artistId, role, position];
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
    );
  }

  @override
  AlbumArtists createAlias(String alias) {
    return AlbumArtists(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(album_id, artist_id, role)',
    'FOREIGN KEY(album_id)REFERENCES albums(album_id)ON DELETE CASCADE',
    'FOREIGN KEY(artist_id)REFERENCES artists(artist_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AlbumArtist extends DataClass implements Insertable<AlbumArtist> {
  final String albumId;
  final String artistId;
  final String role;
  final int position;
  const AlbumArtist({
    required this.albumId,
    required this.artistId,
    required this.role,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['album_id'] = Variable<String>(albumId);
    map['artist_id'] = Variable<String>(artistId);
    map['role'] = Variable<String>(role);
    map['position'] = Variable<int>(position);
    return map;
  }

  AlbumArtistsCompanion toCompanion(bool nullToAbsent) {
    return AlbumArtistsCompanion(
      albumId: Value(albumId),
      artistId: Value(artistId),
      role: Value(role),
      position: Value(position),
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
    };
  }

  AlbumArtist copyWith({
    String? albumId,
    String? artistId,
    String? role,
    int? position,
  }) => AlbumArtist(
    albumId: albumId ?? this.albumId,
    artistId: artistId ?? this.artistId,
    role: role ?? this.role,
    position: position ?? this.position,
  );
  AlbumArtist copyWithCompanion(AlbumArtistsCompanion data) {
    return AlbumArtist(
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      role: data.role.present ? data.role.value : this.role,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumArtist(')
          ..write('albumId: $albumId, ')
          ..write('artistId: $artistId, ')
          ..write('role: $role, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(albumId, artistId, role, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumArtist &&
          other.albumId == this.albumId &&
          other.artistId == this.artistId &&
          other.role == this.role &&
          other.position == this.position);
}

class AlbumArtistsCompanion extends UpdateCompanion<AlbumArtist> {
  final Value<String> albumId;
  final Value<String> artistId;
  final Value<String> role;
  final Value<int> position;
  final Value<int> rowid;
  const AlbumArtistsCompanion({
    this.albumId = const Value.absent(),
    this.artistId = const Value.absent(),
    this.role = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumArtistsCompanion.insert({
    required String albumId,
    required String artistId,
    required String role,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId),
       artistId = Value(artistId),
       role = Value(role);
  static Insertable<AlbumArtist> custom({
    Expression<String>? albumId,
    Expression<String>? artistId,
    Expression<String>? role,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (albumId != null) 'album_id': albumId,
      if (artistId != null) 'artist_id': artistId,
      if (role != null) 'role': role,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumArtistsCompanion copyWith({
    Value<String>? albumId,
    Value<String>? artistId,
    Value<String>? role,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return AlbumArtistsCompanion(
      albumId: albumId ?? this.albumId,
      artistId: artistId ?? this.artistId,
      role: role ?? this.role,
      position: position ?? this.position,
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

class TrackAudioFilePreferences extends Table
    with TableInfo<TrackAudioFilePreferences, TrackAudioFilePreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackAudioFilePreferences(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [trackId, audioFileId, selectedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_audio_file_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackAudioFilePreference> instance, {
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
  TrackAudioFilePreference map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackAudioFilePreference(
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      audioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file_id'],
      )!,
      selectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selected_at'],
      )!,
    );
  }

  @override
  TrackAudioFilePreferences createAlias(String alias) {
    return TrackAudioFilePreferences(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(audio_file_id, track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TrackAudioFilePreference extends DataClass
    implements Insertable<TrackAudioFilePreference> {
  final String trackId;
  final String audioFileId;
  final int selectedAt;
  const TrackAudioFilePreference({
    required this.trackId,
    required this.audioFileId,
    required this.selectedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['audio_file_id'] = Variable<String>(audioFileId);
    map['selected_at'] = Variable<int>(selectedAt);
    return map;
  }

  TrackAudioFilePreferencesCompanion toCompanion(bool nullToAbsent) {
    return TrackAudioFilePreferencesCompanion(
      trackId: Value(trackId),
      audioFileId: Value(audioFileId),
      selectedAt: Value(selectedAt),
    );
  }

  factory TrackAudioFilePreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackAudioFilePreference(
      trackId: serializer.fromJson<String>(json['track_id']),
      audioFileId: serializer.fromJson<String>(json['audio_file_id']),
      selectedAt: serializer.fromJson<int>(json['selected_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'audio_file_id': serializer.toJson<String>(audioFileId),
      'selected_at': serializer.toJson<int>(selectedAt),
    };
  }

  TrackAudioFilePreference copyWith({
    String? trackId,
    String? audioFileId,
    int? selectedAt,
  }) => TrackAudioFilePreference(
    trackId: trackId ?? this.trackId,
    audioFileId: audioFileId ?? this.audioFileId,
    selectedAt: selectedAt ?? this.selectedAt,
  );
  TrackAudioFilePreference copyWithCompanion(
    TrackAudioFilePreferencesCompanion data,
  ) {
    return TrackAudioFilePreference(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      audioFileId: data.audioFileId.present
          ? data.audioFileId.value
          : this.audioFileId,
      selectedAt: data.selectedAt.present
          ? data.selectedAt.value
          : this.selectedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackAudioFilePreference(')
          ..write('trackId: $trackId, ')
          ..write('audioFileId: $audioFileId, ')
          ..write('selectedAt: $selectedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, audioFileId, selectedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackAudioFilePreference &&
          other.trackId == this.trackId &&
          other.audioFileId == this.audioFileId &&
          other.selectedAt == this.selectedAt);
}

class TrackAudioFilePreferencesCompanion
    extends UpdateCompanion<TrackAudioFilePreference> {
  final Value<String> trackId;
  final Value<String> audioFileId;
  final Value<int> selectedAt;
  final Value<int> rowid;
  const TrackAudioFilePreferencesCompanion({
    this.trackId = const Value.absent(),
    this.audioFileId = const Value.absent(),
    this.selectedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackAudioFilePreferencesCompanion.insert({
    required String trackId,
    required String audioFileId,
    required int selectedAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       audioFileId = Value(audioFileId),
       selectedAt = Value(selectedAt);
  static Insertable<TrackAudioFilePreference> custom({
    Expression<String>? trackId,
    Expression<String>? audioFileId,
    Expression<int>? selectedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (audioFileId != null) 'audio_file_id': audioFileId,
      if (selectedAt != null) 'selected_at': selectedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackAudioFilePreferencesCompanion copyWith({
    Value<String>? trackId,
    Value<String>? audioFileId,
    Value<int>? selectedAt,
    Value<int>? rowid,
  }) {
    return TrackAudioFilePreferencesCompanion(
      trackId: trackId ?? this.trackId,
      audioFileId: audioFileId ?? this.audioFileId,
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
    if (audioFileId.present) {
      map['audio_file_id'] = Variable<String>(audioFileId.value);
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
    return (StringBuffer('TrackAudioFilePreferencesCompanion(')
          ..write('trackId: $trackId, ')
          ..write('audioFileId: $audioFileId, ')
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
  static const VerificationMeta _currentAudioFileIdMeta =
      const VerificationMeta('currentAudioFileId');
  late final GeneratedColumn<String> currentAudioFileId =
      GeneratedColumn<String>(
        'current_audio_file_id',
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
    currentAudioFileId,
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
    if (data.containsKey('current_audio_file_id')) {
      context.handle(
        _currentAudioFileIdMeta,
        currentAudioFileId.isAcceptableOrUnknown(
          data['current_audio_file_id']!,
          _currentAudioFileIdMeta,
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
      currentAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_audio_file_id'],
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
    'CHECK(current_audio_file_id IS NULL OR current_track_id IS NOT NULL)',
    'FOREIGN KEY(current_track_id)REFERENCES tracks(track_id)ON DELETE SET NULL',
    'FOREIGN KEY(current_audio_file_id, current_track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PlaybackStateData extends DataClass
    implements Insertable<PlaybackStateData> {
  final int stateId;
  final String? currentTrackId;
  final String? currentAudioFileId;
  final int positionMs;
  final double volume;
  final String repeatMode;
  final int shuffleEnabled;
  final int wasPlaying;
  final int updatedAt;
  const PlaybackStateData({
    required this.stateId,
    this.currentTrackId,
    this.currentAudioFileId,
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
    if (!nullToAbsent || currentAudioFileId != null) {
      map['current_audio_file_id'] = Variable<String>(currentAudioFileId);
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
      currentAudioFileId: currentAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentAudioFileId),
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
      currentAudioFileId: serializer.fromJson<String?>(
        json['current_audio_file_id'],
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
      'current_audio_file_id': serializer.toJson<String?>(currentAudioFileId),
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
    Value<String?> currentAudioFileId = const Value.absent(),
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
    currentAudioFileId: currentAudioFileId.present
        ? currentAudioFileId.value
        : this.currentAudioFileId,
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
      currentAudioFileId: data.currentAudioFileId.present
          ? data.currentAudioFileId.value
          : this.currentAudioFileId,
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
          ..write('currentAudioFileId: $currentAudioFileId, ')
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
    currentAudioFileId,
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
          other.currentAudioFileId == this.currentAudioFileId &&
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
  final Value<String?> currentAudioFileId;
  final Value<int> positionMs;
  final Value<double> volume;
  final Value<String> repeatMode;
  final Value<int> shuffleEnabled;
  final Value<int> wasPlaying;
  final Value<int> updatedAt;
  const PlaybackStateCompanion({
    this.stateId = const Value.absent(),
    this.currentTrackId = const Value.absent(),
    this.currentAudioFileId = const Value.absent(),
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
    this.currentAudioFileId = const Value.absent(),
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
    Expression<String>? currentAudioFileId,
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
      if (currentAudioFileId != null)
        'current_audio_file_id': currentAudioFileId,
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
    Value<String?>? currentAudioFileId,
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
      currentAudioFileId: currentAudioFileId ?? this.currentAudioFileId,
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
    if (currentAudioFileId.present) {
      map['current_audio_file_id'] = Variable<String>(currentAudioFileId.value);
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
          ..write('currentAudioFileId: $currentAudioFileId, ')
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
  static const VerificationMeta _preferredAudioFileIdMeta =
      const VerificationMeta('preferredAudioFileId');
  late final GeneratedColumn<String> preferredAudioFileId =
      GeneratedColumn<String>(
        'preferred_audio_file_id',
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
    preferredAudioFileId,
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
    if (data.containsKey('preferred_audio_file_id')) {
      context.handle(
        _preferredAudioFileIdMeta,
        preferredAudioFileId.isAcceptableOrUnknown(
          data['preferred_audio_file_id']!,
          _preferredAudioFileIdMeta,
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
      preferredAudioFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_audio_file_id'],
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
    'CHECK(preferred_audio_file_id IS NULL OR track_id IS NOT NULL)',
    'FOREIGN KEY(track_id)REFERENCES tracks(track_id)ON DELETE CASCADE',
    'FOREIGN KEY(preferred_audio_file_id, track_id)REFERENCES audio_files(audio_file_id, track_id)ON DELETE RESTRICT',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PlaybackQueueItem extends DataClass
    implements Insertable<PlaybackQueueItem> {
  final String queueItemId;
  final String trackId;
  final String? preferredAudioFileId;
  final int position;
  final int addedAt;
  const PlaybackQueueItem({
    required this.queueItemId,
    required this.trackId,
    this.preferredAudioFileId,
    required this.position,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['queue_item_id'] = Variable<String>(queueItemId);
    map['track_id'] = Variable<String>(trackId);
    if (!nullToAbsent || preferredAudioFileId != null) {
      map['preferred_audio_file_id'] = Variable<String>(preferredAudioFileId);
    }
    map['position'] = Variable<int>(position);
    map['added_at'] = Variable<int>(addedAt);
    return map;
  }

  PlaybackQueueItemsCompanion toCompanion(bool nullToAbsent) {
    return PlaybackQueueItemsCompanion(
      queueItemId: Value(queueItemId),
      trackId: Value(trackId),
      preferredAudioFileId: preferredAudioFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredAudioFileId),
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
      preferredAudioFileId: serializer.fromJson<String?>(
        json['preferred_audio_file_id'],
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
      'preferred_audio_file_id': serializer.toJson<String?>(
        preferredAudioFileId,
      ),
      'position': serializer.toJson<int>(position),
      'added_at': serializer.toJson<int>(addedAt),
    };
  }

  PlaybackQueueItem copyWith({
    String? queueItemId,
    String? trackId,
    Value<String?> preferredAudioFileId = const Value.absent(),
    int? position,
    int? addedAt,
  }) => PlaybackQueueItem(
    queueItemId: queueItemId ?? this.queueItemId,
    trackId: trackId ?? this.trackId,
    preferredAudioFileId: preferredAudioFileId.present
        ? preferredAudioFileId.value
        : this.preferredAudioFileId,
    position: position ?? this.position,
    addedAt: addedAt ?? this.addedAt,
  );
  PlaybackQueueItem copyWithCompanion(PlaybackQueueItemsCompanion data) {
    return PlaybackQueueItem(
      queueItemId: data.queueItemId.present
          ? data.queueItemId.value
          : this.queueItemId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      preferredAudioFileId: data.preferredAudioFileId.present
          ? data.preferredAudioFileId.value
          : this.preferredAudioFileId,
      position: data.position.present ? data.position.value : this.position,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackQueueItem(')
          ..write('queueItemId: $queueItemId, ')
          ..write('trackId: $trackId, ')
          ..write('preferredAudioFileId: $preferredAudioFileId, ')
          ..write('position: $position, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    queueItemId,
    trackId,
    preferredAudioFileId,
    position,
    addedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackQueueItem &&
          other.queueItemId == this.queueItemId &&
          other.trackId == this.trackId &&
          other.preferredAudioFileId == this.preferredAudioFileId &&
          other.position == this.position &&
          other.addedAt == this.addedAt);
}

class PlaybackQueueItemsCompanion extends UpdateCompanion<PlaybackQueueItem> {
  final Value<String> queueItemId;
  final Value<String> trackId;
  final Value<String?> preferredAudioFileId;
  final Value<int> position;
  final Value<int> addedAt;
  final Value<int> rowid;
  const PlaybackQueueItemsCompanion({
    this.queueItemId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.preferredAudioFileId = const Value.absent(),
    this.position = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaybackQueueItemsCompanion.insert({
    required String queueItemId,
    required String trackId,
    this.preferredAudioFileId = const Value.absent(),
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
    Expression<String>? preferredAudioFileId,
    Expression<int>? position,
    Expression<int>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (queueItemId != null) 'queue_item_id': queueItemId,
      if (trackId != null) 'track_id': trackId,
      if (preferredAudioFileId != null)
        'preferred_audio_file_id': preferredAudioFileId,
      if (position != null) 'position': position,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaybackQueueItemsCompanion copyWith({
    Value<String>? queueItemId,
    Value<String>? trackId,
    Value<String?>? preferredAudioFileId,
    Value<int>? position,
    Value<int>? addedAt,
    Value<int>? rowid,
  }) {
    return PlaybackQueueItemsCompanion(
      queueItemId: queueItemId ?? this.queueItemId,
      trackId: trackId ?? this.trackId,
      preferredAudioFileId: preferredAudioFileId ?? this.preferredAudioFileId,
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
    if (preferredAudioFileId.present) {
      map['preferred_audio_file_id'] = Variable<String>(
        preferredAudioFileId.value,
      );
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
          ..write('preferredAudioFileId: $preferredAudioFileId, ')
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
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
  late final Index audioFilesTrackIdx = Index(
    'audio_files_track_idx',
    'CREATE INDEX audio_files_track_idx ON audio_files (track_id)',
  );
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
  late final Albums albums = Albums(this);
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
  late final TrackAudioFilePreferences trackAudioFilePreferences =
      TrackAudioFilePreferences(this);
  late final Index trackAudioFilePreferencesAudioFileIdx = Index(
    'track_audio_file_preferences_audio_file_idx',
    'CREATE INDEX track_audio_file_preferences_audio_file_idx ON track_audio_file_preferences (audio_file_id)',
  );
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
  late final Index playbackQueueItemsAudioFileIdx = Index(
    'playback_queue_items_audio_file_idx',
    'CREATE INDEX playback_queue_items_audio_file_idx ON playback_queue_items (preferred_audio_file_id)',
  );
  late final TrackRedirects trackRedirects = TrackRedirects(this);
  late final Index trackRedirectsCanonicalIdx = Index(
    'track_redirects_canonical_idx',
    'CREATE INDEX track_redirects_canonical_idx ON track_redirects (canonical_track_id)',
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
    audioFilesTrackIdx,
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
    trackMetadata,
    trackMetadataTitleIdx,
    trackMetadataArtworkIdx,
    artists,
    artistsNormalizedNameIdx,
    albums,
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
    trackAudioFilePreferences,
    trackAudioFilePreferencesAudioFileIdx,
    audioFileUsageStats,
    settings,
    playbackState,
    playbackQueueItems,
    playbackQueueItemsPositionUq,
    playbackQueueItemsTrackIdx,
    playbackQueueItemsAudioFileIdx,
    trackRedirects,
    trackRedirectsCanonicalIdx,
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
        TableUpdate('track_audio_file_preferences', kind: UpdateKind.delete),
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
    extends Composer<_$AppDatabase, MusicSources> {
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
    extends Composer<_$AppDatabase, MusicSources> {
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
    extends Composer<_$AppDatabase, MusicSources> {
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
          _$AppDatabase,
          MusicSources,
          MusicSource,
          $MusicSourcesFilterComposer,
          $MusicSourcesOrderingComposer,
          $MusicSourcesAnnotationComposer,
          $MusicSourcesCreateCompanionBuilder,
          $MusicSourcesUpdateCompanionBuilder,
          (
            MusicSource,
            BaseReferences<_$AppDatabase, MusicSources, MusicSource>,
          ),
          MusicSource,
          PrefetchHooks Function()
        > {
  $MusicSourcesTableManager(_$AppDatabase db, MusicSources table)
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
                  BaseReferences<_$AppDatabase, MusicSources, MusicSource>(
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
      _$AppDatabase,
      MusicSources,
      MusicSource,
      $MusicSourcesFilterComposer,
      $MusicSourcesOrderingComposer,
      $MusicSourcesAnnotationComposer,
      $MusicSourcesCreateCompanionBuilder,
      $MusicSourcesUpdateCompanionBuilder,
      (MusicSource, BaseReferences<_$AppDatabase, MusicSources, MusicSource>),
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
    extends Composer<_$AppDatabase, SourceScanRuns> {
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
    extends Composer<_$AppDatabase, SourceScanRuns> {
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
    extends Composer<_$AppDatabase, SourceScanRuns> {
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
          _$AppDatabase,
          SourceScanRuns,
          SourceScanRun,
          $SourceScanRunsFilterComposer,
          $SourceScanRunsOrderingComposer,
          $SourceScanRunsAnnotationComposer,
          $SourceScanRunsCreateCompanionBuilder,
          $SourceScanRunsUpdateCompanionBuilder,
          (
            SourceScanRun,
            BaseReferences<_$AppDatabase, SourceScanRuns, SourceScanRun>,
          ),
          SourceScanRun,
          PrefetchHooks Function()
        > {
  $SourceScanRunsTableManager(_$AppDatabase db, SourceScanRuns table)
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
                  BaseReferences<_$AppDatabase, SourceScanRuns, SourceScanRun>(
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

typedef $SourceScanRunsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      SourceScanRuns,
      SourceScanRun,
      $SourceScanRunsFilterComposer,
      $SourceScanRunsOrderingComposer,
      $SourceScanRunsAnnotationComposer,
      $SourceScanRunsCreateCompanionBuilder,
      $SourceScanRunsUpdateCompanionBuilder,
      (
        SourceScanRun,
        BaseReferences<_$AppDatabase, SourceScanRuns, SourceScanRun>,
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
    extends Composer<_$AppDatabase, SourceScanState> {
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
    extends Composer<_$AppDatabase, SourceScanState> {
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
    extends Composer<_$AppDatabase, SourceScanState> {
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
          _$AppDatabase,
          SourceScanState,
          SourceScanStateData,
          $SourceScanStateFilterComposer,
          $SourceScanStateOrderingComposer,
          $SourceScanStateAnnotationComposer,
          $SourceScanStateCreateCompanionBuilder,
          $SourceScanStateUpdateCompanionBuilder,
          (
            SourceScanStateData,
            BaseReferences<_$AppDatabase, SourceScanState, SourceScanStateData>,
          ),
          SourceScanStateData,
          PrefetchHooks Function()
        > {
  $SourceScanStateTableManager(_$AppDatabase db, SourceScanState table)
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
                    _$AppDatabase,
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
      _$AppDatabase,
      SourceScanState,
      SourceScanStateData,
      $SourceScanStateFilterComposer,
      $SourceScanStateOrderingComposer,
      $SourceScanStateAnnotationComposer,
      $SourceScanStateCreateCompanionBuilder,
      $SourceScanStateUpdateCompanionBuilder,
      (
        SourceScanStateData,
        BaseReferences<_$AppDatabase, SourceScanState, SourceScanStateData>,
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

class $TracksFilterComposer extends Composer<_$AppDatabase, Tracks> {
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

class $TracksOrderingComposer extends Composer<_$AppDatabase, Tracks> {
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

class $TracksAnnotationComposer extends Composer<_$AppDatabase, Tracks> {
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
          _$AppDatabase,
          Tracks,
          Track,
          $TracksFilterComposer,
          $TracksOrderingComposer,
          $TracksAnnotationComposer,
          $TracksCreateCompanionBuilder,
          $TracksUpdateCompanionBuilder,
          (Track, BaseReferences<_$AppDatabase, Tracks, Track>),
          Track,
          PrefetchHooks Function()
        > {
  $TracksTableManager(_$AppDatabase db, Tracks table)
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
                  BaseReferences<_$AppDatabase, Tracks, Track>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TracksProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Tracks,
      Track,
      $TracksFilterComposer,
      $TracksOrderingComposer,
      $TracksAnnotationComposer,
      $TracksCreateCompanionBuilder,
      $TracksUpdateCompanionBuilder,
      (Track, BaseReferences<_$AppDatabase, Tracks, Track>),
      Track,
      PrefetchHooks Function()
    >;
typedef $AudioFilesCreateCompanionBuilder = AudioFilesCompanion Function({
  required String audioFileId,
  Value<String?> trackId,
  Value<int?> fileSize,
  Value<int?> modifiedAt,
  Value<String?> format,
  Value<String?> codec,
  Value<int?> durationMs,
  Value<int?> bitrate,
  Value<int?> sampleRate,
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
  Value<String?> trackId,
  Value<int?> fileSize,
  Value<int?> modifiedAt,
  Value<String?> format,
  Value<String?> codec,
  Value<int?> durationMs,
  Value<int?> bitrate,
  Value<int?> sampleRate,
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

class $AudioFilesFilterComposer extends Composer<_$AppDatabase, AudioFiles> {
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

  ColumnFilters<String> get trackId => $composableBuilder(
    column: $table.trackId,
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

class $AudioFilesOrderingComposer extends Composer<_$AppDatabase, AudioFiles> {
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

  ColumnOrderings<String> get trackId => $composableBuilder(
    column: $table.trackId,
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
    extends Composer<_$AppDatabase, AudioFiles> {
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

  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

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
          _$AppDatabase,
          AudioFiles,
          AudioFile,
          $AudioFilesFilterComposer,
          $AudioFilesOrderingComposer,
          $AudioFilesAnnotationComposer,
          $AudioFilesCreateCompanionBuilder,
          $AudioFilesUpdateCompanionBuilder,
          (AudioFile, BaseReferences<_$AppDatabase, AudioFiles, AudioFile>),
          AudioFile,
          PrefetchHooks Function()
        > {
  $AudioFilesTableManager(_$AppDatabase db, AudioFiles table)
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
                Value<String?> trackId = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<int?> modifiedAt = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String?> codec = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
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
                trackId: trackId,
                fileSize: fileSize,
                modifiedAt: modifiedAt,
                format: format,
                codec: codec,
                durationMs: durationMs,
                bitrate: bitrate,
                sampleRate: sampleRate,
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
                Value<String?> trackId = const Value.absent(),
                Value<int?> fileSize = const Value.absent(),
                Value<int?> modifiedAt = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String?> codec = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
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
                trackId: trackId,
                fileSize: fileSize,
                modifiedAt: modifiedAt,
                format: format,
                codec: codec,
                durationMs: durationMs,
                bitrate: bitrate,
                sampleRate: sampleRate,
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
                  BaseReferences<_$AppDatabase, AudioFiles, AudioFile>(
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
      _$AppDatabase,
      AudioFiles,
      AudioFile,
      $AudioFilesFilterComposer,
      $AudioFilesOrderingComposer,
      $AudioFilesAnnotationComposer,
      $AudioFilesCreateCompanionBuilder,
      $AudioFilesUpdateCompanionBuilder,
      (AudioFile, BaseReferences<_$AppDatabase, AudioFiles, AudioFile>),
      AudioFile,
      PrefetchHooks Function()
    >;
typedef $AudioFileLocationsCreateCompanionBuilder =
    AudioFileLocationsCompanion Function({
      required String locationId,
      required String audioFileId,
      required String locationUri,
      required String normalizedUri,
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
      Value<int> isCurrent,
      Value<int> validFrom,
      Value<int?> validTo,
      Value<int> rowid,
    });

class $AudioFileLocationsFilterComposer
    extends Composer<_$AppDatabase, AudioFileLocations> {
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
    extends Composer<_$AppDatabase, AudioFileLocations> {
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
    extends Composer<_$AppDatabase, AudioFileLocations> {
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
          _$AppDatabase,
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
              _$AppDatabase,
              AudioFileLocations,
              AudioFileLocation
            >,
          ),
          AudioFileLocation,
          PrefetchHooks Function()
        > {
  $AudioFileLocationsTableManager(_$AppDatabase db, AudioFileLocations table)
    : super(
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
                Value<int> isCurrent = const Value.absent(),
                Value<int> validFrom = const Value.absent(),
                Value<int?> validTo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioFileLocationsCompanion(
                locationId: locationId,
                audioFileId: audioFileId,
                locationUri: locationUri,
                normalizedUri: normalizedUri,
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
                required int isCurrent,
                required int validFrom,
                Value<int?> validTo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioFileLocationsCompanion.insert(
                locationId: locationId,
                audioFileId: audioFileId,
                locationUri: locationUri,
                normalizedUri: normalizedUri,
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
                    _$AppDatabase,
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
      _$AppDatabase,
      AudioFileLocations,
      AudioFileLocation,
      $AudioFileLocationsFilterComposer,
      $AudioFileLocationsOrderingComposer,
      $AudioFileLocationsAnnotationComposer,
      $AudioFileLocationsCreateCompanionBuilder,
      $AudioFileLocationsUpdateCompanionBuilder,
      (
        AudioFileLocation,
        BaseReferences<_$AppDatabase, AudioFileLocations, AudioFileLocation>,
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
    extends Composer<_$AppDatabase, SourceAudioFiles> {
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
    extends Composer<_$AppDatabase, SourceAudioFiles> {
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
    extends Composer<_$AppDatabase, SourceAudioFiles> {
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
          _$AppDatabase,
          SourceAudioFiles,
          SourceAudioFile,
          $SourceAudioFilesFilterComposer,
          $SourceAudioFilesOrderingComposer,
          $SourceAudioFilesAnnotationComposer,
          $SourceAudioFilesCreateCompanionBuilder,
          $SourceAudioFilesUpdateCompanionBuilder,
          (
            SourceAudioFile,
            BaseReferences<_$AppDatabase, SourceAudioFiles, SourceAudioFile>,
          ),
          SourceAudioFile,
          PrefetchHooks Function()
        > {
  $SourceAudioFilesTableManager(_$AppDatabase db, SourceAudioFiles table)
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
                    _$AppDatabase,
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
      _$AppDatabase,
      SourceAudioFiles,
      SourceAudioFile,
      $SourceAudioFilesFilterComposer,
      $SourceAudioFilesOrderingComposer,
      $SourceAudioFilesAnnotationComposer,
      $SourceAudioFilesCreateCompanionBuilder,
      $SourceAudioFilesUpdateCompanionBuilder,
      (
        SourceAudioFile,
        BaseReferences<_$AppDatabase, SourceAudioFiles, SourceAudioFile>,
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
    extends Composer<_$AppDatabase, ArtworkAssets> {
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
    extends Composer<_$AppDatabase, ArtworkAssets> {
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
    extends Composer<_$AppDatabase, ArtworkAssets> {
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
          _$AppDatabase,
          ArtworkAssets,
          ArtworkAsset,
          $ArtworkAssetsFilterComposer,
          $ArtworkAssetsOrderingComposer,
          $ArtworkAssetsAnnotationComposer,
          $ArtworkAssetsCreateCompanionBuilder,
          $ArtworkAssetsUpdateCompanionBuilder,
          (
            ArtworkAsset,
            BaseReferences<_$AppDatabase, ArtworkAssets, ArtworkAsset>,
          ),
          ArtworkAsset,
          PrefetchHooks Function()
        > {
  $ArtworkAssetsTableManager(_$AppDatabase db, ArtworkAssets table)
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
                  BaseReferences<_$AppDatabase, ArtworkAssets, ArtworkAsset>(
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

typedef $ArtworkAssetsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      ArtworkAssets,
      ArtworkAsset,
      $ArtworkAssetsFilterComposer,
      $ArtworkAssetsOrderingComposer,
      $ArtworkAssetsAnnotationComposer,
      $ArtworkAssetsCreateCompanionBuilder,
      $ArtworkAssetsUpdateCompanionBuilder,
      (
        ArtworkAsset,
        BaseReferences<_$AppDatabase, ArtworkAssets, ArtworkAsset>,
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
    extends Composer<_$AppDatabase, AudioFileMetadata> {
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
    extends Composer<_$AppDatabase, AudioFileMetadata> {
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
    extends Composer<_$AppDatabase, AudioFileMetadata> {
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
          _$AppDatabase,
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
              _$AppDatabase,
              AudioFileMetadata,
              AudioFileMetadataData
            >,
          ),
          AudioFileMetadataData,
          PrefetchHooks Function()
        > {
  $AudioFileMetadataTableManager(_$AppDatabase db, AudioFileMetadata table)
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
                    _$AppDatabase,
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
      _$AppDatabase,
      AudioFileMetadata,
      AudioFileMetadataData,
      $AudioFileMetadataFilterComposer,
      $AudioFileMetadataOrderingComposer,
      $AudioFileMetadataAnnotationComposer,
      $AudioFileMetadataCreateCompanionBuilder,
      $AudioFileMetadataUpdateCompanionBuilder,
      (
        AudioFileMetadataData,
        BaseReferences<_$AppDatabase, AudioFileMetadata, AudioFileMetadataData>,
      ),
      AudioFileMetadataData,
      PrefetchHooks Function()
    >;
typedef $TrackMetadataCreateCompanionBuilder = TrackMetadataCompanion Function({
  required String trackId,
  Value<String?> title,
  Value<String?> titleOrigin,
  Value<String?> titleSourceAudioFileId,
  Value<int?> year,
  Value<String?> yearOrigin,
  Value<String?> yearSourceAudioFileId,
  Value<String?> genre,
  Value<String?> genreOrigin,
  Value<String?> genreSourceAudioFileId,
  Value<String?> comment,
  Value<String?> commentOrigin,
  Value<String?> commentSourceAudioFileId,
  Value<String?> artworkAssetId,
  Value<String?> artworkOrigin,
  Value<String?> artworkSourceAudioFileId,
  required int updatedAt,
  Value<int> rowid,
});
typedef $TrackMetadataUpdateCompanionBuilder = TrackMetadataCompanion Function({
  Value<String> trackId,
  Value<String?> title,
  Value<String?> titleOrigin,
  Value<String?> titleSourceAudioFileId,
  Value<int?> year,
  Value<String?> yearOrigin,
  Value<String?> yearSourceAudioFileId,
  Value<String?> genre,
  Value<String?> genreOrigin,
  Value<String?> genreSourceAudioFileId,
  Value<String?> comment,
  Value<String?> commentOrigin,
  Value<String?> commentSourceAudioFileId,
  Value<String?> artworkAssetId,
  Value<String?> artworkOrigin,
  Value<String?> artworkSourceAudioFileId,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $TrackMetadataFilterComposer
    extends Composer<_$AppDatabase, TrackMetadata> {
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

  ColumnFilters<String> get titleSourceAudioFileId => $composableBuilder(
    column: $table.titleSourceAudioFileId,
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

  ColumnFilters<String> get yearSourceAudioFileId => $composableBuilder(
    column: $table.yearSourceAudioFileId,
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

  ColumnFilters<String> get genreSourceAudioFileId => $composableBuilder(
    column: $table.genreSourceAudioFileId,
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

  ColumnFilters<String> get commentSourceAudioFileId => $composableBuilder(
    column: $table.commentSourceAudioFileId,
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

  ColumnFilters<String> get artworkSourceAudioFileId => $composableBuilder(
    column: $table.artworkSourceAudioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackMetadataOrderingComposer
    extends Composer<_$AppDatabase, TrackMetadata> {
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

  ColumnOrderings<String> get titleSourceAudioFileId => $composableBuilder(
    column: $table.titleSourceAudioFileId,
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

  ColumnOrderings<String> get yearSourceAudioFileId => $composableBuilder(
    column: $table.yearSourceAudioFileId,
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

  ColumnOrderings<String> get genreSourceAudioFileId => $composableBuilder(
    column: $table.genreSourceAudioFileId,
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

  ColumnOrderings<String> get commentSourceAudioFileId => $composableBuilder(
    column: $table.commentSourceAudioFileId,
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

  ColumnOrderings<String> get artworkSourceAudioFileId => $composableBuilder(
    column: $table.artworkSourceAudioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackMetadataAnnotationComposer
    extends Composer<_$AppDatabase, TrackMetadata> {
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

  GeneratedColumn<String> get titleSourceAudioFileId => $composableBuilder(
    column: $table.titleSourceAudioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get yearOrigin => $composableBuilder(
    column: $table.yearOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get yearSourceAudioFileId => $composableBuilder(
    column: $table.yearSourceAudioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get genreOrigin => $composableBuilder(
    column: $table.genreOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genreSourceAudioFileId => $composableBuilder(
    column: $table.genreSourceAudioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);

  GeneratedColumn<String> get commentOrigin => $composableBuilder(
    column: $table.commentOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get commentSourceAudioFileId => $composableBuilder(
    column: $table.commentSourceAudioFileId,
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

  GeneratedColumn<String> get artworkSourceAudioFileId => $composableBuilder(
    column: $table.artworkSourceAudioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $TrackMetadataTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          TrackMetadata,
          TrackMetadataData,
          $TrackMetadataFilterComposer,
          $TrackMetadataOrderingComposer,
          $TrackMetadataAnnotationComposer,
          $TrackMetadataCreateCompanionBuilder,
          $TrackMetadataUpdateCompanionBuilder,
          (
            TrackMetadataData,
            BaseReferences<_$AppDatabase, TrackMetadata, TrackMetadataData>,
          ),
          TrackMetadataData,
          PrefetchHooks Function()
        > {
  $TrackMetadataTableManager(_$AppDatabase db, TrackMetadata table)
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
                Value<String?> titleSourceAudioFileId = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> yearOrigin = const Value.absent(),
                Value<String?> yearSourceAudioFileId = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<String?> genreOrigin = const Value.absent(),
                Value<String?> genreSourceAudioFileId = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<String?> commentOrigin = const Value.absent(),
                Value<String?> commentSourceAudioFileId = const Value.absent(),
                Value<String?> artworkAssetId = const Value.absent(),
                Value<String?> artworkOrigin = const Value.absent(),
                Value<String?> artworkSourceAudioFileId = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackMetadataCompanion(
                trackId: trackId,
                title: title,
                titleOrigin: titleOrigin,
                titleSourceAudioFileId: titleSourceAudioFileId,
                year: year,
                yearOrigin: yearOrigin,
                yearSourceAudioFileId: yearSourceAudioFileId,
                genre: genre,
                genreOrigin: genreOrigin,
                genreSourceAudioFileId: genreSourceAudioFileId,
                comment: comment,
                commentOrigin: commentOrigin,
                commentSourceAudioFileId: commentSourceAudioFileId,
                artworkAssetId: artworkAssetId,
                artworkOrigin: artworkOrigin,
                artworkSourceAudioFileId: artworkSourceAudioFileId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                Value<String?> title = const Value.absent(),
                Value<String?> titleOrigin = const Value.absent(),
                Value<String?> titleSourceAudioFileId = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> yearOrigin = const Value.absent(),
                Value<String?> yearSourceAudioFileId = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<String?> genreOrigin = const Value.absent(),
                Value<String?> genreSourceAudioFileId = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<String?> commentOrigin = const Value.absent(),
                Value<String?> commentSourceAudioFileId = const Value.absent(),
                Value<String?> artworkAssetId = const Value.absent(),
                Value<String?> artworkOrigin = const Value.absent(),
                Value<String?> artworkSourceAudioFileId = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TrackMetadataCompanion.insert(
                trackId: trackId,
                title: title,
                titleOrigin: titleOrigin,
                titleSourceAudioFileId: titleSourceAudioFileId,
                year: year,
                yearOrigin: yearOrigin,
                yearSourceAudioFileId: yearSourceAudioFileId,
                genre: genre,
                genreOrigin: genreOrigin,
                genreSourceAudioFileId: genreSourceAudioFileId,
                comment: comment,
                commentOrigin: commentOrigin,
                commentSourceAudioFileId: commentSourceAudioFileId,
                artworkAssetId: artworkAssetId,
                artworkOrigin: artworkOrigin,
                artworkSourceAudioFileId: artworkSourceAudioFileId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackMetadata, TrackMetadataData>(table),
                  BaseReferences<
                    _$AppDatabase,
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
      _$AppDatabase,
      TrackMetadata,
      TrackMetadataData,
      $TrackMetadataFilterComposer,
      $TrackMetadataOrderingComposer,
      $TrackMetadataAnnotationComposer,
      $TrackMetadataCreateCompanionBuilder,
      $TrackMetadataUpdateCompanionBuilder,
      (
        TrackMetadataData,
        BaseReferences<_$AppDatabase, TrackMetadata, TrackMetadataData>,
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

class $ArtistsFilterComposer extends Composer<_$AppDatabase, Artists> {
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

class $ArtistsOrderingComposer extends Composer<_$AppDatabase, Artists> {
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

class $ArtistsAnnotationComposer extends Composer<_$AppDatabase, Artists> {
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
          _$AppDatabase,
          Artists,
          Artist,
          $ArtistsFilterComposer,
          $ArtistsOrderingComposer,
          $ArtistsAnnotationComposer,
          $ArtistsCreateCompanionBuilder,
          $ArtistsUpdateCompanionBuilder,
          (Artist, BaseReferences<_$AppDatabase, Artists, Artist>),
          Artist,
          PrefetchHooks Function()
        > {
  $ArtistsTableManager(_$AppDatabase db, Artists table)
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
                  BaseReferences<_$AppDatabase, Artists, Artist>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ArtistsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Artists,
      Artist,
      $ArtistsFilterComposer,
      $ArtistsOrderingComposer,
      $ArtistsAnnotationComposer,
      $ArtistsCreateCompanionBuilder,
      $ArtistsUpdateCompanionBuilder,
      (Artist, BaseReferences<_$AppDatabase, Artists, Artist>),
      Artist,
      PrefetchHooks Function()
    >;
typedef $AlbumsCreateCompanionBuilder = AlbumsCompanion Function({
  required String albumId,
  required String title,
  required String normalizedTitle,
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

class $AlbumsFilterComposer extends Composer<_$AppDatabase, Albums> {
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

class $AlbumsOrderingComposer extends Composer<_$AppDatabase, Albums> {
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

class $AlbumsAnnotationComposer extends Composer<_$AppDatabase, Albums> {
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
          _$AppDatabase,
          Albums,
          Album,
          $AlbumsFilterComposer,
          $AlbumsOrderingComposer,
          $AlbumsAnnotationComposer,
          $AlbumsCreateCompanionBuilder,
          $AlbumsUpdateCompanionBuilder,
          (Album, BaseReferences<_$AppDatabase, Albums, Album>),
          Album,
          PrefetchHooks Function()
        > {
  $AlbumsTableManager(_$AppDatabase db, Albums table)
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
                  BaseReferences<_$AppDatabase, Albums, Album>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AlbumsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Albums,
      Album,
      $AlbumsFilterComposer,
      $AlbumsOrderingComposer,
      $AlbumsAnnotationComposer,
      $AlbumsCreateCompanionBuilder,
      $AlbumsUpdateCompanionBuilder,
      (Album, BaseReferences<_$AppDatabase, Albums, Album>),
      Album,
      PrefetchHooks Function()
    >;
typedef $TrackArtistsCreateCompanionBuilder = TrackArtistsCompanion Function({
  required String trackId,
  required String artistId,
  required String role,
  Value<int> position,
  required String origin,
  Value<String?> sourceAudioFileId,
  Value<int> rowid,
});
typedef $TrackArtistsUpdateCompanionBuilder = TrackArtistsCompanion Function({
  Value<String> trackId,
  Value<String> artistId,
  Value<String> role,
  Value<int> position,
  Value<String> origin,
  Value<String?> sourceAudioFileId,
  Value<int> rowid,
});

class $TrackArtistsFilterComposer
    extends Composer<_$AppDatabase, TrackArtists> {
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

  ColumnFilters<String> get sourceAudioFileId => $composableBuilder(
    column: $table.sourceAudioFileId,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackArtistsOrderingComposer
    extends Composer<_$AppDatabase, TrackArtists> {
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

  ColumnOrderings<String> get sourceAudioFileId => $composableBuilder(
    column: $table.sourceAudioFileId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackArtistsAnnotationComposer
    extends Composer<_$AppDatabase, TrackArtists> {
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

  GeneratedColumn<String> get sourceAudioFileId => $composableBuilder(
    column: $table.sourceAudioFileId,
    builder: (column) => column,
  );
}

class $TrackArtistsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          TrackArtists,
          TrackArtist,
          $TrackArtistsFilterComposer,
          $TrackArtistsOrderingComposer,
          $TrackArtistsAnnotationComposer,
          $TrackArtistsCreateCompanionBuilder,
          $TrackArtistsUpdateCompanionBuilder,
          (
            TrackArtist,
            BaseReferences<_$AppDatabase, TrackArtists, TrackArtist>,
          ),
          TrackArtist,
          PrefetchHooks Function()
        > {
  $TrackArtistsTableManager(_$AppDatabase db, TrackArtists table)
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
                Value<String?> sourceAudioFileId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackArtistsCompanion(
                trackId: trackId,
                artistId: artistId,
                role: role,
                position: position,
                origin: origin,
                sourceAudioFileId: sourceAudioFileId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String artistId,
                required String role,
                Value<int> position = const Value.absent(),
                required String origin,
                Value<String?> sourceAudioFileId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackArtistsCompanion.insert(
                trackId: trackId,
                artistId: artistId,
                role: role,
                position: position,
                origin: origin,
                sourceAudioFileId: sourceAudioFileId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackArtists, TrackArtist>(table),
                  BaseReferences<_$AppDatabase, TrackArtists, TrackArtist>(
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
      _$AppDatabase,
      TrackArtists,
      TrackArtist,
      $TrackArtistsFilterComposer,
      $TrackArtistsOrderingComposer,
      $TrackArtistsAnnotationComposer,
      $TrackArtistsCreateCompanionBuilder,
      $TrackArtistsUpdateCompanionBuilder,
      (TrackArtist, BaseReferences<_$AppDatabase, TrackArtists, TrackArtist>),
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
  Value<String?> sourceAudioFileId,
  Value<int> rowid,
});
typedef $TrackAlbumsUpdateCompanionBuilder = TrackAlbumsCompanion Function({
  Value<String> trackAlbumId,
  Value<String> trackId,
  Value<String> albumId,
  Value<int?> discNumber,
  Value<int?> trackNumber,
  Value<String> origin,
  Value<String?> sourceAudioFileId,
  Value<int> rowid,
});

class $TrackAlbumsFilterComposer extends Composer<_$AppDatabase, TrackAlbums> {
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

  ColumnFilters<String> get sourceAudioFileId => $composableBuilder(
    column: $table.sourceAudioFileId,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackAlbumsOrderingComposer
    extends Composer<_$AppDatabase, TrackAlbums> {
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

  ColumnOrderings<String> get sourceAudioFileId => $composableBuilder(
    column: $table.sourceAudioFileId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackAlbumsAnnotationComposer
    extends Composer<_$AppDatabase, TrackAlbums> {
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

  GeneratedColumn<String> get sourceAudioFileId => $composableBuilder(
    column: $table.sourceAudioFileId,
    builder: (column) => column,
  );
}

class $TrackAlbumsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          TrackAlbums,
          TrackAlbum,
          $TrackAlbumsFilterComposer,
          $TrackAlbumsOrderingComposer,
          $TrackAlbumsAnnotationComposer,
          $TrackAlbumsCreateCompanionBuilder,
          $TrackAlbumsUpdateCompanionBuilder,
          (TrackAlbum, BaseReferences<_$AppDatabase, TrackAlbums, TrackAlbum>),
          TrackAlbum,
          PrefetchHooks Function()
        > {
  $TrackAlbumsTableManager(_$AppDatabase db, TrackAlbums table)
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
                Value<String?> sourceAudioFileId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackAlbumsCompanion(
                trackAlbumId: trackAlbumId,
                trackId: trackId,
                albumId: albumId,
                discNumber: discNumber,
                trackNumber: trackNumber,
                origin: origin,
                sourceAudioFileId: sourceAudioFileId,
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
                Value<String?> sourceAudioFileId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackAlbumsCompanion.insert(
                trackAlbumId: trackAlbumId,
                trackId: trackId,
                albumId: albumId,
                discNumber: discNumber,
                trackNumber: trackNumber,
                origin: origin,
                sourceAudioFileId: sourceAudioFileId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TrackAlbums, TrackAlbum>(table),
                  BaseReferences<_$AppDatabase, TrackAlbums, TrackAlbum>(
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
      _$AppDatabase,
      TrackAlbums,
      TrackAlbum,
      $TrackAlbumsFilterComposer,
      $TrackAlbumsOrderingComposer,
      $TrackAlbumsAnnotationComposer,
      $TrackAlbumsCreateCompanionBuilder,
      $TrackAlbumsUpdateCompanionBuilder,
      (TrackAlbum, BaseReferences<_$AppDatabase, TrackAlbums, TrackAlbum>),
      TrackAlbum,
      PrefetchHooks Function()
    >;
typedef $AlbumArtistsCreateCompanionBuilder = AlbumArtistsCompanion Function({
  required String albumId,
  required String artistId,
  required String role,
  Value<int> position,
  Value<int> rowid,
});
typedef $AlbumArtistsUpdateCompanionBuilder = AlbumArtistsCompanion Function({
  Value<String> albumId,
  Value<String> artistId,
  Value<String> role,
  Value<int> position,
  Value<int> rowid,
});

class $AlbumArtistsFilterComposer
    extends Composer<_$AppDatabase, AlbumArtists> {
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
}

class $AlbumArtistsOrderingComposer
    extends Composer<_$AppDatabase, AlbumArtists> {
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
}

class $AlbumArtistsAnnotationComposer
    extends Composer<_$AppDatabase, AlbumArtists> {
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
}

class $AlbumArtistsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AlbumArtists,
          AlbumArtist,
          $AlbumArtistsFilterComposer,
          $AlbumArtistsOrderingComposer,
          $AlbumArtistsAnnotationComposer,
          $AlbumArtistsCreateCompanionBuilder,
          $AlbumArtistsUpdateCompanionBuilder,
          (
            AlbumArtist,
            BaseReferences<_$AppDatabase, AlbumArtists, AlbumArtist>,
          ),
          AlbumArtist,
          PrefetchHooks Function()
        > {
  $AlbumArtistsTableManager(_$AppDatabase db, AlbumArtists table)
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
                Value<int> rowid = const Value.absent(),
              }) => AlbumArtistsCompanion(
                albumId: albumId,
                artistId: artistId,
                role: role,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String albumId,
                required String artistId,
                required String role,
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumArtistsCompanion.insert(
                albumId: albumId,
                artistId: artistId,
                role: role,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AlbumArtists, AlbumArtist>(table),
                  BaseReferences<_$AppDatabase, AlbumArtists, AlbumArtist>(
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
      _$AppDatabase,
      AlbumArtists,
      AlbumArtist,
      $AlbumArtistsFilterComposer,
      $AlbumArtistsOrderingComposer,
      $AlbumArtistsAnnotationComposer,
      $AlbumArtistsCreateCompanionBuilder,
      $AlbumArtistsUpdateCompanionBuilder,
      (AlbumArtist, BaseReferences<_$AppDatabase, AlbumArtists, AlbumArtist>),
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

class $PlaylistsFilterComposer extends Composer<_$AppDatabase, Playlists> {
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

class $PlaylistsOrderingComposer extends Composer<_$AppDatabase, Playlists> {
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

class $PlaylistsAnnotationComposer extends Composer<_$AppDatabase, Playlists> {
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
          _$AppDatabase,
          Playlists,
          Playlist,
          $PlaylistsFilterComposer,
          $PlaylistsOrderingComposer,
          $PlaylistsAnnotationComposer,
          $PlaylistsCreateCompanionBuilder,
          $PlaylistsUpdateCompanionBuilder,
          (Playlist, BaseReferences<_$AppDatabase, Playlists, Playlist>),
          Playlist,
          PrefetchHooks Function()
        > {
  $PlaylistsTableManager(_$AppDatabase db, Playlists table)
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
                  BaseReferences<_$AppDatabase, Playlists, Playlist>(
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
      _$AppDatabase,
      Playlists,
      Playlist,
      $PlaylistsFilterComposer,
      $PlaylistsOrderingComposer,
      $PlaylistsAnnotationComposer,
      $PlaylistsCreateCompanionBuilder,
      $PlaylistsUpdateCompanionBuilder,
      (Playlist, BaseReferences<_$AppDatabase, Playlists, Playlist>),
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
    extends Composer<_$AppDatabase, PlaylistItems> {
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
    extends Composer<_$AppDatabase, PlaylistItems> {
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
    extends Composer<_$AppDatabase, PlaylistItems> {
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
          _$AppDatabase,
          PlaylistItems,
          PlaylistItem,
          $PlaylistItemsFilterComposer,
          $PlaylistItemsOrderingComposer,
          $PlaylistItemsAnnotationComposer,
          $PlaylistItemsCreateCompanionBuilder,
          $PlaylistItemsUpdateCompanionBuilder,
          (
            PlaylistItem,
            BaseReferences<_$AppDatabase, PlaylistItems, PlaylistItem>,
          ),
          PlaylistItem,
          PrefetchHooks Function()
        > {
  $PlaylistItemsTableManager(_$AppDatabase db, PlaylistItems table)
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
                  BaseReferences<_$AppDatabase, PlaylistItems, PlaylistItem>(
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

typedef $PlaylistItemsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      PlaylistItems,
      PlaylistItem,
      $PlaylistItemsFilterComposer,
      $PlaylistItemsOrderingComposer,
      $PlaylistItemsAnnotationComposer,
      $PlaylistItemsCreateCompanionBuilder,
      $PlaylistItemsUpdateCompanionBuilder,
      (
        PlaylistItem,
        BaseReferences<_$AppDatabase, PlaylistItems, PlaylistItem>,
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

class $TagsFilterComposer extends Composer<_$AppDatabase, Tags> {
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

class $TagsOrderingComposer extends Composer<_$AppDatabase, Tags> {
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

class $TagsAnnotationComposer extends Composer<_$AppDatabase, Tags> {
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
          _$AppDatabase,
          Tags,
          Tag,
          $TagsFilterComposer,
          $TagsOrderingComposer,
          $TagsAnnotationComposer,
          $TagsCreateCompanionBuilder,
          $TagsUpdateCompanionBuilder,
          (Tag, BaseReferences<_$AppDatabase, Tags, Tag>),
          Tag,
          PrefetchHooks Function()
        > {
  $TagsTableManager(_$AppDatabase db, Tags table)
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
                  BaseReferences<_$AppDatabase, Tags, Tag>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TagsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Tags,
      Tag,
      $TagsFilterComposer,
      $TagsOrderingComposer,
      $TagsAnnotationComposer,
      $TagsCreateCompanionBuilder,
      $TagsUpdateCompanionBuilder,
      (Tag, BaseReferences<_$AppDatabase, Tags, Tag>),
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

class $TrackTagsFilterComposer extends Composer<_$AppDatabase, TrackTags> {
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

class $TrackTagsOrderingComposer extends Composer<_$AppDatabase, TrackTags> {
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

class $TrackTagsAnnotationComposer extends Composer<_$AppDatabase, TrackTags> {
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
          _$AppDatabase,
          TrackTags,
          TrackTag,
          $TrackTagsFilterComposer,
          $TrackTagsOrderingComposer,
          $TrackTagsAnnotationComposer,
          $TrackTagsCreateCompanionBuilder,
          $TrackTagsUpdateCompanionBuilder,
          (TrackTag, BaseReferences<_$AppDatabase, TrackTags, TrackTag>),
          TrackTag,
          PrefetchHooks Function()
        > {
  $TrackTagsTableManager(_$AppDatabase db, TrackTags table)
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
                  BaseReferences<_$AppDatabase, TrackTags, TrackTag>(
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
      _$AppDatabase,
      TrackTags,
      TrackTag,
      $TrackTagsFilterComposer,
      $TrackTagsOrderingComposer,
      $TrackTagsAnnotationComposer,
      $TrackTagsCreateCompanionBuilder,
      $TrackTagsUpdateCompanionBuilder,
      (TrackTag, BaseReferences<_$AppDatabase, TrackTags, TrackTag>),
      TrackTag,
      PrefetchHooks Function()
    >;
typedef $TrackAudioFilePreferencesCreateCompanionBuilder =
    TrackAudioFilePreferencesCompanion Function({
      required String trackId,
      required String audioFileId,
      required int selectedAt,
      Value<int> rowid,
    });
typedef $TrackAudioFilePreferencesUpdateCompanionBuilder =
    TrackAudioFilePreferencesCompanion Function({
      Value<String> trackId,
      Value<String> audioFileId,
      Value<int> selectedAt,
      Value<int> rowid,
    });

class $TrackAudioFilePreferencesFilterComposer
    extends Composer<_$AppDatabase, TrackAudioFilePreferences> {
  $TrackAudioFilePreferencesFilterComposer({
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

  ColumnFilters<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TrackAudioFilePreferencesOrderingComposer
    extends Composer<_$AppDatabase, TrackAudioFilePreferences> {
  $TrackAudioFilePreferencesOrderingComposer({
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

  ColumnOrderings<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TrackAudioFilePreferencesAnnotationComposer
    extends Composer<_$AppDatabase, TrackAudioFilePreferences> {
  $TrackAudioFilePreferencesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get audioFileId => $composableBuilder(
    column: $table.audioFileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get selectedAt => $composableBuilder(
    column: $table.selectedAt,
    builder: (column) => column,
  );
}

class $TrackAudioFilePreferencesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          TrackAudioFilePreferences,
          TrackAudioFilePreference,
          $TrackAudioFilePreferencesFilterComposer,
          $TrackAudioFilePreferencesOrderingComposer,
          $TrackAudioFilePreferencesAnnotationComposer,
          $TrackAudioFilePreferencesCreateCompanionBuilder,
          $TrackAudioFilePreferencesUpdateCompanionBuilder,
          (
            TrackAudioFilePreference,
            BaseReferences<
              _$AppDatabase,
              TrackAudioFilePreferences,
              TrackAudioFilePreference
            >,
          ),
          TrackAudioFilePreference,
          PrefetchHooks Function()
        > {
  $TrackAudioFilePreferencesTableManager(
    _$AppDatabase db,
    TrackAudioFilePreferences table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackAudioFilePreferencesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackAudioFilePreferencesOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $TrackAudioFilePreferencesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> audioFileId = const Value.absent(),
                Value<int> selectedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackAudioFilePreferencesCompanion(
                trackId: trackId,
                audioFileId: audioFileId,
                selectedAt: selectedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String audioFileId,
                required int selectedAt,
                Value<int> rowid = const Value.absent(),
              }) => TrackAudioFilePreferencesCompanion.insert(
                trackId: trackId,
                audioFileId: audioFileId,
                selectedAt: selectedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    TrackAudioFilePreferences,
                    TrackAudioFilePreference
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    TrackAudioFilePreferences,
                    TrackAudioFilePreference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TrackAudioFilePreferencesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      TrackAudioFilePreferences,
      TrackAudioFilePreference,
      $TrackAudioFilePreferencesFilterComposer,
      $TrackAudioFilePreferencesOrderingComposer,
      $TrackAudioFilePreferencesAnnotationComposer,
      $TrackAudioFilePreferencesCreateCompanionBuilder,
      $TrackAudioFilePreferencesUpdateCompanionBuilder,
      (
        TrackAudioFilePreference,
        BaseReferences<
          _$AppDatabase,
          TrackAudioFilePreferences,
          TrackAudioFilePreference
        >,
      ),
      TrackAudioFilePreference,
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
    extends Composer<_$AppDatabase, AudioFileUsageStats> {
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
    extends Composer<_$AppDatabase, AudioFileUsageStats> {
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
    extends Composer<_$AppDatabase, AudioFileUsageStats> {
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
          _$AppDatabase,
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
              _$AppDatabase,
              AudioFileUsageStats,
              AudioFileUsageStat
            >,
          ),
          AudioFileUsageStat,
          PrefetchHooks Function()
        > {
  $AudioFileUsageStatsTableManager(_$AppDatabase db, AudioFileUsageStats table)
    : super(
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
                    _$AppDatabase,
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
      _$AppDatabase,
      AudioFileUsageStats,
      AudioFileUsageStat,
      $AudioFileUsageStatsFilterComposer,
      $AudioFileUsageStatsOrderingComposer,
      $AudioFileUsageStatsAnnotationComposer,
      $AudioFileUsageStatsCreateCompanionBuilder,
      $AudioFileUsageStatsUpdateCompanionBuilder,
      (
        AudioFileUsageStat,
        BaseReferences<_$AppDatabase, AudioFileUsageStats, AudioFileUsageStat>,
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

class $SettingsFilterComposer extends Composer<_$AppDatabase, Settings> {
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

class $SettingsOrderingComposer extends Composer<_$AppDatabase, Settings> {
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

class $SettingsAnnotationComposer extends Composer<_$AppDatabase, Settings> {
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
          _$AppDatabase,
          Settings,
          Setting,
          $SettingsFilterComposer,
          $SettingsOrderingComposer,
          $SettingsAnnotationComposer,
          $SettingsCreateCompanionBuilder,
          $SettingsUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, Settings, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $SettingsTableManager(_$AppDatabase db, Settings table)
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
                  BaseReferences<_$AppDatabase, Settings, Setting>(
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
      _$AppDatabase,
      Settings,
      Setting,
      $SettingsFilterComposer,
      $SettingsOrderingComposer,
      $SettingsAnnotationComposer,
      $SettingsCreateCompanionBuilder,
      $SettingsUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, Settings, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $PlaybackStateCreateCompanionBuilder = PlaybackStateCompanion Function({
  Value<int> stateId,
  Value<String?> currentTrackId,
  Value<String?> currentAudioFileId,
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
  Value<String?> currentAudioFileId,
  Value<int> positionMs,
  Value<double> volume,
  Value<String> repeatMode,
  Value<int> shuffleEnabled,
  Value<int> wasPlaying,
  Value<int> updatedAt,
});

class $PlaybackStateFilterComposer
    extends Composer<_$AppDatabase, PlaybackState> {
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

  ColumnFilters<String> get currentAudioFileId => $composableBuilder(
    column: $table.currentAudioFileId,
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
    extends Composer<_$AppDatabase, PlaybackState> {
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

  ColumnOrderings<String> get currentAudioFileId => $composableBuilder(
    column: $table.currentAudioFileId,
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
    extends Composer<_$AppDatabase, PlaybackState> {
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

  GeneratedColumn<String> get currentAudioFileId => $composableBuilder(
    column: $table.currentAudioFileId,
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
          _$AppDatabase,
          PlaybackState,
          PlaybackStateData,
          $PlaybackStateFilterComposer,
          $PlaybackStateOrderingComposer,
          $PlaybackStateAnnotationComposer,
          $PlaybackStateCreateCompanionBuilder,
          $PlaybackStateUpdateCompanionBuilder,
          (
            PlaybackStateData,
            BaseReferences<_$AppDatabase, PlaybackState, PlaybackStateData>,
          ),
          PlaybackStateData,
          PrefetchHooks Function()
        > {
  $PlaybackStateTableManager(_$AppDatabase db, PlaybackState table)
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
                Value<String?> currentAudioFileId = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<String> repeatMode = const Value.absent(),
                Value<int> shuffleEnabled = const Value.absent(),
                Value<int> wasPlaying = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => PlaybackStateCompanion(
                stateId: stateId,
                currentTrackId: currentTrackId,
                currentAudioFileId: currentAudioFileId,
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
                Value<String?> currentAudioFileId = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<String> repeatMode = const Value.absent(),
                Value<int> shuffleEnabled = const Value.absent(),
                Value<int> wasPlaying = const Value.absent(),
                required int updatedAt,
              }) => PlaybackStateCompanion.insert(
                stateId: stateId,
                currentTrackId: currentTrackId,
                currentAudioFileId: currentAudioFileId,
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
                    _$AppDatabase,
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
      _$AppDatabase,
      PlaybackState,
      PlaybackStateData,
      $PlaybackStateFilterComposer,
      $PlaybackStateOrderingComposer,
      $PlaybackStateAnnotationComposer,
      $PlaybackStateCreateCompanionBuilder,
      $PlaybackStateUpdateCompanionBuilder,
      (
        PlaybackStateData,
        BaseReferences<_$AppDatabase, PlaybackState, PlaybackStateData>,
      ),
      PlaybackStateData,
      PrefetchHooks Function()
    >;
typedef $PlaybackQueueItemsCreateCompanionBuilder =
    PlaybackQueueItemsCompanion Function({
      required String queueItemId,
      required String trackId,
      Value<String?> preferredAudioFileId,
      required int position,
      required int addedAt,
      Value<int> rowid,
    });
typedef $PlaybackQueueItemsUpdateCompanionBuilder =
    PlaybackQueueItemsCompanion Function({
      Value<String> queueItemId,
      Value<String> trackId,
      Value<String?> preferredAudioFileId,
      Value<int> position,
      Value<int> addedAt,
      Value<int> rowid,
    });

class $PlaybackQueueItemsFilterComposer
    extends Composer<_$AppDatabase, PlaybackQueueItems> {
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

  ColumnFilters<String> get preferredAudioFileId => $composableBuilder(
    column: $table.preferredAudioFileId,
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
    extends Composer<_$AppDatabase, PlaybackQueueItems> {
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

  ColumnOrderings<String> get preferredAudioFileId => $composableBuilder(
    column: $table.preferredAudioFileId,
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
    extends Composer<_$AppDatabase, PlaybackQueueItems> {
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

  GeneratedColumn<String> get preferredAudioFileId => $composableBuilder(
    column: $table.preferredAudioFileId,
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
          _$AppDatabase,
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
              _$AppDatabase,
              PlaybackQueueItems,
              PlaybackQueueItem
            >,
          ),
          PlaybackQueueItem,
          PrefetchHooks Function()
        > {
  $PlaybackQueueItemsTableManager(_$AppDatabase db, PlaybackQueueItems table)
    : super(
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
                Value<String?> preferredAudioFileId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackQueueItemsCompanion(
                queueItemId: queueItemId,
                trackId: trackId,
                preferredAudioFileId: preferredAudioFileId,
                position: position,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String queueItemId,
                required String trackId,
                Value<String?> preferredAudioFileId = const Value.absent(),
                required int position,
                required int addedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlaybackQueueItemsCompanion.insert(
                queueItemId: queueItemId,
                trackId: trackId,
                preferredAudioFileId: preferredAudioFileId,
                position: position,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PlaybackQueueItems, PlaybackQueueItem>(table),
                  BaseReferences<
                    _$AppDatabase,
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
      _$AppDatabase,
      PlaybackQueueItems,
      PlaybackQueueItem,
      $PlaybackQueueItemsFilterComposer,
      $PlaybackQueueItemsOrderingComposer,
      $PlaybackQueueItemsAnnotationComposer,
      $PlaybackQueueItemsCreateCompanionBuilder,
      $PlaybackQueueItemsUpdateCompanionBuilder,
      (
        PlaybackQueueItem,
        BaseReferences<_$AppDatabase, PlaybackQueueItems, PlaybackQueueItem>,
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
    extends Composer<_$AppDatabase, TrackRedirects> {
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
    extends Composer<_$AppDatabase, TrackRedirects> {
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
    extends Composer<_$AppDatabase, TrackRedirects> {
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
          _$AppDatabase,
          TrackRedirects,
          TrackRedirect,
          $TrackRedirectsFilterComposer,
          $TrackRedirectsOrderingComposer,
          $TrackRedirectsAnnotationComposer,
          $TrackRedirectsCreateCompanionBuilder,
          $TrackRedirectsUpdateCompanionBuilder,
          (
            TrackRedirect,
            BaseReferences<_$AppDatabase, TrackRedirects, TrackRedirect>,
          ),
          TrackRedirect,
          PrefetchHooks Function()
        > {
  $TrackRedirectsTableManager(_$AppDatabase db, TrackRedirects table)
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
                  BaseReferences<_$AppDatabase, TrackRedirects, TrackRedirect>(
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

typedef $TrackRedirectsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      TrackRedirects,
      TrackRedirect,
      $TrackRedirectsFilterComposer,
      $TrackRedirectsOrderingComposer,
      $TrackRedirectsAnnotationComposer,
      $TrackRedirectsCreateCompanionBuilder,
      $TrackRedirectsUpdateCompanionBuilder,
      (
        TrackRedirect,
        BaseReferences<_$AppDatabase, TrackRedirects, TrackRedirect>,
      ),
      TrackRedirect,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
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
  $TrackMetadataTableManager get trackMetadata =>
      $TrackMetadataTableManager(_db, _db.trackMetadata);
  $ArtistsTableManager get artists => $ArtistsTableManager(_db, _db.artists);
  $AlbumsTableManager get albums => $AlbumsTableManager(_db, _db.albums);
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
  $TrackAudioFilePreferencesTableManager get trackAudioFilePreferences =>
      $TrackAudioFilePreferencesTableManager(
        _db,
        _db.trackAudioFilePreferences,
      );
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
}
