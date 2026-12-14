import 'dialect.dart';

/// One saved translation. The history list is a list of these, stored as JSON
/// on the device so the app keeps working with no connection.
class TranslationEntry {
  const TranslationEntry({
    required this.id,
    required this.source,
    required this.output,
    required this.dialect,
    required this.createdAt,
    this.model,
  });

  final String id;
  final String source;
  final String output;
  final Dialect dialect;
  final DateTime createdAt;
  final String? model;

  TranslationEntry copyWith({bool? saved}) => this;

  Map<String, dynamic> toJson() => {
        'id': id,
        'source': source,
        'output': output,
        'dialect': dialect.id,
        'createdAt': createdAt.toIso8601String(),
        if (model != null) 'model': model,
      };

  static TranslationEntry? fromJson(Map<String, dynamic> json) {
    final source = json['source'];
    final output = json['output'];
    if (source is! String || output is! String) return null;
    final created = DateTime.tryParse((json['createdAt'] as String?) ?? '');
    return TranslationEntry(
      id: (json['id'] as String?) ?? created?.microsecondsSinceEpoch.toString() ?? source.hashCode.toString(),
      source: source,
      output: output,
      dialect: Dialect.fromId(json['dialect'] as String?),
      createdAt: created ?? DateTime.now(),
      model: json['model'] as String?,
    );
  }
}
