import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/format.dart';
import '../../app/providers.dart';
import '../../app/widgets.dart';
import '../../core/finance/interest.dart';
import '../../core/finance/money.dart';
import '../../data/tables.dart';

class LoanFormPage extends ConsumerStatefulWidget {
  const LoanFormPage({super.key, required this.borrowerId});
  final int borrowerId;
  @override
  ConsumerState<LoanFormPage> createState() => _LoanFormPageState();
}

class _LoanFormPageState extends ConsumerState<LoanFormPage> {
  final _form = GlobalKey<FormState>();
  final _principal = TextEditingController();
  final _pending = TextEditingController();
  final _rate = TextEditingController();
  final _dueDay = TextEditingController();
  final _monthly = TextEditingController();
  final _notes = TextEditingController();
  DateTime _start = DateTime.now();
  bool _opening = false;
  InterestMethod _method = InterestMethod.fullCycle;
  RepaymentMode _mode = RepaymentMode.flexible;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_principal, _pending, _rate, _dueDay, _monthly, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _money(String? v, {bool required = true}) {
    if (v == null || v.trim().isEmpty) return required ? 'Required' : null;
    try {
      rupeesToPaise(v);
      return null;
    } on FormatException {
      return 'Enter a valid amount';
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(lendingProvider)
          .createLoan(
            borrowerId: widget.borrowerId,
            startDate: _start,
            dueDay: int.parse(_dueDay.text.trim()),
            rateBp: percentToBp(_rate.text),
            method: _method,
            repaymentMode: _mode,
            monthlyPrincipalPaise: _mode == RepaymentMode.flexible
                ? null
                : rupeesToPaise(_monthly.text),
            principalPaise: rupeesToPaise(_principal.text),
            openingInterestPaise: _pending.text.trim().isEmpty
                ? 0
                : rupeesToPaise(_pending.text),
            isOpeningBalance: _opening,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showError(context, e);
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('New loan')),
      body: Form(
        key: _form,
        child: ListView(
          padding: kPagePadding.copyWith(top: 8, bottom: 32),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Existing loan from my notebook'),
              subtitle: const Text(
                'Enter today\'s balances. No history is invented.',
              ),
              value: _opening,
              onChanged: (v) => setState(() => _opening = v),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _principal,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: _opening
                    ? 'Outstanding principal (₹)'
                    : 'Loan amount (₹)',
              ),
              validator: _money,
            ),
            if (_opening) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _pending,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Pending interest (₹)',
                  helperText: 'Kept separate from principal',
                ),
                validator: (v) => _money(v, required: false),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _rate,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Interest rate (% per month)',
              ),
              validator: (v) {
                try {
                  return percentToBp(v ?? '') > 0 ? null : 'Must be above 0';
                } on FormatException {
                  return 'Enter a valid rate, e.g. 2 or 2.5';
                }
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_opening ? 'Balance as of' : 'Start date'),
              subtitle: Text(fmtDate(_start)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _start,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => _start = d);
              },
            ),
            TextFormField(
              controller: _dueDay,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Due day of month (1-31)',
                helperText: 'Short months use the last day',
              ),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return n == null || n < 1 || n > 31 ? 'Enter 1 to 31' : null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<InterestMethod>(
              initialValue: _method,
              decoration: const InputDecoration(labelText: 'Interest method'),
              items: const [
                DropdownMenuItem(
                  value: InterestMethod.fullCycle,
                  child: Text('Full cycle (whole month)'),
                ),
                DropdownMenuItem(
                  value: InterestMethod.dailyProRata,
                  child: Text('Daily pro-rata'),
                ),
              ],
              onChanged: (v) => setState(() => _method = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<RepaymentMode>(
              initialValue: _mode,
              decoration: const InputDecoration(
                labelText: 'Principal repayment',
              ),
              items: const [
                DropdownMenuItem(
                  value: RepaymentMode.flexible,
                  child: Text('Flexible (any time)'),
                ),
                DropdownMenuItem(
                  value: RepaymentMode.fixedMonthly,
                  child: Text('Fixed monthly'),
                ),
                DropdownMenuItem(
                  value: RepaymentMode.fixedPlusExtra,
                  child: Text('Fixed + extra'),
                ),
              ],
              onChanged: (v) => setState(() => _mode = v!),
            ),
            if (_mode != RepaymentMode.flexible) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _monthly,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Monthly principal (₹)',
                ),
                validator: _money,
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            Text(
              'Interest is charged on outstanding principal only and never on pending interest.',
              style: t.textTheme.bodySmall?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(_saving ? 'Saving…' : 'Create loan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
