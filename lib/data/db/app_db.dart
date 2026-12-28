import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:sofey/data/db/tables.dart';

part 'app_db.g.dart';

@DriftDatabase(
  tables: [Personas, Turns, Memories, Routines, StoryProgress, Streaks],
)
class AppDb extends _$AppDb {
  AppDb([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'sofey_local'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await into(personas).insert(
            PersonasCompanion.insert(
              system:
                  'إنتي صوفي، بتتكلمي مصري طبيعي ودافي. ردي بجمل قصيرة وواضحة.',
            ),
          );
        },
      );

  Future<void> forgetEverything() async {
    await transaction(() async {
      await delete(turns).go();
      await delete(memories).go();
      await delete(routines).go();
      await delete(storyProgress).go();
      await delete(streaks).go();
    });
  }
}
