class LetterDeadline {
  const LetterDeadline({required this.label, this.date, this.originalText});

  final String? date;
  final String label;
  final String? originalText;

  factory LetterDeadline.fromJson(Map<String, dynamic> json) {
    return LetterDeadline(
      date: (json["date"] as String?)?.trim().isEmpty ?? true
          ? null
          : (json["date"] as String).trim(),
      label: (json["label"] as String? ?? "").trim(),
      originalText: (json["originalText"] as String?)?.trim(),
    );
  }
}

class LetterAmount {
  const LetterAmount({required this.amount, required this.label});

  final String amount;
  final String label;

  factory LetterAmount.fromJson(Map<String, dynamic> json) {
    return LetterAmount(
      amount: (json["amount"] as String? ?? "").trim(),
      label: (json["label"] as String? ?? "").trim(),
    );
  }
}

class LetterExplanation {
  const LetterExplanation({
    required this.whatItIs,
    required this.whoSentIt,
    required this.whatItAsks,
    required this.deadlines,
    required this.amounts,
    required this.nextSteps,
    required this.caution,
  });

  final String whatItIs;
  final String whoSentIt;
  final String whatItAsks;
  final List<LetterDeadline> deadlines;
  final List<LetterAmount> amounts;
  final List<String> nextSteps;
  final String caution;

  factory LetterExplanation.fromJson(Map<String, dynamic> json) {
    return LetterExplanation(
      whatItIs: (json["whatItIs"] as String? ?? "").trim(),
      whoSentIt: (json["whoSentIt"] as String? ?? "").trim(),
      whatItAsks: (json["whatItAsks"] as String? ?? "").trim(),
      deadlines: [
        for (final item in json["deadlines"] as List? ?? const [])
          if (item is Map)
            LetterDeadline.fromJson(Map<String, dynamic>.from(item)),
      ].where((item) => item.label.isNotEmpty).toList(),
      amounts: [
        for (final item in json["amounts"] as List? ?? const [])
          if (item is Map)
            LetterAmount.fromJson(Map<String, dynamic>.from(item)),
      ].where((item) => item.amount.isNotEmpty).toList(),
      nextSteps: [
        for (final item in json["nextSteps"] as List? ?? const [])
          if (item is String && item.trim().isNotEmpty) item.trim(),
      ],
      caution: (json["caution"] as String? ?? "").trim(),
    );
  }

  String summaryForChat({int maxLength = 3600}) {
    final lines = <String>[
      whatItIs,
      whoSentIt,
      whatItAsks,
      for (final deadline in deadlines)
        deadline.date == null
            ? deadline.label
            : "${deadline.date}: ${deadline.label}",
      for (final amount in amounts) "${amount.label}: ${amount.amount}",
      ...nextSteps,
    ];
    final summary = lines.where((line) => line.trim().isNotEmpty).join("\n");
    if (summary.length <= maxLength) return summary;
    if (maxLength <= 1) return summary.substring(0, maxLength);
    return "${summary.substring(0, maxLength - 1).trimRight()}…";
  }
}

class LetterScanFailure implements Exception {
  const LetterScanFailure(this.code);

  final String code;
}
