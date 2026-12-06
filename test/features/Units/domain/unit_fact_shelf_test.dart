import 'package:dvir/features/Units/domain/models/unit_attribute.dart';
import 'package:dvir/features/Units/domain/unit_fact_shelf.dart';
import 'package:flutter_test/flutter_test.dart';

UnitAttribute _fact(String name, String value) =>
    UnitAttribute(id: name, name: name, value: value);

void main() {
  group('unitFactFigure', () {
    test('splits a number from the unit after it', () {
      expect(unitFactFigure('142 м²'), (number: '142', unit: 'м²'));
      expect(unitFactFigure('10 соток'), (number: '10', unit: 'соток'));
      expect(unitFactFigure('1987'), (number: '1987', unit: ''));
      expect(unitFactFigure('  2,5 м '), (number: '2,5', unit: 'м'));
    });

    test('leaves words to the rows', () {
      expect(unitFactFigure('Цегла'), isNull);
      expect(unitFactFigure('близько 140 м²'), isNull);
      expect(unitFactFigure(''), isNull);
    });

    // An identifier is digits too, and set large it fills its third and
    // still does not fit.
    test('leaves serials and sentences to the rows', () {
      expect(unitFactFigure('09143281'), isNull);
      expect(unitFactFigure('3 кімнати, 2 санвузли'), isNull);
    });
  });

  group('shelveUnitFacts', () {
    final record = [
      _fact('Рік побудови', '1987'),
      _fact('Матеріал стін', 'Цегла'),
      _fact('Площа будинку', '142 м²'),
      _fact('Площа ділянки', '10 соток'),
      _fact('Поверхів', '2'),
      _fact('Опалення', 'Газовий котел'),
    ];

    test('numbers go up in the keeper\'s order, words stay in rows', () {
      final shelf = shelveUnitFacts(record, limit: 5);

      expect(
        [for (final figure in shelf.figures) figure.fact.name],
        ['Рік побудови', 'Площа будинку', 'Площа ділянки'],
      );
      // The fourth number is a row: the line holds three.
      expect(
        [for (final row in shelf.rows) row.name],
        ['Матеріал стін', 'Поверхів'],
      );
    });

    // The hub shows the facts the record's own screen lists first, so a
    // number further down never jumps over the cut.
    test('cuts before it splits', () {
      final shelf = shelveUnitFacts(record, limit: 2);

      expect(shelf.figures.single.fact.name, 'Рік побудови');
      expect(shelf.rows.single.name, 'Матеріал стін');
    });

    test('a record of words has no figures at all', () {
      final shelf = shelveUnitFacts([
        _fact('Опалення', 'Газовий котел'),
        _fact('Матеріал стін', 'Цегла'),
      ], limit: 5);

      expect(shelf.figures, isEmpty);
      expect(shelf.rows, hasLength(2));
    });
  });

  group("the object card's figure", () {
    final record = [
      _fact('Матеріал стін', 'Цегла'),
      _fact('Рік побудови', '1987'),
      _fact('Площа будинку', '142 м²'),
      _fact('Площа ділянки', '10 соток'),
      _fact('Поверхів', '2'),
    ];

    test("is the first number in the keeper's order", () {
      expect(leadUnitFact(record, limit: 5)?.fact.name, 'Рік побудови');
    });

    test('is none when no fact is a number', () {
      expect(leadUnitFact([_fact('Опалення', 'Газ')], limit: 5), isNull);
    });

    // Left out of the line below, and its slot goes to the next number: the
    // line still holds three.
    test("is left out of the facts' own line, which still holds three", () {
      final shelf = shelveUnitFacts(record, limit: 5, withoutLead: true);

      expect(
        [for (final figure in shelf.figures) figure.fact.name],
        ['Площа будинку', 'Площа ділянки', 'Поверхів'],
      );
      expect([for (final row in shelf.rows) row.name], ['Матеріал стін']);
    });
  });
}
