import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../data/auto_backup.dart';
import '../data/lending.dart';
import '../data/repositories.dart';
import '../data/tables.dart';

final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('override databaseProvider in main()'),
);

final borrowerRepoProvider = Provider(
  (ref) => BorrowerRepository(ref.watch(databaseProvider)),
);
final groupRepoProvider = Provider(
  (ref) => GroupRepository(ref.watch(databaseProvider)),
);

class BorrowerFilter {
  const BorrowerFilter({
    this.query = '',
    this.group = const GroupFilter.any(),
    this.status = BorrowerStatus.active,
    this.limit = pageSize,
  });
  static const pageSize = 50;
  final String query;
  final GroupFilter group;
  final BorrowerStatus status;
  final int limit;

  BorrowerFilter copyWith({
    String? query,
    GroupFilter? group,
    BorrowerStatus? status,
    int? limit,
  }) => BorrowerFilter(
    query: query ?? this.query,
    group: group ?? this.group,
    status: status ?? this.status,
    limit: limit ?? this.limit,
  );
}

class BorrowerFilterNotifier extends Notifier<BorrowerFilter> {
  @override
  BorrowerFilter build() => const BorrowerFilter();

  // Any filter change restarts pagination.
  void setQuery(String q) =>
      state = state.copyWith(query: q, limit: BorrowerFilter.pageSize);
  void setGroup(GroupFilter g) =>
      state = state.copyWith(group: g, limit: BorrowerFilter.pageSize);
  void setStatus(BorrowerStatus s) =>
      state = state.copyWith(status: s, limit: BorrowerFilter.pageSize);
  void loadMore() =>
      state = state.copyWith(limit: state.limit + BorrowerFilter.pageSize);
}

final borrowerFilterProvider =
    NotifierProvider<BorrowerFilterNotifier, BorrowerFilter>(
      BorrowerFilterNotifier.new,
    );

final borrowersProvider = StreamProvider<List<BorrowerRow>>((ref) {
  final f = ref.watch(borrowerFilterProvider);
  return ref
      .watch(borrowerRepoProvider)
      .watch(query: f.query, group: f.group, status: f.status, limit: f.limit);
});

final borrowerCountProvider = StreamProvider<int>(
  (ref) => ref.watch(borrowerRepoProvider).watchCount(),
);

final groupSummariesProvider = StreamProvider<List<GroupSummary>>(
  (ref) => ref.watch(groupRepoProvider).watchSummaries(),
);

final activeGroupsProvider = StreamProvider<List<BorrowerGroup>>(
  (ref) => ref.watch(groupRepoProvider).watchActive(),
);

final ungroupedCountProvider = StreamProvider<int>(
  (ref) => ref.watch(groupRepoProvider).watchUngroupedCount(),
);

final lendingProvider = Provider(
  (ref) => LendingService(ref.watch(databaseProvider)),
);

final balancesProvider = StreamProvider<Map<int, LoanBalance>>(
  (ref) => ref.watch(lendingProvider).watchBalances(),
);

final loansOfProvider = StreamProvider.family<List<Loan>, int>(
  (ref, borrowerId) => ref.watch(lendingProvider).watchLoansOf(borrowerId),
);

final ledgerOfProvider = StreamProvider.family<List<LedgerEntry>, int>(
  (ref, loanId) => ref.watch(lendingProvider).watchEntries(loanId),
);

final collectionsOfProvider = StreamProvider.family<List<Collection>, int>(
  (ref, loanId) => ref.watch(lendingProvider).watchCollectionsOf(loanId),
);

/// Month being viewed on the due sheet, as (year, month).
class DueMonthNotifier extends Notifier<(int, int)> {
  @override
  (int, int) build() {
    final n = DateTime.now();
    return (n.year, n.month);
  }

  void shift(int delta) {
    final i = state.$1 * 12 + (state.$2 - 1) + delta;
    state = (i ~/ 12, i % 12 + 1);
  }
}

final dueMonthProvider = NotifierProvider<DueMonthNotifier, (int, int)>(
  DueMonthNotifier.new,
);

/// Recomputed whenever the ledger changes.
final dueSheetProvider = FutureProvider.autoDispose<List<DueRow>>((ref) async {
  ref.watch(balancesProvider);
  final (y, m) = ref.watch(dueMonthProvider);
  final svc = ref.watch(lendingProvider);
  return await svc.hasSnapshot(y, m)
      ? svc.snapshotRows(y, m)
      : svc.dueSheet(y, m);
});

final dueFrozenProvider = FutureProvider.autoDispose<bool>((ref) async {
  ref.watch(balancesProvider);
  final (y, m) = ref.watch(dueMonthProvider);
  return ref.watch(lendingProvider).hasSnapshot(y, m);
});

/// Invalidate after changing backup settings.
final backupHealthProvider = FutureProvider.autoDispose<BackupHealth>(
  (ref) => AutoBackup().health(),
);
