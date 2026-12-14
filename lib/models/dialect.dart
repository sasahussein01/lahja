/// The two target dialects the app speaks.
enum Dialect {
  moroccan,
  algerian;

  /// Short label for segmented controls and chips.
  String get short => this == Dialect.moroccan ? 'مغربي' : 'جزائري';

  /// The dialect name alone, for use inside a sentence.
  String get nameInSentence => this == Dialect.moroccan ? 'المغربية' : 'الجزائرية';

  /// Full label used in headings and history rows.
  String get full => this == Dialect.moroccan ? 'الدارجة المغربية' : 'الدارجة الجزائرية';

  /// The name used inside the model instruction.
  String get promptName =>
      this == Dialect.moroccan ? 'الدارجة المغربية' : 'الدارجة الجزائرية';

  String get id => name;

  static Dialect fromId(String? value) {
    return Dialect.values.firstWhere(
      (d) => d.name == value,
      orElse: () => Dialect.moroccan,
    );
  }

  Dialect get other => this == Dialect.moroccan ? Dialect.algerian : Dialect.moroccan;
}
