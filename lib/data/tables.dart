import 'package:drift/drift.dart';

enum BorrowerStatus { active, archived }

/// Groups used for collection routes (Group A, Village 1, ...).
/// Rows are never deleted, only archived, so history stays resolvable.
class BorrowerGroups extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80).unique()();
  TextColumn get description => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// `autoIncrement` emits SQLite AUTOINCREMENT, so ids are never reused even
/// after rows are removed (borrowers are archived, never deleted).
@TableIndex(name: 'idx_borrowers_name', columns: {#name})
@TableIndex(name: 'idx_borrowers_mobile', columns: {#mobile})
@TableIndex(name: 'idx_borrowers_group', columns: {#groupId})
@TableIndex(name: 'idx_borrowers_status', columns: {#status})
class Borrowers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get mobile => text().nullable()();
  TextColumn get alternateMobile => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  IntColumn get groupId =>
      integer().nullable().references(BorrowerGroups, #id)();
  IntColumn get status => intEnum<BorrowerStatus>()
      .clientDefault(() => BorrowerStatus.active.index)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Append-only record of configuration and financial changes.
@TableIndex(name: 'idx_audit_entity', columns: {#entity, #entityId})
class AuditLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entity => text()();
  IntColumn get entityId => integer()();
  TextColumn get action => text()();
  TextColumn get detail => text().nullable()();
  DateTimeColumn get at => dateTime()();
}
