import 'package:dvir/features/Home/application/writable_objects.dart';
import 'package:dvir/features/Home/domain/models/scope_summary.dart';
import 'package:dvir/features/Shared/domain/types/member_status.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/domain/models/unit_membership.dart';
import 'package:dvir/features/Units/domain/types/unit_role.dart';
import 'package:dvir/features/Units/domain/types/unit_type.dart';
import 'package:flutter_test/flutter_test.dart';

ScopeSummary _unit(
  String id, {
  String? parentId,
  UnitRole role = UnitRole.owner,
  MemberStatus status = MemberStatus.active,
}) => ScopeSummary.unit(
  membership: UnitMembership(
    id: 'um-$id',
    unitId: id,
    userId: 'me',
    role: role,
    status: status,
  ),
  unit: Unit(id: id, label: id, type: UnitType.house, parentId: parentId),
);

List<(String, String)> _shape(List<WritableObject> objects) => [
  for (final object in objects) (object.unit.id, object.root.id),
];

void main() {
  test('puts what stands inside right after its house', () {
    final objects = arrangeWritable([
      _unit('house'),
      _unit('flat'),
      _unit('garage', parentId: 'house'),
      _unit('cellar', parentId: 'garage'),
    ]);

    expect(_shape(objects), [
      ('house', 'house'),
      ('garage', 'house'),
      ('cellar', 'house'),
      ('flat', 'flat'),
    ]);
  });

  test('leaves out what this person may only read', () {
    final objects = arrangeWritable([
      _unit('house'),
      _unit('rented', role: UnitRole.tenant),
    ]);

    expect(_shape(objects), [('house', 'house')]);
  });

  test('family keeps the record too', () {
    final objects = arrangeWritable([_unit('house', role: UnitRole.family)]);

    expect(_shape(objects), [('house', 'house')]);
  });

  test('leaves out an object still waiting for approval', () {
    final objects = arrangeWritable([
      _unit('house', status: MemberStatus.pending),
    ]);

    expect(objects, isEmpty);
  });

  test('a garage under a house it cannot write to stands on its own', () {
    final objects = arrangeWritable([
      _unit('house', role: UnitRole.tenant),
      _unit('garage', parentId: 'house'),
    ]);

    expect(_shape(objects), [('garage', 'garage')]);
  });
}
