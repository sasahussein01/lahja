import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/providers.dart';
import '../models/dialect.dart';
import '../models/translation.dart';
import '../services/translator.dart';

/// Everything the app knows: the provider chain, settings, the saved history,
/// and the state of the translation on screen. One source of truth, one
/// notifier.
class AppState extends ChangeNotifier {
  AppState({Translator? translator}) : _translator = translator ?? Translator();

  final Translator _translator;
  SharedPreferences? _prefs;

  bool _ready = false;
  bool get ready => _ready;

  bool onboarded = false;
  ThemeMode themeMode = ThemeMode.system;
  Dialect dialect = Dialect.moroccan;

  List<ProviderConfig> providers = List<ProviderConfig>.from(ProviderConfig.defaults);

  List<TranslationEntry> history = <TranslationEntry>[];

  bool translating = false;
  TranslationEntry? result;
  bool resultFromCache = false;
  TranslateException? error;
  String? notice;

  String _lastSource = '';
  Dialect _lastDialect = Dialect.moroccan;

  /// The providers that can actually answer right now, in chain order.
  List<ProviderConfig> get readyProviders =>
      providers.where((p) => p.ready).toList();

  bool get hasAnyKey => readyProviders.isNotEmpty;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;

    onboarded = p.getBool('onboarded') ?? false;
    final themeIndex = p.getInt('themeMode') ?? ThemeMode.system.index;
    themeMode = ThemeMode.values[themeIndex.clamp(0, ThemeMode.values.length - 1)];
    dialect = Dialect.fromId(p.getString('dialect'));
    providers = ProviderConfig.decodeList(p.getString('providers'));

    // A key injected at build time makes the app work out of the box. It is
    // only a default: anything the user saves in Settings wins, and the value
    // lives in the build's environment, never in the repository.
    const injectedKey = String.fromEnvironment('GEMINI_API_KEY');
    if (injectedKey.isNotEmpty) {
      providers = [
        for (final provider in providers)
          if (provider.id == 'gemini' && provider.key.trim().isEmpty)
            provider.copyWith(key: injectedKey)
          else
            provider,
      ];
    }

    final rawHistory = p.getString('history');
    if (rawHistory != null) {
      try {
        final decoded = jsonDecode(rawHistory);
        if (decoded is List) {
          history = decoded
              .whereType<Map>()
              .map((row) => TranslationEntry.fromJson(Map<String, dynamic>.from(row)))
              .whereType<TranslationEntry>()
              .toList();
        }
      } catch (_) {
        history = <TranslationEntry>[];
      }
    }

