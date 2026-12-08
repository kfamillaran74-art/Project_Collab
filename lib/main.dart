import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'event_flow.dart';
import 'event_store.dart';
import 'preview_auth_store.dart';
import 'social_flow.dart';
import 'social_store.dart';

void main() => runApp(const TripCircleApp());

class TripCircleApp extends StatelessWidget {
  const TripCircleApp({
    super.key,
    this.store = const FileEventStore(),
    this.authStore = const FilePreviewAuthStore(),
    this.socialStore = const FileSocialStore(),
  });

  final EventStore store;
  final PreviewAuthStore authStore;
  final SocialStore socialStore;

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
    home: SplashPage(
      store: store,
      authStore: authStore,
      socialStore: socialStore,
    ),
  );
}

class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    required this.store,
    required this.authStore,
    required this.socialStore,
  });

  final EventStore store;
  final PreviewAuthStore authStore;
  final SocialStore socialStore;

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
          builder: (_) => WelcomePage(
            store: widget.store,
            authStore: widget.authStore,
            socialStore: widget.socialStore,
          ),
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
  const WelcomePage({
    super.key,
    required this.store,
    required this.authStore,
    required this.socialStore,
  });

  final EventStore store;
  final PreviewAuthStore authStore;
  final SocialStore socialStore;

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
                label: 'Sign up',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PreviewAuthPage(
                      store: store,
                      authStore: authStore,
                      socialStore: socialStore,
                      isSignUp: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PreviewAuthPage(
                        store: store,
                        authStore: authStore,
                        socialStore: socialStore,
                        isSignUp: false,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('Log in'),
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'ON-DEVICE PREVIEW · No secure account yet',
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

class PreviewAuthPage extends StatefulWidget {
  const PreviewAuthPage({
    super.key,
    required this.store,
    required this.authStore,
    required this.socialStore,
    required this.isSignUp,
  });

  final EventStore store;
  final PreviewAuthStore authStore;
  final SocialStore socialStore;
  final bool isSignUp;

  @override
  State<PreviewAuthPage> createState() => _PreviewAuthPageState();
}

class _PreviewAuthPageState extends State<PreviewAuthPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  bool busy = false;
  String? error;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !formKey.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final existing = await widget.authStore.loadProfile();
      final email = emailController.text.trim().toLowerCase();
      LocalProfile profile;
      if (widget.isSignUp) {
        if (existing != null) {
          setState(
            () => error = 'A local profile already exists. Log in to continue.',
          );
          return;
        }
        profile = LocalProfile(name: nameController.text.trim(), email: email);
        await widget.authStore.saveProfile(profile);
      } else {
        if (existing == null || existing.email.toLowerCase() != email) {
          setState(
            () => error = 'No local profile matches this email. Sign up on this device first.',
          );
          return;
        }
        profile = existing;
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => AppShell(
            store: widget.store,
            authStore: widget.authStore,
            socialStore: widget.socialStore,
            profile: profile,
          ),
        ),
        (_) => false,
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Could not open the local profile. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: TripCircleColors.background),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(26, 30, 26, 32),
              children: [
                Image.asset(
                  'assets/branding/splash_logo.png',
                  width: 82,
                  height: 82,
                ),
                const SizedBox(height: 22),
                Text(
                  widget.isSignUp ? 'Create your circle.' : 'Welcome back.',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.isSignUp
                      ? 'Start with a local profile, then plan your events.'
                      : 'Open your events on this device.',
                  style: const TextStyle(
                    color: TripCircleColors.secondaryText,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF1FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'On-device preview: this is not secure sign-in. Your profile and events stay on this phone.',
                    style: TextStyle(color: TripCircleColors.ink, height: 1.4),
                  ),
                ),
                const SizedBox(height: 28),
                if (widget.isSignUp) ...[
                  TextFormField(
                    key: const Key('profile-name'),
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Your name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  key: const Key('profile-email'),
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    return email.contains('@') &&
                            email.split('@').last.contains('.')
                        ? null
                        : 'Enter a valid email';
                  },
                ),
                if (error != null) ...[
                  const SizedBox(height: 16),
                  Text(error!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 25),
                TripCircleButton(
                  key: const Key('auth-submit'),
                  label: widget.isSignUp ? 'Sign up' : 'Log in',
                  onPressed: busy ? null : submit,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => PreviewAuthPage(
                        store: widget.store,
                        authStore: widget.authStore,
                        socialStore: widget.socialStore,
                        isSignUp: !widget.isSignUp,
                      ),
                    ),
                  ),
                  child: Text(
                    widget.isSignUp
                        ? 'Already have a local profile? Log in'
                        : 'New here? Sign up',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.store,
    required this.authStore,
    required this.socialStore,
    required this.profile,
  });

  final EventStore store;
  final PreviewAuthStore authStore;
  final SocialStore socialStore;
  final LocalProfile profile;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 0;
  TripEvent? latestEvent;
  Key eventsKey = UniqueKey();

  void eventCreated(TripEvent event) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() {
      tab = 0;
      latestEvent = event;
      eventsKey = UniqueKey();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => latestEvent = null);
    });
  }

  void signOut() => Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(
      builder: (_) => WelcomePage(
        store: widget.store,
        authStore: widget.authStore,
        socialStore: widget.socialStore,
      ),
    ),
    (_) => false,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: switch (tab) {
      0 => MyEventsPage(
        key: eventsKey,
        store: widget.store,
        socialStore: widget.socialStore,
        initialEvent: latestEvent,
        showCreateAction: false,
      ),
      1 => FriendsPage(socialStore: widget.socialStore),
      2 => InboxPage(socialStore: widget.socialStore, eventStore: widget.store),
      _ => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.all(26),
                children: [
                  const CircleAvatar(
                    radius: 34,
                    child: Icon(Icons.person_rounded, size: 35),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.profile.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.profile.email,
                    style: const TextStyle(
                      color: TripCircleColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'On-device preview · This profile is not a secure account. Events remain on this phone.',
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: signOut,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    },
    floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    floatingActionButton: FloatingActionButton(
      tooltip: 'Add event',
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              CreateEventPage(store: widget.store, onCreated: eventCreated),
        ),
      ),
      backgroundColor: TripCircleColors.blue,
      foregroundColor: Colors.white,
      shape: const CircleBorder(),
      child: const Icon(Icons.add_rounded, size: 30),
    ),
    bottomNavigationBar: BottomAppBar(
      height: 72,
      padding: EdgeInsets.zero,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomTab(
            label: 'Events',
            icon: Icons.event_note_rounded,
            selected: tab == 0,
            onTap: () => setState(() => tab = 0),
          ),
          _BottomTab(
            label: 'Friends',
            icon: Icons.group_outlined,
            selected: tab == 1,
            onTap: () => setState(() => tab = 1),
          ),
          const SizedBox(width: 64),
          _BottomTab(
            label: 'Inbox',
            icon: Icons.mail_outline_rounded,
            selected: tab == 2,
            onTap: () => setState(() => tab = 2),
          ),
          _BottomTab(
            label: 'Profile',
            icon: Icons.person_outline_rounded,
            selected: tab == 3,
            onTap: () => setState(() => tab = 3),
          ),
        ],
      ),
    ),
  );
}

class _BottomTab extends StatelessWidget {
  const _BottomTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: SizedBox(
      width: 52,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 22,
            color: selected
                ? TripCircleColors.blue
                : TripCircleColors.secondaryText,
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? TripCircleColors.blue
                  : TripCircleColors.secondaryText,
            ),
          ),
        ],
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
