import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart';

import 'app_database.dart';
import 'tables.dart';

/// Stable, human-readable borrower code. Ids are never reused.
String borrowerCode(int id) => 'B-${id.toString().padLeft(4, '0')}';

class ValidationException implements Exception {
  ValidationException(this.message);
  final String message;
  @override
  String toString() => message;
}

class BorrowerRow {
  const BorrowerRow(this.borrower, this.groupName);
  final Borrower borrower;
  final String? groupName;
  String get code => borrowerCode(borrower.id);
}

/// Filter by group: [any] = no filter, [ungrouped] = borrowers with no group,
/// otherwise a specific group id.
class GroupFilter {
  const GroupFilter._(this.kind, this.groupId);
  const GroupFilter.any() : this._(0, null);
  const GroupFilter.ungrouped() : this._(1, null);
  const GroupFilter.group(int id) : this._(2, id);
  final int kind;
  final int? groupId;
}

class GroupSummary {
  const GroupSummary(this.group, this.borrowerCount);
  final BorrowerGroup group;
  final int borrowerCount;
}

class BorrowerRepository {
  BorrowerRepository(this._db);
  final AppDatabase _db;

  Future<void> _audit(
    String action,
    int id,
    Map<String, Object?> detail,
  ) async {
    await _db
        .into(_db.auditLogs)
        .insert(
          AuditLogsCompanion.insert(
            entity: 'borrower',
            entityId: id,
            action: action,
            detail: Value(jsonEncode(detail)),
            at: DateTime.now(),
          ),
        );
  }

