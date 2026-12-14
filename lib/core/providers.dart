import 'dart:convert';

/// One provider in the chain. Every provider speaks the same OpenAI-compatible
/// chat-completions shape, so a translation only needs a URL, a model and a key.
class ProviderConfig {
  const ProviderConfig({
    required this.id,
    required this.label,
    required this.baseUrl,
    required this.model,
    this.key = '',
    this.enabled = true,
    this.hint = '',
    this.keyUrl = '',
  });

  final String id;
  final String label;
  final String baseUrl;
  final String model;
  final String key;
  final bool enabled;
  final String hint;
  final String keyUrl;

  bool get ready => enabled && key.trim().isNotEmpty;

  ProviderConfig copyWith({
    String? baseUrl,
    String? model,
    String? key,
    bool? enabled,
    String? label,
  }) {
    return ProviderConfig(
      id: id,
      label: label ?? this.label,
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      key: key ?? this.key,
      enabled: enabled ?? this.enabled,
      hint: hint,
      keyUrl: keyUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'baseUrl': baseUrl,
        'model': model,
        'key': key,
        'enabled': enabled,
        'hint': hint,
        'keyUrl': keyUrl,
      };

  static ProviderConfig? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String) return null;
    final fallback = defaults.firstWhere(
      (p) => p.id == id,
      orElse: () => ProviderConfig(id: id, label: id, baseUrl: '', model: ''),
    );
    return ProviderConfig(
      id: id,
      label: (json['label'] as String?) ?? fallback.label,
      baseUrl: (json['baseUrl'] as String?) ?? fallback.baseUrl,
      model: (json['model'] as String?) ?? fallback.model,
      key: (json['key'] as String?) ?? '',
      enabled: (json['enabled'] as bool?) ?? true,
      hint: (json['hint'] as String?) ?? fallback.hint,
      keyUrl: (json['keyUrl'] as String?) ?? fallback.keyUrl,
    );
  }

  /// The chain as it ships. No key is baked into the build: the user pastes
  /// their own, and the app simply skips a provider that has none.
  static const List<ProviderConfig> defaults = [
    ProviderConfig(
      id: 'gemini',
      label: 'Google Gemini',
      baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai/',
      model: 'gemini-3.1-flash-lite',
      hint: 'مجاني: 15 طلب في الدقيقة و500 في اليوم',
      keyUrl: 'aistudio.google.com/apikey',
    ),
    ProviderConfig(
      id: 'koscompute',
      label: 'Koscompute',
      baseUrl: 'https://api.koscompute.com',
      model: 'kosmik/deepseek-v4.1-flash-uncensored',
      hint: 'سيرفر خاص: طلب واحد في نفس اللحظة',
    ),
    ProviderConfig(
      id: 'custom',
      label: 'مزوّد تالت',
      baseUrl: '',
      model: '',
      enabled: false,
      hint: 'أي سيرفر متوافق مع OpenAI',
    ),
  ];

  static String encodeList(List<ProviderConfig> providers) =>
      jsonEncode(providers.map((p) => p.toJson()).toList());

  static List<ProviderConfig> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return List<ProviderConfig>.from(defaults);
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return List<ProviderConfig>.from(defaults);
      final stored = <String, ProviderConfig>{};
      for (final row in decoded.whereType<Map>()) {
        final config = ProviderConfig.fromJson(Map<String, dynamic>.from(row));
        if (config != null) stored[config.id] = config;
      }
      // Keep the shipped order and make sure every known slot exists, so a
      // stored chain from an older build still opens with all three slots.
      return [
        for (final base in defaults) stored[base.id] ?? base,
      ];
    } catch (_) {
      return List<ProviderConfig>.from(defaults);
    }
  }
}
