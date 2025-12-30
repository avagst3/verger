// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db_service.dart';

// ignore_for_file: type=lint
class $OrchardTable extends Orchard with TableInfo<$OrchardTable, OrchardData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrchardTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _illustrationPathMeta = const VerificationMeta(
    'illustrationPath',
  );
  @override
  late final GeneratedColumn<String> illustrationPath = GeneratedColumn<String>(
    'illustration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mapPathMeta = const VerificationMeta(
    'mapPath',
  );
  @override
  late final GeneratedColumn<String> mapPath = GeneratedColumn<String>(
    'map',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    location,
    illustrationPath,
    mapPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'orchard';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrchardData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('illustration')) {
      context.handle(
        _illustrationPathMeta,
        illustrationPath.isAcceptableOrUnknown(
          data['illustration']!,
          _illustrationPathMeta,
        ),
      );
    }
    if (data.containsKey('map')) {
      context.handle(
        _mapPathMeta,
        mapPath.isAcceptableOrUnknown(data['map']!, _mapPathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrchardData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrchardData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      illustrationPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}illustration'],
      ),
      mapPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}map'],
      ),
    );
  }

  @override
  $OrchardTable createAlias(String alias) {
    return $OrchardTable(attachedDatabase, alias);
  }
}

class OrchardData extends DataClass implements Insertable<OrchardData> {
  final int id;
  final String name;
  final String location;
  final String? illustrationPath;
  final String? mapPath;
  const OrchardData({
    required this.id,
    required this.name,
    required this.location,
    this.illustrationPath,
    this.mapPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['location'] = Variable<String>(location);
    if (!nullToAbsent || illustrationPath != null) {
      map['illustration'] = Variable<String>(illustrationPath);
    }
    if (!nullToAbsent || mapPath != null) {
      map['map'] = Variable<String>(mapPath);
    }
    return map;
  }

  OrchardCompanion toCompanion(bool nullToAbsent) {
    return OrchardCompanion(
      id: Value(id),
      name: Value(name),
      location: Value(location),
      illustrationPath: illustrationPath == null && nullToAbsent
          ? const Value.absent()
          : Value(illustrationPath),
      mapPath: mapPath == null && nullToAbsent
          ? const Value.absent()
          : Value(mapPath),
    );
  }

  factory OrchardData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrchardData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      location: serializer.fromJson<String>(json['location']),
      illustrationPath: serializer.fromJson<String?>(json['illustrationPath']),
      mapPath: serializer.fromJson<String?>(json['mapPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'location': serializer.toJson<String>(location),
      'illustrationPath': serializer.toJson<String?>(illustrationPath),
      'mapPath': serializer.toJson<String?>(mapPath),
    };
  }

  OrchardData copyWith({
    int? id,
    String? name,
    String? location,
    Value<String?> illustrationPath = const Value.absent(),
    Value<String?> mapPath = const Value.absent(),
  }) => OrchardData(
    id: id ?? this.id,
    name: name ?? this.name,
    location: location ?? this.location,
    illustrationPath: illustrationPath.present
        ? illustrationPath.value
        : this.illustrationPath,
    mapPath: mapPath.present ? mapPath.value : this.mapPath,
  );
  OrchardData copyWithCompanion(OrchardCompanion data) {
    return OrchardData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      location: data.location.present ? data.location.value : this.location,
      illustrationPath: data.illustrationPath.present
          ? data.illustrationPath.value
          : this.illustrationPath,
      mapPath: data.mapPath.present ? data.mapPath.value : this.mapPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrchardData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('location: $location, ')
          ..write('illustrationPath: $illustrationPath, ')
          ..write('mapPath: $mapPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, location, illustrationPath, mapPath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrchardData &&
          other.id == this.id &&
          other.name == this.name &&
          other.location == this.location &&
          other.illustrationPath == this.illustrationPath &&
          other.mapPath == this.mapPath);
}

class OrchardCompanion extends UpdateCompanion<OrchardData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> location;
  final Value<String?> illustrationPath;
  final Value<String?> mapPath;
  const OrchardCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.location = const Value.absent(),
    this.illustrationPath = const Value.absent(),
    this.mapPath = const Value.absent(),
  });
  OrchardCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String location,
    this.illustrationPath = const Value.absent(),
    this.mapPath = const Value.absent(),
  }) : name = Value(name),
       location = Value(location);
  static Insertable<OrchardData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? location,
    Expression<String>? illustrationPath,
    Expression<String>? mapPath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (location != null) 'location': location,
      if (illustrationPath != null) 'illustration': illustrationPath,
      if (mapPath != null) 'map': mapPath,
    });
  }

  OrchardCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? location,
    Value<String?>? illustrationPath,
    Value<String?>? mapPath,
  }) {
    return OrchardCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      illustrationPath: illustrationPath ?? this.illustrationPath,
      mapPath: mapPath ?? this.mapPath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (illustrationPath.present) {
      map['illustration'] = Variable<String>(illustrationPath.value);
    }
    if (mapPath.present) {
      map['map'] = Variable<String>(mapPath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrchardCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('location: $location, ')
          ..write('illustrationPath: $illustrationPath, ')
          ..write('mapPath: $mapPath')
          ..write(')'))
        .toString();
  }
}

