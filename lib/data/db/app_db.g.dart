// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_db.dart';

// ignore_for_file: type=lint
class $PersonasTable extends Personas with TableInfo<$PersonasTable, Persona> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Sofey'));
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
      'avatar', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('studio_portrait'));
  static const VerificationMeta _warmthMeta = const VerificationMeta('warmth');
  @override
  late final GeneratedColumn<int> warmth = GeneratedColumn<int>(
      'warmth', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(65));
  static const VerificationMeta _humorMeta = const VerificationMeta('humor');
  @override
  late final GeneratedColumn<int> humor = GeneratedColumn<int>(
      'humor', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(50));
  static const VerificationMeta _talkativenessMeta =
      const VerificationMeta('talkativeness');
  @override
  late final GeneratedColumn<int> talkativeness = GeneratedColumn<int>(
      'talkativeness', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(55));
  static const VerificationMeta _paceMeta = const VerificationMeta('pace');
  @override
  late final GeneratedColumn<int> pace = GeneratedColumn<int>(
      'pace', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(50));
  static const VerificationMeta _dialectMixMeta =
      const VerificationMeta('dialectMix');
  @override
  late final GeneratedColumn<int> dialectMix = GeneratedColumn<int>(
      'dialect_mix', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(90));
  static const VerificationMeta _voiceIdMeta =
      const VerificationMeta('voiceId');
  @override
  late final GeneratedColumn<String> voiceId = GeneratedColumn<String>(
      'voice_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('ar-EG-sulafat'));
  static const VerificationMeta _systemMeta = const VerificationMeta('system');
  @override
  late final GeneratedColumn<String> system = GeneratedColumn<String>(
      'system', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        avatar,
        warmth,
        humor,
        talkativeness,
        pace,
        dialectMix,
        voiceId,
        system
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personas';
  @override
  VerificationContext validateIntegrity(Insertable<Persona> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('avatar')) {
      context.handle(_avatarMeta,
          avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta));
    }
    if (data.containsKey('warmth')) {
      context.handle(_warmthMeta,
          warmth.isAcceptableOrUnknown(data['warmth']!, _warmthMeta));
    }
    if (data.containsKey('humor')) {
      context.handle(
          _humorMeta, humor.isAcceptableOrUnknown(data['humor']!, _humorMeta));
    }
    if (data.containsKey('talkativeness')) {
      context.handle(
          _talkativenessMeta,
          talkativeness.isAcceptableOrUnknown(
              data['talkativeness']!, _talkativenessMeta));
    }
    if (data.containsKey('pace')) {
      context.handle(
          _paceMeta, pace.isAcceptableOrUnknown(data['pace']!, _paceMeta));
    }
    if (data.containsKey('dialect_mix')) {
      context.handle(
          _dialectMixMeta,
          dialectMix.isAcceptableOrUnknown(
              data['dialect_mix']!, _dialectMixMeta));
    }
    if (data.containsKey('voice_id')) {
      context.handle(_voiceIdMeta,
          voiceId.isAcceptableOrUnknown(data['voice_id']!, _voiceIdMeta));
    }
    if (data.containsKey('system')) {
      context.handle(_systemMeta,
          system.isAcceptableOrUnknown(data['system']!, _systemMeta));
    } else if (isInserting) {
      context.missing(_systemMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Persona map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Persona(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      avatar: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}avatar'])!,
      warmth: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}warmth'])!,
      humor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}humor'])!,
      talkativeness: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}talkativeness'])!,
      pace: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}pace'])!,
      dialectMix: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}dialect_mix'])!,
      voiceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}voice_id'])!,
      system: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}system'])!,
    );
  }

  @override
  $PersonasTable createAlias(String alias) {
    return $PersonasTable(attachedDatabase, alias);
  }
}

class Persona extends DataClass implements Insertable<Persona> {
  final int id;
  final String name;
  final String avatar;
  final int warmth;
  final int humor;
  final int talkativeness;
  final int pace;
  final int dialectMix;
  final String voiceId;
  final String system;
  const Persona(
      {required this.id,
      required this.name,
      required this.avatar,
      required this.warmth,
      required this.humor,
      required this.talkativeness,
      required this.pace,
      required this.dialectMix,
      required this.voiceId,
      required this.system});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['avatar'] = Variable<String>(avatar);
    map['warmth'] = Variable<int>(warmth);
    map['humor'] = Variable<int>(humor);
    map['talkativeness'] = Variable<int>(talkativeness);
    map['pace'] = Variable<int>(pace);
    map['dialect_mix'] = Variable<int>(dialectMix);
    map['voice_id'] = Variable<String>(voiceId);
    map['system'] = Variable<String>(system);
    return map;
  }

  PersonasCompanion toCompanion(bool nullToAbsent) {
    return PersonasCompanion(
      id: Value(id),
      name: Value(name),
      avatar: Value(avatar),
      warmth: Value(warmth),
      humor: Value(humor),
      talkativeness: Value(talkativeness),
      pace: Value(pace),
      dialectMix: Value(dialectMix),
      voiceId: Value(voiceId),
      system: Value(system),
    );
  }

  factory Persona.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Persona(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatar: serializer.fromJson<String>(json['avatar']),
      warmth: serializer.fromJson<int>(json['warmth']),
      humor: serializer.fromJson<int>(json['humor']),
      talkativeness: serializer.fromJson<int>(json['talkativeness']),
      pace: serializer.fromJson<int>(json['pace']),
      dialectMix: serializer.fromJson<int>(json['dialectMix']),
      voiceId: serializer.fromJson<String>(json['voiceId']),
      system: serializer.fromJson<String>(json['system']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'avatar': serializer.toJson<String>(avatar),
      'warmth': serializer.toJson<int>(warmth),
      'humor': serializer.toJson<int>(humor),
      'talkativeness': serializer.toJson<int>(talkativeness),
      'pace': serializer.toJson<int>(pace),
      'dialectMix': serializer.toJson<int>(dialectMix),
      'voiceId': serializer.toJson<String>(voiceId),
      'system': serializer.toJson<String>(system),
    };
  }

  Persona copyWith(
          {int? id,
          String? name,
          String? avatar,
          int? warmth,
          int? humor,
          int? talkativeness,
          int? pace,
          int? dialectMix,
          String? voiceId,
          String? system}) =>
      Persona(
        id: id ?? this.id,
        name: name ?? this.name,
        avatar: avatar ?? this.avatar,
        warmth: warmth ?? this.warmth,
        humor: humor ?? this.humor,
        talkativeness: talkativeness ?? this.talkativeness,
        pace: pace ?? this.pace,
        dialectMix: dialectMix ?? this.dialectMix,
        voiceId: voiceId ?? this.voiceId,
        system: system ?? this.system,
      );
  Persona copyWithCompanion(PersonasCompanion data) {
    return Persona(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      warmth: data.warmth.present ? data.warmth.value : this.warmth,
      humor: data.humor.present ? data.humor.value : this.humor,
      talkativeness: data.talkativeness.present
          ? data.talkativeness.value
          : this.talkativeness,
      pace: data.pace.present ? data.pace.value : this.pace,
      dialectMix:
          data.dialectMix.present ? data.dialectMix.value : this.dialectMix,
      voiceId: data.voiceId.present ? data.voiceId.value : this.voiceId,
      system: data.system.present ? data.system.value : this.system,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Persona(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('warmth: $warmth, ')
          ..write('humor: $humor, ')
          ..write('talkativeness: $talkativeness, ')
          ..write('pace: $pace, ')
          ..write('dialectMix: $dialectMix, ')
          ..write('voiceId: $voiceId, ')
          ..write('system: $system')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, avatar, warmth, humor,
      talkativeness, pace, dialectMix, voiceId, system);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Persona &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatar == this.avatar &&
          other.warmth == this.warmth &&
          other.humor == this.humor &&
          other.talkativeness == this.talkativeness &&
          other.pace == this.pace &&
          other.dialectMix == this.dialectMix &&
          other.voiceId == this.voiceId &&
          other.system == this.system);
}

