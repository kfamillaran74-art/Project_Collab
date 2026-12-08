import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tripcircle/preview_auth_store.dart';

void main() {
  test('local preview profile can be reopened', () async {
    final directory = await Directory.systemTemp.createTemp(
      'tripcircle_profile_test_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final store = FilePreviewAuthStore(directory: directory);
    expect(await store.loadProfile(), isNull);
    await store.saveProfile(
      const LocalProfile(name: 'Alex', email: 'alex@example.com'),
    );
    final reopened = await FilePreviewAuthStore(directory: directory)
        .loadProfile();
    expect(reopened?.name, 'Alex');
    expect(reopened?.email, 'alex@example.com');
  });
}
