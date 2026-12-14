import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/dialect.dart';
import 'prompt.dart';

enum TranslateErrorKind {
  rateLimited,
  unauthorized,
  modelMissing,
  network,
  timeout,
  server,
  badResponse,
  emptyInput,
}

class TranslateException implements Exception {
  TranslateException(this.kind, this.message, {this.retryable = true});

  final TranslateErrorKind kind;
  final String message;
  final bool retryable;

  @override
  String toString() => message;
}

class Translator {
  Translator({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Turns whatever the user typed into a full chat-completions URL.
  /// Accepts a bare host, a `/v1` root, or the complete endpoint.
  static Uri endpointFor(String baseUrl) {
    var base = baseUrl.trim();
    if (base.isEmpty) {
      throw TranslateException(
        TranslateErrorKind.badResponse,
        'عنوان الـ API فاضي. راجع إعدادات المزوّد.',
        retryable: false,
      );
    }
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    if (base.endsWith('/chat/completions')) return Uri.parse(base);
    if (base.endsWith('/v1')) return Uri.parse('$base/chat/completions');
    return Uri.parse('$base/v1/chat/completions');
  }

  Future<String> translate({
    required String text,
    required Dialect dialect,
    required String apiKey,
    required String baseUrl,
    required String model,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw TranslateException(
        TranslateErrorKind.emptyInput,
        'اكتب حاجة الأول.',
        retryable: false,
      );
    }
    if (apiKey.trim().isEmpty) {
      throw TranslateException(
        TranslateErrorKind.unauthorized,
        'مفيش مفتاح محفوظ. افتح الإعدادات وحط المفتاح.',
        retryable: false,
      );
    }

    final body = jsonEncode({
      'model': model.trim(),
      'messages': [
        {'role': 'system', 'content': systemPrompt(dialect)},
        {'role': 'user', 'content': trimmed},
      ],
      'temperature': 0.25,
      'top_p': 0.9,
      'max_tokens': 1200,
      'stream': false,
    });

    final uri = endpointFor(baseUrl);
    var attempt = 0;
    while (true) {
      attempt++;
      try {
        final response = await _client
            .post(
              uri,
              headers: {
                'Authorization': 'Bearer ${apiKey.trim()}',
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: utf8.encode(body),
            )
            .timeout(const Duration(seconds: 75));

        if (response.statusCode == 200) {
          return _readContent(response);
        }

        final detail = _readError(response);
        if (response.statusCode == 429) {
          // The endpoint allows one request at a time. One quiet retry is
          // usually enough; after that the user gets the button back.
          if (attempt < 2) {
            await Future<void>.delayed(const Duration(seconds: 3));
            continue;
          }
          throw TranslateException(
            TranslateErrorKind.rateLimited,
            'المحرك مشغول دلوقتي (طلبات كتير في نفس اللحظة). استنى ثانية وحاول تاني.',
          );
        }
        if (response.statusCode == 401 || response.statusCode == 403) {
          throw TranslateException(
            TranslateErrorKind.unauthorized,
            'المفتاح مرفوض من السيرفر. راجع المفتاح في الإعدادات.',
            retryable: false,
          );
        }
        if (response.statusCode == 404) {
          throw TranslateException(
            TranslateErrorKind.modelMissing,
            'اسم الموديل مش موجود على السيرفر ده. راجع اسم الموديل في الإعدادات.',
            retryable: false,
          );
        }
        if (response.statusCode >= 500) {
          throw TranslateException(
            TranslateErrorKind.server,
            'السيرفر رجع خطأ (${response.statusCode}). حاول تاني بعد شوية.',
          );
        }
        throw TranslateException(
          TranslateErrorKind.badResponse,
          'الطلب اترفض (${response.statusCode})${detail.isEmpty ? '' : ': $detail'}',
        );
      } on TranslateException {
        rethrow;
      } on TimeoutException {
        throw TranslateException(
          TranslateErrorKind.timeout,
          'السيرفر اتأخر في الرد. جرب تاني.',
        );
      } on SocketException {
        throw TranslateException(
          TranslateErrorKind.network,
          'مفيش اتصال بالإنترنت.',
        );
      } on http.ClientException {
        throw TranslateException(
          TranslateErrorKind.network,
          'مفيش اتصال بالإنترنت.',
        );
      } on FormatException {
        throw TranslateException(
          TranslateErrorKind.badResponse,
          'رد غير مفهوم من السيرفر.',
        );
      }
    }
  }

  String _readContent(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw TranslateException(
        TranslateErrorKind.badResponse,
        'رد غير مفهوم من السيرفر.',
      );
    }
    if (decoded is! Map) {
      throw TranslateException(
        TranslateErrorKind.badResponse,
        'رد غير مفهوم من السيرفر.',
      );
    }
    final choices = decoded['choices'];
    String? content;
    if (choices is List && choices.isNotEmpty) {
      final first = choices.first;
      if (first is Map) {
        final message = first['message'];
        if (message is Map) {
          final raw = message['content'];
          if (raw is String) content = raw;
          if (raw is List) {
            final buffer = StringBuffer();
            for (final part in raw) {
              if (part is Map && part['text'] is String) {
                buffer.write(part['text'] as String);
              }
            }
            content = buffer.toString();
          }
        }
        if (content == null && first['text'] is String) {
          content = first['text'] as String;
        }
      }
    }
    final cleaned = _clean(content ?? '');
    if (cleaned.isEmpty) {
      throw TranslateException(
        TranslateErrorKind.badResponse,
        'المحرك رجع رد فاضي. حاول تاني.',
      );
    }
    return cleaned;
  }

  /// Strips the wrapping a chat model sometimes adds even when told not to:
  /// quote marks around the whole answer, or a leading "الترجمة:" label.
  String _clean(String raw) {
    var text = raw.trim();
    if (text.length > 1 &&
        ((text.startsWith('"') && text.endsWith('"')) ||
            (text.startsWith('«') && text.endsWith('»')))) {
      text = text.substring(1, text.length - 1).trim();
    }
    for (final label in const [
      'الترجمة:',
      'الترجمة بالدارجة:',
      'الترجمة إلى الدارجة المغربية:',
      'الترجمة إلى الدارجة الجزائرية:',
      'Translation:',
    ]) {
      if (text.startsWith(label)) {
        text = text.substring(label.length).trim();
      }
    }
    return text;
  }

  String _readError(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map) {
        final error = decoded['error'];
        if (error is Map && error['message'] is String) {
          return (error['message'] as String).trim();
        }
        if (decoded['message'] is String) {
          return (decoded['message'] as String).trim();
        }
      }
    } catch (_) {
      // An error body that is not JSON carries nothing useful.
    }
    return '';
  }
}
