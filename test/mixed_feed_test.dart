import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:varadhi/providers/home_providers.dart';
import 'package:varadhi/providers/core_providers.dart';
import 'package:varadhi/core/storage/secure_storage_service.dart';

class MockSecureStorage implements SecureStorageService {
  final Map<String, String> _map = {};

  @override
  Future<void> write(String key, String value) async {
    _map[key] = value;
  }

  @override
  Future<String?> read(String key) async {
    return _map[key];
  }

  @override
  Future<void> delete(String key) async {
    _map.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fetch mixedFeedProvider', () async {
    HttpOverrides.global = null; // Disable HTTP block inside the test execution
    
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(MockSecureStorage()),
      ],
    );
    addTearDown(container.dispose);

    debugPrint('Reading mixedFeedProvider...');
    try {
      final mixedFeed = await container.read(mixedFeedProvider.future);
      debugPrint('Mixed Feed loaded successfully!');
      debugPrint('Keys in mixedFeed: ${mixedFeed.keys}');
      debugPrint('Ads count: ${(mixedFeed['ads'] as List?)?.length}');
      debugPrint('Polls count: ${(mixedFeed['polls'] as List?)?.length}');
      debugPrint('Posters count: ${(mixedFeed['posters'] as List?)?.length}');
      debugPrint('Quote: ${mixedFeed['quote']}');
    } catch (e, stack) {
      debugPrint('Error in mixedFeedProvider: $e');
      debugPrint(stack.toString());
    }
  });
}
