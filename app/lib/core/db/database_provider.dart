import 'package:hometown_workforce/core/db/database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_provider.g.dart';

/// The single app-wide [AppDatabase] instance. Opened in bootstrap and shared
/// through Riverpod; repositories read it via `ref.read(appDatabaseProvider)`.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}
