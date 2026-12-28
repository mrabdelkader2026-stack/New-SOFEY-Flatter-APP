import 'package:drift/drift.dart';

enum Speaker { user, sofey }

enum RoutineKind { nudge, reading, bedtime }

class Personas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withDefault(const Constant('Sofey'))();
  TextColumn get avatar => text().withDefault(const Constant('studio_portrait'))();
  IntColumn get warmth => integer().withDefault(const Constant(65))();
  IntColumn get humor => integer().withDefault(const Constant(50))();
  IntColumn get talkativeness => integer().withDefault(const Constant(55))();
  IntColumn get pace => integer().withDefault(const Constant(50))();
  IntColumn get dialectMix => integer().withDefault(const Constant(90))();
  TextColumn get voiceId => text().withDefault(const Constant('ar-EG-sulafat'))();
  TextColumn get system => text()();
}

class Turns extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  TextColumn get speaker => textEnum<Speaker>()();
  TextColumn get content => text()();
  TextColumn get glossEn => text().nullable()();
  TextColumn get lang => text().withDefault(const Constant('ar-EG'))();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
}

class Memories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fact => text()();
  TextColumn get source => text()();
  DateTimeColumn get lastUsed => dateTime().nullable()();
  IntColumn get weight => integer().withDefault(const Constant(1))();
}

class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  IntColumn get minuteOfDay => integer()();
  TextColumn get days => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get kind => textEnum<RoutineKind>()();
}

class StoryProgress extends Table {
  TextColumn get storyId => text()();
  TextColumn get nodeId => text()();
  TextColumn get visited => text()();
  DateTimeColumn get at => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {storyId};
}

class Streaks extends Table {
  TextColumn get id => text()();
  IntColumn get count => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastDay => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
