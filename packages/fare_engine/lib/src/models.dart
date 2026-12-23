/// How a passenger travels.
enum Mode { jeepney, uvExpress, bus, tricycle }

/// Who is paying. Students, seniors and PWD get the statutory discount on
/// regulated fares.
enum PassengerType { regular, student, senior, pwd }

/// How far the number can be trusted.
enum Confidence {
  /// The rule has a source link and a last-verified date.
  verified,

  /// Placeholder or unconfirmed. The UI must show it as an estimate.
  estimate,
}

/// What a line of the fare breakdown means. The UI turns these into
/// (translated) words, so the engine never produces display text.
enum LineKind { base, distance, discount }

/// One fare rule for one mode, as stored in a data pack.
class FareRule {
  const FareRule({
    required this.id,
    required this.mode,
    required this.regulated,
    required this.effectiveDate,
    this.baseMeters = 0,
    this.baseCentavos = 0,
    this.perKmCentavos = 0,
    this.typicalLowCentavos,
    this.typicalHighCentavos,
    this.sourceUrl,
    this.verifiedOn,
  });

  factory FareRule.fromJson(Map<String, Object?> json) {
    final modeName = json['mode'];
    final mode = Mode.values.where((m) => m.name == modeName).firstOrNull;
    if (mode == null) {
      throw FormatException('Unknown mode: $modeName');
    }
    final verified = json['verified_on'];
    return FareRule(
      id: json['id']! as String,
      mode: mode,
      regulated: json['regulated']! as bool,
      effectiveDate: DateTime.parse(json['effective_date']! as String),
      baseMeters: (json['base_meters'] as int?) ?? 0,
      baseCentavos: (json['base_centavos'] as int?) ?? 0,
      perKmCentavos: (json['per_km_centavos'] as int?) ?? 0,
      typicalLowCentavos: json['typical_low_centavos'] as int?,
      typicalHighCentavos: json['typical_high_centavos'] as int?,
      sourceUrl: json['source_url'] as String?,
      verifiedOn: verified == null ? null : DateTime.parse(verified as String),
    );
  }

  final String id;
  final Mode mode;

  /// Regulated fares follow the formula. Unregulated ones (tricycle) only
  /// have a typical range.
  final bool regulated;
  final DateTime effectiveDate;

  /// Distance covered by the base fare, in meters.
  final int baseMeters;
  final int baseCentavos;

  /// Added for each kilometer past [baseMeters], in centavos.
  final int perKmCentavos;
  final int? typicalLowCentavos;
  final int? typicalHighCentavos;
  final String? sourceUrl;
  final DateTime? verifiedOn;

  Confidence get confidence => sourceUrl != null && verifiedOn != null
      ? Confidence.verified
      : Confidence.estimate;
}

class FareLine {
  const FareLine(this.kind, this.centavos, {this.meters});

  final LineKind kind;

  /// Negative for discounts.
  final int centavos;

  /// For [LineKind.distance]: the extra meters being charged.
  final int? meters;
}

/// The answer shown to the passenger.
class FareEstimate {
  const FareEstimate({
    required this.lowPeso,
    required this.highPeso,
    required this.lines,
    required this.ruleId,
    required this.effectiveDate,
    required this.verifiedOn,
    required this.confidence,
    required this.discountApplied,
  });

  /// Whole pesos. Equal to [highPeso] when the fare is exact.
  final int lowPeso;
  final int highPeso;
  final List<FareLine> lines;
  final String ruleId;
  final DateTime effectiveDate;
  final DateTime? verifiedOn;
  final Confidence confidence;
  final bool discountApplied;

  bool get isRange => lowPeso != highPeso;
}

class NoFareRuleException implements Exception {
  const NoFareRuleException(this.mode, this.asOf);

  final Mode mode;
  final DateTime asOf;

  @override
  String toString() => 'No fare rule for ${mode.name} on $asOf';
}
