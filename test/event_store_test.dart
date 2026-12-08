import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tripcircle/event_store.dart';

void main() {
  test(
    'saved events survive a new store instance and cross month boundaries',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'tripcircle_event_test_',
      );
      try {
        final event = TripEvent(
          id: 'event-1',
          title: 'New Year trip',
          type: 'Vacation',
          location: 'Baguio City',
          startDate: DateTime(2026, 12, 31),
          activities: [
            ['Pack bags'],
            ['Visit the market'],
          ],
        );

        await FileEventStore(directory: directory).saveEvent(event);
        final reopened = await FileEventStore(directory: directory)
            .loadEvents();
        expect(reopened, hasLength(1));
        expect(reopened.single.title, 'New Year trip');
        expect(reopened.single.activities[1], ['Visit the market']);
        expect(reopened.single.dateForDay(1), DateTime(2027, 1, 1));

        await FileEventStore(directory: directory).deleteEvent('event-1');
        expect(
          await FileEventStore(directory: directory).loadEvents(),
          isEmpty,
        );
      } finally {
        final file = File(
          '${directory.path}${Platform.pathSeparator}tripcircle_events.json',
        );
        if (await file.exists()) await file.delete();
        await directory.delete();
      }
    },
  );
}
