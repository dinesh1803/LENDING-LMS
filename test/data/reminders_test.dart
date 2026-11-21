import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/data/app_database.dart';
import 'package:lms_app/data/lending.dart';
import 'package:lms_app/data/reminders.dart';

Loan loan(int id, int due) => Loan(id: id, borrowerId: 1, startDay: 0, dueDay: due, method: 0, repaymentMode: 0,
    accruedThroughDay: 0, status: 0, isOpeningBalance: false, createdAt: DateTime(2026), );

void main() {
  test('counts loans due per day, clamps to month end, skips zero balance', () {
    final loans = [loan(1, 5), loan(2, 5), loan(3, 31), loan(4, 6)];
    final bal = {1: const LoanBalance(100, 0), 2: const LoanBalance(0, 0), 3: const LoanBalance(100, 0), 4: const LoanBalance(100, 0)};
    final c = dueCounts(loans, bal, DateTime(2026, 2, 26), days: 4); // 26,27,28 Feb, 1 Mar
    expect(c, [0, 0, 1, 0]); // loan 3 clamps to 28 Feb
    final d = dueCounts(loans, bal, DateTime(2026, 3, 4), days: 3); // 4,5,6 Mar
    expect(d, [0, 1, 1]);
  });
}
