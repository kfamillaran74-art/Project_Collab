import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'event_store.dart';
import 'social_store.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key, required this.socialStore});

  final SocialStore socialStore;

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  late Future<SocialData> data = widget.socialStore.load();
  SocialData? visibleData;
  String query = '';

  void refresh() => setState(() {
    visibleData = null;
    data = widget.socialStore.load();
  });

  Future<void> sendRequest(PreviewPerson person) async {
    try {
      final current = await widget.socialStore.load();
      final updated = current.copyWith(
        sentRequests: {...current.sentRequests, person.id}.toList(),
      );
      if (mounted) setState(() => visibleData = updated);
      await widget.socialStore.save(updated);
    } catch (_) {
      if (mounted) refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the demo request.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Friends')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: FutureBuilder<SocialData>(
            future: data,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: refresh,
                    child: const Text('Try again'),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final social = visibleData ?? snapshot.data!;
              final results = previewPeople.where((person) {
                final text = query.trim().toLowerCase();
                return person.name.toLowerCase().contains(text) ||
                    person.username.toLowerCase().contains(text);
              }).toList();
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
                children: [
                  const _DemoNotice(
                    'Preview people only. Search and requests stay on this phone until real accounts are connected.',
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    key: const Key('people-search'),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search demo people',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => query = value),
                  ),
                  const SizedBox(height: 18),
                  Text('People', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (results.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(18),
                      child: Text('No demo people match your search.'),
                    ),
                  for (final person in results)
                    Card(
                      color: Colors.white,
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline_rounded),
                        ),
                        title: Text(person.name),
                        subtitle: Text(person.username),
                        trailing: social.friends.contains(person.id)
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: TripCircleColors.blue,
                              )
                            : social.sentRequests.contains(person.id)
                            ? const Text('Pending')
                            : social.receivedRequests.contains(person.id)
                            ? const Text('In Inbox')
                            : TextButton(
                                onPressed: () => sendRequest(person),
                                child: const Text('Add'),
                              ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class InboxPage extends StatefulWidget {
  const InboxPage({
    super.key,
    required this.socialStore,
    required this.eventStore,
  });

  final SocialStore socialStore;
  final EventStore eventStore;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late Future<SocialData> data = widget.socialStore.load();
  SocialData? visibleData;

  void refresh() => setState(() {
    visibleData = null;
    data = widget.socialStore.load();
  });

  Future<void> previewIncoming() async {
    try {
      final current = await widget.socialStore.load();
      final updated = current.copyWith(
        receivedRequests: current.friends.contains('maya')
            ? current.receivedRequests
            : {...current.receivedRequests, 'maya'}.toList(),
        demoInvite: true,
        demoInviteAccepted: false,
      );
      if (mounted) setState(() => visibleData = updated);
      await widget.socialStore.save(updated);
    } catch (_) {
      if (mounted) refresh();
      showError();
    }
  }

  void showError() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update the demo inbox.')),
      );
    }
  }

  Future<void> answerFriend(String id, bool accept) async {
    try {
      final current = await widget.socialStore.load();
      final updated = current.copyWith(
        receivedRequests: current.receivedRequests
            .where((person) => person != id)
            .toList(),
        friends: accept ? {...current.friends, id}.toList() : null,
      );
      if (mounted) setState(() => visibleData = updated);
      await widget.socialStore.save(updated);
    } catch (_) {
      if (mounted) refresh();
      showError();
    }
  }

  Future<void> answerInvite(bool accept) async {
    try {
      final current = await widget.socialStore.load();
      if (accept) {
        final start = DateTime.now();
        await widget.eventStore.saveEvent(
          TripEvent(
            id: 'demo-invitation-weekend-camp',
            title: 'Demo weekend camp',
            type: 'School trip',
            location: 'Baguio City',
            startDate: DateTime(start.year, start.month, start.day),
            activities: const [[], []],
          ),
        );
      }
      final updated = current.copyWith(
        demoInvite: false,
        demoInviteAccepted: accept,
      );
      if (mounted) setState(() => visibleData = updated);
      await widget.socialStore.save(updated);
      if (accept && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demo event added. Open Events to see it.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) refresh();
      showError();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Inbox')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: FutureBuilder<SocialData>(
            future: data,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: refresh,
                    child: const Text('Try again'),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final social = visibleData ?? snapshot.data!;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
                children: [
                  const _DemoNotice(
                    'Invitations and requests here are an on-device demo. Nothing is delivered to another phone.',
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: social.demoInviteAccepted
                        ? null
                        : previewIncoming,
                    icon: const Icon(Icons.play_circle_outline_rounded),
                    label: Text(
                      social.demoInviteAccepted
                          ? 'Demo invitation accepted'
                          : 'Preview an incoming invitation',
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Event invitations',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (social.demoInvite)
                    Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'DEMO INVITATION',
                              style: TextStyle(
                                color: TripCircleColors.blue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Weekend camp',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'From Leo Santos · School trip · 2 days · Baguio City',
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: () => answerInvite(false),
                                  child: const Text('Decline'),
                                ),
                                FilledButton(
                                  onPressed: () => answerInvite(true),
                                  child: const Text('Accept'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('No event invitations right now.'),
                    ),
                  const SizedBox(height: 22),
                  Text(
                    'Friend requests',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (social.receivedRequests.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('No incoming friend requests.'),
                    ),
                  for (final id in social.receivedRequests)
                    if (previewPeople.any((person) => person.id == id))
                      Card(
                        color: Colors.white,
                        child: ListTile(
                          title: Text(
                            previewPeople
                                .firstWhere((person) => person.id == id)
                                .name,
                          ),
                          subtitle: const Text('Demo friend request'),
                          trailing: Wrap(
                            spacing: 3,
                            children: [
                              IconButton(
                                tooltip: 'Decline friend request',
                                onPressed: () => answerFriend(id, false),
                                icon: const Icon(Icons.close_rounded),
                              ),
                              IconButton(
                                tooltip: 'Accept friend request',
                                onPressed: () => answerFriend(id, true),
                                icon: const Icon(Icons.check_rounded),
                              ),
                            ],
                          ),
                        ),
                      ),
                  if (social.sentRequests.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Sent requests',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    for (final id in social.sentRequests)
                      if (previewPeople.any((person) => person.id == id))
                        ListTile(
                          title: Text(
                            previewPeople
                                .firstWhere((person) => person.id == id)
                                .name,
                          ),
                          subtitle: const Text('Pending in this demo'),
                        ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class InvitePeoplePage extends StatefulWidget {
  const InvitePeoplePage({
    super.key,
    required this.event,
    required this.socialStore,
  });

  final TripEvent event;
  final SocialStore socialStore;

  @override
  State<InvitePeoplePage> createState() => _InvitePeoplePageState();
}

class _InvitePeoplePageState extends State<InvitePeoplePage> {
  late Future<SocialData> data = widget.socialStore.load();
  SocialData? visibleData;
  String query = '';

  Future<void> invite(PreviewPerson person) async {
    try {
      final current = await widget.socialStore.load();
      final key = '${widget.event.id}:${person.id}';
      final updated = current.copyWith(
        sentInvites: {...current.sentInvites, key}.toList(),
      );
      if (mounted) setState(() => visibleData = updated);
      await widget.socialStore.save(updated);
    } catch (_) {
      if (mounted) {
        setState(() {
          visibleData = null;
          data = widget.socialStore.load();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the demo invitation.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Invite people')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: FutureBuilder<SocialData>(
            future: data,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Could not open demo people.'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final social = visibleData ?? snapshot.data!;
              final results = previewPeople.where((person) {
                final text = query.trim().toLowerCase();
                return person.name.toLowerCase().contains(text) ||
                    person.username.contains(text);
              });
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _DemoNotice(
                    'Preview only: invitations for ${widget.event.title} stay on this phone.',
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    key: const Key('invite-search'),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search demo people',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => query = value),
                  ),
                  const SizedBox(height: 14),
                  for (final person in results)
                    Card(
                      color: Colors.white,
                      child: ListTile(
                        title: Text(person.name),
                        subtitle: Text(person.username),
                        trailing:
                            social.sentInvites.contains(
                              '${widget.event.id}:${person.id}',
                            )
                            ? const Text('Invited')
                            : TextButton(
                                onPressed: () => invite(person),
                                child: const Text('Invite'),
                              ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFEEF1FF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      message,
      style: const TextStyle(color: TripCircleColors.ink, height: 1.35),
    ),
  );
}
