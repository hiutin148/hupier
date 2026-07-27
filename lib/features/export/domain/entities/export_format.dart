enum ExportFormat {
  csv,
  pdf;

  String get displayName => switch (this) {
    ExportFormat.csv => 'CSV (.csv)',
    ExportFormat.pdf => 'PDF (.pdf)',
  };

  String get extension => switch (this) {
    ExportFormat.csv => 'csv',
    ExportFormat.pdf => 'pdf',
  };
}