class PersonasCompanion extends UpdateCompanion<Persona> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> avatar;
  final Value<int> warmth;
  final Value<int> humor;
  final Value<int> talkativeness;
  final Value<int> pace;
  final Value<int> dialectMix;
  final Value<String> voiceId;
  final Value<String> system;
  const PersonasCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatar = const Value.absent(),
    this.warmth = const Value.absent(),
    this.humor = const Value.absent(),
    this.talkativeness = const Value.absent(),
    this.pace = const Value.absent(),
    this.dialectMix = const Value.absent(),
    this.voiceId = const Value.absent(),
    this.system = const Value.absent(),
  });
  PersonasCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatar = const Value.absent(),
    this.warmth = const Value.absent(),
    this.humor = const Value.absent(),
    this.talkativeness = const Value.absent(),
    this.pace = const Value.absent(),
    this.dialectMix = const Value.absent(),
    this.voiceId = const Value.absent(),
    required String system,
  }) : system = Value(system);
  static Insertable<Persona> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? avatar,
    Expression<int>? warmth,
    Expression<int>? humor,
    Expression<int>? talkativeness,
    Expression<int>? pace,
    Expression<int>? dialectMix,
    Expression<String>? voiceId,
    Expression<String>? system,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatar != null) 'avatar': avatar,
      if (warmth != null) 'warmth': warmth,
      if (humor != null) 'humor': humor,
      if (talkativeness != null) 'talkativeness': talkativeness,
      if (pace != null) 'pace': pace,
      if (dialectMix != null) 'dialect_mix': dialectMix,
      if (voiceId != null) 'voice_id': voiceId,
      if (system != null) 'system': system,
    });
  }

  PersonasCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? avatar,
      Value<int>? warmth,
      Value<int>? humor,
      Value<int>? talkativeness,
      Value<int>? pace,
      Value<int>? dialectMix,
      Value<String>? voiceId,
      Value<String>? system}) {
    return PersonasCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      warmth: warmth ?? this.warmth,
      humor: humor ?? this.humor,
      talkativeness: talkativeness ?? this.talkativeness,
      pace: pace ?? this.pace,
      dialectMix: dialectMix ?? this.dialectMix,
      voiceId: voiceId ?? this.voiceId,
      system: system ?? this.system,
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
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (warmth.present) {
      map['warmth'] = Variable<int>(warmth.value);
    }
    if (humor.present) {
      map['humor'] = Variable<int>(humor.value);
    }
    if (talkativeness.present) {
      map['talkativeness'] = Variable<int>(talkativeness.value);
    }
    if (pace.present) {
      map['pace'] = Variable<int>(pace.value);
    }
    if (dialectMix.present) {
      map['dialect_mix'] = Variable<int>(dialectMix.value);
    }
    if (voiceId.present) {
      map['voice_id'] = Variable<String>(voiceId.value);
    }
    if (system.present) {
      map['system'] = Variable<String>(system.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonasCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('warmth: $warmth, ')
          ..write('humor: $humor, ')
          ..write('talkativeness: $talkativeness, ')
          ..write('pace: $pace, ')
          ..write('dialectMix: $dialectMix, ')
          ..write('voiceId: $voiceId, ')
          ..write('system: $system')
          ..write(')'))
        .toString();
  }
}

class $TurnsTable extends Turns with TableInfo<$TurnsTable, Turn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TurnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
      'at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<Speaker, String> speaker =
      GeneratedColumn<String>('speaker', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Speaker>($TurnsTable.$converterspeaker);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _glossEnMeta =
      const VerificationMeta('glossEn');
  @override
  late final GeneratedColumn<String> glossEn = GeneratedColumn<String>(
      'gloss_en', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _langMeta = const VerificationMeta('lang');
  @override
  late final GeneratedColumn<String> lang = GeneratedColumn<String>(
      'lang', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('ar-EG'));
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
      'pinned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("pinned" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, at, speaker, content, glossEn, lang, pinned];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'turns';
  @override
  VerificationContext validateIntegrity(Insertable<Turn> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('gloss_en')) {
      context.handle(_glossEnMeta,
          glossEn.isAcceptableOrUnknown(data['gloss_en']!, _glossEnMeta));
    }
    if (data.containsKey('lang')) {
      context.handle(
          _langMeta, lang.isAcceptableOrUnknown(data['lang']!, _langMeta));
    }
    if (data.containsKey('pinned')) {
      context.handle(_pinnedMeta,
          pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Turn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Turn(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      at: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}at'])!,
      speaker: $TurnsTable.$converterspeaker.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}speaker'])!),
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      glossEn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gloss_en']),
      lang: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lang'])!,
      pinned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}pinned'])!,
    );
  }

  @override
  $TurnsTable createAlias(String alias) {
    return $TurnsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Speaker, String, String> $converterspeaker =
      const EnumNameConverter<Speaker>(Speaker.values);
}

class Turn extends DataClass implements Insertable<Turn> {
  final int id;
  final DateTime at;
  final Speaker speaker;
  final String content;
  final String? glossEn;
  final String lang;
  final bool pinned;
  const Turn(
      {required this.id,
      required this.at,
      required this.speaker,
      required this.content,
      this.glossEn,
      required this.lang,
      required this.pinned});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    {
      map['speaker'] =
          Variable<String>($TurnsTable.$converterspeaker.toSql(speaker));
    }
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || glossEn != null) {
      map['gloss_en'] = Variable<String>(glossEn);
    }
    map['lang'] = Variable<String>(lang);
    map['pinned'] = Variable<bool>(pinned);
    return map;
  }

  TurnsCompanion toCompanion(bool nullToAbsent) {
    return TurnsCompanion(
      id: Value(id),
      at: Value(at),
      speaker: Value(speaker),
      content: Value(content),
      glossEn: glossEn == null && nullToAbsent
          ? const Value.absent()
          : Value(glossEn),
      lang: Value(lang),
      pinned: Value(pinned),
    );
  }

  factory Turn.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Turn(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      speaker: $TurnsTable.$converterspeaker
          .fromJson(serializer.fromJson<String>(json['speaker'])),
      content: serializer.fromJson<String>(json['content']),
      glossEn: serializer.fromJson<String?>(json['glossEn']),
      lang: serializer.fromJson<String>(json['lang']),
      pinned: serializer.fromJson<bool>(json['pinned']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'speaker': serializer
          .toJson<String>($TurnsTable.$converterspeaker.toJson(speaker)),
      'content': serializer.toJson<String>(content),
      'glossEn': serializer.toJson<String?>(glossEn),
      'lang': serializer.toJson<String>(lang),
      'pinned': serializer.toJson<bool>(pinned),
    };
  }

  Turn copyWith(
          {int? id,
          DateTime? at,
          Speaker? speaker,
          String? content,
          Value<String?> glossEn = const Value.absent(),
          String? lang,
          bool? pinned}) =>
      Turn(
        id: id ?? this.id,
        at: at ?? this.at,
        speaker: speaker ?? this.speaker,
        content: content ?? this.content,
        glossEn: glossEn.present ? glossEn.value : this.glossEn,
        lang: lang ?? this.lang,
        pinned: pinned ?? this.pinned,
      );
  Turn copyWithCompanion(TurnsCompanion data) {
    return Turn(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      speaker: data.speaker.present ? data.speaker.value : this.speaker,
      content: data.content.present ? data.content.value : this.content,
      glossEn: data.glossEn.present ? data.glossEn.value : this.glossEn,
      lang: data.lang.present ? data.lang.value : this.lang,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Turn(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('speaker: $speaker, ')
          ..write('content: $content, ')
          ..write('glossEn: $glossEn, ')
          ..write('lang: $lang, ')
          ..write('pinned: $pinned')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, speaker, content, glossEn, lang, pinned);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Turn &&
          other.id == this.id &&
          other.at == this.at &&
          other.speaker == this.speaker &&
          other.content == this.content &&
          other.glossEn == this.glossEn &&
          other.lang == this.lang &&
          other.pinned == this.pinned);
}

