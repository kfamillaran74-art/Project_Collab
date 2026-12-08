import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripcircle/event_store.dart';
import 'package:tripcircle/main.dart';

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
  Future<void> showWelcome(WidgetTester tester, EventStore store) async {
    await tester.pumpWidget(TripCircleApp(store: store));
    expect(find.byType(SplashPage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
  }

  testWidgets('welcome fits a narrow phone viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await showWelcome(tester, MemoryEventStore());
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Create an event'), 220);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an event can be created, edited, and reopened', (tester) async {
    final store = MemoryEventStore();
    await showWelcome(tester, store);

    await tester.scrollUntilVisible(find.text('Create an event'), 250);
    await tester.tap(find.text('Create an event'));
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

    await tester.pumpWidget(const SizedBox());
    await showWelcome(tester, store);
    await tester.scrollUntilVisible(find.text('My events'), 250);
    await tester.tap(find.text('My events'));
    await tester.pumpAndSettle();
    expect(find.text('Summer getaway'), findsOneWidget);
  });
}
