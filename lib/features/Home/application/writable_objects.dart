import 'package:dvir/features/Home/application/my_scopes_controller.dart';
import 'package:dvir/features/Home/domain/models/scope_summary.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'writable_objects.g.dart';

/// An object something can be filed into, and the top-level object it stands
/// in — the heading a garage is listed under when the place has to be chosen.
typedef WritableObject = ({Unit unit, Unit root});

/// Every object this person keeps the record of, each one followed by what
/// stands inside it.
///
/// What a tab offers to add into. The tabs list across every object, but a
/// number or a paper still belongs to one, so adding from there asks which —
/// and the garage has to be found under its house, not somewhere at the end of
/// the list as the flat membership list would put it.
///
/// Read from the memberships the scope list already holds rather than from
/// each object's members: one role per object is all it takes, and asking
/// every object for its people to draw one button would be a read per object.
List<WritableObject> arrangeWritable(List<ScopeSummary> scopes) {
  final units = <String, Unit>{
    for (final scope in scopes)
      if (scope case UnitSummary(
        :final unit?,
        :final membership,
      ) when scope.isActive && membership.role.keepsRecord)
        unit.id: unit,
  };

  final childrenOf = <String, List<Unit>>{};
  final roots = <Unit>[];
  for (final unit in units.values) {
    final parentId = unit.parentId;
    // A parent this person does not keep is no heading for them: the garage
    // they were handed stands on its own in their list.
    if (parentId != null && units.containsKey(parentId)) {
      childrenOf.putIfAbsent(parentId, () => []).add(unit);
    } else {
      roots.add(unit);
    }
  }

  final ordered = <WritableObject>[];
  void visit(Unit unit, Unit root) {
    ordered.add((unit: unit, root: root));
    for (final child in childrenOf[unit.id] ?? const <Unit>[]) {
      visit(child, root);
    }
  }

  for (final root in roots) {
    visit(root, root);
  }

  return ordered;
}

@riverpod
AsyncValue<List<WritableObject>> writableObjects(Ref ref) => ref
    .watch(myScopesProvider)
    .whenData((data) => arrangeWritable(data?.scopes ?? const []));
