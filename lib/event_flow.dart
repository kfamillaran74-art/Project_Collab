import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'event_store.dart';
import 'social_flow.dart';
import 'social_store.dart';

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key, required this.store, this.onCreated});

  final EventStore store;
  final ValueChanged<TripEvent>? onCreated;

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  int days = 1;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: TripCircleColors.background,
      title: const Text('Create an event'),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
            children: [
              const Text(
                'FIRST, THE DAYS',
                style: TextStyle(
                  color: TripCircleColors.blue,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'How many days is your event?',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800, height: 1.15),
              ),
              const SizedBox(height: 12),
              const Text(
                'We’ll make a space to plan activities for every day.',
                style: TextStyle(
                  color: TripCircleColors.secondaryText,
                  fontSize: 16,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 36),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 25,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: const Color(0xFFE6E9F3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'Remove a day',
                      onPressed: days > 1 ? () => setState(() => days--) : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Column(
                      children: [
                        Text(
                          '$days',
                          style: const TextStyle(
                            fontSize: 58,
                            height: 1,
                            fontWeight: FontWeight.w800,
                            color: TripCircleColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          days == 1 ? 'day' : 'days',
                          style: const TextStyle(
                            color: TripCircleColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Add a day',
                      onPressed: days < 60
                          ? () => setState(() => days++)
                          : null,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Choose the length now. Add event details next.',
                style: TextStyle(
                  color: TripCircleColors.secondaryText,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 42),
              TripCircleButton(
                label: 'Continue',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EventDetailsPage(
                      store: widget.store,
                      days: days,
                      onCreated: widget.onCreated,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class EventDetailsPage extends StatefulWidget {
  const EventDetailsPage({
    super.key,
    required this.store,
    required this.days,
    this.onCreated,
  });

  final EventStore store;
  final int days;
  final ValueChanged<TripEvent>? onCreated;

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  static const types = [
    'Vacation',
    'Holiday',
    'Family trip',
    'School trip',
    'Celebration',
    'Other',
  ];

  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final locationController = TextEditingController();
  DateTime startDate = DateTime.now();
  String eventType = types.first;
  bool saving = false;

  @override
  void dispose() {
    titleController.dispose();
    locationController.dispose();
    super.dispose();
  }

  Future<void> pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => startDate = picked);
  }

  Future<void> createEvent() async {
    if (saving || !formKey.currentState!.validate()) return;
    final event = TripEvent(
      id: DateTime.now().toUtc().microsecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      type: eventType,
      location: locationController.text.trim(),
      startDate: DateTime(startDate.year, startDate.month, startDate.day),
      activities: List.generate(widget.days, (_) => <String>[]),
    );
    setState(() => saving = true);
    try {
      await widget.store.saveEvent(event);
      if (!mounted) return;
      if (widget.onCreated != null) {
        widget.onCreated!(event);
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) =>
              MyEventsPage(store: widget.store, initialEvent: event),
        ),
        (_) => false,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save this event. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: TripCircleColors.background,
      title: const Text('Event details'),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(26, 22, 26, 28),
              children: [
                Text(
                  'Tell us about your event.',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.days} ${widget.days == 1 ? 'day' : 'days'} to plan together',
                  style: const TextStyle(color: TripCircleColors.secondaryText),
                ),
                const SizedBox(height: 28),
                TextFormField(
                  key: const Key('event-name'),
                  controller: titleController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Event name',
                    hintText: 'e.g. Summer getaway',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter an event name'
                      : null,
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  key: const Key('event-type'),
                  initialValue: eventType,
                  decoration: const InputDecoration(
                    labelText: 'Event type',
                    border: OutlineInputBorder(),
                  ),
                  items: types
                      .map(
                        (type) =>
                            DropdownMenuItem(value: type, child: Text(type)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => eventType = value);
                  },
                ),
                const SizedBox(height: 18),
                TextFormField(
                  key: const Key('event-location'),
                  controller: locationController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'e.g. Baguio City',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a location'
                      : null,
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  key: const Key('start-date'),
                  onPressed: pickStartDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(
                    'Starts ${MaterialLocalizations.of(context).formatMediumDate(startDate)}',
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 17,
                      horizontal: 16,
                    ),
                    alignment: Alignment.centerLeft,
                  ),
                ),
                const SizedBox(height: 34),
                TripCircleButton(
                  label: saving ? 'Saving...' : 'Create event',
                  onPressed: saving ? null : createEvent,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class MyEventsPage extends StatefulWidget {
  const MyEventsPage({
    super.key,
    required this.store,
    this.initialEvent,
    this.showCreateAction = true,
    this.socialStore,
  });

  final EventStore store;
  final TripEvent? initialEvent;
  final bool showCreateAction;
  final SocialStore? socialStore;

  @override
  State<MyEventsPage> createState() => _MyEventsPageState();
}

class _MyEventsPageState extends State<MyEventsPage> {
  late Future<List<TripEvent>> eventsFuture;

  @override
  void initState() {
    super.initState();
    eventsFuture = widget.store.loadEvents();
    if (widget.initialEvent != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) openEvent(widget.initialEvent!);
      });
    }
  }

  void refresh() => setState(() {
    eventsFuture = widget.store.loadEvents();
  });

  Future<void> openEvent(TripEvent event) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DayPlanPage(
          store: widget.store,
          event: event,
          socialStore: widget.socialStore,
        ),
      ),
    );
    if (mounted) refresh();
  }

  Future<void> deleteEvent(TripEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text(
          'Remove ${event.title} and its day plans from this device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.store.deleteEvent(event.id);
      if (mounted) refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete this event.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: TripCircleColors.background,
      title: const Text('My events'),
      actions: widget.showCreateAction
          ? [
              IconButton(
                tooltip: 'Create event',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CreateEventPage(store: widget.store),
                  ),
                ),
                icon: const Icon(Icons.add_rounded),
              ),
            ]
          : [],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: FutureBuilder<List<TripEvent>>(
            future: eventsFuture,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Could not open saved events.'),
                      TextButton(
                        onPressed: refresh,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final events = snapshot.data!.reversed.toList();
              if (events.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.event_note_rounded,
                        size: 62,
                        color: TripCircleColors.blue,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No events yet',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Create an event to start planning.',
                        style: TextStyle(color: TripCircleColors.secondaryText),
                      ),
                      const SizedBox(height: 24),
                      if (widget.showCreateAction)
                        FilledButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  CreateEventPage(store: widget.store),
                            ),
                          ),
                          child: const Text('Create an event'),
                        ),
                    ],
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                itemCount: events.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final event = events[index];
                  final dates = MaterialLocalizations.of(context);
                  final first = dates.formatMediumDate(event.startDate);
                  final last = dates.formatMediumDate(
                    event.dateForDay(event.dayCount - 1),
                  );
                  return Card(
                    color: Colors.white,
                    child: ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFEEF1FF),
                        child: Icon(
                          Icons.route_rounded,
                          color: TripCircleColors.blue,
                        ),
                      ),
                      title: Text(
                        event.title,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${event.type} · ${event.location}\n$first – $last',
                      ),
                      isThreeLine: true,
                      onTap: () => openEvent(event),
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Event options',
                        onSelected: (value) {
                          if (value == 'delete') deleteEvent(event);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete event'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    ),
  );
}

class DayPlanPage extends StatefulWidget {
  const DayPlanPage({
    super.key,
    required this.store,
    required this.event,
    this.socialStore,
  });

  final EventStore store;
  final TripEvent event;
  final SocialStore? socialStore;

  @override
  State<DayPlanPage> createState() => _DayPlanPageState();
}

class _DayPlanPageState extends State<DayPlanPage> {
  late TripEvent event = widget.event;
  int selectedDay = 0;
  bool saving = false;

  Future<void> saveActivities(List<List<String>> activities) async {
    if (saving) return;
    final updated = event.withActivities(activities);
    setState(() => saving = true);
    try {
      await widget.store.saveEvent(updated);
      if (mounted) setState(() => event = updated);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the day plan.')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> addActivity() async {
    var draft = '';
    final targetDay = selectedDay;
    final activity = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Add to Day ${targetDay + 1}'),
        content: TextField(
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'e.g. Visit the museum'),
          onChanged: (value) => draft = value,
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(draft.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (!mounted || activity == null || activity.isEmpty) return;
    final updated = event.activities.map((day) => [...day]).toList();
    updated[targetDay].add(activity);
    await saveActivities(updated);
  }

  Future<void> removeActivity(int index) async {
    final updated = event.activities.map((day) => [...day]).toList();
    updated[selectedDay].removeAt(index);
    await saveActivities(updated);
  }

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatFullDate(event.dateForDay(selectedDay));
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TripCircleColors.background,
        title: Text(event.title),
        actions: [
          if (widget.socialStore != null)
            IconButton(
              tooltip: 'Invite people',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => InvitePeoplePage(
                    event: event,
                    socialStore: widget.socialStore!,
                  ),
                ),
              ),
              icon: const Icon(Icons.person_add_alt_1_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.location,
                    style: const TextStyle(
                      color: TripCircleColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Every day has a story.',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 45,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: event.dayCount,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) => ChoiceChip(
                        label: Text('Day ${index + 1}'),
                        selected: selectedDay == index,
                        onSelected: (_) => setState(() => selectedDay = index),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    date,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: event.activities[selectedDay].isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.edit_calendar_rounded,
                                  size: 58,
                                  color: TripCircleColors.blue,
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  'Nothing planned for Day ${selectedDay + 1} yet.',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Start with one activity.',
                                  style: TextStyle(
                                    color: TripCircleColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            itemCount: event.activities[selectedDay].length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) => Card(
                              color: Colors.white,
                              child: ListTile(
                                leading: const Icon(
                                  Icons.place_outlined,
                                  color: TripCircleColors.blue,
                                ),
                                title: Text(
                                  event.activities[selectedDay][index],
                                ),
                                trailing: IconButton(
                                  tooltip: 'Remove activity',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: saving
                                      ? null
                                      : () => removeActivity(index),
                                ),
                              ),
                            ),
                          ),
                  ),
                  TripCircleButton(
                    label: saving ? 'Saving...' : 'Add activity',
                    icon: Icons.add_rounded,
                    onPressed: saving ? null : addActivity,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
