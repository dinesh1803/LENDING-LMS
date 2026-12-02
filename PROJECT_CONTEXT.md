# Personal Lending Management System — project context

Single-owner, offline-first Flutter Android app replacing handwritten notebooks of ~200 borrowers; must scale to 10,000+ borrowers / 50,000+ transactions. Zero cost (no Google Cloud). Production use by the owner.

## Business rules (never break)
- Interest on **outstanding principal only**, no compounding. No duplicate accrual.
- Append-only ledger; corrections are reversals. Money = integer paise (`Paise`, `RateBp`); dates = integer day numbers (days since 1970-01-01 UTC).
- Honest reporting; Hindi/Tamil names must render in PDFs (Noto fonts bundled in assets/fonts).

## Stack
Flutter 3.50.1 / Dart 3.14; Drift 2.35.4 + sqlite3 3.9.1 (SQLite3MultipleCiphers, 256-bit key in Keystore); flutter_riverpod ^3.5 (Notifier); go_router ^18; animations; flutter_secure_storage; UI import `package:material_ui/material_ui.dart`. Also: cryptography, share_plus (`SharePlus.instance.share`), file_picker ^13.4, image_picker (new), local_auth ^3, excel, archive, pdf, printing, saf_stream, saf_util, flutter_local_notifications, timezone, url_launcher.

## Layout
`lib/app` (theme, router, providers, widgets, borrower_avatar), `lib/core` (finance math, temp_files sweeper), `lib/data` (tables, app_database, lending, repositories, reports, importer, backup, auto_backup, reminders), `lib/features/*` (borrowers, dashboard, due, groups, import, loans, reports, security, settings, shell). Tests: `test/data`, `test/finance`, `test/ui` (no test/core).

## Ledger
TxType: 0 openingPrincipal, 1 openingInterest, 2 interestAccrual, 3 interestCollection, 4 principalRepayment, 5 interestAdjustment, 6 principalAdjustment, 7 reversal. DB triggers block ledger UPDATE/DELETE; unique indexes `uq_accrual_period`, `uq_reversal_once`.

## Backup / restore
- File: "LMSB1" | salt | nonce | AES-256-GCM, PBKDF2 200k. `allowBackup=false`.
- Restore is staged (`lms.db.restore`) and swapped on next start by `applyPendingRestore` (re-runnable; old DB kept as `lms.db.before-restore` + its key until deleted by hand).
- Drive backup = user picks a Drive folder via SAF; passphrase in secure storage; runs at most every 20h on app start/pause; keeps 7 files `lms-backup-YYYY-MM-DD.lmsbackup`. Not a true background scheduler.

## PIN lock
Gates UI only, fails closed. 5 free tries, then 30s..16min delay (wall clock + in-process Stopwatch). Hard stop at 10 wrong tries (only once device unlock has worked). Device unlock (fingerprint/screen lock) is the recovery path. PIN or device unlock required before: turn off PIN, backup, auto-backup change, restore. FLAG_SECURE set in MainActivity. `PinStore.resetMonotonicForTest()` is test-only.

## Commands
- Always: `cd ~/lms_app && . ./env.sh`
- Tests: `flutter test test/data test/finance test/ui` ; analyze: `flutter analyze` (only style infos expected)
- Codegen (after changing tables): `dart run build_runner build --delete-conflicting-outputs`
- Release: `flutter build apk --release --split-per-abi`, verify "✓ Built", copy `build/app/outputs/flutter-apk/*-release.apk` to `~/lms_release/`. Keystore: `~/lms_keystore/`, `android/key.properties`.
- Widget tests with Drift: `tester.runAsync` + `settle()`; real file I/O inside `testWidgets` hangs — use sync reads.
- Not a git repo. Pre-arena code backup: `~/lms_backup_pre_arena/`. Arena skill run data: `.arena/` (gitignored).

## Session history
UI polish (impeccable), user guide PDF (`~/lms_release/Lending_Manager_User_Guide.pdf`, regenerated 2026-11-22 from `~/lms_guide/guide.html` via `google-chrome --headless --no-sandbox --print-to-pdf`), arena security review + functional review (champion diff applied: FLAG_SECURE, input caps, temp-file sweeper, re-runnable restore, importer limits, PIN hardening, closed-loan guard, due-sheet fix), signed split-per-abi APKs built.

