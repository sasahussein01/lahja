import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lahja/core/providers.dart';
import 'package:lahja/state/app_state.dart';

/// Run with:
///   flutter test --dart-define=GEMINI_API_KEY=env-test-key test/env_key_test.dart
///
/// The build injects the key through --dart-define, so these tests check the
/// two rules that make that safe: the injected value is only a default, and a
/// key the user saved in Settings always wins.
void main() {
  const injected = String.fromEnvironment('GEMINI_API_KEY');

  test('the build-time key fills an empty Gemini slot', () async {
    if (injected.isEmpty) {
      // Without the define there is nothing to assert; CI passes it in the
      // build, and the golden suite runs without it.
      return;
    }
    SharedPreferences.setMockInitialValues({
      'providers': ProviderConfig.encodeList(ProviderConfig.defaults),
    });
    final state = AppState();
    await state.load();
    expect(state.providerById('gemini').key, injected);
    expect(state.hasAnyKey, isTrue);
  });

  test('a key saved in settings overrides the build-time key', () async {
    if (injected.isEmpty) return;
    final saved = ProviderConfig.defaults.first.copyWith(key: 'key-from-settings');
    SharedPreferences.setMockInitialValues({
      'providers': ProviderConfig.encodeList([saved, ...ProviderConfig.defaults.skip(1)]),
    });
    final state = AppState();
    await state.load();
    expect(state.providerById('gemini').key, 'key-from-settings');
  });

  test('an empty define leaves the app asking for a key', () async {
    if (injected.isNotEmpty) return;
    SharedPreferences.setMockInitialValues({
      'providers': ProviderConfig.encodeList(ProviderConfig.defaults),
    });
    final state = AppState();
    await state.load();
    expect(state.providerById('gemini').key, isEmpty);
    expect(state.hasAnyKey, isFalse);
  });

  test('the saved providers survive a round trip', () {
    final encoded = ProviderConfig.encodeList(ProviderConfig.defaults);
    final decoded = ProviderConfig.decodeList(encoded);
    expect(decoded.length, ProviderConfig.defaults.length);
    expect(decoded.first.id, 'gemini');
    expect(decoded.first.baseUrl, contains('generativelanguage'));
  });
}
