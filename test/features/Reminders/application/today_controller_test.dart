import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/application/today_controller.dart';
import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedToday extends Today {
  _FixedToday(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

void main() {
  // The real day listens to the app's lifecycle, which needs a binding.
  TestWidgetsFlutterBinding.ensureInitialized();

  test('today is the local midnight of the day', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final now = DateTime.now();

    expect(
      container.read(todayProvider),
      DateTime(now.year, now.month, now.day),
    );
  });

  // What an app left open overnight must do: the same list, read on the next
  // day, says the date has passed.
  test('the line follows the day, not the moment it was built', () async {
    final boiler = ObjectReminder(
      scope: const ScopeRef.unit('u1'),
      objectLabel: 'Будинок',
      reminder: Reminder(
        id: 'r1',
        title: 'Котел',
        dueOn: DateTime.utc(2027, 3, 15),
      ),
    );

    Future<ProviderContainer> on(DateTime day) async {
      final container = ProviderContainer(
        overrides: [
          todayProvider.overrideWith(() => _FixedToday(day)),
          openRemindersProvider.overrideWith((ref) async => [boiler]),
        ],
      );
      addTearDown(container.dispose);
      await container.read(openRemindersProvider.future);

      return container;
    }

    final dayBefore = await on(DateTime(2027, 3, 14));
    final dayAfter = await on(DateTime(2027, 3, 16));

    expect(dayBefore.read(dueSummaryProvider)?.soon, 1);
    expect(dayAfter.read(dueSummaryProvider)?.overdue, 1);
  });
}
