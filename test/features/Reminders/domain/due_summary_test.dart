import 'package:dvir/features/Reminders/domain/due_summary.dart';
import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2027, 3, 15, 10);

ObjectReminder _row(String title, int daysFromNow, {int lead = 30}) =>
    ObjectReminder(
      scope: const ScopeRef.unit('u1'),
      objectLabel: 'Будинок',
      reminder: Reminder(
        id: title,
        title: title,
        dueOn: DateTime.utc(2027, 3, 15 + daysFromNow),
        leadDays: lead,
      ),
    );

void main() {
  test('nothing within its lead is nothing to say', () {
    expect(DueSummary.of([_row('Страховка', 90)], _now), isNull);
    expect(DueSummary.of(const [], _now), isNull);
  });

  test('counts overdue and soon apart, titles in reading order', () {
    final summary = DueSummary.of([
      _row('Котел', -3),
      _row('Ворота', 0),
      _row('Фільтр', 12),
      _row('Страховка', 90),
    ], _now);

    expect(summary?.overdue, 1);
    expect(summary?.soon, 2);
    expect(summary?.titles, ['Котел', 'Ворота', 'Фільтр']);
  });

  test('the lead is each reminder\'s own', () {
    expect(DueSummary.of([_row('Фільтр', 12, lead: 7)], _now), isNull);
    expect(DueSummary.of([_row('Фільтр', 6, lead: 7)], _now)?.soon, 1);
  });
}
