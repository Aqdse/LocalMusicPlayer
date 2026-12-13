import 'package:drift/drift.dart';

part 'schema_v6_database.g.dart';

/// Isolated schema-export database for validating the v6 Drift source.
///
/// This class is not used by AppDatabase or the application runtime.
@DriftDatabase(include: {'schema_v6.drift'})
class SchemaV6Database extends _$SchemaV6Database {
  SchemaV6Database(super.executor);

  @override
  int get schemaVersion => 6;
}
