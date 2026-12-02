import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Borrowers,
    BorrowerGroups,
    AuditLogs,
    Loans,
    LoanRates,
    LedgerEntries,
    Collections,
    DueSnapshots,
    AppSettings,
    BorrowerFiles,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Bump together with a step in [onUpgrade]. Every step must be additive and
  /// is covered by test/data/migration_test.dart.
  static const currentVersion = 3;

  @override
  int get schemaVersion => currentVersion;

  /// Database-level guarantees that do not depend on app code being correct.
  static const guardStatements = [
    // The ledger is append-only.
    '''CREATE TRIGGER IF NOT EXISTS ledger_no_update BEFORE UPDATE ON ledger_entries
       BEGIN SELECT RAISE(ABORT, 'ledger is append-only'); END''',
    '''CREATE TRIGGER IF NOT EXISTS ledger_no_delete BEFORE DELETE ON ledger_entries
       BEGIN SELECT RAISE(ABORT, 'ledger is append-only'); END''',
    // One interest accrual per loan and period (type 2 = interestAccrual).
    '''CREATE UNIQUE INDEX IF NOT EXISTS uq_accrual_period
       ON ledger_entries (loan_id, period_end_day) WHERE type = 2''',
    // An entry can be reversed at most once.
    '''CREATE UNIQUE INDEX IF NOT EXISTS uq_reversal_once
       ON ledger_entries (reverses_id) WHERE reverses_id IS NOT NULL''',
  ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      for (final s in guardStatements) {
        await customStatement(s);
      }
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(loans);
        await m.createTable(loanRates);
        await m.createTable(ledgerEntries);
        await m.createTable(collections);
        await m.createTable(dueSnapshots);
        await m.createTable(appSettings);
        for (final i in allSchemaEntities.whereType<Index>().where(
          (i) =>
              i.entityName.startsWith('idx_') &&
              (i.entityName.contains('loans') ||
                  i.entityName.contains('rates') ||
                  i.entityName.contains('ledger') ||
                  i.entityName.contains('collections') ||
                  i.entityName.contains('snap')),
        )) {
          await m.create(i);
        }
        for (final s in guardStatements) {
          await customStatement(s);
        }
      }
      if (from < 3) {
        await m.createTable(borrowerFiles);
        await m.create(
          allSchemaEntities.whereType<Index>().firstWhere(
            (i) => i.entityName == 'idx_bfiles_borrower',
          ),
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );
}