    _ready = true;
    notifyListeners();
  }

  Future<void> _persistSettings() async {
    final p = _prefs;
    if (p == null) return;
    await p.setBool('onboarded', onboarded);
    await p.setInt('themeMode', themeMode.index);
    await p.setString('dialect', dialect.id);
    await p.setString('providers', ProviderConfig.encodeList(providers));
  }

  Future<void> _persistHistory() async {
    final p = _prefs;
    if (p == null) return;
    await p.setString(
      'history',
      jsonEncode(history.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> completeOnboarding() async {
    onboarded = true;
    notifyListeners();
    await _persistSettings();
  }

  Future<void> setDialect(Dialect value) async {
    if (dialect == value) return;
    dialect = value;
    notifyListeners();
    await _persistSettings();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    if (themeMode == value) return;
    themeMode = value;
    notifyListeners();
    await _persistSettings();
  }

  ProviderConfig providerById(String id) =>
      providers.firstWhere((p) => p.id == id, orElse: () => providers.first);

  Future<void> updateProvider(
    String id, {
    String? key,
    String? baseUrl,
    String? model,
    bool? enabled,
    String? label,
  }) async {
    providers = [
      for (final p in providers)
        if (p.id == id)
          p.copyWith(
            key: key,
            baseUrl: baseUrl,
            model: model,
            enabled: enabled,
            label: label,
          )
        else
          p,
    ];
    notifyListeners();
    await _persistSettings();
  }

  TranslationEntry? cachedFor(String source, Dialect target) {
    final key = source.trim();
    for (final entry in history) {
      if (entry.source.trim() == key && entry.dialect == target) return entry;
    }
    return null;
  }

  /// Translates [text]. A stored translation of the same text and dialect is
  /// served straight away and costs nothing; [force] skips the cache and asks
  /// the chain again.
  Future<void> translate(String text, Dialect target, {bool force = false}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || translating) return;

    _lastSource = trimmed;
    _lastDialect = target;

    if (!force) {
      final cached = cachedFor(trimmed, target);
      if (cached != null) {
        result = cached;
        resultFromCache = true;
        error = null;
        notice = 'الترجمة دي محفوظة على جهازك، مفيش طلب اتبعت.';
        dialect = target;
        notifyListeners();
        return;
      }
    }

    final chain = readyProviders;
    if (chain.isEmpty) {
      result = null;
      resultFromCache = false;
      error = TranslateException(
        TranslateErrorKind.unauthorized,
        'مفيش مزوّد جاهز. حط مفتاح من الإعدادات وهنشتغل على طول.',
        retryable: false,
      );
      notifyListeners();
      return;
    }

    translating = true;
    error = null;
    notice = null;
    notifyListeners();

    TranslateException? lastError;
    var sawRateLimit = false;

    try {
      for (final provider in chain) {
        try {
          final output = await _translator.translate(
            text: trimmed,
            dialect: target,
            apiKey: provider.key,
            baseUrl: provider.baseUrl,
            model: provider.model,
          );
          final entry = TranslationEntry(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            source: trimmed,
            output: output,
            dialect: target,
            createdAt: DateTime.now(),
            model: '${provider.label} · ${provider.model}',
          );
          _remember(entry);
          result = entry;
          resultFromCache = false;
          dialect = target;
          error = null;
          lastError = null;
          break;
        } on TranslateException catch (e) {
          lastError = e;
          if (e.kind == TranslateErrorKind.rateLimited) sawRateLimit = true;
          // A provider that is out of quota, out of credit, misconfigured or
          // offline hands the text to the next one in the chain. The user's
          // text is never lost and never has to be retyped.
          continue;
        }
      }

      if (lastError != null) {
        result = null;
        resultFromCache = false;
        error = sawRateLimit
            ? TranslateException(
                TranslateErrorKind.rateLimited,
                _exhaustedMessage(),
                retryable: true,
              )
            : lastError;
      }
    } finally {
      translating = false;
      notifyListeners();
      await _persistHistory();
      await _persistSettings();
    }
  }

  String _exhaustedMessage() {
    final reset = nextGeminiReset();
    final hour = reset.hour % 12 == 0 ? 12 : reset.hour % 12;
    final minute = reset.minute.toString().padLeft(2, '0');
    final suffix = reset.hour >= 12 ? 'م' : 'ص';
    return 'كل المزوّدين اللي عندهم مفاتيح خلصوا حصتهم دلوقتي. '
        'الحصة المجانية بترجع الساعة $hour:$minute $suffix بتوقيت القاهرة. '
        'أو ضيف مفتاح لمزوّد تاني من الإعدادات.';
  }

  Future<void> retry() async {
    if (_lastSource.isEmpty) return;
    await translate(_lastSource, _lastDialect, force: true);
  }

  void _remember(TranslationEntry entry) {
    history.removeWhere(
      (e) => e.source.trim() == entry.source.trim() && e.dialect == entry.dialect,
    );
    history.insert(0, entry);
    if (history.length > 200) {
      history = history.sublist(0, 200);
    }
  }

  Future<void> deleteEntry(String id) async {
    history.removeWhere((e) => e.id == id);
    if (result?.id == id) {
      result = null;
      resultFromCache = false;
    }
    notifyListeners();
    await _persistHistory();
  }

  Future<void> clearHistory() async {
    history = <TranslationEntry>[];
    result = null;
    resultFromCache = false;
    notifyListeners();
    await _persistHistory();
  }

  void clearResult() {
    result = null;
    resultFromCache = false;
    error = null;
    notice = null;
    notifyListeners();
  }

  /// The Gemini free tier resets at midnight Pacific time. Returns that moment
  /// as a local [DateTime] so the message can name a time he recognises.
  static DateTime nextGeminiReset([DateTime? from]) {
    final now = (from ?? DateTime.now()).toUtc();
    // Pacific is UTC-8 in winter and UTC-7 in summer.
    final offsetHours = (now.month >= 3 && now.month <= 10) ? -7 : -8;
    final pacificNow = now.add(Duration(hours: offsetHours));
    final nextMidnightPacific = DateTime.utc(
      pacificNow.year,
      pacificNow.month,
      pacificNow.day,
    ).add(const Duration(days: 1));
    final resetUtc = nextMidnightPacific.subtract(Duration(hours: offsetHours));
    return resetUtc.toLocal();
  }

  /// A one-line connection check for one provider, used by the settings page.
  Future<String?> testProvider(String id) async {
    final provider = providerById(id);
    if (provider.key.trim().isEmpty) return 'مفيش مفتاح محفوظ للمزوّد ده.';
    try {
      await _translator.translate(
        text: 'ازيك',
        dialect: Dialect.moroccan,
        apiKey: provider.key,
        baseUrl: provider.baseUrl,
        model: provider.model,
      );
      return null;
    } on TranslateException catch (e) {
      return e.message;
    }
  }
}
