import 'package:fare_engine/fare_engine.dart';
import 'package:test/test.dart';

// These numbers are PLACEHOLDERS that exercise the maths. They are not real
// fares. Real rules come from the data repo and need a source and a date.
final _jeepney = FareRule(
  id: 'test-jeepney-2026',
  mode: Mode.jeepney,
  regulated: true,
  effectiveDate: DateTime(2026, 1, 1),
  baseMeters: 4000,
  baseCentavos: 1400,
  perKmCentavos: 175,
);

final _tricycle = FareRule(
  id: 'test-tricycle',
  mode: Mode.tricycle,
  regulated: false,
  effectiveDate: DateTime(2026, 1, 1),
  typicalLowCentavos: 2000,
  typicalHighCentavos: 4000,
);

final _asOf = DateTime(2026, 11, 1);

void main() {
  final engine = FareEngine([_jeepney, _tricycle]);

  group('regulated fares', () {
    test('inside the base distance costs the base fare', () {
      final e = engine.estimate(
        mode: Mode.jeepney,
        distanceMeters: 3000,
        asOf: _asOf,
      );
      expect(e.lowPeso, 14);
      expect(e.isRange, isFalse);
      expect(e.lines.map((l) => l.kind), [LineKind.base]);
    });

    test('exactly the base distance has no distance line', () {
      final e = engine.estimate(
        mode: Mode.jeepney,
        distanceMeters: 4000,
        asOf: _asOf,
      );
      expect(e.lowPeso, 14);
      expect(e.lines.length, 1);
    });

    test('adds per-km past the base and rounds to the nearest peso', () {
      // 14.00 + 8.4 km x 1.75 = 28.70 -> 29
      final e = engine.estimate(
        mode: Mode.jeepney,
        distanceMeters: 12400,
        asOf: _asOf,
      );
      expect(e.lowPeso, 29);
      expect(e.lines[1].kind, LineKind.distance);
      expect(e.lines[1].centavos, 1470);
      expect(e.lines[1].meters, 8400);
    });

    test('students get 20% off and the breakdown shows it', () {
      // 28.70 - 5.74 = 22.96 -> 23
      final e = engine.estimate(
        mode: Mode.jeepney,
        distanceMeters: 12400,
        asOf: _asOf,
        passenger: PassengerType.student,
      );
      expect(e.lowPeso, 23);
      expect(e.discountApplied, isTrue);
      expect(e.lines.last.kind, LineKind.discount);
      expect(e.lines.last.centavos, -574);
    });

    test('senior and PWD get the same discount as students', () {
      for (final p in [PassengerType.senior, PassengerType.pwd]) {
        final e = engine.estimate(
          mode: Mode.jeepney,
          distanceMeters: 12400,
          asOf: _asOf,
          passenger: p,
        );
        expect(e.lowPeso, 23);
      }
    });

    test('a rule without source and date is only an estimate', () {
      final e = engine.estimate(
        mode: Mode.jeepney,
        distanceMeters: 5000,
        asOf: _asOf,
      );
      expect(e.confidence, Confidence.estimate);
    });
  });

  group('unregulated fares', () {
    test('tricycle returns a range and never a discount', () {
      final e = engine.estimate(
        mode: Mode.tricycle,
        distanceMeters: 2000,
        asOf: _asOf,
        passenger: PassengerType.student,
      );
      expect(e.lowPeso, 20);
      expect(e.highPeso, 40);
      expect(e.isRange, isTrue);
      expect(e.discountApplied, isFalse);
    });
  });

  group('rule selection', () {
    test('uses the newest rule already in force', () {
      final newer = FareRule(
        id: 'test-jeepney-2027',
        mode: Mode.jeepney,
        regulated: true,
        effectiveDate: DateTime(2027, 1, 1),
        baseMeters: 4000,
        baseCentavos: 1500,
        perKmCentavos: 200,
      );
      final e = FareEngine([_jeepney, newer]);
      expect(
        e
            .estimate(
              mode: Mode.jeepney,
              distanceMeters: 3000,
              asOf: DateTime(2026, 12, 31),
            )
            .lowPeso,
        14,
      );
      expect(
        e
            .estimate(
              mode: Mode.jeepney,
              distanceMeters: 3000,
              asOf: DateTime(2027, 1, 1),
            )
            .lowPeso,
        15,
      );
    });

    test('throws when no rule exists for the mode', () {
      expect(
        () =>
            engine.estimate(mode: Mode.bus, distanceMeters: 1000, asOf: _asOf),
        throwsA(isA<NoFareRuleException>()),
      );
    });

    test('throws when the rule is not yet in force', () {
      expect(
        () => engine.estimate(
          mode: Mode.jeepney,
          distanceMeters: 1000,
          asOf: DateTime(2025, 12, 31),
        ),
        throwsA(isA<NoFareRuleException>()),
      );
    });
  });

  group('input checks', () {
    test('rejects a zero or negative distance', () {
      expect(
        () =>
            engine.estimate(mode: Mode.jeepney, distanceMeters: 0, asOf: _asOf),
        throwsArgumentError,
      );
    });
  });

  group('FareRule.fromJson', () {
    test('reads a verified rule from a data pack', () {
      final rule = FareRule.fromJson({
        'id': 'x',
        'mode': 'uvExpress',
        'regulated': true,
        'effective_date': '2026-01-01',
        'base_meters': 6000,
        'base_centavos': 3000,
        'per_km_centavos': 250,
        'source_url': 'https://example.com/order',
        'verified_on': '2026-10-01',
      });
      expect(rule.mode, Mode.uvExpress);
      expect(rule.confidence, Confidence.verified);
    });

    test('rejects an unknown mode', () {
      expect(
        () => FareRule.fromJson({
          'id': 'x',
          'mode': 'helicopter',
          'regulated': true,
          'effective_date': '2026-01-01',
        }),
        throwsFormatException,
      );
    });
  });
}
