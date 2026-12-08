import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripcircle/event_store.dart';
import 'package:tripcircle/main.dart';
import 'package:tripcircle/preview_auth_store.dart';
import 'package:tripcircle/social_store.dart';
import 'package:tripcircle/social_flow.dart';

class MemorySocialStore implements SocialStore {
  SocialData data = const SocialData();

  @override
  Future<SocialData> load() => SynchronousFuture(data);

  @override
  Future<void> save(SocialData value) {
    data = value;
    return SynchronousFuture(null);
  }
}

class MemoryPreviewAuthStore implements PreviewAuthStore {
  LocalProfile? profile;

  @override
  Future<LocalProfile?> loadProfile() async => profile;

  @override
  Future<void> saveProfile(LocalProfile value) async => profile = value;
}

class MemoryEventStore implements EventStore {
  final events = <TripEvent>[];

  @override
  Future<List<TripEvent>> loadEvents() async => [...events];

  @override
  Future<void> saveEvent(TripEvent event) async {
    final index = events.indexWhere((item) => item.id == event.id);
    if (index == -1) {
      events.add(event);
    } else {
      events[index] = event;
    }
  }

  @override
  Future<void> deleteEvent(String id) async {
    events.removeWhere((event) => event.id == id);
  }
}

void main() {
  Future<void> showWelcome(
    WidgetTester tester,
    EventStore store,
    PreviewAuthStore authStore,
  ) async {
    await tester.pumpWidget(TripCircleApp(store: store, authStore: authStore));
    expect(find.byType(SplashPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
  }

  testWidgets('welcome fits a narrow phone viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await showWelcome(tester, MemoryEventStore(), MemoryPreviewAuthStore());
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Sign up'), 220);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an event can be created, edited, and reopened', (tester) async {
    final store = MemoryEventStore();
    final authStore = MemoryPreviewAuthStore();
    await showWelcome(tester, store, authStore);

    await tester.scrollUntilVisible(find.text('Sign up'), 250);
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not secure sign-in'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('profile-name')), 'Alex');
    await tester.enterText(
      find.byKey(const Key('profile-email')),
      'alex@example.com',
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('auth-submit')),
      180,
      scrollable: find
          .descendant(
            of: find.byType(PreviewAuthPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Events'), findsOneWidget);
    expect(find.byTooltip('Add event'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Alex'), findsOneWidget);
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add event'));
    await tester.pumpAndSettle();
    expect(find.text('How many days is your event?'), findsOneWidget);

    await tester.tap(find.byTooltip('Add a day'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('event-name')),
      'Summer getaway',
    );
    await tester.enterText(
      find.byKey(const Key('event-location')),
      'Baguio City',
    );
    await tester.ensureVisible(find.text('Create event'));
    await tester.tap(find.text('Create event'));
    await tester.pumpAndSettle();

    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text('Day 2'), findsOneWidget);
    await tester.tap(find.text('Add activity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Museum visit');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(find.text('Museum visit'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('My events'), findsOneWidget);
    await tester.tap(find.text('Summer getaway'));
    await tester.pumpAndSettle();
    expect(find.text('Museum visit'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Log in'), 250);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('profile-email')),
      'alex@example.com',
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('auth-submit')),
      180,
      scrollable: find
          .descendant(
            of: find.byType(PreviewAuthPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Summer getaway'), findsOneWidget);
  });

  testWidgets(
    'friends, inbox, and event invitations preview on a narrow phone',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final events = MemoryEventStore();
      final social = MemorySocialStore();
      await tester.pumpWidget(
        MaterialApp(
          home: AppShell(
            store: events,
            authStore: MemoryPreviewAuthStore(),
            socialStore: social,
            profile: const LocalProfile(
              name: 'Alex',
              email: 'alex@example.com',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Friends'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('people-search')), 'maya');
      await tester.pump();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(social.data.sentRequests, contains('maya'));

      await tester.tap(find.text('Inbox'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preview an incoming invitation'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Event invitations'), findsOneWidget);
      expect(find.text('No event invitations right now.'), findsNothing);
      final inboxList = find.descendant(
        of: find.byType(InboxPage),
        matching: find.byType(ListView),
      );
      await tester.drag(inboxList, const Offset(0, -230));
      await tester.pumpAndSettle();
      expect(find.text('Weekend camp'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
      await tester.pumpAndSettle();
      await tester.drag(inboxList, const Offset(0, -140));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Accept friend request'));
      await tester.pumpAndSettle();
      expect(social.data.friends, contains('maya'));
      expect(
        events.events.any((event) => event.title == 'Demo weekend camp'),
        isTrue,
      );
      await tester.tap(find.text('Events'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Demo weekend camp'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Invite people'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('invite-search')), 'nina');
      await tester.pump();
      await tester.tap(find.text('Invite'));
      await tester.pumpAndSettle();
      expect(find.text('Invited'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
