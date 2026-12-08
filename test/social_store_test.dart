import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tripcircle/social_store.dart';

void main() {
  test('demo social state survives reopening the local store', () async {
    final directory = await Directory.systemTemp.createTemp(
      'tripcircle_social_test_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final store = FileSocialStore(directory: directory);
    expect((await store.load()).friends, isEmpty);
    await store.save(
      const SocialData(
        friends: ['maya'],
        sentRequests: ['nina'],
        sentInvites: ['event-1:leo'],
        demoInviteAccepted: true,
      ),
    );
    final reopened = await FileSocialStore(directory: directory).load();
    expect(reopened.friends, ['maya']);
    expect(reopened.sentRequests, ['nina']);
    expect(reopened.sentInvites, ['event-1:leo']);
    expect(reopened.demoInviteAccepted, isTrue);
  });
}
