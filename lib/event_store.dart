import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class TripEvent {
  const TripEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.location,
    required this.startDate,
    required this.activities,
  });

  final String id;
  final String title;
  final String type;
  final String location;
  final DateTime startDate;
  final List<List<String>> activities;

  int get dayCount => activities.length;

  DateTime dateForDay(int index) =>
      DateTime(startDate.year, startDate.month, startDate.day + index);

  TripEvent withActivities(List<List<String>> updatedActivities) => TripEvent(
    id: id,
    title: title,
    type: type,
    location: location,
    startDate: startDate,
    activities: updatedActivities,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'type': type,
    'location': location,
    'startDate': startDate.toIso8601String(),
    'activities': activities,
  };

  factory TripEvent.fromJson(Map<String, dynamic> json) => TripEvent(
    id: json['id'] as String,
    title: json['title'] as String,
    type: json['type'] as String,
    location: json['location'] as String,
    startDate: DateTime.parse(json['startDate'] as String),
    activities: (json['activities'] as List<dynamic>)
        .map((day) => (day as List<dynamic>).cast<String>())
        .toList(),
  );
}

abstract class EventStore {
  Future<List<TripEvent>> loadEvents();
  Future<void> saveEvent(TripEvent event);
  Future<void> deleteEvent(String id);
}

class FileEventStore implements EventStore {
  const FileEventStore({this.directory});

  final Directory? directory;

  Future<File> _eventsFile() async {
    final folder = directory ?? await getApplicationDocumentsDirectory();
    return File(
      '${folder.path}${Platform.pathSeparator}tripcircle_events.json',
    );
  }

  @override
  Future<List<TripEvent>> loadEvents() async {
    final file = await _eventsFile();
    if (!await file.exists()) return [];
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List<dynamic>) {
      throw const FormatException('Saved events have an invalid format.');
    }
    return decoded
        .map((item) => TripEvent.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveEvent(TripEvent event) async {
    final events = await loadEvents();
    final index = events.indexWhere((item) => item.id == event.id);
    if (index == -1) {
      events.add(event);
    } else {
      events[index] = event;
    }
    await _writeEvents(events);
  }

  @override
  Future<void> deleteEvent(String id) async {
    final events = await loadEvents();
    events.removeWhere((event) => event.id == id);
    await _writeEvents(events);
  }

  Future<void> _writeEvents(List<TripEvent> events) async {
    final file = await _eventsFile();
    await file.writeAsString(
      jsonEncode(events.map((event) => event.toJson()).toList()),
      flush: true,
    );
  }
}
