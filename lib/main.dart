import 'dart:async';

import 'package:material_ui/material_ui.dart';

void main() => runApp(const TripCircleApp());

class TripCircleApp extends StatelessWidget {
  const TripCircleApp({super.key});

  static const ink = Color(0xFF192642);
  static const blue = Color(0xFF546CEB);
  static const background = Color(0xFFF8F9FD);

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TripCircle',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue),
      textTheme: Theme.of(context).textTheme
          .apply(bodyColor: ink, displayColor: ink),
    ),
    home: const SplashPage(),
  );
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const WelcomePage()),
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TripCircleApp.background,
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/branding/splash_logo.png',
              width: 150,
              height: 150,
            ),
            const SizedBox(height: 18),
            const Text(
              'tripcircle',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.4,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Make plans. Make memories.',
              style: TextStyle(color: Color(0xFF68748D), fontSize: 15),
            ),
          ],
        ),
      ),
    ),
  );
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(26, 22, 26, 32),
            children: [
              const _Brand(),
              const SizedBox(height: 36),
              const _PlanPreview(),
              const SizedBox(height: 38),
              Text(
                'Make plans.\nMake memories.',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 40,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Bring everyone and every day together in one place. '
                'Plan trips, celebrations, and events with your circle.',
                style: TextStyle(
                  color: Color(0xFF68748D),
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 23),
              const Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  _FeatureChip(Icons.calendar_month_outlined, 'Plan each day'),
                  _FeatureChip(Icons.group_outlined, 'Plan together'),
                ],
              ),
              const SizedBox(height: 34),
              _PrimaryButton(
                label: 'Create an event',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CreateEventPage(),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Center(
                child: Text(
                  'Every great plan starts here.',
                  style: TextStyle(color: Color(0xFF8994AA), fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Image.asset('assets/branding/splash_logo.png', width: 43, height: 43),
      const SizedBox(width: 11),
      const Text(
        'tripcircle',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.1,
        ),
      ),
    ],
  );
}

class _PlanPreview extends StatelessWidget {
  const _PlanPreview();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 342,
    child: Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF8B9AF8), TripCircleApp.blue],
              ),
            ),
          ),
        ),
        Positioned(
          right: -20,
          top: -30,
          child: Container(
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x33FFFFFF), width: 24),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 20,
          top: 35,
          bottom: 17,
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33253A99),
                  blurRadius: 24,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.wb_sunny_rounded,
                      color: Color(0xFFFFB56B),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Coastal weekend',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  '3 days  •  6 people',
                  style: TextStyle(color: Color(0xFF8994AA), fontSize: 12),
                ),
                const SizedBox(height: 17),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF1FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'DAY 2  ·  SATURDAY',
                    style: TextStyle(
                      color: TripCircleApp.blue,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const _PreviewRow(
                  '09:00',
                  'Morning walk',
                  Icons.directions_walk_rounded,
                ),
                const _PreviewRow(
                  '12:30',
                  'Lunch together',
                  Icons.restaurant_rounded,
                ),
                const _PreviewRow(
                  '17:00',
                  'Sunset photos',
                  Icons.photo_camera_rounded,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 8,
          top: 18,
          child: Transform.rotate(
            angle: 0.08,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD99E),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(color: Color(0x2217233F), blurRadius: 12),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_rounded,
                    color: Color(0xFFE07E65),
                    size: 14,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Together',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow(this.time, this.title, this.icon);

  final String time;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        Text(
          time,
          style: const TextStyle(color: Color(0xFF8994AA), fontSize: 11),
        ),
        const SizedBox(width: 11),
        Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F4FE),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: TripCircleApp.blue, size: 15),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: const Color(0xFFE6E9F3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: TripCircleApp.blue),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 58,
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: TripCircleApp.blue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          if (icon != null) ...[const SizedBox(width: 12), Icon(icon)],
        ],
      ),
    ),
  );
}

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  int days = 1;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: TripCircleApp.background,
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
                  color: TripCircleApp.blue,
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
                  color: Color(0xFF68748D),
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
                            color: TripCircleApp.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          days == 1 ? 'day' : 'days',
                          style: const TextStyle(color: Color(0xFF68748D)),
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
                'Choose the length now. You can plan each day next.',
                style: TextStyle(color: Color(0xFF68748D), fontSize: 14),
              ),
              const SizedBox(height: 42),
              _PrimaryButton(
                label: 'Plan the days',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DayPlanPage(days: days),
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

class DayPlanPage extends StatefulWidget {
  const DayPlanPage({super.key, required this.days});

  final int days;

  @override
  State<DayPlanPage> createState() => _DayPlanPageState();
}

class _DayPlanPageState extends State<DayPlanPage> {
  late final List<List<String>> activities = List.generate(
    widget.days,
    (_) => [],
  );
  int selectedDay = 0;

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
    setState(() => activities[targetDay].add(activity));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: TripCircleApp.background,
      title: const Text('Your day plan'),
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
                const Text(
                  'Every day has a story.',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Add activities and shape the plan as you go.',
                  style: TextStyle(color: Color(0xFF68748D)),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 45,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.days,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) => ChoiceChip(
                      label: Text('Day ${index + 1}'),
                      selected: selectedDay == index,
                      onSelected: (_) => setState(() => selectedDay = index),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: activities[selectedDay].isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.edit_calendar_rounded,
                                size: 58,
                                color: TripCircleApp.blue,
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
                                style: TextStyle(color: Color(0xFF68748D)),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: activities[selectedDay].length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) => Card(
                            color: Colors.white,
                            child: ListTile(
                              leading: const Icon(
                                Icons.place_outlined,
                                color: TripCircleApp.blue,
                              ),
                              title: Text(activities[selectedDay][index]),
                              trailing: IconButton(
                                tooltip: 'Remove activity',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => setState(
                                  () => activities[selectedDay].removeAt(index),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
                _PrimaryButton(
                  label: 'Add activity',
                  icon: Icons.add_rounded,
                  onPressed: addActivity,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