class $FruitsTable extends Fruits with TableInfo<$FruitsTable, Fruit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FruitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'fruits',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeRipeMeta = const VerificationMeta(
    'timeRipe',
  );
  @override
  late final GeneratedColumn<String> timeRipe = GeneratedColumn<String>(
    'ripe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timePlantMeta = const VerificationMeta(
    'timePlant',
  );
  @override
  late final GeneratedColumn<String> timePlant = GeneratedColumn<String>(
    'plant',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _illustrationPathMeta = const VerificationMeta(
    'illustrationPath',
  );
  @override
  late final GeneratedColumn<String> illustrationPath = GeneratedColumn<String>(
    'illustration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    timeRipe,
    timePlant,
    type,
    illustrationPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fruits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Fruit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fruits')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['fruits']!, _nameMeta),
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
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('ripe')) {
      context.handle(
        _timeRipeMeta,
        timeRipe.isAcceptableOrUnknown(data['ripe']!, _timeRipeMeta),
      );
    } else if (isInserting) {
      context.missing(_timeRipeMeta);
    }
    if (data.containsKey('plant')) {
      context.handle(
        _timePlantMeta,
        timePlant.isAcceptableOrUnknown(data['plant']!, _timePlantMeta),
      );
    } else if (isInserting) {
      context.missing(_timePlantMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('illustration')) {
      context.handle(
        _illustrationPathMeta,
        illustrationPath.isAcceptableOrUnknown(
          data['illustration']!,
          _illustrationPathMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Fruit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fruit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fruits'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      timeRipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ripe'],
      )!,
      timePlant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plant'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      illustrationPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}illustration'],
      ),
    );
  }

  @override
  $FruitsTable createAlias(String alias) {
    return $FruitsTable(attachedDatabase, alias);
  }
}

class Fruit extends DataClass implements Insertable<Fruit> {
  final int id;
  final String name;
  final String description;
  final String timeRipe;
  final String timePlant;
  final String type;
  final String? illustrationPath;
  const Fruit({
    required this.id,
    required this.name,
    required this.description,
    required this.timeRipe,
    required this.timePlant,
    required this.type,
    this.illustrationPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fruits'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['ripe'] = Variable<String>(timeRipe);
    map['plant'] = Variable<String>(timePlant);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || illustrationPath != null) {
      map['illustration'] = Variable<String>(illustrationPath);
    }
    return map;
  }

