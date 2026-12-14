import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:lahja/models/dialect.dart';
import 'package:lahja/services/prompt.dart';
import 'package:lahja/services/translator.dart';

http.Response okResponse(String content) => http.Response(
      jsonEncode({
        'choices': [
          {
            'message': {'role': 'assistant', 'content': content},
          }
        ],
      }),
      200,
      headers: {'content-type': 'application/json'},
    );

void main() {
  group('endpoint', () {
    test('bare host gets the OpenAI path', () {
      expect(
        Translator.endpointFor('https://api.koscompute.com').toString(),
        'https://api.koscompute.com/v1/chat/completions',
      );
    });

    test('a /v1 root gets the rest of the path', () {
      expect(
        Translator.endpointFor('https://x.dev/v1/').toString(),
        'https://x.dev/v1/chat/completions',
      );
    });

    test('a complete endpoint is left alone', () {
      expect(
        Translator.endpointFor('https://x.dev/v1/chat/completions').toString(),
        'https://x.dev/v1/chat/completions',
      );
    });
  });

  group('translate', () {
    test('returns the message content, without wrapping quotes', () async {
      final translator = Translator(
        client: MockClient((_) async => okResponse('"كيف داير يا صاحبي؟"')),
      );
      final out = await translator.translate(
        text: 'عامل ايه يا صاحبي؟',
        dialect: Dialect.moroccan,
        apiKey: 'k',
        baseUrl: 'https://x.dev',
        model: 'm',
      );
      expect(out, 'كيف داير يا صاحبي؟');
    });

    test('drops a leading label the model adds anyway', () async {
      final translator = Translator(
        client: MockClient((_) async => okResponse('الترجمة: واش راك؟')),
      );
      final out = await translator.translate(
        text: 'عامل ايه؟',
        dialect: Dialect.algerian,
        apiKey: 'k',
        baseUrl: 'https://x.dev',
        model: 'm',
      );
      expect(out, 'واش راك؟');
    });

    test('429 becomes a rate-limit error after one quiet retry', () async {
      var calls = 0;
      final translator = Translator(
        client: MockClient((_) async {
          calls++;
          return http.Response(
            jsonEncode({
              'error': {
                'message': 'quota exceeded',
                'code': 'rate_limit_exceeded',
              }
            }),
            429,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      await expectLater(
        translator.translate(
          text: 'ازيك',
          dialect: Dialect.moroccan,
          apiKey: 'k',
          baseUrl: 'https://x.dev',
          model: 'm',
        ),
        throwsA(
          isA<TranslateException>().having(
            (e) => e.kind,
            'kind',
            TranslateErrorKind.rateLimited,
          ),
        ),
      );
      expect(calls, 2);
    });

    test('401 is not retried and says the key is the problem', () async {
      var calls = 0;
      final translator = Translator(
        client: MockClient((_) async {
          calls++;
          return http.Response('{"error":{"message":"bad key"}}', 401);
        }),
      );
      await expectLater(
        translator.translate(
          text: 'ازيك',
          dialect: Dialect.moroccan,
          apiKey: 'k',
          baseUrl: 'https://x.dev',
          model: 'm',
        ),
        throwsA(
          isA<TranslateException>()
              .having((e) => e.kind, 'kind', TranslateErrorKind.unauthorized)
              .having((e) => e.retryable, 'retryable', false),
        ),
      );
      expect(calls, 1);
    });

    test('an empty answer is an error, not an empty result', () async {
      final translator = Translator(
        client: MockClient((_) async => okResponse('   ')),
      );
      await expectLater(
        translator.translate(
          text: 'ازيك',
          dialect: Dialect.moroccan,
          apiKey: 'k',
          baseUrl: 'https://x.dev',
          model: 'm',
        ),
        throwsA(
          isA<TranslateException>().having(
            (e) => e.kind,
            'kind',
            TranslateErrorKind.badResponse,
          ),
        ),
      );
    });

    test('a missing key fails before any request', () async {
      var calls = 0;
      final translator = Translator(
        client: MockClient((_) async {
          calls++;
          return okResponse('x');
        }),
      );
      await expectLater(
        translator.translate(
          text: 'ازيك',
          dialect: Dialect.moroccan,
          apiKey: '',
          baseUrl: 'https://x.dev',
          model: 'm',
        ),
        throwsA(isA<TranslateException>()),
      );
      expect(calls, 0);
    });
  });

  group('prompt', () {
    test('names the target dialect and carries example pairs', () {
      final moroccan = systemPrompt(Dialect.moroccan);
      final algerian = systemPrompt(Dialect.algerian);
      expect(moroccan, contains('الدارجة المغربية'));
      expect(moroccan, contains('دابا'));
      expect(algerian, contains('الدارجة الجزائرية'));
      expect(algerian, contains('ضرك'));
      expect(moroccan, isNot(equals(algerian)));
    });

    test('forbids commentary and Modern Standard Arabic drift', () {
      final prompt = systemPrompt(Dialect.moroccan);
      expect(prompt, contains('اكتب الترجمة فقط'));
      expect(prompt, contains('ممنوع الفصحى'));
    });
  });
}
