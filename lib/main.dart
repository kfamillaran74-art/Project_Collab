import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'event_flow.dart';
import 'event_store.dart';

void main() => runApp(const TripCircleApp());

class TripCircleApp extends StatelessWidget {
  const TripCircleApp({super.key, this.store = const FileEventStore()});

  final EventStore store;

  static const ink = TripCircleColors.ink;
  static const blue = TripCircleColors.blue;
  static const background = TripCircleColors.background;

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
    home: SplashPage(store: store),
  );
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.store});

  final EventStore store;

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
        MaterialPageRoute<void>(
          builder: (_) => WelcomePage(store: widget.store),
        ),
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
  const WelcomePage({super.key, required this.store});

  final EventStore store;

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
              TripCircleButton(
                label: 'Create an event',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CreateEventPage(store: store),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => MyEventsPage(store: store),
                    ),
                  ),
                  icon: const Icon(Icons.event_note_outlined),
                  label: const Text('My events'),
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
