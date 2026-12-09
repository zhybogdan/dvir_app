import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/core/extensions/date_time_x.dart';
import 'package:dvir/core/notifications/toast_controller.dart';
import 'package:dvir/features/Documents/domain/models/document.dart';
import 'package:dvir/features/Documents/presentation/components/document_tile.dart';
import 'package:dvir/features/Reminders/data/reminders_repository.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// «Нагадати про термін» on a paper: the sheet starts from the paper's name,
// and the date it saves keeps a link back to it.

typedef _Added = ({ScopeRef scope, String title, String? documentId});

class _FakeRepository implements RemindersRepository {
  final List<_Added> added = [];

  @override
  Future<void> addReminder({
    required ScopeRef scope,
    required String title,
    required DateTime dueOn,
    int leadDays = Reminder.defaultLeadDays,
    int? repeatMonths,
    String? documentId,
  }) async => added.add((scope: scope, title: title, documentId: documentId));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const _scope = ScopeRef.unit('house');

final _policy = Document(
  id: 'd1',
  title: 'Поліс КАСКО',
  storagePath: 'house/d1.pdf',
  createdAt: DateTime.utc(2026, 11, 2),
);

Future<_FakeRepository> _pump(WidgetTester tester) async {
  final repository = _FakeRepository();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [remindersRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DocumentTile(scope: _scope, document: _policy, canEdit: true),
        ),
      ),
    ),
  );
  await tester.pump();

  return repository;
}

void main() {
  final l10n = AppLocalizationsUk();

  Future<void> openFromMenu(WidgetTester tester) async {
    await tester.tap(find.byTooltip(l10n.moreActions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.remindAboutDocument));
    await tester.pumpAndSettle();
  }

  testWidgets('the sheet starts from the paper\'s name', (tester) async {
    await _pump(tester);

    await openFromMenu(tester);

    expect(find.text(l10n.reminderAddTitle), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'Поліс КАСКО',
    );
  });

  testWidgets('the saved date is linked to the paper and announced', (
    tester,
  ) async {
    final repository = await _pump(tester);

    await openFromMenu(tester);
    await tester.tap(find.byIcon(Icons.event_outlined));
    await tester.pumpAndSettle();
    // As in the sheet's own test: the 28th of next month is never greyed out.
    await tester.tap(find.byTooltip('Наступний місяць'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('28'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.saveCta));
    await tester.pumpAndSettle();

    expect(repository.added, [
      (scope: _scope, title: 'Поліс КАСКО', documentId: 'd1'),
    ]);

    final today = DateTime.now();
    final nextMonth = DateTime(today.year, today.month + 1);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DocumentTile)),
    );
    expect(
      container.read(toastControllerProvider).map((toast) => toast.message),
      [
        l10n.reminderSetOn(
          DateTime.utc(nextMonth.year, nextMonth.month, 28).asShortDate,
        ),
      ],
    );
  });
}