class TurnsCompanion extends UpdateCompanion<Turn> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<Speaker> speaker;
  final Value<String> content;
  final Value<String?> glossEn;
  final Value<String> lang;
  final Value<bool> pinned;
  const TurnsCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.speaker = const Value.absent(),
    this.content = const Value.absent(),
    this.glossEn = const Value.absent(),
    this.lang = const Value.absent(),
    this.pinned = const Value.absent(),
  });
  TurnsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required Speaker speaker,
    required String content,
    this.glossEn = const Value.absent(),
    this.lang = const Value.absent(),
    this.pinned = const Value.absent(),
  })  : at = Value(at),
        speaker = Value(speaker),
        content = Value(content);
  static Insertable<Turn> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? speaker,
    Expression<String>? content,
    Expression<String>? glossEn,
    Expression<String>? lang,
    Expression<bool>? pinned,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (speaker != null) 'speaker': speaker,
      if (content != null) 'content': content,
      if (glossEn != null) 'gloss_en': glossEn,
      if (lang != null) 'lang': lang,
      if (pinned != null) 'pinned': pinned,
    });
  }

  TurnsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? at,
      Value<Speaker>? speaker,
      Value<String>? content,
      Value<String?>? glossEn,
      Value<String>? lang,
      Value<bool>? pinned}) {
    return TurnsCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      speaker: speaker ?? this.speaker,
      content: content ?? this.content,
      glossEn: glossEn ?? this.glossEn,
      lang: lang ?? this.lang,
      pinned: pinned ?? this.pinned,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (speaker.present) {
      map['speaker'] =
          Variable<String>($TurnsTable.$converterspeaker.toSql(speaker.value));
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (glossEn.present) {
      map['gloss_en'] = Variable<String>(glossEn.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(lang.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TurnsCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('speaker: $speaker, ')
          ..write('content: $content, ')
          ..write('glossEn: $glossEn, ')
          ..write('lang: $lang, ')
          ..write('pinned: $pinned')
          ..write(')'))
        .toString();
  }
}

class $MemoriesTable extends Memories with TableInfo<$MemoriesTable, Memory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _factMeta = const VerificationMeta('fact');
  @override
  late final GeneratedColumn<String> fact = GeneratedColumn<String>(
      'fact', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastUsedMeta =
      const VerificationMeta('lastUsed');
  @override
  late final GeneratedColumn<DateTime> lastUsed = GeneratedColumn<DateTime>(
      'last_used', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<int> weight = GeneratedColumn<int>(
      'weight', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  @override
  List<GeneratedColumn> get $columns => [id, fact, source, lastUsed, weight];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memories';
  @override
  VerificationContext validateIntegrity(Insertable<Memory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fact')) {
      context.handle(
          _factMeta, fact.isAcceptableOrUnknown(data['fact']!, _factMeta));
    } else if (isInserting) {
      context.missing(_factMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('last_used')) {
      context.handle(_lastUsedMeta,
          lastUsed.isAcceptableOrUnknown(data['last_used']!, _lastUsedMeta));
    }
    if (data.containsKey('weight')) {
      context.handle(_weightMeta,
          weight.isAcceptableOrUnknown(data['weight']!, _weightMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Memory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Memory(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      fact: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fact'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      lastUsed: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_used']),
      weight: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}weight'])!,
    );
  }

  @override
  $MemoriesTable createAlias(String alias) {
    return $MemoriesTable(attachedDatabase, alias);
  }
}

class Memory extends DataClass implements Insertable<Memory> {
  final int id;
  final String fact;
  final String source;
  final DateTime? lastUsed;
  final int weight;
  const Memory(
      {required this.id,
      required this.fact,
      required this.source,
      this.lastUsed,
      required this.weight});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fact'] = Variable<String>(fact);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || lastUsed != null) {
      map['last_used'] = Variable<DateTime>(lastUsed);
    }
    map['weight'] = Variable<int>(weight);
    return map;
  }

  MemoriesCompanion toCompanion(bool nullToAbsent) {
    return MemoriesCompanion(
      id: Value(id),
      fact: Value(fact),
      source: Value(source),
      lastUsed: lastUsed == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsed),
      weight: Value(weight),
    );
  }

  factory Memory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Memory(
      id: serializer.fromJson<int>(json['id']),
      fact: serializer.fromJson<String>(json['fact']),
      source: serializer.fromJson<String>(json['source']),
      lastUsed: serializer.fromJson<DateTime?>(json['lastUsed']),
      weight: serializer.fromJson<int>(json['weight']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fact': serializer.toJson<String>(fact),
      'source': serializer.toJson<String>(source),
      'lastUsed': serializer.toJson<DateTime?>(lastUsed),
      'weight': serializer.toJson<int>(weight),
    };
  }

  Memory copyWith(
          {int? id,
          String? fact,
          String? source,
          Value<DateTime?> lastUsed = const Value.absent(),
          int? weight}) =>
      Memory(
        id: id ?? this.id,
        fact: fact ?? this.fact,
        source: source ?? this.source,
        lastUsed: lastUsed.present ? lastUsed.value : this.lastUsed,
        weight: weight ?? this.weight,
      );
  Memory copyWithCompanion(MemoriesCompanion data) {
    return Memory(
      id: data.id.present ? data.id.value : this.id,
      fact: data.fact.present ? data.fact.value : this.fact,
      source: data.source.present ? data.source.value : this.source,
      lastUsed: data.lastUsed.present ? data.lastUsed.value : this.lastUsed,
      weight: data.weight.present ? data.weight.value : this.weight,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Memory(')
          ..write('id: $id, ')
          ..write('fact: $fact, ')
          ..write('source: $source, ')
          ..write('lastUsed: $lastUsed, ')
          ..write('weight: $weight')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fact, source, lastUsed, weight);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Memory &&
          other.id == this.id &&
          other.fact == this.fact &&
          other.source == this.source &&
          other.lastUsed == this.lastUsed &&
          other.weight == this.weight);
}

class MemoriesCompanion extends UpdateCompanion<Memory> {
  final Value<int> id;
  final Value<String> fact;
  final Value<String> source;
  final Value<DateTime?> lastUsed;
  final Value<int> weight;
  const MemoriesCompanion({
    this.id = const Value.absent(),
    this.fact = const Value.absent(),
    this.source = const Value.absent(),
    this.lastUsed = const Value.absent(),
    this.weight = const Value.absent(),
  });
  MemoriesCompanion.insert({
    this.id = const Value.absent(),
    required String fact,
    required String source,
    this.lastUsed = const Value.absent(),
    this.weight = const Value.absent(),
  })  : fact = Value(fact),
        source = Value(source);
  static Insertable<Memory> custom({
    Expression<int>? id,
    Expression<String>? fact,
    Expression<String>? source,
    Expression<DateTime>? lastUsed,
    Expression<int>? weight,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fact != null) 'fact': fact,
      if (source != null) 'source': source,
      if (lastUsed != null) 'last_used': lastUsed,
      if (weight != null) 'weight': weight,
    });
  }

  MemoriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? fact,
      Value<String>? source,
      Value<DateTime?>? lastUsed,
      Value<int>? weight}) {
    return MemoriesCompanion(
      id: id ?? this.id,
      fact: fact ?? this.fact,
      source: source ?? this.source,
      lastUsed: lastUsed ?? this.lastUsed,
      weight: weight ?? this.weight,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fact.present) {
      map['fact'] = Variable<String>(fact.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (lastUsed.present) {
      map['last_used'] = Variable<DateTime>(lastUsed.value);
    }
    if (weight.present) {
      map['weight'] = Variable<int>(weight.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoriesCompanion(')
          ..write('id: $id, ')
          ..write('fact: $fact, ')
          ..write('source: $source, ')
          ..write('lastUsed: $lastUsed, ')
          ..write('weight: $weight')
          ..write(')'))
        .toString();
  }
}

class $RoutinesTable extends Routines with TableInfo<$RoutinesTable, Routine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _minuteOfDayMeta =
      const VerificationMeta('minuteOfDay');
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
      'minute_of_day', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<String> days = GeneratedColumn<String>(
      'days', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  late final GeneratedColumnWithTypeConverter<RoutineKind, String> kind =
      GeneratedColumn<String>('kind', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<RoutineKind>($RoutinesTable.$converterkind);
  @override
  List<GeneratedColumn> get $columns =>
      [id, title, minuteOfDay, days, enabled, kind];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(Insertable<Routine> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
          _minuteOfDayMeta,
          minuteOfDay.isAcceptableOrUnknown(
              data['minute_of_day']!, _minuteOfDayMeta));
    } else if (isInserting) {
      context.missing(_minuteOfDayMeta);
    }
    if (data.containsKey('days')) {
      context.handle(
          _daysMeta, days.isAcceptableOrUnknown(data['days']!, _daysMeta));
    } else if (isInserting) {
      context.missing(_daysMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Routine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Routine(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      minuteOfDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}minute_of_day'])!,
      days: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}days'])!,
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      kind: $RoutinesTable.$converterkind.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!),
    );
  }

  @override
  $RoutinesTable createAlias(String alias) {
    return $RoutinesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RoutineKind, String, String> $converterkind =
      const EnumNameConverter<RoutineKind>(RoutineKind.values);
}

class Routine extends DataClass implements Insertable<Routine> {
  final int id;
  final String title;
  final int minuteOfDay;
  final String days;
  final bool enabled;
  final RoutineKind kind;
  const Routine(
      {required this.id,
      required this.title,
      required this.minuteOfDay,
      required this.days,
      required this.enabled,
      required this.kind});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['minute_of_day'] = Variable<int>(minuteOfDay);
    map['days'] = Variable<String>(days);
    map['enabled'] = Variable<bool>(enabled);
    {
      map['kind'] = Variable<String>($RoutinesTable.$converterkind.toSql(kind));
    }
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      title: Value(title),
      minuteOfDay: Value(minuteOfDay),
      days: Value(days),
      enabled: Value(enabled),
      kind: Value(kind),
    );
  }

  factory Routine.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Routine(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      minuteOfDay: serializer.fromJson<int>(json['minuteOfDay']),
      days: serializer.fromJson<String>(json['days']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      kind: $RoutinesTable.$converterkind
          .fromJson(serializer.fromJson<String>(json['kind'])),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'minuteOfDay': serializer.toJson<int>(minuteOfDay),
      'days': serializer.toJson<String>(days),
      'enabled': serializer.toJson<bool>(enabled),
      'kind':
          serializer.toJson<String>($RoutinesTable.$converterkind.toJson(kind)),
    };
  }

  Routine copyWith(
          {int? id,
          String? title,
          int? minuteOfDay,
          String? days,
          bool? enabled,
          RoutineKind? kind}) =>
      Routine(
        id: id ?? this.id,
        title: title ?? this.title,
        minuteOfDay: minuteOfDay ?? this.minuteOfDay,
        days: days ?? this.days,
        enabled: enabled ?? this.enabled,
        kind: kind ?? this.kind,
      );
  Routine copyWithCompanion(RoutinesCompanion data) {
    return Routine(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      minuteOfDay:
          data.minuteOfDay.present ? data.minuteOfDay.value : this.minuteOfDay,
      days: data.days.present ? data.days.value : this.days,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Routine(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('days: $days, ')
          ..write('enabled: $enabled, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, minuteOfDay, days, enabled, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Routine &&
          other.id == this.id &&
          other.title == this.title &&
          other.minuteOfDay == this.minuteOfDay &&
          other.days == this.days &&
          other.enabled == this.enabled &&
          other.kind == this.kind);
}

class RoutinesCompanion extends UpdateCompanion<Routine> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> minuteOfDay;
  final Value<String> days;
  final Value<bool> enabled;
  final Value<RoutineKind> kind;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.days = const Value.absent(),
    this.enabled = const Value.absent(),
    this.kind = const Value.absent(),
  });
  RoutinesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required int minuteOfDay,
    required String days,
    this.enabled = const Value.absent(),
    required RoutineKind kind,
  })  : title = Value(title),
        minuteOfDay = Value(minuteOfDay),
        days = Value(days),
        kind = Value(kind);
  static Insertable<Routine> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? minuteOfDay,
    Expression<String>? days,
    Expression<bool>? enabled,
    Expression<String>? kind,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (days != null) 'days': days,
      if (enabled != null) 'enabled': enabled,
      if (kind != null) 'kind': kind,
    });
  }

  RoutinesCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<int>? minuteOfDay,
      Value<String>? days,
      Value<bool>? enabled,
      Value<RoutineKind>? kind}) {
    return RoutinesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      days: days ?? this.days,
      enabled: enabled ?? this.enabled,
      kind: kind ?? this.kind,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (days.present) {
      map['days'] = Variable<String>(days.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (kind.present) {
      map['kind'] =
          Variable<String>($RoutinesTable.$converterkind.toSql(kind.value));
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('days: $days, ')
          ..write('enabled: $enabled, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }
}

class $StoryProgressTable extends StoryProgress
    with TableInfo<$StoryProgressTable, StoryProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _storyIdMeta =
      const VerificationMeta('storyId');
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
      'story_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
      'node_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _visitedMeta =
      const VerificationMeta('visited');
  @override
  late final GeneratedColumn<String> visited = GeneratedColumn<String>(
      'visited', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
      'at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [storyId, nodeId, visited, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_progress';
  @override
  VerificationContext validateIntegrity(Insertable<StoryProgressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('story_id')) {
      context.handle(_storyIdMeta,
          storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta));
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(_nodeIdMeta,
          nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta));
    } else if (isInserting) {
      context.missing(_nodeIdMeta);
    }
    if (data.containsKey('visited')) {
      context.handle(_visitedMeta,
          visited.isAcceptableOrUnknown(data['visited']!, _visitedMeta));
    } else if (isInserting) {
      context.missing(_visitedMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {storyId};
  @override
  StoryProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryProgressData(
      storyId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}story_id'])!,
      nodeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}node_id'])!,
      visited: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}visited'])!,
      at: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}at'])!,
    );
  }

  @override
  $StoryProgressTable createAlias(String alias) {
    return $StoryProgressTable(attachedDatabase, alias);
  }
}

