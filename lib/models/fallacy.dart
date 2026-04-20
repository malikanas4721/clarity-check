class Fallacy {
  final String type;
  final String excerpt;
  final String explanation;
  final int start;
  final int end;
  final int severity; // 1..3

  const Fallacy({
    required this.type,
    required this.excerpt,
    required this.explanation,
    required this.start,
    required this.end,
    required this.severity,
  });

  factory Fallacy.fromJson(Map<String, dynamic> json) {
    return Fallacy(
      type: (json['type'] ?? 'Fallacy') as String,
      excerpt: (json['excerpt'] ?? '') as String,
      explanation: (json['explanation'] ?? '') as String,
      start: (json['start'] ?? 0) as int,
      end: (json['end'] ?? 0) as int,
      severity: (json['severity'] ?? 1) as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'excerpt': excerpt,
    'explanation': explanation,
    'start': start,
    'end': end,
    'severity': severity,
  };
}
