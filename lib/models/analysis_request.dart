class AnalysisRequest {
  final String text;
  final String language;
  final bool includeRewrite;

  const AnalysisRequest({
    required this.text,
    this.language = 'en',
    this.includeRewrite = true,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'language': language,
    'includeRewrite': includeRewrite,
  };
}
