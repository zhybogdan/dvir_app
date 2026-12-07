import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_sheet.dart';
import 'package:dvir/features/Reminders/presentation/reminder_l10n.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _l10n = AppLocalizationsUk();

/// A button that opens the sheet and keeps what it hands back.
class _Opener extends StatelessWidget {
  const _Opener({required this.onResult, this.reminder});

  final ValueChanged<ReminderDraft?> onResult;
  final Reminder? reminder;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () async =>
        onResult(await ReminderSheet.open(context, reminder: reminder)),
    child: const Text('open'),
  );
}

void main() {
  late ReminderDraft? result;

  Future<void> open(WidgetTester tester, {Reminder? reminder}) async {
    result = null;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocales.supported,
        locale: AppLocales.uk,
        home: Scaffold(
          body: _Opener(
            reminder: reminder,
            onResult: (draft) => result = draft,
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text(_l10n.saveCta));
    await tester.pumpAndSettle();
  }

  testWidgets('an empty sheet asks for a title and a day', (tester) async {
    await open(tester);

    await save(tester);

    expect(find.text(_l10n.reminderTitleRequired), findsOneWidget);
    expect(find.text(_l10n.reminderDateRequired), findsOneWidget);
    expect(find.byType(ReminderSheet), findsOneWidget);
  });

  testWidgets('a new reminder comes back with a picked day and the defaults', (
    tester,
  ) async {
    await open(tester);

    await tester.enterText(find.byType(TextFormField), 'Страховка');
    await tester.tap(find.byIcon(Icons.event_outlined));
    await tester.pumpAndSettle();
    // The calendar opens on today's month, and the 28th is in every month;
    // a day before today is greyed out, so the next month is used.
    await tester.tap(find.byTooltip('Наступний місяць'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('28'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await save(tester);

    final draft = result;
    expect(draft, isNotNull);
    if (draft == null) return;
    final today = DateTime.now();
    final nextMonth = DateTime(today.year, today.month + 1);
    expect(draft.title, 'Страховка');
    expect(draft.dueOn, DateTime.utc(nextMonth.year, nextMonth.month, 28));
    expect(draft.repeatMonths, isNull);
    expect(draft.leadDays, Reminder.defaultLeadDays);
  });

  testWidgets('an edited reminder keeps its day and takes a new repeat', (
    tester,
  ) async {
    final dueOn = DateTime.utc(2027, 3, 15);
    await open(
      tester,
      reminder: Reminder(id: 'r', title: 'Котел', dueOn: dueOn),
    );

    expect(find.text('15.03.2027'), findsOneWidget);

    await tester.tap(find.text(_l10n.reminderRepeatNone));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.reminderRepeatYearly));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.reminderLeadWeek));
    await tester.pumpAndSettle();
    await save(tester);

    final draft = result;
    expect(draft, isNotNull);
    if (draft == null) return;
    expect(draft.title, 'Котел');
    expect(draft.dueOn, dueOn);
    expect(draft.repeatMonths, 12);
    expect(draft.leadDays, 7);
  });

  // The picker asserts when its first day is after the initial one, which is
  // what an overdue reminder would hand it if the range began at today.
  testWidgets('an overdue reminder still opens its calendar', (tester) async {
    final past = ReminderSchedule.dayOf(
      DateTime.now().subtract(const Duration(days: 40)),
    );
    await open(
      tester,
      reminder: Reminder(id: 'r', title: 'Фільтр', dueOn: past),
    );

    await tester.tap(find.byIcon(Icons.event_outlined));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  group('reminderRepeatLabel', () {
    test('reads whole years as years and the rest as months', () {
      expect(reminderRepeatLabel(null, _l10n), 'Не повторювати');
      expect(reminderRepeatLabel(1, _l10n), 'Щомісяця');
      expect(reminderRepeatLabel(6, _l10n), 'Кожні 6 місяців');
      expect(reminderRepeatLabel(12, _l10n), 'Щороку');
      expect(reminderRepeatLabel(24, _l10n), 'Кожні 2 роки');
      expect(reminderRepeatLabel(120, _l10n), 'Кожні 10 років');
      expect(reminderRepeatLabel(3, _l10n), 'Кожні 3 місяці');
    });
  });
}
