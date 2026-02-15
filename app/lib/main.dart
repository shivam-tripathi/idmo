import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/utils/bloc_observer.dart';
import 'core/utils/logger.dart';
import 'injection_container.dart';
import 'features/characters/presentation/pages/character_selection_page.dart';
import 'features/characters/presentation/bloc/character_bloc.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/onboarding_page.dart';
import 'features/auth/presentation/pages/parent_profile_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set up BlocObserver
  Bloc.observer = SimpleBlocObserver();
  
  AppLogger.i('App starting...');
  
  try {
    // Initialize dependency injection
    await initDependencies();
    AppLogger.i('Dependencies initialized successfully');
  } catch (e, stackTrace) {
    AppLogger.e('Failed to initialize dependencies', e, stackTrace);
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (context) => sl<AuthBloc>()..add(const AuthEvent.appStarted()),
      child: MaterialApp(
        title: 'IDMO Adventure',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
          textTheme: GoogleFonts.fredokaTextTheme(),
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return state.when(
          initial: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          unauthenticated: () => const LoginPage(),
          onboardingRequired: (user) => OnboardingPage(user: user),
          authenticated: (user, children, selectedChildId) => const HomePage(),
          error: (message) => Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: $message'),
                  ElevatedButton(
                    onPressed: () => context.read<AuthBloc>().add(const AuthEvent.appStarted()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String? selectedChildId;
        String childName = 'Explorer';
        
        state.maybeWhen(
          authenticated: (_, children, id) {
            selectedChildId = id;
            try {
              final child = children.firstWhere((c) => c.id == id);
              childName = child.name;
            } catch (_) {
              childName = id;
            }
          },
          orElse: () {},
        );

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_suggest_rounded, color: Colors.white, size: 30),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ParentProfilePage()),
                ),
              ),
            ],
          ),
          body: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade900],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // App Icon/Mascot with Glow
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded, 
                    size: 100, 
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'Hi, $childName!',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.orangeAccent,
                  ),
                ),
                const Text(
                  'IDMO Adventure!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 42, 
                    fontWeight: FontWeight.black,
                    color: Colors.white,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your learning journey starts here',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18, 
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 60),
                // Play Button
                ElevatedButton(
                  onPressed: selectedChildId != null ? () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => BlocProvider<CharacterBloc>(
                          create: (context) => sl<CharacterBloc>(),
                          child: CharacterSelectionPage(childId: selectedChildId!),
                        ),
                      ),
                    );
                  } : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    elevation: 10,
                    shadowColor: Colors.orange.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.play_arrow_rounded, size: 32),
                      SizedBox(width: 10),
                      Text(
                        'START ADVENTURE',
                        style: TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.black,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }
}
