import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Documents/application/documents_controller.dart';
import 'package:dvir/features/Documents/data/document_files.dart';
import 'package:dvir/features/Documents/domain/models/document.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_tile.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// A reminder set from a paper names the paper, and opens it from its menu —
// on a list of dates, where nothing else listens to the papers' actions.

class _FakeFiles implements DocumentFiles {
  final List<String> opened = [];

  @override
  Future<void> open(Document document) async => opened.add(document.id);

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

Reminder _reminder({String? documentId, String? documentTitle}) => Reminder(
  id: 'r1',
  title: 'Страховка',
  dueOn: DateTime.utc(DateTime.now().year + 1, 3, 15),
  documentId: documentId,
  documentTitle: documentTitle,
);

Future<_FakeFiles> _pump(WidgetTester tester, Reminder reminder) async {
  final files = _FakeFiles();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentFilesProvider.overrideWithValue(files),
        documentsProvider.overrideWith((ref, scope) async => [_policy]),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ReminderTile(scope: _scope, reminder: reminder, canEdit: true),
        ),
      ),
    ),
  );
  await tester.pump();

  return files;
}

void main() {
  final l10n = AppLocalizationsUk();

  testWidgets('the row names the paper and its menu opens it', (tester) async {
    final files = await _pump(
      tester,
      _reminder(documentId: 'd1', documentTitle: 'Поліс КАСКО'),
    );

    expect(find.text('Поліс КАСКО'), findsOneWidget);

    await tester.tap(find.text('Страховка'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.reminderOpenDocument));
    await tester.pumpAndSettle();

    expect(files.opened, ['d1']);
  });

  // The sheet starts from the paper's name; kept, the line would repeat the
  // title. The paper is still one tap away in the menu.
  testWidgets('a paper named like the reminder is not named twice', (
    tester,
  ) async {
    await _pump(
      tester,
      _reminder(documentId: 'd1', documentTitle: 'Страховка'),
    );

    expect(find.text('Страховка'), findsOneWidget);

    await tester.tap(find.text('Страховка'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.reminderOpenDocument), findsOneWidget);
  });

  testWidgets('a reminder without a paper offers none', (tester) async {
    await _pump(tester, _reminder());

    await tester.tap(find.text('Страховка'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.reminderOpenDocument), findsNothing);
  });
}
