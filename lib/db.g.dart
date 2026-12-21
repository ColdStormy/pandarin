// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $LecturesTable extends Lectures with TableInfo<$LecturesTable, Lecture> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LecturesTable(this.attachedDatabase, [this._alias]);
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
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lectures';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lecture> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lecture map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lecture(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $LecturesTable createAlias(String alias) {
    return $LecturesTable(attachedDatabase, alias);
  }
}

class Lecture extends DataClass implements Insertable<Lecture> {
  final int id;
  final String name;
  const Lecture({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  LecturesCompanion toCompanion(bool nullToAbsent) {
    return LecturesCompanion(id: Value(id), name: Value(name));
  }

  factory Lecture.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lecture(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  Lecture copyWith({int? id, String? name}) =>
      Lecture(id: id ?? this.id, name: name ?? this.name);
  Lecture copyWithCompanion(LecturesCompanion data) {
    return Lecture(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lecture(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lecture && other.id == this.id && other.name == this.name);
}

class LecturesCompanion extends UpdateCompanion<Lecture> {
  final Value<int> id;
  final Value<String> name;
  const LecturesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  LecturesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<Lecture> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  LecturesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return LecturesCompanion(id: id ?? this.id, name: name ?? this.name);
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
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LecturesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, VocabCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _lectureIdMeta = const VerificationMeta(
    'lectureId',
  );
  @override
  late final GeneratedColumn<int> lectureId = GeneratedColumn<int>(
    'lecture_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lectures (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _germanMeta = const VerificationMeta('german');
  @override
  late final GeneratedColumn<String> german = GeneratedColumn<String>(
    'german',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinyinMeta = const VerificationMeta('pinyin');
  @override
  late final GeneratedColumn<String> pinyin = GeneratedColumn<String>(
    'pinyin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hanziMeta = const VerificationMeta('hanzi');
  @override
  late final GeneratedColumn<String> hanzi = GeneratedColumn<String>(
    'hanzi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, lectureId, german, pinyin, hanzi];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<VocabCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lecture_id')) {
      context.handle(
        _lectureIdMeta,
        lectureId.isAcceptableOrUnknown(data['lecture_id']!, _lectureIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lectureIdMeta);
    }
    if (data.containsKey('german')) {
      context.handle(
        _germanMeta,
        german.isAcceptableOrUnknown(data['german']!, _germanMeta),
      );
    } else if (isInserting) {
      context.missing(_germanMeta);
    }
    if (data.containsKey('pinyin')) {
      context.handle(
        _pinyinMeta,
        pinyin.isAcceptableOrUnknown(data['pinyin']!, _pinyinMeta),
      );
    } else if (isInserting) {
      context.missing(_pinyinMeta);
    }
    if (data.containsKey('hanzi')) {
      context.handle(
        _hanziMeta,
        hanzi.isAcceptableOrUnknown(data['hanzi']!, _hanziMeta),
      );
    } else if (isInserting) {
      context.missing(_hanziMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VocabCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VocabCard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lectureId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lecture_id'],
      )!,
      german: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}german'],
      )!,
      pinyin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pinyin'],
      )!,
      hanzi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hanzi'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class VocabCard extends DataClass implements Insertable<VocabCard> {
  final int id;
  final int lectureId;
  final String german;
  final String pinyin;
  final String hanzi;
  const VocabCard({
    required this.id,
    required this.lectureId,
    required this.german,
    required this.pinyin,
    required this.hanzi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lecture_id'] = Variable<int>(lectureId);
    map['german'] = Variable<String>(german);
    map['pinyin'] = Variable<String>(pinyin);
    map['hanzi'] = Variable<String>(hanzi);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      lectureId: Value(lectureId),
      german: Value(german),
      pinyin: Value(pinyin),
      hanzi: Value(hanzi),
    );
  }

  factory VocabCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VocabCard(
      id: serializer.fromJson<int>(json['id']),
      lectureId: serializer.fromJson<int>(json['lectureId']),
      german: serializer.fromJson<String>(json['german']),
      pinyin: serializer.fromJson<String>(json['pinyin']),
      hanzi: serializer.fromJson<String>(json['hanzi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lectureId': serializer.toJson<int>(lectureId),
      'german': serializer.toJson<String>(german),
      'pinyin': serializer.toJson<String>(pinyin),
      'hanzi': serializer.toJson<String>(hanzi),
    };
  }

  VocabCard copyWith({
    int? id,
    int? lectureId,
    String? german,
    String? pinyin,
    String? hanzi,
  }) => VocabCard(
    id: id ?? this.id,
    lectureId: lectureId ?? this.lectureId,
    german: german ?? this.german,
    pinyin: pinyin ?? this.pinyin,
    hanzi: hanzi ?? this.hanzi,
  );
  VocabCard copyWithCompanion(CardsCompanion data) {
    return VocabCard(
      id: data.id.present ? data.id.value : this.id,
      lectureId: data.lectureId.present ? data.lectureId.value : this.lectureId,
      german: data.german.present ? data.german.value : this.german,
      pinyin: data.pinyin.present ? data.pinyin.value : this.pinyin,
      hanzi: data.hanzi.present ? data.hanzi.value : this.hanzi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VocabCard(')
          ..write('id: $id, ')
          ..write('lectureId: $lectureId, ')
          ..write('german: $german, ')
          ..write('pinyin: $pinyin, ')
          ..write('hanzi: $hanzi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lectureId, german, pinyin, hanzi);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VocabCard &&
          other.id == this.id &&
          other.lectureId == this.lectureId &&
          other.german == this.german &&
          other.pinyin == this.pinyin &&
          other.hanzi == this.hanzi);
}

class CardsCompanion extends UpdateCompanion<VocabCard> {
  final Value<int> id;
  final Value<int> lectureId;
  final Value<String> german;
  final Value<String> pinyin;
  final Value<String> hanzi;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.lectureId = const Value.absent(),
    this.german = const Value.absent(),
    this.pinyin = const Value.absent(),
    this.hanzi = const Value.absent(),
  });
  CardsCompanion.insert({
    this.id = const Value.absent(),
    required int lectureId,
    required String german,
    required String pinyin,
    required String hanzi,
  }) : lectureId = Value(lectureId),
       german = Value(german),
       pinyin = Value(pinyin),
       hanzi = Value(hanzi);
  static Insertable<VocabCard> custom({
    Expression<int>? id,
    Expression<int>? lectureId,
    Expression<String>? german,
    Expression<String>? pinyin,
    Expression<String>? hanzi,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lectureId != null) 'lecture_id': lectureId,
      if (german != null) 'german': german,
      if (pinyin != null) 'pinyin': pinyin,
      if (hanzi != null) 'hanzi': hanzi,
    });
  }

  CardsCompanion copyWith({
    Value<int>? id,
    Value<int>? lectureId,
    Value<String>? german,
    Value<String>? pinyin,
    Value<String>? hanzi,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      lectureId: lectureId ?? this.lectureId,
      german: german ?? this.german,
      pinyin: pinyin ?? this.pinyin,
      hanzi: hanzi ?? this.hanzi,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lectureId.present) {
      map['lecture_id'] = Variable<int>(lectureId.value);
    }
    if (german.present) {
      map['german'] = Variable<String>(german.value);
    }
    if (pinyin.present) {
      map['pinyin'] = Variable<String>(pinyin.value);
    }
    if (hanzi.present) {
      map['hanzi'] = Variable<String>(hanzi.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('lectureId: $lectureId, ')
          ..write('german: $german, ')
          ..write('pinyin: $pinyin, ')
          ..write('hanzi: $hanzi')
          ..write(')'))
        .toString();
  }
}

class $CardStatsTable extends CardStats
    with TableInfo<$CardStatsTable, CardStat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Lang, String> fromLang =
      GeneratedColumn<String>(
        'from_lang',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Lang>($CardStatsTable.$converterfromLang);
  @override
  late final GeneratedColumnWithTypeConverter<Lang, String> toLang =
      GeneratedColumn<String>(
        'to_lang',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Lang>($CardStatsTable.$convertertoLang);
  static const VerificationMeta _positiveMeta = const VerificationMeta(
    'positive',
  );
  @override
  late final GeneratedColumn<int> positive = GeneratedColumn<int>(
    'positive',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _negativeMeta = const VerificationMeta(
    'negative',
  );
  @override
  late final GeneratedColumn<int> negative = GeneratedColumn<int>(
    'negative',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    cardId,
    fromLang,
    toLang,
    positive,
    negative,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardStat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('positive')) {
      context.handle(
        _positiveMeta,
        positive.isAcceptableOrUnknown(data['positive']!, _positiveMeta),
      );
    }
    if (data.containsKey('negative')) {
      context.handle(
        _negativeMeta,
        negative.isAcceptableOrUnknown(data['negative']!, _negativeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId, fromLang, toLang};
  @override
  CardStat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardStat(
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      fromLang: $CardStatsTable.$converterfromLang.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}from_lang'],
        )!,
      ),
      toLang: $CardStatsTable.$convertertoLang.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}to_lang'],
        )!,
      ),
      positive: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}positive'],
      )!,
      negative: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}negative'],
      )!,
    );
  }

