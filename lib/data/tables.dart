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
  IntColumn get status => intEnum<BorrowerStatus>().clientDefault(
    () => BorrowerStatus.active.index,
  )();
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

// ---------------------------------------------------------------------------
// Schema v2: loans, ledger, collections, due-sheet snapshots, settings.
// Dates are stored as integer day numbers (days since 1970-01-01 UTC) so they
// never shift with time zones; see lib/core/finance/day.dart.
// ---------------------------------------------------------------------------

enum LoanStatus { active, closed }

enum RepaymentMode { flexible, fixedMonthly, fixedPlusExtra }

@TableIndex(name: 'idx_loans_borrower', columns: {#borrowerId})
@TableIndex(name: 'idx_loans_status', columns: {#status})
class Loans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get borrowerId => integer().references(Borrowers, #id)();
  IntColumn get startDay => integer()();
  IntColumn get dueDay => integer()(); // 1..31, clamped to month end
  IntColumn get method => integer()(); // InterestMethod.index
  IntColumn get repaymentMode => integer()(); // RepaymentMode.index
  IntColumn get monthlyPrincipalPaise => integer().nullable()();

  /// Interest is accounted for up to this day (start day, or migration date).
  IntColumn get accruedThroughDay => integer()();
  IntColumn get status =>
      integer().clientDefault(() => LoanStatus.active.index)();
  BoolColumn get isOpeningBalance =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get closedDay => integer().nullable()();
}

/// Rate history: a loan's rate on a day is the latest term with
/// effectiveFromDay <= day. Terms are only ever added.
@TableIndex(name: 'idx_rates_loan', columns: {#loanId})
class LoanRates extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get loanId => integer().references(Loans, #id)();
  IntColumn get effectiveFromDay => integer()();
  IntColumn get rateBp => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Append-only (enforced by database triggers). Corrections are new rows.
@TableIndex(name: 'idx_ledger_loan', columns: {#loanId, #effectiveDay})
class LedgerEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get loanId => integer().references(Loans, #id)();
  IntColumn get type => integer()(); // TxType.index
  IntColumn get amountPaise => integer()();
  IntColumn get effectiveDay => integer()();
  IntColumn get reversesId =>
      integer().nullable().references(LedgerEntries, #id)();

  /// For interest accruals: the due day the interest belongs to. A partial
  /// unique index makes a second accrual for the same loan+period impossible.
  IntColumn get periodEndDay => integer().nullable()();
  IntColumn get collectionId => integer().nullable()();
  IntColumn get batchId => integer().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@TableIndex(name: 'idx_collections_loan', columns: {#loanId})
@TableIndex(name: 'idx_collections_day', columns: {#day})
class Collections extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get loanId => integer().references(Loans, #id)();
  IntColumn get borrowerId => integer().references(Borrowers, #id)();
  IntColumn get day => integer()();
  IntColumn get interestPaise => integer()();
  IntColumn get principalPaise => integer()();
  TextColumn get paymentMode => text().withDefault(const Constant('Cash'))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get reversedAt => dateTime().nullable()();
}

/// Frozen copy of what was due for a month, so later edits never rewrite
/// history.
@TableIndex(name: 'idx_snap_month', columns: {#month})
class DueSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get month => text()(); // yyyy-MM
  IntColumn get loanId => integer()();
  IntColumn get borrowerId => integer()();
  TextColumn get borrowerName => text()();
  IntColumn get groupId => integer().nullable()();
  TextColumn get groupName => text().nullable()();
  IntColumn get dueDay => integer()();
  IntColumn get interestDuePaise => integer()();
  IntColumn get principalDuePaise => integer()();
  IntColumn get outstandingPrincipalPaise => integer()();
  DateTimeColumn get generatedAt => dateTime()();
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

// ---------------------------------------------------------------------------
// Schema v3: borrower photo and documents. Stored in the database (not as loose
// files) so the encrypted backup and restore carry them, and so they are
// encrypted at rest with the rest of the data. Kept out of `borrowers` so the
// wide borrower queries never load image bytes.
// ---------------------------------------------------------------------------

/// kind 0 = profile photo (at most one per borrower), 1 = document.
@TableIndex(name: 'idx_bfiles_borrower', columns: {#borrowerId, #kind})
class BorrowerFiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get borrowerId => integer().references(Borrowers, #id)();
  IntColumn get kind => integer()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get mime => text().nullable()();
  BlobColumn get data => blob()();
  DateTimeColumn get createdAt => dateTime()();
}