  /// Live, paginated list. Increase [limit] to load more (keyset-free but
  /// index-backed; fine for 10k rows).
  Stream<List<BorrowerRow>> watch({
    String query = '',
    GroupFilter group = const GroupFilter.any(),
    BorrowerStatus status = BorrowerStatus.active,
    int limit = 50,
  }) {
    final q = _db.select(_db.borrowers).join([
      leftOuterJoin(
        _db.borrowerGroups,
        _db.borrowerGroups.id.equalsExp(_db.borrowers.groupId),
      ),
    ]);
    q.where(_db.borrowers.status.equalsValue(status));
    switch (group.kind) {
      case 1:
        q.where(_db.borrowers.groupId.isNull());
      case 2:
        q.where(_db.borrowers.groupId.equals(group.groupId!));
    }
    final term = query.trim().replaceAll(RegExp(r'[%_\\]'), '');
    if (term.isNotEmpty) {
      final like = '%$term%';
      final codeNum = int.tryParse(
        term.toUpperCase().replaceFirst(RegExp(r'^B-?'), ''),
      );
      Expression<bool> cond =
          _db.borrowers.name.like(like) |
          _db.borrowers.mobile.like(like) |
          _db.borrowers.alternateMobile.like(like);
      if (codeNum != null) cond = cond | _db.borrowers.id.equals(codeNum);
      q.where(cond);
    }
    q.orderBy([OrderingTerm.asc(_db.borrowers.name)]);
    q.limit(limit);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          BorrowerRow(
            r.readTable(_db.borrowers),
            r.readTableOrNull(_db.borrowerGroups)?.name,
          ),
      ],
    );
  }

  Future<Borrower?> byId(int id) => (_db.select(
    _db.borrowers,
  )..where((b) => b.id.equals(id))).getSingleOrNull();

  Stream<int> watchCount({BorrowerStatus status = BorrowerStatus.active}) {
    final c = _db.borrowers.id.count();
    final q = _db.selectOnly(_db.borrowers)
      ..addColumns([c])
      ..where(_db.borrowers.status.equalsValue(status));
    return q.watchSingle().map((r) => r.read(c) ?? 0);
  }

  Future<List<Borrower>> findByMobile(String mobile) =>
      (_db.select(_db.borrowers)..where(
            (b) => b.mobile.equals(mobile) | b.alternateMobile.equals(mobile),
          ))
          .get();

  static String? _clean(String? s) {
    final t = s?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  static String? _validMobile(String? raw) {
    final m = _clean(raw);
    if (m == null) return null;
    final digits = m.replaceAll(RegExp(r'[\s\-+]'), '');
    if (!RegExp(r'^\d{7,15}$').hasMatch(digits)) {
      throw ValidationException('Enter a valid mobile number');
    }
    return digits;
  }

  Future<int> create({
    required String name,
    String? mobile,
    String? alternateMobile,
    String? address,
    String? notes,
    int? groupId,
  }) async {
    final n = name.trim();
    if (n.isEmpty) throw ValidationException('Name is required');
    final now = DateTime.now();
    return _db.transaction(() async {
      final id = await _db
          .into(_db.borrowers)
          .insert(
            BorrowersCompanion.insert(
              name: n,
              mobile: Value(_validMobile(mobile)),
              alternateMobile: Value(_validMobile(alternateMobile)),
              address: Value(_clean(address)),
              notes: Value(_clean(notes)),
              groupId: Value(groupId),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _audit('create', id, {'name': n, 'groupId': groupId});
      return id;
    });
  }

  Future<void> update(
    int id, {
    required String name,
    String? mobile,
    String? alternateMobile,
    String? address,
    String? notes,
    int? groupId,
  }) async {
    final n = name.trim();
    if (n.isEmpty) throw ValidationException('Name is required');
    await _db.transaction(() async {
      final before = await byId(id);
      if (before == null) throw ValidationException('Borrower not found');
      await (_db.update(_db.borrowers)..where((b) => b.id.equals(id))).write(
        BorrowersCompanion(
          name: Value(n),
          mobile: Value(_validMobile(mobile)),
          alternateMobile: Value(_validMobile(alternateMobile)),
          address: Value(_clean(address)),
          notes: Value(_clean(notes)),
          groupId: Value(groupId),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _audit('update', id, {
        'name': [before.name, n],
        if (before.groupId != groupId) 'groupId': [before.groupId, groupId],
      });
    });
  }

  /// Moving groups only changes the assignment; loans/ledger are untouched.
  Future<void> moveToGroup(int id, int? groupId) async {
    await _db.transaction(() async {
      final before = await byId(id);
      if (before == null) return;
      await (_db.update(_db.borrowers)..where((b) => b.id.equals(id))).write(
        BorrowersCompanion(
          groupId: Value(groupId),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _audit('move_group', id, {'from': before.groupId, 'to': groupId});
    });
  }

  Future<void> setStatus(int id, BorrowerStatus status) async {
    await _db.transaction(() async {
      await (_db.update(_db.borrowers)..where((b) => b.id.equals(id))).write(
        BorrowersCompanion(
          status: Value(status),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _audit(
        status == BorrowerStatus.archived ? 'archive' : 'restore',
        id,
        {},
      );
    });
  }
}

class GroupRepository {
  GroupRepository(this._db);
  final AppDatabase _db;

  Future<void> _audit(String action, int id, Map<String, Object?> detail) => _db
      .into(_db.auditLogs)
      .insert(
        AuditLogsCompanion.insert(
          entity: 'group',
          entityId: id,
          action: action,
          detail: Value(jsonEncode(detail)),
          at: DateTime.now(),
        ),
      );

  Stream<List<GroupSummary>> watchSummaries({bool includeArchived = false}) {
    final count = _db.borrowers.id.count();
    final q = _db.select(_db.borrowerGroups).join([
      leftOuterJoin(
        _db.borrowers,
        _db.borrowers.groupId.equalsExp(_db.borrowerGroups.id) &
            _db.borrowers.status.equalsValue(BorrowerStatus.active),
      ),
    ]);
    q.groupBy([_db.borrowerGroups.id]);
    q.addColumns([count]);
    if (!includeArchived) q.where(_db.borrowerGroups.archived.equals(false));
    q.orderBy([OrderingTerm.asc(_db.borrowerGroups.name)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          GroupSummary(r.readTable(_db.borrowerGroups), r.read(count) ?? 0),
      ],
    );
  }

  Stream<int> watchUngroupedCount() {
    final c = _db.borrowers.id.count();
    final q = _db.selectOnly(_db.borrowers)
      ..addColumns([c])
      ..where(
        _db.borrowers.groupId.isNull() &
            _db.borrowers.status.equalsValue(BorrowerStatus.active),
      );
    return q.watchSingle().map((r) => r.read(c) ?? 0);
  }

  Stream<List<BorrowerGroup>> watchActive() =>
      (_db.select(_db.borrowerGroups)
            ..where((g) => g.archived.equals(false))
            ..orderBy([(g) => OrderingTerm.asc(g.name)]))
          .watch();

  Future<void> _ensureUniqueName(String name, {int? exceptId}) async {
    final rows = await (_db.select(
      _db.borrowerGroups,
    )..where((g) => g.name.lower().equals(name.toLowerCase()))).get();
    if (rows.any((g) => g.id != exceptId)) {
      throw ValidationException('A group named "$name" already exists');
    }
  }

  Future<int> create(String name, {String? description}) async {
    final n = name.trim();
    if (n.isEmpty) throw ValidationException('Group name is required');
    return _db.transaction(() async {
      await _ensureUniqueName(n);
      final now = DateTime.now();
      final id = await _db
          .into(_db.borrowerGroups)
          .insert(
            BorrowerGroupsCompanion.insert(
              name: n,
              description: Value(
                description?.trim().isEmpty ?? true
                    ? null
                    : description!.trim(),
              ),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _audit('create', id, {'name': n});
      return id;
    });
  }

  Future<void> rename(int id, String name) async {
    final n = name.trim();
    if (n.isEmpty) throw ValidationException('Group name is required');
    await _db.transaction(() async {
      await _ensureUniqueName(n, exceptId: id);
      await (_db.update(
        _db.borrowerGroups,
      )..where((g) => g.id.equals(id))).write(
        BorrowerGroupsCompanion(
          name: Value(n),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _audit('rename', id, {'name': n});
    });
  }

  Future<void> setArchived(int id, bool archived) async {
    await _db.transaction(() async {
      await (_db.update(
        _db.borrowerGroups,
      )..where((g) => g.id.equals(id))).write(
        BorrowerGroupsCompanion(
          archived: Value(archived),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _audit(archived ? 'archive' : 'restore', id, {});
    });
  }
}

/// Document list entry: everything except the bytes.
class BorrowerDoc {
  const BorrowerDoc(this.id, this.name, this.mime, this.size, this.createdAt);
  final int id, size;
  final String name;
  final String? mime;
  final DateTime createdAt;
  bool get isImage => (mime ?? '').startsWith('image/');
}

/// Profile photo and documents of a borrower. Bytes live in the database, so
/// backups carry them.
class BorrowerFileRepository {
  BorrowerFileRepository(this._db);
  final AppDatabase _db;

  static const maxDocBytes = 10 * 1024 * 1024;
  static const maxPhotoBytes = 2 * 1024 * 1024;
  static const maxDocsPerBorrower = 30;

  Future<void> _audit(int id, String action, Map<String, Object?> d) => _db
      .into(_db.auditLogs)
      .insert(
        AuditLogsCompanion.insert(
          entity: 'borrower',
          entityId: id,
          action: action,
          detail: Value(jsonEncode(d)),
          at: DateTime.now(),
        ),
      );

  Stream<Uint8List?> watchPhoto(int borrowerId) =>
      (_db.select(_db.borrowerFiles)
            ..where((f) => f.borrowerId.equals(borrowerId) & f.kind.equals(0))
            ..limit(1))
          .watch()
          .map((r) => r.isEmpty ? null : r.first.data);

  Future<void> setPhoto(int borrowerId, Uint8List bytes) async {
    if (bytes.isEmpty) throw ValidationException('Empty image');
    if (bytes.length > maxPhotoBytes) {
      throw ValidationException('Photo is too large (max 2 MB)');
    }
    await _db.transaction(() async {
      await (_db.delete(
        _db.borrowerFiles,
      )..where((f) => f.borrowerId.equals(borrowerId) & f.kind.equals(0))).go();
      await _db
          .into(_db.borrowerFiles)
          .insert(
            BorrowerFilesCompanion.insert(
              borrowerId: borrowerId,
              kind: 0,
              name: 'photo',
              mime: const Value('image/jpeg'),
              data: bytes,
              createdAt: DateTime.now(),
            ),
          );
      await _audit(borrowerId, 'photo_set', {'bytes': bytes.length});
    });
  }

  Future<void> removePhoto(int borrowerId) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.borrowerFiles,
      )..where((f) => f.borrowerId.equals(borrowerId) & f.kind.equals(0))).go();
      await _audit(borrowerId, 'photo_removed', {});
    });
  }

  Stream<List<BorrowerDoc>> watchDocs(int borrowerId) {
    final f = _db.borrowerFiles;
    final size = f.data.length;
    final q = _db.selectOnly(f)
      ..addColumns([f.id, f.name, f.mime, f.createdAt, size])
      ..where(f.borrowerId.equals(borrowerId) & f.kind.equals(1))
      ..orderBy([OrderingTerm.desc(f.createdAt), OrderingTerm.desc(f.id)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          BorrowerDoc(
            r.read(f.id)!,
            r.read(f.name)!,
            r.read(f.mime),
            r.read(size) ?? 0,
            r.read(f.createdAt)!,
          ),
      ],
    );
  }

  Future<int> addDoc(
    int borrowerId, {
    required String name,
    String? mime,
    required Uint8List bytes,
  }) async {
    final n = name.trim();
    if (n.isEmpty) throw ValidationException('Document name is required');
    if (n.length > 120) throw ValidationException('Name is too long');
    if (bytes.isEmpty) throw ValidationException('The file is empty');
    if (bytes.length > maxDocBytes) {
      throw ValidationException('File is too large (max 10 MB)');
    }
    return _db.transaction(() async {
      final count =
          await (_db.selectOnly(_db.borrowerFiles)
                ..addColumns([_db.borrowerFiles.id.count()])
                ..where(
                  _db.borrowerFiles.borrowerId.equals(borrowerId) &
                      _db.borrowerFiles.kind.equals(1),
                ))
              .map((r) => r.read(_db.borrowerFiles.id.count()) ?? 0)
              .getSingle();
      if (count >= maxDocsPerBorrower) {
        throw ValidationException(
          'Up to $maxDocsPerBorrower documents per borrower',
        );
      }
      final id = await _db
          .into(_db.borrowerFiles)
          .insert(
            BorrowerFilesCompanion.insert(
              borrowerId: borrowerId,
              kind: 1,
              name: n,
              mime: Value(mime),
              data: bytes,
              createdAt: DateTime.now(),
            ),
          );
      await _audit(borrowerId, 'doc_added', {
        'name': n,
        'bytes': bytes.length,
      });
      return id;
    });
  }

  Future<Uint8List?> docBytes(int id) async {
    final r =
        await (_db.select(_db.borrowerFiles)
              ..where((f) => f.id.equals(id) & f.kind.equals(1)))
            .getSingleOrNull();
    return r?.data;
  }

  Future<void> renameDoc(int id, String name) async {
    final n = name.trim();
    if (n.isEmpty) throw ValidationException('Document name is required');
    if (n.length > 120) throw ValidationException('Name is too long');
    await (_db.update(_db.borrowerFiles)
          ..where((f) => f.id.equals(id) & f.kind.equals(1)))
        .write(BorrowerFilesCompanion(name: Value(n)));
  }

  Future<void> deleteDoc(int id) async {
    await _db.transaction(() async {
      final r =
          await (_db.select(_db.borrowerFiles)
                ..where((f) => f.id.equals(id) & f.kind.equals(1)))
              .getSingleOrNull();
      if (r == null) return;
      await (_db.delete(_db.borrowerFiles)..where((f) => f.id.equals(id))).go();
      await _audit(r.borrowerId, 'doc_deleted', {'name': r.name});
    });
  }
}
