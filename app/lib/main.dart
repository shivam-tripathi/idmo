import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/utils/bloc_observer.dart';
import 'core/utils/logger.dart';
import 'injection_container.dart';
import 'features/characters/presentation/pages/character_selection_page.dart';
import 'features/characters/presentation/bloc/character_bloc.dart';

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
    return MaterialApp(
      title: 'IDMO Engine',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('IDMO Engine'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.chat, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 24),
            const Text(
              'Interest-Driven Microskill Orchestration',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => BlocProvider<CharacterBloc>(
                      create: (context) => sl<CharacterBloc>(),
                      child: const CharacterSelectionPage(childId: 'demo_child_001'),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start Adventure'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Demo Child ID: demo_child_001',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