  FruitsCompanion toCompanion(bool nullToAbsent) {
    return FruitsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      timeRipe: Value(timeRipe),
      timePlant: Value(timePlant),
      type: Value(type),
      illustrationPath: illustrationPath == null && nullToAbsent
          ? const Value.absent()
          : Value(illustrationPath),
    );
  }

  factory Fruit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fruit(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      timeRipe: serializer.fromJson<String>(json['timeRipe']),
      timePlant: serializer.fromJson<String>(json['timePlant']),
      type: serializer.fromJson<String>(json['type']),
      illustrationPath: serializer.fromJson<String?>(json['illustrationPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'timeRipe': serializer.toJson<String>(timeRipe),
      'timePlant': serializer.toJson<String>(timePlant),
      'type': serializer.toJson<String>(type),
      'illustrationPath': serializer.toJson<String?>(illustrationPath),
    };
  }

  Fruit copyWith({
    int? id,
    String? name,
    String? description,
    String? timeRipe,
    String? timePlant,
    String? type,
    Value<String?> illustrationPath = const Value.absent(),
  }) => Fruit(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    timeRipe: timeRipe ?? this.timeRipe,
    timePlant: timePlant ?? this.timePlant,
    type: type ?? this.type,
    illustrationPath: illustrationPath.present
        ? illustrationPath.value
        : this.illustrationPath,
  );
  Fruit copyWithCompanion(FruitsCompanion data) {
    return Fruit(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      timeRipe: data.timeRipe.present ? data.timeRipe.value : this.timeRipe,
      timePlant: data.timePlant.present ? data.timePlant.value : this.timePlant,
      type: data.type.present ? data.type.value : this.type,
      illustrationPath: data.illustrationPath.present
          ? data.illustrationPath.value
          : this.illustrationPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fruit(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('timeRipe: $timeRipe, ')
          ..write('timePlant: $timePlant, ')
          ..write('type: $type, ')
          ..write('illustrationPath: $illustrationPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    timeRipe,
    timePlant,
    type,
    illustrationPath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fruit &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.timeRipe == this.timeRipe &&
          other.timePlant == this.timePlant &&
          other.type == this.type &&
          other.illustrationPath == this.illustrationPath);
}

class FruitsCompanion extends UpdateCompanion<Fruit> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> timeRipe;
  final Value<String> timePlant;
  final Value<String> type;
  final Value<String?> illustrationPath;
  const FruitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.timeRipe = const Value.absent(),
    this.timePlant = const Value.absent(),
    this.type = const Value.absent(),
    this.illustrationPath = const Value.absent(),
  });
  FruitsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String description,
    required String timeRipe,
    required String timePlant,
    required String type,
    this.illustrationPath = const Value.absent(),
  }) : name = Value(name),
       description = Value(description),
       timeRipe = Value(timeRipe),
       timePlant = Value(timePlant),
       type = Value(type);
  static Insertable<Fruit> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? timeRipe,
    Expression<String>? timePlant,
    Expression<String>? type,
    Expression<String>? illustrationPath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'fruits': name,
      if (description != null) 'description': description,
      if (timeRipe != null) 'ripe': timeRipe,
      if (timePlant != null) 'plant': timePlant,
      if (type != null) 'type': type,
      if (illustrationPath != null) 'illustration': illustrationPath,
    });
  }

  FruitsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? timeRipe,
    Value<String>? timePlant,
    Value<String>? type,
    Value<String?>? illustrationPath,
  }) {
    return FruitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      timeRipe: timeRipe ?? this.timeRipe,
      timePlant: timePlant ?? this.timePlant,
      type: type ?? this.type,
      illustrationPath: illustrationPath ?? this.illustrationPath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['fruits'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (timeRipe.present) {
      map['ripe'] = Variable<String>(timeRipe.value);
    }
    if (timePlant.present) {
      map['plant'] = Variable<String>(timePlant.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (illustrationPath.present) {
      map['illustration'] = Variable<String>(illustrationPath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FruitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('timeRipe: $timeRipe, ')
          ..write('timePlant: $timePlant, ')
          ..write('type: $type, ')
          ..write('illustrationPath: $illustrationPath')
          ..write(')'))
        .toString();
  }
}

class $TreesTable extends Trees with TableInfo<$TreesTable, Tree> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TreesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _orchardIdMeta = const VerificationMeta(
    'orchardId',
  );
  @override
  late final GeneratedColumn<int> orchardId = GeneratedColumn<int>(
    'orchard_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES orchard (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fruitIdMeta = const VerificationMeta(
    'fruitId',
  );
  @override
  late final GeneratedColumn<int> fruitId = GeneratedColumn<int>(
    'fruit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fruits (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowMeta = const VerificationMeta('row');
  @override
  late final GeneratedColumn<String> row = GeneratedColumn<String>(
    'row',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _columnMeta = const VerificationMeta('column');
  @override
  late final GeneratedColumn<String> column = GeneratedColumn<String>(
    'column',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _datePlantMeta = const VerificationMeta(
    'datePlant',
  );
  @override
  late final GeneratedColumn<DateTime> datePlant = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orchardId,
    fruitId,
    name,
    row,
    column,
    datePlant,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trees';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tree> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('orchard_id')) {
      context.handle(
        _orchardIdMeta,
        orchardId.isAcceptableOrUnknown(data['orchard_id']!, _orchardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orchardIdMeta);
    }
    if (data.containsKey('fruit_id')) {
      context.handle(
        _fruitIdMeta,
        fruitId.isAcceptableOrUnknown(data['fruit_id']!, _fruitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fruitIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('row')) {
      context.handle(
        _rowMeta,
        row.isAcceptableOrUnknown(data['row']!, _rowMeta),
      );
    } else if (isInserting) {
      context.missing(_rowMeta);
    }
    if (data.containsKey('column')) {
      context.handle(
        _columnMeta,
        column.isAcceptableOrUnknown(data['column']!, _columnMeta),
      );
    } else if (isInserting) {
      context.missing(_columnMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _datePlantMeta,
        datePlant.isAcceptableOrUnknown(data['date']!, _datePlantMeta),
      );
    } else if (isInserting) {
      context.missing(_datePlantMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tree map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tree(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      orchardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orchard_id'],
      )!,
      fruitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fruit_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      row: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row'],
      )!,
      column: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}column'],
      )!,
      datePlant: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $TreesTable createAlias(String alias) {
    return $TreesTable(attachedDatabase, alias);
  }
}

class Tree extends DataClass implements Insertable<Tree> {
  final int id;
  final int orchardId;
  final int fruitId;
  final String name;
  final String row;
  final String column;
  final DateTime datePlant;
  const Tree({
    required this.id,
    required this.orchardId,
    required this.fruitId,
    required this.name,
    required this.row,
    required this.column,
    required this.datePlant,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['orchard_id'] = Variable<int>(orchardId);
    map['fruit_id'] = Variable<int>(fruitId);
    map['name'] = Variable<String>(name);
    map['row'] = Variable<String>(row);
    map['column'] = Variable<String>(column);
    map['date'] = Variable<DateTime>(datePlant);
    return map;
  }

  TreesCompanion toCompanion(bool nullToAbsent) {
    return TreesCompanion(
      id: Value(id),
      orchardId: Value(orchardId),
      fruitId: Value(fruitId),
      name: Value(name),
      row: Value(row),
      column: Value(column),
      datePlant: Value(datePlant),
    );
  }

  factory Tree.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tree(
      id: serializer.fromJson<int>(json['id']),
      orchardId: serializer.fromJson<int>(json['orchardId']),
      fruitId: serializer.fromJson<int>(json['fruitId']),
      name: serializer.fromJson<String>(json['name']),
      row: serializer.fromJson<String>(json['row']),
      column: serializer.fromJson<String>(json['column']),
      datePlant: serializer.fromJson<DateTime>(json['datePlant']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'orchardId': serializer.toJson<int>(orchardId),
      'fruitId': serializer.toJson<int>(fruitId),
      'name': serializer.toJson<String>(name),
      'row': serializer.toJson<String>(row),
      'column': serializer.toJson<String>(column),
      'datePlant': serializer.toJson<DateTime>(datePlant),
    };
  }

  Tree copyWith({
    int? id,
    int? orchardId,
    int? fruitId,
    String? name,
    String? row,
    String? column,
    DateTime? datePlant,
  }) => Tree(
    id: id ?? this.id,
    orchardId: orchardId ?? this.orchardId,
    fruitId: fruitId ?? this.fruitId,
    name: name ?? this.name,
    row: row ?? this.row,
    column: column ?? this.column,
    datePlant: datePlant ?? this.datePlant,
  );
  Tree copyWithCompanion(TreesCompanion data) {
    return Tree(
      id: data.id.present ? data.id.value : this.id,
      orchardId: data.orchardId.present ? data.orchardId.value : this.orchardId,
      fruitId: data.fruitId.present ? data.fruitId.value : this.fruitId,
      name: data.name.present ? data.name.value : this.name,
      row: data.row.present ? data.row.value : this.row,
      column: data.column.present ? data.column.value : this.column,
      datePlant: data.datePlant.present ? data.datePlant.value : this.datePlant,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tree(')
          ..write('id: $id, ')
          ..write('orchardId: $orchardId, ')
          ..write('fruitId: $fruitId, ')
          ..write('name: $name, ')
          ..write('row: $row, ')
          ..write('column: $column, ')
          ..write('datePlant: $datePlant')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, orchardId, fruitId, name, row, column, datePlant);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tree &&
          other.id == this.id &&
          other.orchardId == this.orchardId &&
          other.fruitId == this.fruitId &&
          other.name == this.name &&
          other.row == this.row &&
          other.column == this.column &&
          other.datePlant == this.datePlant);
}

class TreesCompanion extends UpdateCompanion<Tree> {
  final Value<int> id;
  final Value<int> orchardId;
  final Value<int> fruitId;
  final Value<String> name;
  final Value<String> row;
  final Value<String> column;
  final Value<DateTime> datePlant;
  const TreesCompanion({
    this.id = const Value.absent(),
    this.orchardId = const Value.absent(),
    this.fruitId = const Value.absent(),
    this.name = const Value.absent(),
    this.row = const Value.absent(),
    this.column = const Value.absent(),
    this.datePlant = const Value.absent(),
  });
  TreesCompanion.insert({
    this.id = const Value.absent(),
    required int orchardId,
    required int fruitId,
    required String name,
    required String row,
    required String column,
    required DateTime datePlant,
  }) : orchardId = Value(orchardId),
       fruitId = Value(fruitId),
       name = Value(name),
       row = Value(row),
       column = Value(column),
       datePlant = Value(datePlant);
  static Insertable<Tree> custom({
    Expression<int>? id,
    Expression<int>? orchardId,
    Expression<int>? fruitId,
    Expression<String>? name,
    Expression<String>? row,
    Expression<String>? column,
    Expression<DateTime>? datePlant,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orchardId != null) 'orchard_id': orchardId,
      if (fruitId != null) 'fruit_id': fruitId,
      if (name != null) 'name': name,
      if (row != null) 'row': row,
      if (column != null) 'column': column,
      if (datePlant != null) 'date': datePlant,
    });
  }

  TreesCompanion copyWith({
    Value<int>? id,
    Value<int>? orchardId,
    Value<int>? fruitId,
    Value<String>? name,
    Value<String>? row,
    Value<String>? column,
    Value<DateTime>? datePlant,
  }) {
    return TreesCompanion(
      id: id ?? this.id,
      orchardId: orchardId ?? this.orchardId,
      fruitId: fruitId ?? this.fruitId,
      name: name ?? this.name,
      row: row ?? this.row,
      column: column ?? this.column,
      datePlant: datePlant ?? this.datePlant,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (orchardId.present) {
      map['orchard_id'] = Variable<int>(orchardId.value);
    }
    if (fruitId.present) {
      map['fruit_id'] = Variable<int>(fruitId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (row.present) {
      map['row'] = Variable<String>(row.value);
    }
    if (column.present) {
      map['column'] = Variable<String>(column.value);
    }
    if (datePlant.present) {
      map['date'] = Variable<DateTime>(datePlant.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TreesCompanion(')
          ..write('id: $id, ')
          ..write('orchardId: $orchardId, ')
          ..write('fruitId: $fruitId, ')
          ..write('name: $name, ')
          ..write('row: $row, ')
          ..write('column: $column, ')
          ..write('datePlant: $datePlant')
          ..write(')'))
        .toString();
  }
}

class $CommentTable extends Comment with TableInfo<$CommentTable, CommentData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommentTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _treeIdMeta = const VerificationMeta('treeId');
  @override
  late final GeneratedColumn<int> treeId = GeneratedColumn<int>(
    'tree_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trees (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, treeId, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comment';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommentData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tree_id')) {
      context.handle(
        _treeIdMeta,
        treeId.isAcceptableOrUnknown(data['tree_id']!, _treeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_treeIdMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommentData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommentData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      treeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tree_id'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $CommentTable createAlias(String alias) {
    return $CommentTable(attachedDatabase, alias);
  }
}

class CommentData extends DataClass implements Insertable<CommentData> {
  final int id;
  final int treeId;
  final String data;
  const CommentData({
    required this.id,
    required this.treeId,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tree_id'] = Variable<int>(treeId);
    map['data'] = Variable<String>(data);
    return map;
  }

  CommentCompanion toCompanion(bool nullToAbsent) {
    return CommentCompanion(
      id: Value(id),
      treeId: Value(treeId),
      data: Value(data),
    );
  }

  factory CommentData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommentData(
      id: serializer.fromJson<int>(json['id']),
      treeId: serializer.fromJson<int>(json['treeId']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'treeId': serializer.toJson<int>(treeId),
      'data': serializer.toJson<String>(data),
    };
  }

  CommentData copyWith({int? id, int? treeId, String? data}) => CommentData(
    id: id ?? this.id,
    treeId: treeId ?? this.treeId,
    data: data ?? this.data,
  );
  CommentData copyWithCompanion(CommentCompanion data) {
    return CommentData(
      id: data.id.present ? data.id.value : this.id,
      treeId: data.treeId.present ? data.treeId.value : this.treeId,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommentData(')
          ..write('id: $id, ')
          ..write('treeId: $treeId, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, treeId, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommentData &&
          other.id == this.id &&
          other.treeId == this.treeId &&
          other.data == this.data);
}

class CommentCompanion extends UpdateCompanion<CommentData> {
  final Value<int> id;
  final Value<int> treeId;
  final Value<String> data;
  const CommentCompanion({
    this.id = const Value.absent(),
    this.treeId = const Value.absent(),
    this.data = const Value.absent(),
  });
  CommentCompanion.insert({
    this.id = const Value.absent(),
    required int treeId,
    required String data,
  }) : treeId = Value(treeId),
       data = Value(data);
  static Insertable<CommentData> custom({
    Expression<int>? id,
    Expression<int>? treeId,
    Expression<String>? data,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (treeId != null) 'tree_id': treeId,
      if (data != null) 'data': data,
    });
  }

  CommentCompanion copyWith({
    Value<int>? id,
    Value<int>? treeId,
    Value<String>? data,
  }) {
    return CommentCompanion(
      id: id ?? this.id,
      treeId: treeId ?? this.treeId,
      data: data ?? this.data,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (treeId.present) {
      map['tree_id'] = Variable<int>(treeId.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommentCompanion(')
          ..write('id: $id, ')
          ..write('treeId: $treeId, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OrchardTable orchard = $OrchardTable(this);
  late final $FruitsTable fruits = $FruitsTable(this);
  late final $TreesTable trees = $TreesTable(this);
  late final $CommentTable comment = $CommentTable(this);
  late final OrchardDao orchardDao = OrchardDao(this as AppDatabase);
  late final FruitsDao fruitsDao = FruitsDao(this as AppDatabase);
  late final TreesDao treesDao = TreesDao(this as AppDatabase);
  late final CommentDao commentDao = CommentDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    orchard,
    fruits,
    trees,
    comment,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'orchard',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('trees', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trees',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('comment', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$OrchardTableCreateCompanionBuilder =
    OrchardCompanion Function({
      Value<int> id,
      required String name,
      required String location,
      Value<String?> illustrationPath,
      Value<String?> mapPath,
    });
typedef $$OrchardTableUpdateCompanionBuilder =
    OrchardCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> location,
      Value<String?> illustrationPath,
      Value<String?> mapPath,
    });

final class $$OrchardTableReferences
    extends BaseReferences<_$AppDatabase, $OrchardTable, OrchardData> {
  $$OrchardTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TreesTable, List<Tree>> _treesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.trees,
    aliasName: $_aliasNameGenerator(db.orchard.id, db.trees.orchardId),
  );

  $$TreesTableProcessedTableManager get treesRefs {
    final manager = $$TreesTableTableManager(
      $_db,
      $_db.trees,
    ).filter((f) => f.orchardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_treesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OrchardTableFilterComposer
    extends Composer<_$AppDatabase, $OrchardTable> {
  $$OrchardTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get illustrationPath => $composableBuilder(
    column: $table.illustrationPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mapPath => $composableBuilder(
    column: $table.mapPath,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> treesRefs(
    Expression<bool> Function($$TreesTableFilterComposer f) f,
  ) {
    final $$TreesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trees,
      getReferencedColumn: (t) => t.orchardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreesTableFilterComposer(
            $db: $db,
            $table: $db.trees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrchardTableOrderingComposer
    extends Composer<_$AppDatabase, $OrchardTable> {
  $$OrchardTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get illustrationPath => $composableBuilder(
    column: $table.illustrationPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mapPath => $composableBuilder(
    column: $table.mapPath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrchardTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrchardTable> {
  $$OrchardTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get illustrationPath => $composableBuilder(
    column: $table.illustrationPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mapPath =>
      $composableBuilder(column: $table.mapPath, builder: (column) => column);

  Expression<T> treesRefs<T extends Object>(
    Expression<T> Function($$TreesTableAnnotationComposer a) f,
  ) {
    final $$TreesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trees,
      getReferencedColumn: (t) => t.orchardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreesTableAnnotationComposer(
            $db: $db,
            $table: $db.trees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrchardTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrchardTable,
          OrchardData,
          $$OrchardTableFilterComposer,
          $$OrchardTableOrderingComposer,
          $$OrchardTableAnnotationComposer,
          $$OrchardTableCreateCompanionBuilder,
          $$OrchardTableUpdateCompanionBuilder,
          (OrchardData, $$OrchardTableReferences),
          OrchardData,
          PrefetchHooks Function({bool treesRefs})
        > {
  $$OrchardTableTableManager(_$AppDatabase db, $OrchardTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrchardTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrchardTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrchardTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String?> illustrationPath = const Value.absent(),
                Value<String?> mapPath = const Value.absent(),
              }) => OrchardCompanion(
                id: id,
                name: name,
                location: location,
                illustrationPath: illustrationPath,
                mapPath: mapPath,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String location,
                Value<String?> illustrationPath = const Value.absent(),
                Value<String?> mapPath = const Value.absent(),
              }) => OrchardCompanion.insert(
                id: id,
                name: name,
                location: location,
                illustrationPath: illustrationPath,
                mapPath: mapPath,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OrchardTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({treesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (treesRefs) db.trees],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (treesRefs)
                    await $_getPrefetchedData<OrchardData, $OrchardTable, Tree>(
                      currentTable: table,
                      referencedTable: $$OrchardTableReferences._treesRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$OrchardTableReferences(db, table, p0).treesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.orchardId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OrchardTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrchardTable,
      OrchardData,
      $$OrchardTableFilterComposer,
      $$OrchardTableOrderingComposer,
      $$OrchardTableAnnotationComposer,
      $$OrchardTableCreateCompanionBuilder,
      $$OrchardTableUpdateCompanionBuilder,
      (OrchardData, $$OrchardTableReferences),
      OrchardData,
      PrefetchHooks Function({bool treesRefs})
    >;
typedef $$FruitsTableCreateCompanionBuilder =
    FruitsCompanion Function({
      Value<int> id,
      required String name,
      required String description,
      required String timeRipe,
      required String timePlant,
      required String type,
      Value<String?> illustrationPath,
    });
typedef $$FruitsTableUpdateCompanionBuilder =
    FruitsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> description,
      Value<String> timeRipe,
      Value<String> timePlant,
      Value<String> type,
      Value<String?> illustrationPath,
    });

final class $$FruitsTableReferences
    extends BaseReferences<_$AppDatabase, $FruitsTable, Fruit> {
  $$FruitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TreesTable, List<Tree>> _treesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.trees,
    aliasName: $_aliasNameGenerator(db.fruits.id, db.trees.fruitId),
  );

  $$TreesTableProcessedTableManager get treesRefs {
    final manager = $$TreesTableTableManager(
      $_db,
      $_db.trees,
    ).filter((f) => f.fruitId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_treesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FruitsTableFilterComposer
    extends Composer<_$AppDatabase, $FruitsTable> {
  $$FruitsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeRipe => $composableBuilder(
    column: $table.timeRipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timePlant => $composableBuilder(
    column: $table.timePlant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get illustrationPath => $composableBuilder(
    column: $table.illustrationPath,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> treesRefs(
    Expression<bool> Function($$TreesTableFilterComposer f) f,
  ) {
    final $$TreesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trees,
      getReferencedColumn: (t) => t.fruitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreesTableFilterComposer(
            $db: $db,
            $table: $db.trees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FruitsTableOrderingComposer
    extends Composer<_$AppDatabase, $FruitsTable> {
  $$FruitsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeRipe => $composableBuilder(
    column: $table.timeRipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timePlant => $composableBuilder(
    column: $table.timePlant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get illustrationPath => $composableBuilder(
    column: $table.illustrationPath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FruitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FruitsTable> {
  $$FruitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeRipe =>
      $composableBuilder(column: $table.timeRipe, builder: (column) => column);

  GeneratedColumn<String> get timePlant =>
      $composableBuilder(column: $table.timePlant, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get illustrationPath => $composableBuilder(
    column: $table.illustrationPath,
    builder: (column) => column,
  );

  Expression<T> treesRefs<T extends Object>(
    Expression<T> Function($$TreesTableAnnotationComposer a) f,
  ) {
    final $$TreesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trees,
      getReferencedColumn: (t) => t.fruitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreesTableAnnotationComposer(
            $db: $db,
            $table: $db.trees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FruitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FruitsTable,
          Fruit,
          $$FruitsTableFilterComposer,
          $$FruitsTableOrderingComposer,
          $$FruitsTableAnnotationComposer,
          $$FruitsTableCreateCompanionBuilder,
          $$FruitsTableUpdateCompanionBuilder,
          (Fruit, $$FruitsTableReferences),
          Fruit,
          PrefetchHooks Function({bool treesRefs})
        > {
  $$FruitsTableTableManager(_$AppDatabase db, $FruitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FruitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FruitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FruitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> timeRipe = const Value.absent(),
                Value<String> timePlant = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> illustrationPath = const Value.absent(),
              }) => FruitsCompanion(
                id: id,
                name: name,
                description: description,
                timeRipe: timeRipe,
                timePlant: timePlant,
                type: type,
                illustrationPath: illustrationPath,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String description,
                required String timeRipe,
                required String timePlant,
                required String type,
                Value<String?> illustrationPath = const Value.absent(),
              }) => FruitsCompanion.insert(
                id: id,
                name: name,
                description: description,
                timeRipe: timeRipe,
                timePlant: timePlant,
                type: type,
                illustrationPath: illustrationPath,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$FruitsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({treesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (treesRefs) db.trees],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (treesRefs)
                    await $_getPrefetchedData<Fruit, $FruitsTable, Tree>(
                      currentTable: table,
                      referencedTable: $$FruitsTableReferences._treesRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$FruitsTableReferences(db, table, p0).treesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.fruitId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FruitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FruitsTable,
      Fruit,
      $$FruitsTableFilterComposer,
      $$FruitsTableOrderingComposer,
      $$FruitsTableAnnotationComposer,
      $$FruitsTableCreateCompanionBuilder,
      $$FruitsTableUpdateCompanionBuilder,
      (Fruit, $$FruitsTableReferences),
      Fruit,
      PrefetchHooks Function({bool treesRefs})
    >;
typedef $$TreesTableCreateCompanionBuilder =
    TreesCompanion Function({
      Value<int> id,
      required int orchardId,
      required int fruitId,
      required String name,
      required String row,
      required String column,
      required DateTime datePlant,
    });
typedef $$TreesTableUpdateCompanionBuilder =
    TreesCompanion Function({
      Value<int> id,
      Value<int> orchardId,
      Value<int> fruitId,
      Value<String> name,
      Value<String> row,
      Value<String> column,
      Value<DateTime> datePlant,
    });

final class $$TreesTableReferences
    extends BaseReferences<_$AppDatabase, $TreesTable, Tree> {
  $$TreesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OrchardTable _orchardIdTable(_$AppDatabase db) => db.orchard
      .createAlias($_aliasNameGenerator(db.trees.orchardId, db.orchard.id));

  $$OrchardTableProcessedTableManager get orchardId {
    final $_column = $_itemColumn<int>('orchard_id')!;

    final manager = $$OrchardTableTableManager(
      $_db,
      $_db.orchard,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orchardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FruitsTable _fruitIdTable(_$AppDatabase db) => db.fruits.createAlias(
    $_aliasNameGenerator(db.trees.fruitId, db.fruits.id),
  );

  $$FruitsTableProcessedTableManager get fruitId {
    final $_column = $_itemColumn<int>('fruit_id')!;

    final manager = $$FruitsTableTableManager(
      $_db,
      $_db.fruits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fruitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CommentTable, List<CommentData>>
  _commentRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.comment,
    aliasName: $_aliasNameGenerator(db.trees.id, db.comment.treeId),
  );

  $$CommentTableProcessedTableManager get commentRefs {
    final manager = $$CommentTableTableManager(
      $_db,
      $_db.comment,
    ).filter((f) => f.treeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_commentRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TreesTableFilterComposer extends Composer<_$AppDatabase, $TreesTable> {
  $$TreesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get row => $composableBuilder(
    column: $table.row,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get column => $composableBuilder(
    column: $table.column,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get datePlant => $composableBuilder(
    column: $table.datePlant,
    builder: (column) => ColumnFilters(column),
  );

  $$OrchardTableFilterComposer get orchardId {
    final $$OrchardTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orchardId,
      referencedTable: $db.orchard,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrchardTableFilterComposer(
            $db: $db,
            $table: $db.orchard,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FruitsTableFilterComposer get fruitId {
    final $$FruitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fruitId,
      referencedTable: $db.fruits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FruitsTableFilterComposer(
            $db: $db,
            $table: $db.fruits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> commentRefs(
    Expression<bool> Function($$CommentTableFilterComposer f) f,
  ) {
    final $$CommentTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comment,
      getReferencedColumn: (t) => t.treeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommentTableFilterComposer(
            $db: $db,
            $table: $db.comment,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TreesTableOrderingComposer
    extends Composer<_$AppDatabase, $TreesTable> {
  $$TreesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get row => $composableBuilder(
    column: $table.row,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get column => $composableBuilder(
    column: $table.column,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get datePlant => $composableBuilder(
    column: $table.datePlant,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrchardTableOrderingComposer get orchardId {
    final $$OrchardTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orchardId,
      referencedTable: $db.orchard,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrchardTableOrderingComposer(
            $db: $db,
            $table: $db.orchard,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FruitsTableOrderingComposer get fruitId {
    final $$FruitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fruitId,
      referencedTable: $db.fruits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FruitsTableOrderingComposer(
            $db: $db,
            $table: $db.fruits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TreesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TreesTable> {
  $$TreesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get row =>
      $composableBuilder(column: $table.row, builder: (column) => column);

  GeneratedColumn<String> get column =>
      $composableBuilder(column: $table.column, builder: (column) => column);

  GeneratedColumn<DateTime> get datePlant =>
      $composableBuilder(column: $table.datePlant, builder: (column) => column);

  $$OrchardTableAnnotationComposer get orchardId {
    final $$OrchardTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orchardId,
      referencedTable: $db.orchard,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrchardTableAnnotationComposer(
            $db: $db,
            $table: $db.orchard,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FruitsTableAnnotationComposer get fruitId {
    final $$FruitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fruitId,
      referencedTable: $db.fruits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FruitsTableAnnotationComposer(
            $db: $db,
            $table: $db.fruits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> commentRefs<T extends Object>(
    Expression<T> Function($$CommentTableAnnotationComposer a) f,
  ) {
    final $$CommentTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comment,
      getReferencedColumn: (t) => t.treeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommentTableAnnotationComposer(
            $db: $db,
            $table: $db.comment,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TreesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TreesTable,
          Tree,
          $$TreesTableFilterComposer,
          $$TreesTableOrderingComposer,
          $$TreesTableAnnotationComposer,
          $$TreesTableCreateCompanionBuilder,
          $$TreesTableUpdateCompanionBuilder,
          (Tree, $$TreesTableReferences),
          Tree,
          PrefetchHooks Function({
            bool orchardId,
            bool fruitId,
            bool commentRefs,
          })
        > {
  $$TreesTableTableManager(_$AppDatabase db, $TreesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TreesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TreesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TreesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> orchardId = const Value.absent(),
                Value<int> fruitId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> row = const Value.absent(),
                Value<String> column = const Value.absent(),
                Value<DateTime> datePlant = const Value.absent(),
              }) => TreesCompanion(
                id: id,
                orchardId: orchardId,
                fruitId: fruitId,
                name: name,
                row: row,
                column: column,
                datePlant: datePlant,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int orchardId,
                required int fruitId,
                required String name,
                required String row,
                required String column,
                required DateTime datePlant,
              }) => TreesCompanion.insert(
                id: id,
                orchardId: orchardId,
                fruitId: fruitId,
                name: name,
                row: row,
                column: column,
                datePlant: datePlant,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$TreesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({orchardId = false, fruitId = false, commentRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (commentRefs) db.comment],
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
                        if (orchardId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.orchardId,
                                    referencedTable: $$TreesTableReferences
                                        ._orchardIdTable(db),
                                    referencedColumn: $$TreesTableReferences
                                        ._orchardIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (fruitId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.fruitId,
                                    referencedTable: $$TreesTableReferences
                                        ._fruitIdTable(db),
                                    referencedColumn: $$TreesTableReferences
                                        ._fruitIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (commentRefs)
                        await $_getPrefetchedData<
                          Tree,
                          $TreesTable,
                          CommentData
                        >(
                          currentTable: table,
                          referencedTable: $$TreesTableReferences
                              ._commentRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TreesTableReferences(db, table, p0).commentRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.treeId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TreesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TreesTable,
      Tree,
      $$TreesTableFilterComposer,
      $$TreesTableOrderingComposer,
      $$TreesTableAnnotationComposer,
      $$TreesTableCreateCompanionBuilder,
      $$TreesTableUpdateCompanionBuilder,
      (Tree, $$TreesTableReferences),
      Tree,
      PrefetchHooks Function({bool orchardId, bool fruitId, bool commentRefs})
    >;
typedef $$CommentTableCreateCompanionBuilder =
    CommentCompanion Function({
      Value<int> id,
      required int treeId,
      required String data,
    });
typedef $$CommentTableUpdateCompanionBuilder =
    CommentCompanion Function({
      Value<int> id,
      Value<int> treeId,
      Value<String> data,
    });

final class $$CommentTableReferences
    extends BaseReferences<_$AppDatabase, $CommentTable, CommentData> {
  $$CommentTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TreesTable _treeIdTable(_$AppDatabase db) => db.trees.createAlias(
    $_aliasNameGenerator(db.comment.treeId, db.trees.id),
  );

  $$TreesTableProcessedTableManager get treeId {
    final $_column = $_itemColumn<int>('tree_id')!;

    final manager = $$TreesTableTableManager(
      $_db,
      $_db.trees,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_treeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CommentTableFilterComposer
    extends Composer<_$AppDatabase, $CommentTable> {
  $$CommentTableFilterComposer({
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

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  $$TreesTableFilterComposer get treeId {
    final $$TreesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.treeId,
      referencedTable: $db.trees,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreesTableFilterComposer(
            $db: $db,
            $table: $db.trees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CommentTableOrderingComposer
    extends Composer<_$AppDatabase, $CommentTable> {
  $$CommentTableOrderingComposer({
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

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  $$TreesTableOrderingComposer get treeId {
    final $$TreesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.treeId,
      referencedTable: $db.trees,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreesTableOrderingComposer(
            $db: $db,
            $table: $db.trees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CommentTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommentTable> {
  $$CommentTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  $$TreesTableAnnotationComposer get treeId {
    final $$TreesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.treeId,
      referencedTable: $db.trees,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreesTableAnnotationComposer(
            $db: $db,
            $table: $db.trees,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CommentTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommentTable,
          CommentData,
          $$CommentTableFilterComposer,
          $$CommentTableOrderingComposer,
          $$CommentTableAnnotationComposer,
          $$CommentTableCreateCompanionBuilder,
          $$CommentTableUpdateCompanionBuilder,
          (CommentData, $$CommentTableReferences),
          CommentData,
          PrefetchHooks Function({bool treeId})
        > {
  $$CommentTableTableManager(_$AppDatabase db, $CommentTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommentTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommentTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommentTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> treeId = const Value.absent(),
                Value<String> data = const Value.absent(),
              }) => CommentCompanion(id: id, treeId: treeId, data: data),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int treeId,
                required String data,
              }) => CommentCompanion.insert(id: id, treeId: treeId, data: data),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CommentTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({treeId = false}) {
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
                    if (treeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.treeId,
                                referencedTable: $$CommentTableReferences
                                    ._treeIdTable(db),
                                referencedColumn: $$CommentTableReferences
                                    ._treeIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$CommentTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommentTable,
      CommentData,
      $$CommentTableFilterComposer,
      $$CommentTableOrderingComposer,
      $$CommentTableAnnotationComposer,
      $$CommentTableCreateCompanionBuilder,
      $$CommentTableUpdateCompanionBuilder,
      (CommentData, $$CommentTableReferences),
      CommentData,
      PrefetchHooks Function({bool treeId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OrchardTableTableManager get orchard =>
      $$OrchardTableTableManager(_db, _db.orchard);
  $$FruitsTableTableManager get fruits =>
      $$FruitsTableTableManager(_db, _db.fruits);
  $$TreesTableTableManager get trees =>
      $$TreesTableTableManager(_db, _db.trees);
  $$CommentTableTableManager get comment =>
      $$CommentTableTableManager(_db, _db.comment);
}
