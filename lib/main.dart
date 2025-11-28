import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/main2.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'login.dart';
import 'register.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ddbqqsifculsmgykmojp.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRkYnFxc2lmY3Vsc21neWttb2pwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMxNTU2MDYsImV4cCI6MjA3ODczMTYwNn0.vMlFlhc49upDaf41Vnoksvrjo8LYooUDlyDXVumlAwE',
  );

  runApp(const NeuroFitApp());
}

final supabase = Supabase.instance.client;

class NeuroFitApp extends StatelessWidget {
  const NeuroFitApp({ super.key });

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF0F172A);
    const card = Color(0xFF1E293B);
    const text = Color(0xFFF1F5F9);
    const primary = Color(0xFF7C3AED);

    return MaterialApp(
      title: 'NeuroFit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        primaryColor: primary,
        colorScheme: const ColorScheme.dark(surface: card, primary: primary),
        cardColor: card,
        fontFamily: 'Roboto',

        //TEXT FIELDS FOR LOGIN, REGISTER, ETC.
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF253246),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF334155)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 2),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF334155)),
          ),
          labelStyle: const TextStyle(color: Colors.white70),
          hintStyle: const TextStyle(color: Colors.white54),
          errorStyle: const TextStyle(color: Colors.redAccent),
        ),

        //CURSOR COLOR
        textSelectionTheme: const TextSelectionThemeData(cursorColor: primary),

        //BUTTONS
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(vertical: 14),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        //CREATE AN ACCOUNT/SIGN IN LINK
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
        ),

        appBarTheme: const AppBarTheme(backgroundColor: bg, elevation: 0),
        textTheme: const TextTheme(bodyMedium: TextStyle(color: text)),
      ),
      home: const AuthSwitcher(),
    );
  }
}

//SWITCH FROM LOGIN TO REGISTRATION AND VICE VERSA
class AuthSwitcher extends StatefulWidget {
  const AuthSwitcher({ super.key });

  @override
  State<AuthSwitcher> createState() => _AuthSwitcherState();
}

class _AuthSwitcherState extends State<AuthSwitcher> {
  bool _isLoggedIn = false;
  String _username = 'Athlete';
  bool _showRegister = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final session = supabase.auth.currentSession;
    if (session != null) {
      final user = supabase.auth.currentUser;
      setState(() {
        _isLoggedIn = true;
        _username = user?.userMetadata?['username'] ?? user?.email?.split('@').first ?? 'Athlete';
      });
    }
  }

  void _handleLogin(String username) {
    setState(() {
      _isLoggedIn = true;
      _username = username;
    });
  }

  void _handleLogout() {
    setState(() {
      _isLoggedIn = false;
      _showRegister = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) {
      return Scaffold(
        resizeToAvoidBottomInset: true,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _showRegister 
                  ? RegisterCard(
                      onSuccess: () {
                        setState(() => _showRegister = false);
                      },
                      onSwitchToLogin: () {
                        setState(() => _showRegister = false);
                      },
                    )
                  : LoginCard(
                      onLogin: _handleLogin,
                      onSwitchToRegister: () {
                        setState(() => _showRegister = true);
                      },
                    ),
            ),
          ),
        ),
      );
    }

    return NeuroFitShell(username: _username, onLogout: _handleLogout);
  }
}

//SIDEBAR + DRAWER AND OTHER PAGES
class NeuroFitShell extends StatefulWidget {
  final String username;
  final VoidCallback onLogout;

  const NeuroFitShell({
    super.key,
    required this.username,
    required this.onLogout,
  });

  @override
  State<NeuroFitShell> createState() => _NeuroFitShellState();
}

class _NeuroFitShellState extends State<NeuroFitShell> {
  int _selectedIndex = 0;
  static const _sections = [
    'Dashboard',
    'Progress',
    'Log Workout',
    'Body Diagram',
    'History',
    'Generate Workout Plan',
    'Social Feed',
    'Settings',
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    Widget body;
    switch (_selectedIndex) {
      case 0:
        body = DashboardScreen(username: widget.username);
        break;
      case 1:
        body = const LogWorkoutScreen();
        break;
      case 2:
        body = const BodyDiagramScreen();
        break;
      case 3:
        body = const ProgressScreen();
        break;
      case 4:
        body = const HistoryScreen();
        break;
      case 5:
        body = const GeneratePlanScreen();
        break;
      case 6:
        body = const SocialFeedScreen();
        break;
      case 7:
        body = const SettingsScreen();
        break;
      default:
        body = const SizedBox.shrink();
    }

    final sidebar = NavigationRail(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (i) => setState(() => _selectedIndex = i),
      labelType: isWide ? NavigationRailLabelType.selected : NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: Text('Dashboard'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.fitness_center_outlined),
          selectedIcon: Icon(Icons.fitness_center),
          label: Text('Log Workout'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.accessibility_new_outlined),
          selectedIcon: Icon(Icons.accessibility_new),
          label: Text('Body Diagram'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights),
          label: Text('Progress'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.history),
          selectedIcon: Icon(Icons.history_toggle_off),
          label: Text('History'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.auto_awesome),
          selectedIcon: Icon(Icons.auto_awesome_mosaic),
          label: Text('Generate Plan'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people),
          label: Text('Social Feed'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: Text('Settings'),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('NeuroFit'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
          TextButton(
            onPressed: widget.onLogout,
            child: const Text('Logout'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (isWide) sidebar,
          if (isWide) const VerticalDivider(width: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: body,
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: isWide ? null : Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DrawerHeader(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'NeuroFit',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Welcome, ${widget.username}'),
                  ],
                ),
              ),
              for (var i = 0; i < _sections.length; i++)
                ListTile(
                  title: Text(_sections[i]),
                  selected: i == _selectedIndex,
                  onTap: () {
                    setState(() => _selectedIndex = i);
                    Navigator.of(context).pop();
                  },
                ),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: widget.onLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}