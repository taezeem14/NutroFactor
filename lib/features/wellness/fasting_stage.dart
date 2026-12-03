/// Physiological metabolic stage reached during an intermittent fasting window.
class FastingStage {
  const FastingStage({
    required this.name,
    required this.shortLabel,
    required this.minHours,
    required this.maxHours,
    required this.description,
  });

  final String name;
  final String shortLabel;
  final int minHours;
  final int? maxHours;
  final String description;

  /// Post-prandial fed phase (0–4 hours).
  static const FastingStage anabolic = FastingStage(
    name: 'Anabolic',
    shortLabel: '0–4h',
    minHours: 0,
    maxHours: 4,
    description:
        'Digesting and absorbing nutrients while elevated insulin directs glucose '
        'and amino acids into muscle and liver glycogen storage.',
  );

  /// Post-absorptive transition phase (4–12 hours).
  static const FastingStage catabolic = FastingStage(
    name: 'Catabolic',
    shortLabel: '4–12h',
    minHours: 4,
    maxHours: 12,
    description:
        'Blood glucose and insulin taper downward as liver glycogenolysis supplies '
        'steady energy and the body transitions away from fed-state storage.',
  );

  /// Lipolysis and metabolic switching phase (12–16 hours).
  static const FastingStage fatBurning = FastingStage(
    name: 'Fat Burning',
    shortLabel: '12–16h',
    minHours: 12,
    maxHours: 16,
    description:
        'Liver glycogen runs low, mobilizing stored triglycerides via lipolysis '
        'to accelerate fatty-acid oxidation and early ketone production.',
  );

  /// Deep fasting phase (16+ hours).
  static const FastingStage ketosisAutophagy = FastingStage(
    name: 'Ketosis & Autophagy',
    shortLabel: '16h+',
    minHours: 16,
    maxHours: null,
    description:
        'Sustained fat oxidation and ketone signaling support metabolic flexibility '
        'while upregulating cellular recycling (autophagy) pathways.',
  );

  /// Chronological list of all physiological fasting stages.
  static const List<FastingStage> stages = <FastingStage>[
    anabolic,
    catabolic,
    fatBurning,
    ketosisAutophagy,
  ];

  /// Built-in intermittent fasting protocol presets.
  static const List<({String protocol, int hours, String subtitle})> presets =
      <({String protocol, int hours, String subtitle})>[
    (
      protocol: '14:10',
      hours: 14,
      subtitle: 'Gentle 14-hour circadian fast',
    ),
    (
      protocol: '16:8',
      hours: 16,
      subtitle: 'Classic daily fat-burning window',
    ),
    (
      protocol: '18:6',
      hours: 18,
      subtitle: 'Extended metabolic flexibility',
    ),
    (
      protocol: '20:4',
      hours: 20,
      subtitle: 'Warrior deep-fasting protocol',
    ),
    (
      protocol: 'OMAD',
      hours: 23,
      subtitle: 'One meal a day (23:1)',
    ),
    (
      protocol: 'Custom',
      hours: 16,
      subtitle: 'Choose your own fasting target',
    ),
  ];

  /// Resolves the active physiological [FastingStage] for a given [elapsed] fast duration.
  static FastingStage stageForElapsed(Duration elapsed) {
    if (elapsed.isNegative) {
      return anabolic;
    }
    final int elapsedHours = elapsed.inHours;
    if (elapsedHours < 4) {
      return anabolic;
    }
    if (elapsedHours < 12) {
      return catabolic;
    }
    if (elapsedHours < 16) {
      return fatBurning;
    }
    return ketosisAutophagy;
  }

  /// Returns the next upcoming [FastingStage], or `null` once in the final stage.
  static FastingStage? nextStageFor(Duration elapsed) {
    final FastingStage current = stageForElapsed(elapsed);
    final int idx = stages.indexOf(current);
    if (idx < 0 || idx + 1 >= stages.length) {
      return null;
    }
    return stages[idx + 1];
  }

  /// Returns remaining time before entering the next stage, or `null` at 16h+.
  static Duration? timeUntilNextStage(Duration elapsed) {
    final FastingStage? next = nextStageFor(elapsed);
    if (next == null) {
      return null;
    }
    final Duration safeElapsed = elapsed.isNegative ? Duration.zero : elapsed;
    final Duration threshold = Duration(hours: next.minHours);
    final Duration remaining = threshold - safeElapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Fractional progress (`0.0..1.0`) within this stage for [elapsed].
  /// For the open-ended 16h+ stage, scales smoothly from 16h toward 24h.
  double progressFor(Duration elapsed) {
    final double hours =
        (elapsed.isNegative ? 0.0 : elapsed.inSeconds / 3600.0);
    final int upperBound = maxHours ?? (minHours + 8);
    final double span = (upperBound - minHours).toDouble();
    if (span <= 0) return 1.0;
    return ((hours - minHours) / span).clamp(0.0, 1.0).toDouble();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FastingStage &&
        other.name == name &&
        other.shortLabel == shortLabel &&
        other.minHours == minHours &&
        other.maxHours == maxHours &&
        other.description == description;
  }

  @override
  int get hashCode =>
      Object.hash(name, shortLabel, minHours, maxHours, description);

  @override
  String toString() =>
      'FastingStage(name: $name, shortLabel: $shortLabel, minHours: $minHours, maxHours: $maxHours)';
}
