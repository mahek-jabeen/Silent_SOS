import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/sos_provider.dart';
import 'providers/volunteer_map_provider.dart';
import 'core/theme.dart';
import 'core/constants.dart';
import 'ui/splash/splash_screen.dart';
import 'ui/auth/login_screen.dart';
import 'ui/auth/signup_screen.dart';
import 'ui/home/home_screen.dart';
import 'ui/first_aid/first_aid_screen.dart';
import 'ui/contacts/contact_list.dart';
import 'ui/contacts/add_contact.dart';
import 'ui/settings/settings_screen.dart';
import 'ui/home/volunteer_map_osm.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // We're using the manual installation on non-web platforms since Google sign in plugin doesn't yet support Dart initialization.
  // See related issue: https://github.com/flutter/flutter/issues/96391

  // We store the app and auth to make testing with a named instance easier.
  await Firebase.initializeApp();
  runApp(const SilentSOSApp());
}

class SilentSOSApp extends StatelessWidget {
  const SilentSOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SOSProvider()),
        ChangeNotifierProvider(create: (_) => VolunteerMapProvider()),
      ],
      child: MaterialApp(
        title: 'Silent SOS',
        theme: AppThemeV2.light(),
        darkTheme: AppThemeV2.dark(),
        themeMode: ThemeMode.system,
        // Use home to avoid null initial route issues during hot reload
        home: const SplashScreen(),
        routes: {
          // Do not register '/' when home is provided
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.signup: (_) => const SignupScreen(),
          AppRoutes.home: (_) => const MainShell(),
          '/first_aid': (_) => const FirstAidScreen(),
          '/contacts': (_) => const ContactListScreen(),
          '/add_contact': (_) => const AddContactScreen(),
          '/settings': (_) => const SettingsScreen(),
          '/volunteer_map': (_) => const VolunteerMapOSMScreen(),
        },
        onUnknownRoute: (settings) => MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: const RouteSettings(name: AppRoutes.splash),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<Widget> pages = const [
    HomeScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        selectedIndex: _index,
        onDestinationSelected: (index) {
          setState(() {
            _index = index;
          });
        },
      ),
    );
  }
}
