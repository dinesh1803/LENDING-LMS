import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';
import '../data/repositories.dart';
import '../data/tables.dart';

final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('override databaseProvider in main()'),
);

final borrowerRepoProvider =
    Provider((ref) => BorrowerRepository(ref.watch(databaseProvider)));
final groupRepoProvider =
    Provider((ref) => GroupRepository(ref.watch(databaseProvider)));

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
  }) =>
      BorrowerFilter(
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
  void setQuery(String q) => state = state.copyWith(query: q, limit: BorrowerFilter.pageSize);
  void setGroup(GroupFilter g) => state = state.copyWith(group: g, limit: BorrowerFilter.pageSize);
  void setStatus(BorrowerStatus s) => state = state.copyWith(status: s, limit: BorrowerFilter.pageSize);
  void loadMore() => state = state.copyWith(limit: state.limit + BorrowerFilter.pageSize);
}

final borrowerFilterProvider =
    NotifierProvider<BorrowerFilterNotifier, BorrowerFilter>(
        BorrowerFilterNotifier.new);

final borrowersProvider = StreamProvider<List<BorrowerRow>>((ref) {
  final f = ref.watch(borrowerFilterProvider);
  return ref.watch(borrowerRepoProvider).watch(
        query: f.query,
        group: f.group,
        status: f.status,
        limit: f.limit,
      );
});

final borrowerCountProvider = StreamProvider<int>(
    (ref) => ref.watch(borrowerRepoProvider).watchCount());

final groupSummariesProvider = StreamProvider<List<GroupSummary>>(
    (ref) => ref.watch(groupRepoProvider).watchSummaries());

final activeGroupsProvider = StreamProvider<List<BorrowerGroup>>(
    (ref) => ref.watch(groupRepoProvider).watchActive());

final ungroupedCountProvider = StreamProvider<int>(
    (ref) => ref.watch(groupRepoProvider).watchUngroupedCount());
