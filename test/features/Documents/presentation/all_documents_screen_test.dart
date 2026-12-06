import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Documents/application/documents_controller.dart';
import 'package:dvir/features/Documents/domain/models/document.dart';
import 'package:dvir/features/Documents/presentation/screens/all_documents_screen.dart';
import 'package:dvir/features/Home/application/my_scopes_controller.dart';
import 'package:dvir/features/Home/domain/models/scope_summary.dart';
import 'package:dvir/features/Shared/domain/types/member_status.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/domain/models/unit_membership.dart';
import 'package:dvir/features/Units/domain/types/unit_role.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:dvir/l10n/app_localizations_uk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// The papers tab adds the way the phones tab does: which object first, and
// only when there is more than one. The sheet that follows is the object
// screen's own source sheet, so reaching it is all that is pinned here.

ScopeSummary _unit(
  String id,
  String label, {
  String? parentId,
  UnitRole role = UnitRole.owner,
}) => ScopeSummary.unit(
  membership: UnitMembership(
    id: 'um-$id',
    unitId: id,
    userId: 'me',
    role: role,
    status: MemberStatus.active,
  ),
  unit: Unit(id: id, label: label, type: UnitType.house, parentId: parentId),
);

Future<void> _pump(WidgetTester tester, List<ScopeSummary> scopes) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        myScopesProvider.overrideWith(
          (ref) async => (userId: 'me', scopes: scopes),
        ),
        documentsProvider.overrideWith(
          (ref, scope) async => const <Document>[],
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocales.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AllDocumentsScreen(),
      ),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  final l10n = AppLocalizationsUk();

  testWidgets('one object: the plus goes straight to where the file is from', (
    tester,
  ) async {
    await _pump(tester, [_unit('house', 'Будинок на Садовій')]);

    await tester.tap(find.byTooltip(l10n.unitAddCta));
    await tester.pumpAndSettle();

    expect(find.text(l10n.objectPickerTitle), findsNothing);
    expect(find.text(l10n.documentSourceTitle), findsOneWidget);
  });

  testWidgets('a house with a garage: asks which, then where the file is', (
    tester,
  ) async {
    await _pump(tester, [
      _unit('house', 'Будинок на Садовій'),
      _unit('garage', 'Гараж', parentId: 'house'),
    ]);

    await tester.tap(find.byTooltip(l10n.unitAddCta));
    await tester.pumpAndSettle();

    expect(find.text(l10n.objectPickerTitle), findsOneWidget);

    await tester.tap(find.text('Гараж'));
    await tester.pumpAndSettle();

    expect(find.text(l10n.documentSourceTitle), findsOneWidget);
  });

  testWidgets('nothing this person may write to: no plus at all', (
    tester,
  ) async {
    await _pump(tester, [_unit('flat', 'Квартира', role: UnitRole.tenant)]);

    expect(find.byTooltip(l10n.unitAddCta), findsNothing);
  });
}