  @override
  $CardStatsTable createAlias(String alias) {
    return $CardStatsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Lang, String, String> $converterfromLang =
      const EnumNameConverter<Lang>(Lang.values);
  static JsonTypeConverter2<Lang, String, String> $convertertoLang =
      const EnumNameConverter<Lang>(Lang.values);
}

class CardStat extends DataClass implements Insertable<CardStat> {
  final int cardId;
  final Lang fromLang;
  final Lang toLang;
  final int positive;
  final int negative;
  const CardStat({
    required this.cardId,
    required this.fromLang,
    required this.toLang,
    required this.positive,
    required this.negative,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<int>(cardId);
    {
      map['from_lang'] = Variable<String>(
        $CardStatsTable.$converterfromLang.toSql(fromLang),
      );
    }
    {
      map['to_lang'] = Variable<String>(
        $CardStatsTable.$convertertoLang.toSql(toLang),
      );
    }
    map['positive'] = Variable<int>(positive);
    map['negative'] = Variable<int>(negative);
    return map;
  }

  CardStatsCompanion toCompanion(bool nullToAbsent) {
    return CardStatsCompanion(
      cardId: Value(cardId),
      fromLang: Value(fromLang),
      toLang: Value(toLang),
      positive: Value(positive),
      negative: Value(negative),
    );
  }

  factory CardStat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardStat(
      cardId: serializer.fromJson<int>(json['cardId']),
      fromLang: $CardStatsTable.$converterfromLang.fromJson(
        serializer.fromJson<String>(json['fromLang']),
      ),
      toLang: $CardStatsTable.$convertertoLang.fromJson(
        serializer.fromJson<String>(json['toLang']),
      ),
      positive: serializer.fromJson<int>(json['positive']),
      negative: serializer.fromJson<int>(json['negative']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<int>(cardId),
      'fromLang': serializer.toJson<String>(
        $CardStatsTable.$converterfromLang.toJson(fromLang),
      ),
      'toLang': serializer.toJson<String>(
        $CardStatsTable.$convertertoLang.toJson(toLang),
      ),
      'positive': serializer.toJson<int>(positive),
      'negative': serializer.toJson<int>(negative),
    };
  }

  CardStat copyWith({
    int? cardId,
    Lang? fromLang,
    Lang? toLang,
    int? positive,
    int? negative,
  }) => CardStat(
    cardId: cardId ?? this.cardId,
    fromLang: fromLang ?? this.fromLang,
    toLang: toLang ?? this.toLang,
    positive: positive ?? this.positive,
    negative: negative ?? this.negative,
  );
  CardStat copyWithCompanion(CardStatsCompanion data) {
    return CardStat(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      fromLang: data.fromLang.present ? data.fromLang.value : this.fromLang,
      toLang: data.toLang.present ? data.toLang.value : this.toLang,
      positive: data.positive.present ? data.positive.value : this.positive,
      negative: data.negative.present ? data.negative.value : this.negative,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardStat(')
          ..write('cardId: $cardId, ')
          ..write('fromLang: $fromLang, ')
          ..write('toLang: $toLang, ')
          ..write('positive: $positive, ')
          ..write('negative: $negative')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cardId, fromLang, toLang, positive, negative);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardStat &&
          other.cardId == this.cardId &&
          other.fromLang == this.fromLang &&
          other.toLang == this.toLang &&
          other.positive == this.positive &&
          other.negative == this.negative);
}

class CardStatsCompanion extends UpdateCompanion<CardStat> {
  final Value<int> cardId;
  final Value<Lang> fromLang;
  final Value<Lang> toLang;
  final Value<int> positive;
  final Value<int> negative;
  final Value<int> rowid;
  const CardStatsCompanion({
    this.cardId = const Value.absent(),
    this.fromLang = const Value.absent(),
    this.toLang = const Value.absent(),
    this.positive = const Value.absent(),
    this.negative = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardStatsCompanion.insert({
    required int cardId,
    required Lang fromLang,
    required Lang toLang,
    this.positive = const Value.absent(),
    this.negative = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cardId = Value(cardId),
       fromLang = Value(fromLang),
       toLang = Value(toLang);
  static Insertable<CardStat> custom({
    Expression<int>? cardId,
    Expression<String>? fromLang,
    Expression<String>? toLang,
    Expression<int>? positive,
    Expression<int>? negative,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (fromLang != null) 'from_lang': fromLang,
      if (toLang != null) 'to_lang': toLang,
      if (positive != null) 'positive': positive,
      if (negative != null) 'negative': negative,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardStatsCompanion copyWith({
    Value<int>? cardId,
    Value<Lang>? fromLang,
    Value<Lang>? toLang,
    Value<int>? positive,
    Value<int>? negative,
    Value<int>? rowid,
  }) {
    return CardStatsCompanion(
      cardId: cardId ?? this.cardId,
      fromLang: fromLang ?? this.fromLang,
      toLang: toLang ?? this.toLang,
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (fromLang.present) {
      map['from_lang'] = Variable<String>(
        $CardStatsTable.$converterfromLang.toSql(fromLang.value),
      );
    }
    if (toLang.present) {
      map['to_lang'] = Variable<String>(
        $CardStatsTable.$convertertoLang.toSql(toLang.value),
      );
    }
    if (positive.present) {
      map['positive'] = Variable<int>(positive.value);
    }
    if (negative.present) {
      map['negative'] = Variable<int>(negative.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardStatsCompanion(')
          ..write('cardId: $cardId, ')
          ..write('fromLang: $fromLang, ')
          ..write('toLang: $toLang, ')
          ..write('positive: $positive, ')
          ..write('negative: $negative, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _memoryThresholdMeta = const VerificationMeta(
    'memoryThreshold',
  );
  @override
  late final GeneratedColumn<int> memoryThreshold = GeneratedColumn<int>(
    'memory_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minAnswersMeta = const VerificationMeta(
    'minAnswers',
  );
  @override
  late final GeneratedColumn<int> minAnswers = GeneratedColumn<int>(
    'min_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  @override
  List<GeneratedColumn> get $columns => [id, memoryThreshold, minAnswers];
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
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('memory_threshold')) {
      context.handle(
        _memoryThresholdMeta,
        memoryThreshold.isAcceptableOrUnknown(
          data['memory_threshold']!,
          _memoryThresholdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_memoryThresholdMeta);
    }
    if (data.containsKey('min_answers')) {
      context.handle(
        _minAnswersMeta,
        minAnswers.isAcceptableOrUnknown(data['min_answers']!, _minAnswersMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      memoryThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}memory_threshold'],
      )!,
      minAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_answers'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final int id;
  final int memoryThreshold;
  final int minAnswers;
  const Setting({
    required this.id,
    required this.memoryThreshold,
    required this.minAnswers,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['memory_threshold'] = Variable<int>(memoryThreshold);
    map['min_answers'] = Variable<int>(minAnswers);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      memoryThreshold: Value(memoryThreshold),
      minAnswers: Value(minAnswers),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      id: serializer.fromJson<int>(json['id']),
      memoryThreshold: serializer.fromJson<int>(json['memoryThreshold']),
      minAnswers: serializer.fromJson<int>(json['minAnswers']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memoryThreshold': serializer.toJson<int>(memoryThreshold),
      'minAnswers': serializer.toJson<int>(minAnswers),
    };
  }

  Setting copyWith({int? id, int? memoryThreshold, int? minAnswers}) => Setting(
    id: id ?? this.id,
    memoryThreshold: memoryThreshold ?? this.memoryThreshold,
    minAnswers: minAnswers ?? this.minAnswers,
  );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      id: data.id.present ? data.id.value : this.id,
      memoryThreshold: data.memoryThreshold.present
          ? data.memoryThreshold.value
          : this.memoryThreshold,
      minAnswers: data.minAnswers.present
          ? data.minAnswers.value
          : this.minAnswers,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('id: $id, ')
          ..write('memoryThreshold: $memoryThreshold, ')
          ..write('minAnswers: $minAnswers')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, memoryThreshold, minAnswers);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.id == this.id &&
          other.memoryThreshold == this.memoryThreshold &&
          other.minAnswers == this.minAnswers);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<int> id;
  final Value<int> memoryThreshold;
  final Value<int> minAnswers;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.memoryThreshold = const Value.absent(),
    this.minAnswers = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    required int memoryThreshold,
    this.minAnswers = const Value.absent(),
  }) : memoryThreshold = Value(memoryThreshold);
  static Insertable<Setting> custom({
    Expression<int>? id,
    Expression<int>? memoryThreshold,
    Expression<int>? minAnswers,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memoryThreshold != null) 'memory_threshold': memoryThreshold,
      if (minAnswers != null) 'min_answers': minAnswers,
    });
  }

  SettingsCompanion copyWith({
    Value<int>? id,
    Value<int>? memoryThreshold,
    Value<int>? minAnswers,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      memoryThreshold: memoryThreshold ?? this.memoryThreshold,
      minAnswers: minAnswers ?? this.minAnswers,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memoryThreshold.present) {
      map['memory_threshold'] = Variable<int>(memoryThreshold.value);
    }
    if (minAnswers.present) {
      map['min_answers'] = Variable<int>(minAnswers.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('memoryThreshold: $memoryThreshold, ')
          ..write('minAnswers: $minAnswers')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $LecturesTable lectures = $LecturesTable(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $CardStatsTable cardStats = $CardStatsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    lectures,
    cards,
    cardStats,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lectures',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cards', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('card_stats', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$LecturesTableCreateCompanionBuilder = LecturesCompanion Function({
  Value<int> id,
  required String name,
});
typedef $$LecturesTableUpdateCompanionBuilder = LecturesCompanion Function({
  Value<int> id,
  Value<String> name,
});

final class $$LecturesTableReferences
    extends BaseReferences<_$AppDb, $LecturesTable, Lecture> {
  $$LecturesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CardsTable, List<VocabCard>> _cardsRefsTable(
    _$AppDb db,
  ) => MultiTypedResultKey.fromTable(
    db.cards,
    aliasName: 'lectures__id__cards__lecture_id',
  );

  $$CardsTableProcessedTableManager get cardsRefs {
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.lectureId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LecturesTableFilterComposer extends Composer<_$AppDb, $LecturesTable> {
  $$LecturesTableFilterComposer({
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

  Expression<bool> cardsRefs(
    Expression<bool> Function($$CardsTableFilterComposer f) f,
  ) {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.lectureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LecturesTableOrderingComposer
    extends Composer<_$AppDb, $LecturesTable> {
  $$LecturesTableOrderingComposer({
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
}

class $$LecturesTableAnnotationComposer
    extends Composer<_$AppDb, $LecturesTable> {
  $$LecturesTableAnnotationComposer({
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

  Expression<T> cardsRefs<T extends Object>(
    Expression<T> Function($$CardsTableAnnotationComposer a) f,
  ) {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.lectureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LecturesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $LecturesTable,
          Lecture,
          $$LecturesTableFilterComposer,
          $$LecturesTableOrderingComposer,
          $$LecturesTableAnnotationComposer,
          $$LecturesTableCreateCompanionBuilder,
          $$LecturesTableUpdateCompanionBuilder,
          (Lecture, $$LecturesTableReferences),
          Lecture,
          PrefetchHooks Function({bool cardsRefs})
        > {
  $$LecturesTableTableManager(_$AppDb db, $LecturesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LecturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LecturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LecturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => LecturesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => LecturesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LecturesTable, Lecture>(table),
                  $$LecturesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cardsRefs) db.cards],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cardsRefs)
                    await $_getPrefetchedDataByColumns<
                      Lecture,
                      $LecturesTable,
                      VocabCard,
                      $CardsTable
                    >(
                      currentTable: table,
                      referencedTable: $$LecturesTableReferences
                          ._cardsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LecturesTableReferences(db, table, p0).cardsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'lecture_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LecturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $LecturesTable,
      Lecture,
      $$LecturesTableFilterComposer,
      $$LecturesTableOrderingComposer,
      $$LecturesTableAnnotationComposer,
      $$LecturesTableCreateCompanionBuilder,
      $$LecturesTableUpdateCompanionBuilder,
      (Lecture, $$LecturesTableReferences),
      Lecture,
      PrefetchHooks Function({bool cardsRefs})
    >;
typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  required int lectureId,
  required String german,
  required String pinyin,
  required String hanzi,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  Value<int> lectureId,
  Value<String> german,
  Value<String> pinyin,
  Value<String> hanzi,
});

final class $$CardsTableReferences
    extends BaseReferences<_$AppDb, $CardsTable, VocabCard> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LecturesTable _lectureIdTable(_$AppDb db) =>
      db.lectures.createAlias('cards__lecture_id__lectures__id');

  $$LecturesTableProcessedTableManager get lectureId {
    final $_column = $_itemColumn<int>('lecture_id')!;

    final manager = $$LecturesTableTableManager(
      $_db,
      $_db.lectures,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lectureIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CardStatsTable, List<CardStat>>
  _cardStatsRefsTable(_$AppDb db) => MultiTypedResultKey.fromTable(
    db.cardStats,
    aliasName: 'cards__id__card_stats__card_id',
  );

  $$CardStatsTableProcessedTableManager get cardStatsRefs {
    final manager = $$CardStatsTableTableManager(
      $_db,
      $_db.cardStats,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardStatsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CardsTableFilterComposer extends Composer<_$AppDb, $CardsTable> {
  $$CardsTableFilterComposer({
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

  ColumnFilters<String> get german => $composableBuilder(
    column: $table.german,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinyin => $composableBuilder(
    column: $table.pinyin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hanzi => $composableBuilder(
    column: $table.hanzi,
    builder: (column) => ColumnFilters(column),
  );

  $$LecturesTableFilterComposer get lectureId {
    final $$LecturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lectureId,
      referencedTable: $db.lectures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LecturesTableFilterComposer(
            $db: $db,
            $table: $db.lectures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> cardStatsRefs(
    Expression<bool> Function($$CardStatsTableFilterComposer f) f,
  ) {
    final $$CardStatsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardStats,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardStatsTableFilterComposer(
            $db: $db,
            $table: $db.cardStats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableOrderingComposer extends Composer<_$AppDb, $CardsTable> {
  $$CardsTableOrderingComposer({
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

  ColumnOrderings<String> get german => $composableBuilder(
    column: $table.german,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinyin => $composableBuilder(
    column: $table.pinyin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hanzi => $composableBuilder(
    column: $table.hanzi,
    builder: (column) => ColumnOrderings(column),
  );

  $$LecturesTableOrderingComposer get lectureId {
    final $$LecturesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lectureId,
      referencedTable: $db.lectures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LecturesTableOrderingComposer(
            $db: $db,
            $table: $db.lectures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardsTableAnnotationComposer extends Composer<_$AppDb, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get german =>
      $composableBuilder(column: $table.german, builder: (column) => column);

  GeneratedColumn<String> get pinyin =>
      $composableBuilder(column: $table.pinyin, builder: (column) => column);

  GeneratedColumn<String> get hanzi =>
      $composableBuilder(column: $table.hanzi, builder: (column) => column);

  $$LecturesTableAnnotationComposer get lectureId {
    final $$LecturesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lectureId,
      referencedTable: $db.lectures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LecturesTableAnnotationComposer(
            $db: $db,
            $table: $db.lectures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> cardStatsRefs<T extends Object>(
    Expression<T> Function($$CardStatsTableAnnotationComposer a) f,
  ) {
    final $$CardStatsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardStats,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardStatsTableAnnotationComposer(
            $db: $db,
            $table: $db.cardStats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CardsTable,
          VocabCard,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (VocabCard, $$CardsTableReferences),
          VocabCard,
          PrefetchHooks Function({bool lectureId, bool cardStatsRefs})
        > {
  $$CardsTableTableManager(_$AppDb db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lectureId = const Value.absent(),
                Value<String> german = const Value.absent(),
                Value<String> pinyin = const Value.absent(),
                Value<String> hanzi = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                lectureId: lectureId,
                german: german,
                pinyin: pinyin,
                hanzi: hanzi,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int lectureId,
                required String german,
                required String pinyin,
                required String hanzi,
              }) => CardsCompanion.insert(
                id: id,
                lectureId: lectureId,
                german: german,
                pinyin: pinyin,
                hanzi: hanzi,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, VocabCard>(table),
                  $$CardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lectureId = false, cardStatsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cardStatsRefs) db.cardStats],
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
                    if (lectureId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lectureId,
                        referencedTable: $$CardsTableReferences._lectureIdTable(
                          db,
                        ),
                        referencedColumn: $$CardsTableReferences
                            ._lectureIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cardStatsRefs)
                    await $_getPrefetchedDataByColumns<
                      VocabCard,
                      $CardsTable,
                      CardStat,
                      $CardStatsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CardsTableReferences
                          ._cardStatsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CardsTableReferences(db, table, p0).cardStatsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'card_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CardsTable,
      VocabCard,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (VocabCard, $$CardsTableReferences),
      VocabCard,
      PrefetchHooks Function({bool lectureId, bool cardStatsRefs})
    >;
typedef $$CardStatsTableCreateCompanionBuilder = CardStatsCompanion Function({
  required int cardId,
  required Lang fromLang,
  required Lang toLang,
  Value<int> positive,
  Value<int> negative,
  Value<int> rowid,
});
typedef $$CardStatsTableUpdateCompanionBuilder = CardStatsCompanion Function({
  Value<int> cardId,
  Value<Lang> fromLang,
  Value<Lang> toLang,
  Value<int> positive,
  Value<int> negative,
  Value<int> rowid,
});

final class $$CardStatsTableReferences
    extends BaseReferences<_$AppDb, $CardStatsTable, CardStat> {
  $$CardStatsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CardsTable _cardIdTable(_$AppDb db) =>
      db.cards.createAlias('card_stats__card_id__cards__id');

  $$CardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CardStatsTableFilterComposer
    extends Composer<_$AppDb, $CardStatsTable> {
  $$CardStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Lang, Lang, String> get fromLang =>
      $composableBuilder(
        column: $table.fromLang,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Lang, Lang, String> get toLang =>
      $composableBuilder(
        column: $table.toLang,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get positive => $composableBuilder(
    column: $table.positive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get negative => $composableBuilder(
    column: $table.negative,
    builder: (column) => ColumnFilters(column),
  );

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardStatsTableOrderingComposer
    extends Composer<_$AppDb, $CardStatsTable> {
  $$CardStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fromLang => $composableBuilder(
    column: $table.fromLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toLang => $composableBuilder(
    column: $table.toLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positive => $composableBuilder(
    column: $table.positive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get negative => $composableBuilder(
    column: $table.negative,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardStatsTableAnnotationComposer
    extends Composer<_$AppDb, $CardStatsTable> {
  $$CardStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Lang, String> get fromLang =>
      $composableBuilder(column: $table.fromLang, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Lang, String> get toLang =>
      $composableBuilder(column: $table.toLang, builder: (column) => column);

  GeneratedColumn<int> get positive =>
      $composableBuilder(column: $table.positive, builder: (column) => column);

  GeneratedColumn<int> get negative =>
      $composableBuilder(column: $table.negative, builder: (column) => column);

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardStatsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CardStatsTable,
          CardStat,
          $$CardStatsTableFilterComposer,
          $$CardStatsTableOrderingComposer,
          $$CardStatsTableAnnotationComposer,
          $$CardStatsTableCreateCompanionBuilder,
          $$CardStatsTableUpdateCompanionBuilder,
          (CardStat, $$CardStatsTableReferences),
          CardStat,
          PrefetchHooks Function({bool cardId})
        > {
  $$CardStatsTableTableManager(_$AppDb db, $CardStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> cardId = const Value.absent(),
                Value<Lang> fromLang = const Value.absent(),
                Value<Lang> toLang = const Value.absent(),
                Value<int> positive = const Value.absent(),
                Value<int> negative = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardStatsCompanion(
                cardId: cardId,
                fromLang: fromLang,
                toLang: toLang,
                positive: positive,
                negative: negative,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int cardId,
                required Lang fromLang,
                required Lang toLang,
                Value<int> positive = const Value.absent(),
                Value<int> negative = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardStatsCompanion.insert(
                cardId: cardId,
                fromLang: fromLang,
                toLang: toLang,
                positive: positive,
                negative: negative,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardStatsTable, CardStat>(table),
                  $$CardStatsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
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
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$CardStatsTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$CardStatsTableReferences
                            ._cardIdTable(db)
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

typedef $$CardStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CardStatsTable,
      CardStat,
      $$CardStatsTableFilterComposer,
      $$CardStatsTableOrderingComposer,
      $$CardStatsTableAnnotationComposer,
      $$CardStatsTableCreateCompanionBuilder,
      $$CardStatsTableUpdateCompanionBuilder,
      (CardStat, $$CardStatsTableReferences),
      CardStat,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  required int memoryThreshold,
  Value<int> minAnswers,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  Value<int> memoryThreshold,
  Value<int> minAnswers,
});

class $$SettingsTableFilterComposer extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

  ColumnFilters<int> get memoryThreshold => $composableBuilder(
    column: $table.memoryThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minAnswers => $composableBuilder(
    column: $table.minAnswers,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

  ColumnOrderings<int> get memoryThreshold => $composableBuilder(
    column: $table.memoryThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minAnswers => $composableBuilder(
    column: $table.minAnswers,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get memoryThreshold => $composableBuilder(
    column: $table.memoryThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minAnswers => $composableBuilder(
    column: $table.minAnswers,
    builder: (column) => column,
  );
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDb, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDb db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> memoryThreshold = const Value.absent(),
                Value<int> minAnswers = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                memoryThreshold: memoryThreshold,
                minAnswers: minAnswers,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int memoryThreshold,
                Value<int> minAnswers = const Value.absent(),
              }) => SettingsCompanion.insert(
                id: id,
                memoryThreshold: memoryThreshold,
                minAnswers: minAnswers,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDb, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDb, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$LecturesTableTableManager get lectures =>
      $$LecturesTableTableManager(_db, _db.lectures);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$CardStatsTableTableManager get cardStats =>
      $$CardStatsTableTableManager(_db, _db.cardStats);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
