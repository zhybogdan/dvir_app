import 'package:dvir/features/Units/domain/models/unit_attribute.dart';

/// Which of an object's facts the hub sets as figures and which as rows.
///
/// A record reads flat when "1987" and "Цегла" weigh the same, so the facts
/// that are numbers go up in large type and the words stay in rows under them.
/// Free-form facts carry no type, so a number is recognised by its first
/// character, and the order the keeper dragged them into decides which numbers
/// make the top: the shelf is assembled by moving rows, not by a pin.
///
/// Lives in `domain/` because it is the answer to a question rather than a
/// widget, and the answer has edges worth a test of their own.

/// One fact set as a figure: the number large, whatever follows it small.
typedef UnitFactFigure = ({UnitAttribute fact, String number, String unit});

typedef UnitFactShelf = ({
  List<UnitFactFigure> figures,
  List<UnitAttribute> rows,
});

/// The most figures one line holds on the narrowest phone.
const int unitFactFigureSlots = 3;

/// A number of six characters fills a third of a 360dp phone at the figure's
/// size, and a longer one — a meter's serial, a cadastral number — is an
/// identifier rather than a quantity, read better in a row.
const int _numberMaxLength = 6;

/// "соток", "поверхи": a unit, not a sentence. "3 кімнати, 2 санвузли" opens
/// with a number too, and set as a figure it would be cut to its first word.
const int _unitMaxLength = 8;

final RegExp _figure = RegExp(r'^(\d[\d\s.,]*)(.*)$');

/// The value split into its number and its unit, or null when it is not a
/// quantity short enough to stand as a figure.
({String number, String unit})? unitFactFigure(String value) {
  final match = _figure.firstMatch(value.trim());
  if (match == null) return null;

  final number = (match.group(1) ?? '').trim();
  final unit = (match.group(2) ?? '').trim();
  if (number.length > _numberMaxLength || unit.length > _unitMaxLength) {
    return null;
  }

  return (number: number, unit: unit);
}

/// The first [limit] facts, in the keeper's order, split into the figures the
/// top line holds and the rows below it.
///
/// The cut comes first and the split second, so the hub always shows the same
/// facts the record's own screen lists first; a fourth number among them is a
/// row rather than a reason to reach further down the record.
///
/// [withoutLead] leaves out the [leadUnitFact], which the object's card above
/// already carries, and gives its slot to the next number in line: the same
/// figure twice on one screen reads as a mistake.
UnitFactShelf shelveUnitFacts(
  List<UnitAttribute> facts, {
  required int limit,
  bool withoutLead = false,
}) {
  final slots = unitFactFigureSlots + (withoutLead ? 1 : 0);
  final figures = <UnitFactFigure>[];
  final rows = <UnitAttribute>[];

  for (final fact in facts.take(limit)) {
    final figure = figures.length < slots ? unitFactFigure(fact.value) : null;

    if (figure == null) {
      rows.add(fact);
    } else {
      figures.add((fact: fact, number: figure.number, unit: figure.unit));
    }
  }

  return (
    figures: withoutLead ? figures.skip(1).toList() : figures,
    rows: rows,
  );
}

/// The one figure the object's own card sets large: the first number in the
/// keeper's order among the facts the hub shows. Null when none of them is a
/// number — the card then has no figure rather than a placeholder for one.
UnitFactFigure? leadUnitFact(List<UnitAttribute> facts, {required int limit}) =>
    shelveUnitFacts(facts, limit: limit).figures.firstOrNull;
