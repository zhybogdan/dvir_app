import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder_log_entry.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_log_kind.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_history_sheet.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Holds one reminder's history in memory and writes notes back into it.
class _FakeRepository implements RemindersRepository {
  _FakeRepository(this.lines);

  List<ReminderLogEntry> lines;

  @override
  Future<List<ReminderLogEntry>> logOf(String reminderId) async => lines;

  @override
  Future<void> setLogNote(String logId, String? note) async {
    final trimmed = note?.trim();
    lines = [
      for (final line in lines)
        line.id == logId
            ? line.copyWith(
                note: trimmed == null || trimmed.isEmpty ? null : trimmed,
              )
            : line,
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const _scope = ScopeRef.unit('u1');
final _reminder = Reminder(
  id: 'boiler',
  title: 'Котел',
  dueOn: DateTime.utc(2028, 3, 15),
  repeatMonths: 12,
);

Future<_FakeRepository> _pump(
  WidgetTester tester,
  List<ReminderLogEntry> lines,
) async {
  final repository = _FakeRepository(lines);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [remindersRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ReminderHistorySheet.open(
                context,
                scope: _scope,
                reminder: _reminder,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();

  return repository;
}

void main() {
  final l10n = AppLocalizationsUk();

  testWidgets('an empty history says what will come', (tester) async {
    await _pump(tester, const []);

    expect(find.text('Котел'), findsOneWidget);
    expect(find.text(l10n.reminderHistoryEmpty), findsOneWidget);
  });

  testWidgets('each line says how it closed and offers a note', (tester) async {
    await _pump(tester, [
      ReminderLogEntry(
        id: 'b',
        kind: ReminderLogKind.skipped,
        dueOn: DateTime.utc(2027, 3, 15),
        at: DateTime.utc(2027, 3, 16, 9),
      ),
      ReminderLogEntry(
        id: 'a',
        kind: ReminderLogKind.done,
        dueOn: DateTime.utc(2026, 3, 15),
        at: DateTime.utc(2026, 3, 20, 9),
        note: 'Замінили анод',
      ),
    ]);

    expect(find.text(l10n.reminderLogSkipped), findsOneWidget);
    expect(find.text(l10n.reminderComplete), findsOneWidget);
    expect(find.text('Замінили анод'), findsOneWidget);
    expect(find.text(l10n.reminderNoteAdd), findsOneWidget);
  });

  testWidgets('a note written on a line shows on it', (tester) async {
    final repository = await _pump(tester, [
      ReminderLogEntry(
        id: 'a',
        kind: ReminderLogKind.done,
        dueOn: DateTime.utc(2027, 3, 15),
        at: DateTime.utc(2027, 3, 20, 9),
      ),
    ]);

    await tester.tap(find.text(l10n.reminderNoteAdd));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '  Майстер Петро  ');
    await tester.tap(find.text(l10n.saveCta));
    await tester.pumpAndSettle();

    expect(repository.lines.single.note, 'Майстер Петро');
    expect(find.text('Майстер Петро'), findsOneWidget);
    expect(find.text(l10n.reminderNoteAdd), findsNothing);
  });
}