class StoryProgressData extends DataClass
    implements Insertable<StoryProgressData> {
  final String storyId;
  final String nodeId;
  final String visited;
  final DateTime at;
  const StoryProgressData(
      {required this.storyId,
      required this.nodeId,
      required this.visited,
      required this.at});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['story_id'] = Variable<String>(storyId);
    map['node_id'] = Variable<String>(nodeId);
    map['visited'] = Variable<String>(visited);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  StoryProgressCompanion toCompanion(bool nullToAbsent) {
    return StoryProgressCompanion(
      storyId: Value(storyId),
      nodeId: Value(nodeId),
      visited: Value(visited),
      at: Value(at),
    );
  }

  factory StoryProgressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryProgressData(
      storyId: serializer.fromJson<String>(json['storyId']),
      nodeId: serializer.fromJson<String>(json['nodeId']),
      visited: serializer.fromJson<String>(json['visited']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'storyId': serializer.toJson<String>(storyId),
      'nodeId': serializer.toJson<String>(nodeId),
      'visited': serializer.toJson<String>(visited),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  StoryProgressData copyWith(
          {String? storyId, String? nodeId, String? visited, DateTime? at}) =>
      StoryProgressData(
        storyId: storyId ?? this.storyId,
        nodeId: nodeId ?? this.nodeId,
        visited: visited ?? this.visited,
        at: at ?? this.at,
      );
  StoryProgressData copyWithCompanion(StoryProgressCompanion data) {
    return StoryProgressData(
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      visited: data.visited.present ? data.visited.value : this.visited,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryProgressData(')
          ..write('storyId: $storyId, ')
          ..write('nodeId: $nodeId, ')
          ..write('visited: $visited, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(storyId, nodeId, visited, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryProgressData &&
          other.storyId == this.storyId &&
          other.nodeId == this.nodeId &&
          other.visited == this.visited &&
          other.at == this.at);
}

class StoryProgressCompanion extends UpdateCompanion<StoryProgressData> {
  final Value<String> storyId;
  final Value<String> nodeId;
  final Value<String> visited;
  final Value<DateTime> at;
  final Value<int> rowid;
  const StoryProgressCompanion({
    this.storyId = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.visited = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoryProgressCompanion.insert({
    required String storyId,
    required String nodeId,
    required String visited,
    required DateTime at,
    this.rowid = const Value.absent(),
  })  : storyId = Value(storyId),
        nodeId = Value(nodeId),
        visited = Value(visited),
        at = Value(at);
  static Insertable<StoryProgressData> custom({
    Expression<String>? storyId,
    Expression<String>? nodeId,
    Expression<String>? visited,
    Expression<DateTime>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (storyId != null) 'story_id': storyId,
      if (nodeId != null) 'node_id': nodeId,
      if (visited != null) 'visited': visited,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoryProgressCompanion copyWith(
      {Value<String>? storyId,
      Value<String>? nodeId,
      Value<String>? visited,
      Value<DateTime>? at,
      Value<int>? rowid}) {
    return StoryProgressCompanion(
      storyId: storyId ?? this.storyId,
      nodeId: nodeId ?? this.nodeId,
      visited: visited ?? this.visited,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (visited.present) {
      map['visited'] = Variable<String>(visited.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryProgressCompanion(')
          ..write('storyId: $storyId, ')
          ..write('nodeId: $nodeId, ')
          ..write('visited: $visited, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StreaksTable extends Streaks with TableInfo<$StreaksTable, Streak> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreaksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
      'count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastDayMeta =
      const VerificationMeta('lastDay');
  @override
  late final GeneratedColumn<DateTime> lastDay = GeneratedColumn<DateTime>(
      'last_day', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, count, lastDay];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'streaks';
  @override
  VerificationContext validateIntegrity(Insertable<Streak> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
          _countMeta, count.isAcceptableOrUnknown(data['count']!, _countMeta));
    }
    if (data.containsKey('last_day')) {
      context.handle(_lastDayMeta,
          lastDay.isAcceptableOrUnknown(data['last_day']!, _lastDayMeta));
    } else if (isInserting) {
      context.missing(_lastDayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Streak map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Streak(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      count: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}count'])!,
      lastDay: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_day'])!,
    );
  }

  @override
  $StreaksTable createAlias(String alias) {
    return $StreaksTable(attachedDatabase, alias);
  }
}

class Streak extends DataClass implements Insertable<Streak> {
  final String id;
  final int count;
  final DateTime lastDay;
  const Streak({required this.id, required this.count, required this.lastDay});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['count'] = Variable<int>(count);
    map['last_day'] = Variable<DateTime>(lastDay);
    return map;
  }

  StreaksCompanion toCompanion(bool nullToAbsent) {
    return StreaksCompanion(
      id: Value(id),
      count: Value(count),
      lastDay: Value(lastDay),
    );
  }

  factory Streak.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Streak(
      id: serializer.fromJson<String>(json['id']),
      count: serializer.fromJson<int>(json['count']),
      lastDay: serializer.fromJson<DateTime>(json['lastDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'count': serializer.toJson<int>(count),
      'lastDay': serializer.toJson<DateTime>(lastDay),
    };
  }

  Streak copyWith({String? id, int? count, DateTime? lastDay}) => Streak(
        id: id ?? this.id,
        count: count ?? this.count,
        lastDay: lastDay ?? this.lastDay,
      );
  Streak copyWithCompanion(StreaksCompanion data) {
    return Streak(
      id: data.id.present ? data.id.value : this.id,
      count: data.count.present ? data.count.value : this.count,
      lastDay: data.lastDay.present ? data.lastDay.value : this.lastDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Streak(')
          ..write('id: $id, ')
          ..write('count: $count, ')
          ..write('lastDay: $lastDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, count, lastDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Streak &&
          other.id == this.id &&
          other.count == this.count &&
          other.lastDay == this.lastDay);
}

class StreaksCompanion extends UpdateCompanion<Streak> {
  final Value<String> id;
  final Value<int> count;
  final Value<DateTime> lastDay;
  final Value<int> rowid;
  const StreaksCompanion({
    this.id = const Value.absent(),
    this.count = const Value.absent(),
    this.lastDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StreaksCompanion.insert({
    required String id,
    this.count = const Value.absent(),
    required DateTime lastDay,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        lastDay = Value(lastDay);
  static Insertable<Streak> custom({
    Expression<String>? id,
    Expression<int>? count,
    Expression<DateTime>? lastDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (count != null) 'count': count,
      if (lastDay != null) 'last_day': lastDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StreaksCompanion copyWith(
      {Value<String>? id,
      Value<int>? count,
      Value<DateTime>? lastDay,
      Value<int>? rowid}) {
    return StreaksCompanion(
      id: id ?? this.id,
      count: count ?? this.count,
      lastDay: lastDay ?? this.lastDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (lastDay.present) {
      map['last_day'] = Variable<DateTime>(lastDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreaksCompanion(')
          ..write('id: $id, ')
          ..write('count: $count, ')
          ..write('lastDay: $lastDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $PersonasTable personas = $PersonasTable(this);
  late final $TurnsTable turns = $TurnsTable(this);
  late final $MemoriesTable memories = $MemoriesTable(this);
  late final $RoutinesTable routines = $RoutinesTable(this);
  late final $StoryProgressTable storyProgress = $StoryProgressTable(this);
  late final $StreaksTable streaks = $StreaksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [personas, turns, memories, routines, storyProgress, streaks];
}

typedef $$PersonasTableCreateCompanionBuilder = PersonasCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> avatar,
  Value<int> warmth,
  Value<int> humor,
  Value<int> talkativeness,
  Value<int> pace,
  Value<int> dialectMix,
  Value<String> voiceId,
  required String system,
});
typedef $$PersonasTableUpdateCompanionBuilder = PersonasCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> avatar,
  Value<int> warmth,
  Value<int> humor,
  Value<int> talkativeness,
  Value<int> pace,
  Value<int> dialectMix,
  Value<String> voiceId,
  Value<String> system,
});

class $$PersonasTableFilterComposer extends Composer<_$AppDb, $PersonasTable> {
  $$PersonasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get avatar => $composableBuilder(
      column: $table.avatar, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get warmth => $composableBuilder(
      column: $table.warmth, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get humor => $composableBuilder(
      column: $table.humor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get talkativeness => $composableBuilder(
      column: $table.talkativeness, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pace => $composableBuilder(
      column: $table.pace, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dialectMix => $composableBuilder(
      column: $table.dialectMix, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get voiceId => $composableBuilder(
      column: $table.voiceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get system => $composableBuilder(
      column: $table.system, builder: (column) => ColumnFilters(column));
}

class $$PersonasTableOrderingComposer
    extends Composer<_$AppDb, $PersonasTable> {
  $$PersonasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avatar => $composableBuilder(
      column: $table.avatar, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get warmth => $composableBuilder(
      column: $table.warmth, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get humor => $composableBuilder(
      column: $table.humor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get talkativeness => $composableBuilder(
      column: $table.talkativeness,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pace => $composableBuilder(
      column: $table.pace, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dialectMix => $composableBuilder(
      column: $table.dialectMix, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voiceId => $composableBuilder(
      column: $table.voiceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get system => $composableBuilder(
      column: $table.system, builder: (column) => ColumnOrderings(column));
}

class $$PersonasTableAnnotationComposer
    extends Composer<_$AppDb, $PersonasTable> {
  $$PersonasTableAnnotationComposer({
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

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<int> get warmth =>
      $composableBuilder(column: $table.warmth, builder: (column) => column);

  GeneratedColumn<int> get humor =>
      $composableBuilder(column: $table.humor, builder: (column) => column);

  GeneratedColumn<int> get talkativeness => $composableBuilder(
      column: $table.talkativeness, builder: (column) => column);

  GeneratedColumn<int> get pace =>
      $composableBuilder(column: $table.pace, builder: (column) => column);

  GeneratedColumn<int> get dialectMix => $composableBuilder(
      column: $table.dialectMix, builder: (column) => column);

  GeneratedColumn<String> get voiceId =>
      $composableBuilder(column: $table.voiceId, builder: (column) => column);

  GeneratedColumn<String> get system =>
      $composableBuilder(column: $table.system, builder: (column) => column);
}

class $$PersonasTableTableManager extends RootTableManager<
    _$AppDb,
    $PersonasTable,
    Persona,
    $$PersonasTableFilterComposer,
    $$PersonasTableOrderingComposer,
    $$PersonasTableAnnotationComposer,
    $$PersonasTableCreateCompanionBuilder,
    $$PersonasTableUpdateCompanionBuilder,
    (Persona, BaseReferences<_$AppDb, $PersonasTable, Persona>),
    Persona,
    PrefetchHooks Function()> {
  $$PersonasTableTableManager(_$AppDb db, $PersonasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> avatar = const Value.absent(),
            Value<int> warmth = const Value.absent(),
            Value<int> humor = const Value.absent(),
            Value<int> talkativeness = const Value.absent(),
            Value<int> pace = const Value.absent(),
            Value<int> dialectMix = const Value.absent(),
            Value<String> voiceId = const Value.absent(),
            Value<String> system = const Value.absent(),
          }) =>
              PersonasCompanion(
            id: id,
            name: name,
            avatar: avatar,
            warmth: warmth,
            humor: humor,
            talkativeness: talkativeness,
            pace: pace,
            dialectMix: dialectMix,
            voiceId: voiceId,
            system: system,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> avatar = const Value.absent(),
            Value<int> warmth = const Value.absent(),
            Value<int> humor = const Value.absent(),
            Value<int> talkativeness = const Value.absent(),
            Value<int> pace = const Value.absent(),
            Value<int> dialectMix = const Value.absent(),
            Value<String> voiceId = const Value.absent(),
            required String system,
          }) =>
              PersonasCompanion.insert(
            id: id,
            name: name,
            avatar: avatar,
            warmth: warmth,
            humor: humor,
            talkativeness: talkativeness,
            pace: pace,
            dialectMix: dialectMix,
            voiceId: voiceId,
            system: system,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PersonasTableProcessedTableManager = ProcessedTableManager<
    _$AppDb,
    $PersonasTable,
    Persona,
    $$PersonasTableFilterComposer,
    $$PersonasTableOrderingComposer,
    $$PersonasTableAnnotationComposer,
    $$PersonasTableCreateCompanionBuilder,
    $$PersonasTableUpdateCompanionBuilder,
    (Persona, BaseReferences<_$AppDb, $PersonasTable, Persona>),
    Persona,
    PrefetchHooks Function()>;
typedef $$TurnsTableCreateCompanionBuilder = TurnsCompanion Function({
  Value<int> id,
  required DateTime at,
  required Speaker speaker,
  required String content,
  Value<String?> glossEn,
  Value<String> lang,
  Value<bool> pinned,
});
typedef $$TurnsTableUpdateCompanionBuilder = TurnsCompanion Function({
  Value<int> id,
  Value<DateTime> at,
  Value<Speaker> speaker,
  Value<String> content,
  Value<String?> glossEn,
  Value<String> lang,
  Value<bool> pinned,
});

class $$TurnsTableFilterComposer extends Composer<_$AppDb, $TurnsTable> {
  $$TurnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Speaker, Speaker, String> get speaker =>
      $composableBuilder(
          column: $table.speaker,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get glossEn => $composableBuilder(
      column: $table.glossEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lang => $composableBuilder(
      column: $table.lang, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pinned => $composableBuilder(
      column: $table.pinned, builder: (column) => ColumnFilters(column));
}

class $$TurnsTableOrderingComposer extends Composer<_$AppDb, $TurnsTable> {
  $$TurnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get speaker => $composableBuilder(
      column: $table.speaker, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get glossEn => $composableBuilder(
      column: $table.glossEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lang => $composableBuilder(
      column: $table.lang, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pinned => $composableBuilder(
      column: $table.pinned, builder: (column) => ColumnOrderings(column));
}

class $$TurnsTableAnnotationComposer extends Composer<_$AppDb, $TurnsTable> {
  $$TurnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Speaker, String> get speaker =>
      $composableBuilder(column: $table.speaker, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get glossEn =>
      $composableBuilder(column: $table.glossEn, builder: (column) => column);

  GeneratedColumn<String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);
}

class $$TurnsTableTableManager extends RootTableManager<
    _$AppDb,
    $TurnsTable,
    Turn,
    $$TurnsTableFilterComposer,
    $$TurnsTableOrderingComposer,
    $$TurnsTableAnnotationComposer,
    $$TurnsTableCreateCompanionBuilder,
    $$TurnsTableUpdateCompanionBuilder,
    (Turn, BaseReferences<_$AppDb, $TurnsTable, Turn>),
    Turn,
    PrefetchHooks Function()> {
  $$TurnsTableTableManager(_$AppDb db, $TurnsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TurnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TurnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TurnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> at = const Value.absent(),
            Value<Speaker> speaker = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String?> glossEn = const Value.absent(),
            Value<String> lang = const Value.absent(),
            Value<bool> pinned = const Value.absent(),
          }) =>
              TurnsCompanion(
            id: id,
            at: at,
            speaker: speaker,
            content: content,
            glossEn: glossEn,
            lang: lang,
            pinned: pinned,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime at,
            required Speaker speaker,
            required String content,
            Value<String?> glossEn = const Value.absent(),
            Value<String> lang = const Value.absent(),
            Value<bool> pinned = const Value.absent(),
          }) =>
              TurnsCompanion.insert(
            id: id,
            at: at,
            speaker: speaker,
            content: content,
            glossEn: glossEn,
            lang: lang,
            pinned: pinned,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TurnsTableProcessedTableManager = ProcessedTableManager<
    _$AppDb,
    $TurnsTable,
    Turn,
    $$TurnsTableFilterComposer,
    $$TurnsTableOrderingComposer,
    $$TurnsTableAnnotationComposer,
    $$TurnsTableCreateCompanionBuilder,
    $$TurnsTableUpdateCompanionBuilder,
    (Turn, BaseReferences<_$AppDb, $TurnsTable, Turn>),
    Turn,
    PrefetchHooks Function()>;
typedef $$MemoriesTableCreateCompanionBuilder = MemoriesCompanion Function({
  Value<int> id,
  required String fact,
  required String source,
  Value<DateTime?> lastUsed,
  Value<int> weight,
});
typedef $$MemoriesTableUpdateCompanionBuilder = MemoriesCompanion Function({
  Value<int> id,
  Value<String> fact,
  Value<String> source,
  Value<DateTime?> lastUsed,
  Value<int> weight,
});

class $$MemoriesTableFilterComposer extends Composer<_$AppDb, $MemoriesTable> {
  $$MemoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fact => $composableBuilder(
      column: $table.fact, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastUsed => $composableBuilder(
      column: $table.lastUsed, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get weight => $composableBuilder(
      column: $table.weight, builder: (column) => ColumnFilters(column));
}

class $$MemoriesTableOrderingComposer
    extends Composer<_$AppDb, $MemoriesTable> {
  $$MemoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fact => $composableBuilder(
      column: $table.fact, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastUsed => $composableBuilder(
      column: $table.lastUsed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get weight => $composableBuilder(
      column: $table.weight, builder: (column) => ColumnOrderings(column));
}

class $$MemoriesTableAnnotationComposer
    extends Composer<_$AppDb, $MemoriesTable> {
  $$MemoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fact =>
      $composableBuilder(column: $table.fact, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsed =>
      $composableBuilder(column: $table.lastUsed, builder: (column) => column);

  GeneratedColumn<int> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);
}

class $$MemoriesTableTableManager extends RootTableManager<
    _$AppDb,
    $MemoriesTable,
    Memory,
    $$MemoriesTableFilterComposer,
    $$MemoriesTableOrderingComposer,
    $$MemoriesTableAnnotationComposer,
    $$MemoriesTableCreateCompanionBuilder,
    $$MemoriesTableUpdateCompanionBuilder,
    (Memory, BaseReferences<_$AppDb, $MemoriesTable, Memory>),
    Memory,
    PrefetchHooks Function()> {
  $$MemoriesTableTableManager(_$AppDb db, $MemoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> fact = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<DateTime?> lastUsed = const Value.absent(),
            Value<int> weight = const Value.absent(),
          }) =>
              MemoriesCompanion(
            id: id,
            fact: fact,
            source: source,
            lastUsed: lastUsed,
            weight: weight,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String fact,
            required String source,
            Value<DateTime?> lastUsed = const Value.absent(),
            Value<int> weight = const Value.absent(),
          }) =>
              MemoriesCompanion.insert(
            id: id,
            fact: fact,
            source: source,
            lastUsed: lastUsed,
            weight: weight,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MemoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDb,
    $MemoriesTable,
    Memory,
    $$MemoriesTableFilterComposer,
    $$MemoriesTableOrderingComposer,
    $$MemoriesTableAnnotationComposer,
    $$MemoriesTableCreateCompanionBuilder,
    $$MemoriesTableUpdateCompanionBuilder,
    (Memory, BaseReferences<_$AppDb, $MemoriesTable, Memory>),
    Memory,
    PrefetchHooks Function()>;
typedef $$RoutinesTableCreateCompanionBuilder = RoutinesCompanion Function({
  Value<int> id,
  required String title,
  required int minuteOfDay,
  required String days,
  Value<bool> enabled,
  required RoutineKind kind,
});
typedef $$RoutinesTableUpdateCompanionBuilder = RoutinesCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<int> minuteOfDay,
  Value<String> days,
  Value<bool> enabled,
  Value<RoutineKind> kind,
});

class $$RoutinesTableFilterComposer extends Composer<_$AppDb, $RoutinesTable> {
  $$RoutinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
      column: $table.minuteOfDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get days => $composableBuilder(
      column: $table.days, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<RoutineKind, RoutineKind, String> get kind =>
      $composableBuilder(
          column: $table.kind,
          builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $$RoutinesTableOrderingComposer
    extends Composer<_$AppDb, $RoutinesTable> {
  $$RoutinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
      column: $table.minuteOfDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get days => $composableBuilder(
      column: $table.days, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));
}

class $$RoutinesTableAnnotationComposer
    extends Composer<_$AppDb, $RoutinesTable> {
  $$RoutinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
      column: $table.minuteOfDay, builder: (column) => column);

  GeneratedColumn<String> get days =>
      $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RoutineKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$RoutinesTableTableManager extends RootTableManager<
    _$AppDb,
    $RoutinesTable,
    Routine,
    $$RoutinesTableFilterComposer,
    $$RoutinesTableOrderingComposer,
    $$RoutinesTableAnnotationComposer,
    $$RoutinesTableCreateCompanionBuilder,
    $$RoutinesTableUpdateCompanionBuilder,
    (Routine, BaseReferences<_$AppDb, $RoutinesTable, Routine>),
    Routine,
    PrefetchHooks Function()> {
  $$RoutinesTableTableManager(_$AppDb db, $RoutinesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int> minuteOfDay = const Value.absent(),
            Value<String> days = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<RoutineKind> kind = const Value.absent(),
          }) =>
              RoutinesCompanion(
            id: id,
            title: title,
            minuteOfDay: minuteOfDay,
            days: days,
            enabled: enabled,
            kind: kind,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            required int minuteOfDay,
            required String days,
            Value<bool> enabled = const Value.absent(),
            required RoutineKind kind,
          }) =>
              RoutinesCompanion.insert(
            id: id,
            title: title,
            minuteOfDay: minuteOfDay,
            days: days,
            enabled: enabled,
            kind: kind,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RoutinesTableProcessedTableManager = ProcessedTableManager<
    _$AppDb,
    $RoutinesTable,
    Routine,
    $$RoutinesTableFilterComposer,
    $$RoutinesTableOrderingComposer,
    $$RoutinesTableAnnotationComposer,
    $$RoutinesTableCreateCompanionBuilder,
    $$RoutinesTableUpdateCompanionBuilder,
    (Routine, BaseReferences<_$AppDb, $RoutinesTable, Routine>),
    Routine,
    PrefetchHooks Function()>;
typedef $$StoryProgressTableCreateCompanionBuilder = StoryProgressCompanion
    Function({
  required String storyId,
  required String nodeId,
  required String visited,
  required DateTime at,
  Value<int> rowid,
});
typedef $$StoryProgressTableUpdateCompanionBuilder = StoryProgressCompanion
    Function({
  Value<String> storyId,
  Value<String> nodeId,
  Value<String> visited,
  Value<DateTime> at,
  Value<int> rowid,
});

class $$StoryProgressTableFilterComposer
    extends Composer<_$AppDb, $StoryProgressTable> {
  $$StoryProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get storyId => $composableBuilder(
      column: $table.storyId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nodeId => $composableBuilder(
      column: $table.nodeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get visited => $composableBuilder(
      column: $table.visited, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnFilters(column));
}

class $$StoryProgressTableOrderingComposer
    extends Composer<_$AppDb, $StoryProgressTable> {
  $$StoryProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get storyId => $composableBuilder(
      column: $table.storyId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nodeId => $composableBuilder(
      column: $table.nodeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get visited => $composableBuilder(
      column: $table.visited, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get at => $composableBuilder(
      column: $table.at, builder: (column) => ColumnOrderings(column));
}

class $$StoryProgressTableAnnotationComposer
    extends Composer<_$AppDb, $StoryProgressTable> {
  $$StoryProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<String> get nodeId =>
      $composableBuilder(column: $table.nodeId, builder: (column) => column);

  GeneratedColumn<String> get visited =>
      $composableBuilder(column: $table.visited, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$StoryProgressTableTableManager extends RootTableManager<
    _$AppDb,
    $StoryProgressTable,
    StoryProgressData,
    $$StoryProgressTableFilterComposer,
    $$StoryProgressTableOrderingComposer,
    $$StoryProgressTableAnnotationComposer,
    $$StoryProgressTableCreateCompanionBuilder,
    $$StoryProgressTableUpdateCompanionBuilder,
    (
      StoryProgressData,
      BaseReferences<_$AppDb, $StoryProgressTable, StoryProgressData>
    ),
    StoryProgressData,
    PrefetchHooks Function()> {
  $$StoryProgressTableTableManager(_$AppDb db, $StoryProgressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoryProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> storyId = const Value.absent(),
            Value<String> nodeId = const Value.absent(),
            Value<String> visited = const Value.absent(),
            Value<DateTime> at = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StoryProgressCompanion(
            storyId: storyId,
            nodeId: nodeId,
            visited: visited,
            at: at,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String storyId,
            required String nodeId,
            required String visited,
            required DateTime at,
            Value<int> rowid = const Value.absent(),
          }) =>
              StoryProgressCompanion.insert(
            storyId: storyId,
            nodeId: nodeId,
            visited: visited,
            at: at,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StoryProgressTableProcessedTableManager = ProcessedTableManager<
    _$AppDb,
    $StoryProgressTable,
    StoryProgressData,
    $$StoryProgressTableFilterComposer,
    $$StoryProgressTableOrderingComposer,
    $$StoryProgressTableAnnotationComposer,
    $$StoryProgressTableCreateCompanionBuilder,
    $$StoryProgressTableUpdateCompanionBuilder,
    (
      StoryProgressData,
      BaseReferences<_$AppDb, $StoryProgressTable, StoryProgressData>
    ),
    StoryProgressData,
    PrefetchHooks Function()>;
typedef $$StreaksTableCreateCompanionBuilder = StreaksCompanion Function({
  required String id,
  Value<int> count,
  required DateTime lastDay,
  Value<int> rowid,
});
typedef $$StreaksTableUpdateCompanionBuilder = StreaksCompanion Function({
  Value<String> id,
  Value<int> count,
  Value<DateTime> lastDay,
  Value<int> rowid,
});

class $$StreaksTableFilterComposer extends Composer<_$AppDb, $StreaksTable> {
  $$StreaksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get count => $composableBuilder(
      column: $table.count, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastDay => $composableBuilder(
      column: $table.lastDay, builder: (column) => ColumnFilters(column));
}

class $$StreaksTableOrderingComposer extends Composer<_$AppDb, $StreaksTable> {
  $$StreaksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get count => $composableBuilder(
      column: $table.count, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastDay => $composableBuilder(
      column: $table.lastDay, builder: (column) => ColumnOrderings(column));
}

class $$StreaksTableAnnotationComposer
    extends Composer<_$AppDb, $StreaksTable> {
  $$StreaksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<DateTime> get lastDay =>
      $composableBuilder(column: $table.lastDay, builder: (column) => column);
}

class $$StreaksTableTableManager extends RootTableManager<
    _$AppDb,
    $StreaksTable,
    Streak,
    $$StreaksTableFilterComposer,
    $$StreaksTableOrderingComposer,
    $$StreaksTableAnnotationComposer,
    $$StreaksTableCreateCompanionBuilder,
    $$StreaksTableUpdateCompanionBuilder,
    (Streak, BaseReferences<_$AppDb, $StreaksTable, Streak>),
    Streak,
    PrefetchHooks Function()> {
  $$StreaksTableTableManager(_$AppDb db, $StreaksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StreaksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StreaksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StreaksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> count = const Value.absent(),
            Value<DateTime> lastDay = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StreaksCompanion(
            id: id,
            count: count,
            lastDay: lastDay,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<int> count = const Value.absent(),
            required DateTime lastDay,
            Value<int> rowid = const Value.absent(),
          }) =>
              StreaksCompanion.insert(
            id: id,
            count: count,
            lastDay: lastDay,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StreaksTableProcessedTableManager = ProcessedTableManager<
    _$AppDb,
    $StreaksTable,
    Streak,
    $$StreaksTableFilterComposer,
    $$StreaksTableOrderingComposer,
    $$StreaksTableAnnotationComposer,
    $$StreaksTableCreateCompanionBuilder,
    $$StreaksTableUpdateCompanionBuilder,
    (Streak, BaseReferences<_$AppDb, $StreaksTable, Streak>),
    Streak,
    PrefetchHooks Function()>;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$PersonasTableTableManager get personas =>
      $$PersonasTableTableManager(_db, _db.personas);
  $$TurnsTableTableManager get turns =>
      $$TurnsTableTableManager(_db, _db.turns);
  $$MemoriesTableTableManager get memories =>
      $$MemoriesTableTableManager(_db, _db.memories);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db, _db.routines);
  $$StoryProgressTableTableManager get storyProgress =>
      $$StoryProgressTableTableManager(_db, _db.storyProgress);
  $$StreaksTableTableManager get streaks =>
      $$StreaksTableTableManager(_db, _db.streaks);
}
