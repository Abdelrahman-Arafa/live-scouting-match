class MatchReportDocument {
  final String title;
  final String subtitle;
  final List<MatchReportSection> sections;

  const MatchReportDocument({
    required this.title,
    required this.subtitle,
    required this.sections,
  });
}

class MatchReportSection {
  final String title;
  final List<String> columns;
  final List<List<String>> rows;
  final List<double> columnWeights;

  const MatchReportSection({
    required this.title,
    required this.columns,
    required this.rows,
    this.columnWeights = const [],
  });
}
