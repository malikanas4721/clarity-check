class HighlightSpan {
  final int start;
  final int end;
  final String label;
  final int severity; // 1..3

  const HighlightSpan({
    required this.start,
    required this.end,
    required this.label,
    required this.severity,
  });

  factory HighlightSpan.fromJson(Map<String, dynamic> json) {
    return HighlightSpan(
      start: (json['start'] ?? 0) as int,
      end: (json['end'] ?? 0) as int,
      label: (json['label'] ?? 'Flag') as String,
      severity: (json['severity'] ?? 1) as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'start': start,
    'end': end,
    'label': label,
    'severity': severity,
  };
}
