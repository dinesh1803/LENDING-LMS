import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/core/finance/due_date.dart';
import 'package:lms_app/core/finance/interest.dart';
import 'package:lms_app/core/finance/ledger.dart';
import 'package:lms_app/core/finance/money.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

// ₹1,00,000 = 10,000,000 paise. Expected values below are computed by hand.
const lakh = 10000000;

Cycle janCycle() =>
    Cycle(nominalStart: d(2027, 1, 5), accrueFrom: d(2027, 1, 5), end: d(2027, 2, 5));

int monthly(int principal, int bp, {List<PrincipalChange> ch = const []}) =>
    cycleInterest(
      method: InterestMethod.fullCycle,
      cycle: janCycle(),
      openingPrincipal: principal,
      changes: ch,
      rates: [RateTerm(d(2026, 1, 1), bp)],
    );

void main() {
  group('money', () {
    test('half-up rounding', () {
      expect(divRoundHalfUp(5, 2), 3);
      expect(divRoundHalfUp(1, 2), 1); // tie rounds up
      expect(divRoundHalfUp(1, 3), 0);
      expect(divRoundHalfUp(833250, 10000), 83); // 83.325
      expect(divRoundHalfUp(5000, 10000), 1); // 0.5
    });
    test('parsing and INR formatting', () {
      expect(rupeesToPaise('1,00,000'), lakh);
      expect(rupeesToPaise('₹12.5'), 1250);
      expect(percentToBp('2.5'), 250);
      expect(percentToBp('3'), 300);
      expect(formatInr(lakh), '₹1,00,000.00');
      expect(formatInr(123456789), '₹12,34,567.89');
      expect(formatInr(-50000, showPaise: false), '-₹500');
      expect(() => rupeesToPaise('abc'), throwsFormatException);
    });
  });

  group('full monthly cycle interest', () {
    test('1% / 2% / 3% on ₹1,00,000', () {
      expect(monthly(lakh, 100), 100000); // ₹1,000
      expect(monthly(lakh, 200), 200000); // ₹2,000
      expect(monthly(lakh, 300), 300000); // ₹3,000
    });
    test('two loans, same borrower, different rates and due days', () {
      expect(monthly(lakh, 200), 200000); // LN-001 2%
      expect(monthly(5000000, 300), 150000); // LN-002 ₹50,000 @ 3%
      final due5 = dueCycles(
          dueDay: 5, accruedThrough: d(2027, 1, 5), asOf: d(2027, 2, 12));
      final due10 = dueCycles(
          dueDay: 10, accruedThrough: d(2027, 1, 10), asOf: d(2027, 2, 12));
      expect(due5.map((c) => c.end), [d(2027, 2, 5)]);
      expect(due10.map((c) => c.end), [d(2027, 2, 10)]);
    });
    test('interest is on outstanding principal after repayment (₹90,000 @2%)',
        () {
      // ₹10,000 repaid in December, before the January cycle starts.
      final ch = [PrincipalChange(d(2026, 12, 20), -1000000)];
      expect(monthly(lakh, 200, ch: ch), 180000);
    });
    test('rounding edge cases', () {
      expect(monthly(3333, 250), 83);
      expect(monthly(1, 5000), 1);
      expect(monthly(10050, 250), 251);
    });
    test('repayment before / after due date only affects the next cycle', () {
      final ch = [PrincipalChange(d(2027, 1, 20), -1000000)];
      expect(monthly(lakh, 200, ch: ch), 200000); // same cycle unchanged
      final feb = Cycle(
          nominalStart: d(2027, 2, 5),
          accrueFrom: d(2027, 2, 5),
          end: d(2027, 3, 5));
      expect(
        cycleInterest(
          method: InterestMethod.fullCycle,
          cycle: feb,
          openingPrincipal: lakh,
          changes: ch,
          rates: [RateTerm(d(2026, 1, 1), 200)],
        ),
        180000,
      );
      // Repayment after the due date (Feb 6) does not touch the Feb 5 cycle.
      final late = [PrincipalChange(d(2027, 2, 6), -1000000)];
      expect(monthly(lakh, 200, ch: late), 200000);
    });
  });

  group('daily pro-rata interest', () {
    int pro(List<PrincipalChange> ch, List<RateTerm> rates) => cycleInterest(
          method: InterestMethod.dailyProRata,
          cycle: janCycle(),
          openingPrincipal: lakh,
          changes: ch,
          rates: rates,
        );
    final r2 = [RateTerm(d(2026, 1, 1), 200)];
    test('no change equals the monthly interest', () {
      expect(pro([], r2), 200000);
    });
    test('mid-cycle repayment: 15 days @₹1L + 16 days @₹90k', () {
      // (1e7*200*15 + 9e6*200*16) / (10000*31) = 189677.4 -> 189677
      expect(pro([PrincipalChange(d(2027, 1, 20), -1000000)], r2), 189677);
    });
    test('backdated payment lowers interest from its effective date', () {
      // (1e7*200*5 + 9e6*200*26) / 310000 = 183225.8 -> 183226
      expect(pro([PrincipalChange(d(2027, 1, 10), -1000000)], r2), 183226);
    });
    test('rate change inside cycle is applied from its effective date', () {
      // (1e7*200*15 + 1e7*300*16) / 310000 = 251612.9 -> 251613
      final rates = [RateTerm(d(2026, 1, 1), 200), RateTerm(d(2027, 1, 20), 300)];
      expect(pro([], rates), 251613);
    });
  });

  group('interest rate changes (full cycle)', () {
    test('new rate applies only to cycles starting on/after effective date',
        () {
      final rates = [RateTerm(d(2026, 1, 1), 200), RateTerm(d(2027, 2, 5), 300)];
      int run(Cycle c) => cycleInterest(
            method: InterestMethod.fullCycle,
            cycle: c,
            openingPrincipal: lakh,
            changes: [],
            rates: rates,
          );
      expect(run(janCycle()), 200000);
      expect(
          run(Cycle(
              nominalStart: d(2027, 2, 5),
              accrueFrom: d(2027, 2, 5),
              end: d(2027, 3, 5))),
          300000);
    });
  });

  group('due dates', () {
    test('February, leap year, 30-day months, fixed days', () {
      expect(dueDateFor(2027, 2, 31), d(2027, 2, 28));
      expect(dueDateFor(2027, 2, 29), d(2027, 2, 28));
      expect(dueDateFor(2028, 2, 31), d(2028, 2, 29));
      expect(dueDateFor(2028, 2, 29), d(2028, 2, 29));
      expect(dueDateFor(2027, 4, 31), d(2027, 4, 30));
      expect(dueDateFor(2027, 7, 5), d(2027, 7, 5));
      expect(() => dueDateFor(2027, 1, 32), throwsRangeError);
    });
    test('next due follows the calendar, not +30 days', () {
      expect(nextDueAfter(d(2027, 1, 31), 31), d(2027, 2, 28));
      expect(nextDueAfter(d(2027, 2, 28), 31), d(2027, 3, 31));
      expect(nextDueAfter(d(2027, 12, 5), 5), d(2028, 1, 5));
      final ends = dueCycles(
              dueDay: 31, accruedThrough: d(2027, 1, 31), asOf: d(2027, 4, 30))
          .map((c) => c.end);
      expect(ends, [d(2027, 2, 28), d(2027, 3, 31), d(2027, 4, 30)]);
    });
  });

  group('accrual planning', () {
    test('already-posted periods are never generated twice', () {
      final all = dueCycles(
          dueDay: 5, accruedThrough: d(2027, 1, 5), asOf: d(2027, 4, 10));
      expect(all.map((c) => c.end), [d(2027, 2, 5), d(2027, 3, 5), d(2027, 4, 5)]);
      final again = dueCycles(
        dueDay: 5,
        accruedThrough: d(2027, 1, 5),
        asOf: d(2027, 4, 10),
        alreadyPostedEnds: {d(2027, 2, 5), d(2027, 3, 5)},
      );
      expect(again.map((c) => c.end), [d(2027, 4, 5)]);
    });
    test('migrated loan accrues nothing before the chosen start', () {
      expect(
        dueCycles(dueDay: 5, accruedThrough: d(2027, 1, 20), asOf: d(2027, 2, 4)),
        isEmpty,
      );
    });
  });

  group('ledger', () {
    LedgerEntry e(String id, TxType t, int amt, DateTime date, {String? rev}) =>
        LedgerEntry(
            id: id,
            loanId: 'LN-001',
            type: t,
            amountPaise: amt,
            effectiveDate: date,
            reversesId: rev);

    test('opening principal and pending interest stay separate', () {
      final b = balanceFromLedger([
        e('1', TxType.openingPrincipal, 8000000, d(2027, 1, 1)),
        e('2', TxType.openingInterest, 400000, d(2027, 1, 1)),
      ]);
      expect(b.principal, 8000000);
      expect(b.interest, 400000);
    });
    test('unpaid interest carries forward without compounding', () {
      // Pending 4,000 + new accrual on principal only (2% of 1,00,000).
      final accrual = monthly(lakh, 200);
      final b = balanceFromLedger([
        e('1', TxType.openingPrincipal, lakh, d(2027, 1, 1)),
        e('2', TxType.openingInterest, 400000, d(2027, 1, 1)),
        e('3', TxType.interestAccrual, accrual, d(2027, 2, 5)),
      ]);
      expect(b.interest, 600000);
      expect(b.principal, lakh);
    });
    test('partial interest and partial principal collection', () {
      final bal = const Balance(principal: lakh, interest: 600000);
      final a = allocatePayment(
          balance: bal, interestPaise: 250000, principalPaise: 1000000);
      expect(a.interest, 250000);
      expect(a.principal, 1000000);
      final after = balanceFromLedger([
        e('1', TxType.openingPrincipal, lakh, d(2027, 1, 1)),
        e('2', TxType.openingInterest, 600000, d(2027, 1, 1)),
        e('3', TxType.interestCollection, a.interest, d(2027, 2, 5)),
        e('4', TxType.principalRepayment, a.principal, d(2027, 2, 5)),
      ]);
      expect(after.interest, 350000);
      expect(after.principal, 9000000);
    });
    test('allocation never lets interest reduce principal or overpay', () {
      final bal = const Balance(principal: 1000, interest: 500);
      expect(() => allocatePayment(balance: bal, interestPaise: 600, principalPaise: 0),
          throwsA(isA<PostingException>()));
      expect(() => allocatePayment(balance: bal, interestPaise: 0, principalPaise: 1001),
          throwsA(isA<PostingException>()));
      expect(() => allocatePayment(balance: bal, interestPaise: 0, principalPaise: 0),
          throwsA(isA<PostingException>()));
    });
    test('reversal restores balances and keeps the original row', () {
      final entries = [
        e('1', TxType.openingPrincipal, lakh, d(2027, 1, 1)),
        e('2', TxType.openingInterest, 400000, d(2027, 1, 1)),
        e('3', TxType.interestCollection, 400000, d(2027, 2, 5)),
        e('4', TxType.reversal, 0, d(2027, 2, 6), rev: '3'),
      ];
      final b = balanceFromLedger(entries);
      expect(b.interest, 400000);
      expect(entries.length, 4); // nothing deleted
    });
    test('as-of balance for backdated views', () {
      final entries = [
        e('1', TxType.openingPrincipal, lakh, d(2027, 1, 1)),
        e('2', TxType.principalRepayment, 1000000, d(2027, 1, 20)),
      ];
      expect(balanceFromLedger(entries, asOf: d(2027, 1, 10)).principal, lakh);
      expect(balanceFromLedger(entries, asOf: d(2027, 1, 20)).principal, 9000000);
    });
    test('full closure, closed-loan behaviour', () {
      expect(canClose(const Balance(principal: 0, interest: 0)), isTrue);
      expect(canClose(const Balance(principal: 1, interest: 0)), isFalse);
      expect(canClose(const Balance(principal: 0, interest: 1)), isFalse);
      expect(
        () => allocatePayment(
            balance: const Balance(principal: 0, interest: 0),
            interestPaise: 1,
            principalPaise: 0,
            loanActive: false),
        throwsA(isA<PostingException>()),
      );
    });
  });

  group('fixed monthly principal', () {
    test('instalment, carry-over and cap at outstanding', () {
      expect(scheduledPrincipalDue(
          monthlyPaise: 500000, carriedOverPaise: 0, outstandingPrincipal: lakh), 500000);
      expect(scheduledPrincipalDue(
          monthlyPaise: 500000, carriedOverPaise: 500000, outstandingPrincipal: lakh), 1000000);
      expect(scheduledPrincipalDue(
          monthlyPaise: 500000, carriedOverPaise: 0, outstandingPrincipal: 300000), 300000);
    });
    test('extra repayment is split without double counting', () {
      var s = splitPrincipalPayment(paid: 800000, scheduledDue: 500000);
      expect((s.scheduled, s.voluntary), (500000, 300000));
      s = splitPrincipalPayment(paid: 200000, scheduledDue: 500000);
      expect((s.scheduled, s.voluntary), (200000, 0));
    });
  });
}