## Added in the latest session (photo, documents, printable sheet)
- **Schema v3**: table `BorrowerFiles` (id, borrowerId, kind 0=photo/1=document, name, mime, data blob, createdAt; index `idx_bfiles_borrower`). Stored in the DB, not loose files, so encrypted backup/restore carries them and wide borrower queries never load bytes. Migration in `app_database.dart` (`from < 3`).
- `BorrowerFileRepository` (repositories.dart): one photo per borrower (max 2 MB, replaced on set), documents max 10 MB each, 30 per borrower, named by the user, rename/delete, audited. Providers: `borrowerPhotoProvider`, `borrowerDocsProvider` (autoDispose families).
- UI: `BorrowerPhoto` (tap avatar on borrower detail → camera/gallery/remove) and `DocumentsSection` (scan with camera or pick PDF/image, name dialog, view images in-app, share PDFs) in `features/borrowers/borrower_files.dart`; `BorrowerAvatar` shows the photo in list and due sheet. Photo can be added only after the borrower is saved.
- Temp sweeper now also deletes .jpg/.jpeg/.png/.webp after 30 min.
- **Printable collection sheet** (due-sheet page, PDF landscape + Excel) for the upcoming/selected month: name, phone, total amount given, remaining principal, interest, blank principal-given, blank interest-given, blank paid date, paid/not-paid boxes to fill by hand. (Built in reports.dart / due_sheet_page.dart.)
- Tests: `test/data/borrower_files_test.dart` (incl. backup round trip and v2→v3 upgrade).

## Added after that (charts, due tab, foreclosure, home, UX overhaul, rate + breakdown)
- **Charts** (fl_chart): 6-month profit series (`profitSeriesProvider`), outstanding by group (`groupOutstandingProvider`). `data/home_stats.dart` (`HomeStatsService`, `homeStatsProvider`) feeds profit this month/year, lent this month, due this month, overdue count.
- **Home order**: backup banner, hero, onboarding card (only with no borrowers), quick actions, top borrowers, KPI tiles, stat cards, charts. Shell shows an overdue badge on the Due tab.
- **Due tab**: grouped by group; quick collect per row (saves immediately, live preview, Undo); "needs attention" filter; freeze month (snapshots, `snapshotRows` rebuild from stored totals only). `DueRow` has `carriedInterest` and `rateBp` (null for snapshots).
- **Foreclosure / dues split**: loan detail "Foreclose (pay off & close)" (full interest + full principal, closes loan). Loan form "Number of dues (optional)" splits principal equally (`_splitByDues`).
- **Reports**: Outstanding has Rate, Next due, Status columns (+CSV); `loanDueInfo`/`DueInfo`; date-range chips. Collection sheet (`DueWorksheet`, `ReportExport.dueWorksheetPdf`) is 13 columns incl. Due date, Rate and "Interest (why this amount)". `interestBreakdown()`/`rateText()` in reports.dart: interest due = unpaid earlier interest + this month's planned interest, shown as "Nov ₹3,000 + Dec ₹3,000" (label "Earlier" if carried != one month); omitted when nothing carried. Rate = bp of a percent per month, `rateOn(...)`.
- **UX pass**: borrower list (loan info via `borrowerLoanInfoProvider`, filters), form, groups (`_GroupNameDialog`, Save disabled until rebuild; widget tests need `await tester.pump()` after enterText), import, loan pages, theme tokens.
- State at last build: schema still v3, 117 tests passing, analyze = style infos only, signed split-per-abi APKs in `~/lms_release/`.

## Never verified on a real device
PIN delay and fingerprint; blank Recents thumbnail / screenshot block; restore after force-stop; Drive SAF writes; notifications and WhatsApp/call intents; Hindi/Tamil PDF visuals; animation feel; performance at 10,000 borrowers; camera/gallery/document pickers (new); layout of the new Home/Due/report screens; the 13-column landscape collection-sheet PDF and its 6.5pt breakdown line.

## Known limitations
LIKE search (no FTS5); `dueSheet` is N+1 per loan; fixed-principal carry-over is 0 in some paths; first-partial-cycle assumption unconfirmed; spec's 33 mandatory tests not mapped; Drive backup not a true scheduler; PIN delay skippable by clock change + force-stop; importer name/group length-limit inconsistency (100/50) unreconciled; backup grows with photos/documents. Borrower-list filters apply only to loaded rows (no sort chips); list 'overdue' rule is an approximation; snapshot (frozen) due rows have no rate/breakdown; breakdown labels carried interest 'Earlier' unless exactly one month's worth.

## Open ideas
Overdue/defaulter list; group route sheet; FTS5 search; fixed-principal carry-over; map the 33 tests; group 'collect all' (ask first); the founder-skill pipeline is waiting for the user to name a business idea (do not run without it).
