import 'due_date.dart';
import 'money.dart';

enum TxType {
  openingPrincipal,
  openingInterest,
  interestAccrual,
  interestCollection,
  principalRepayment,
  interestAdjustment, // signed amount
  principalAdjustment, // signed amount
  reversal,
}

/// An immutable posted ledger row. Amounts are positive except for the two
/// adjustment types, which are signed.
class LedgerEntry {
  LedgerEntry({
    required this.id,
    required this.loanId,
    required this.type,
    required this.amountPaise,
    required DateTime effectiveDate,
    this.reversesId,
  }) : effectiveDate = dateOnly(effectiveDate);

  final String id;
  final String loanId;
  final TxType type;
  final Paise amountPaise;
  final DateTime effectiveDate;

  /// For [TxType.reversal]: the id of the entry being reversed.
  final String? reversesId;
}

class Balance {
  const Balance({required this.principal, required this.interest});
  final Paise principal;
  final Paise interest;
  Paise get total => principal + interest;
  bool get isSettled => principal == 0 && interest == 0;

  @override
  String toString() => 'Balance(principal: $principal, interest: $interest)';
}

({Paise dPrincipal, Paise dInterest}) _effect(LedgerEntry e) {
  switch (e.type) {
    case TxType.openingPrincipal:
      return (dPrincipal: e.amountPaise, dInterest: 0);
    case TxType.openingInterest:
    case TxType.interestAccrual:
      return (dPrincipal: 0, dInterest: e.amountPaise);
    case TxType.interestCollection:
      return (dPrincipal: 0, dInterest: -e.amountPaise);
    case TxType.principalRepayment:
      return (dPrincipal: -e.amountPaise, dInterest: 0);
    case TxType.interestAdjustment:
      return (dPrincipal: 0, dInterest: e.amountPaise);
    case TxType.principalAdjustment:
      return (dPrincipal: e.amountPaise, dInterest: 0);
    case TxType.reversal:
      return (dPrincipal: 0, dInterest: 0);
  }
}

/// Reconstructs a loan's balance from its ledger. A reversal cancels exactly
/// the entry it references; the original row is kept for the audit trail.
/// Optionally restricted to entries effective on or before [asOf].
Balance balanceFromLedger(Iterable<LedgerEntry> entries, {DateTime? asOf}) {
  final cutoff = asOf == null ? null : dateOnly(asOf);
  final reversed = <String>{
    for (final e in entries)
      if (e.type == TxType.reversal && e.reversesId != null) e.reversesId!,
  };
  var principal = 0;
  var interest = 0;
  for (final e in entries) {
    if (e.type == TxType.reversal || reversed.contains(e.id)) continue;
    if (cutoff != null && e.effectiveDate.isAfter(cutoff)) continue;
    final fx = _effect(e);
    principal += fx.dPrincipal;
    interest += fx.dInterest;
  }
  return Balance(principal: principal, interest: interest);
}

class PostingException implements Exception {
  PostingException(this.message);
  final String message;
  @override
  String toString() => 'PostingException: $message';
}

/// Validates a collection and returns the explicit allocation. Interest can
/// never silently reduce principal and vice versa.
({Paise interest, Paise principal}) allocatePayment({
  required Balance balance,
  required Paise interestPaise,
  required Paise principalPaise,
  bool loanActive = true,
}) {
  if (!loanActive) throw PostingException('Loan is closed');
  if (interestPaise < 0 || principalPaise < 0) {
    throw PostingException('Amounts cannot be negative');
  }
  if (interestPaise == 0 && principalPaise == 0) {
    throw PostingException('Nothing to collect');
  }
  if (interestPaise > balance.interest) {
    throw PostingException('Interest collected exceeds pending interest');
  }
  if (principalPaise > balance.principal) {
    throw PostingException('Principal collected exceeds outstanding principal');
  }
  return (interest: interestPaise, principal: principalPaise);
}

/// A loan may only be closed when nothing is outstanding.
bool canClose(Balance balance) => balance.isSettled;

/// Principal due on a fixed-principal schedule: this month's instalment plus
/// any unpaid earlier instalments, never more than what is outstanding.
Paise scheduledPrincipalDue({
  required Paise monthlyPaise,
  required Paise carriedOverPaise,
  required Paise outstandingPrincipal,
}) {
  final due = monthlyPaise + carriedOverPaise;
  return due > outstandingPrincipal ? outstandingPrincipal : due;
}

/// Splits a principal receipt into the scheduled instalment and a voluntary
/// extra so one payment is never counted twice.
({Paise scheduled, Paise voluntary}) splitPrincipalPayment({
  required Paise paid,
  required Paise scheduledDue,
}) {
  final scheduled = paid < scheduledDue ? paid : scheduledDue;
  return (scheduled: scheduled, voluntary: paid - scheduled);
}
