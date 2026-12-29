import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'models/curriculum.dart';
import 'screens/home_screen.dart';
import 'services/device_mode.dart';
import 'services/progress_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GanitSopeApp());
}

class GanitSopeApp extends StatelessWidget {
  const GanitSopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Map standard Android TV remote OK / Select / D-pad center keys globally
    // so every button, chip, tab, and list item works with a TV remote.
    return Shortcuts(
      shortcuts: <LogicalKeySet, Intent>{
        LogicalKeySet(LogicalKeyboardKey.select): const ActivateIntent(),
        LogicalKeySet(LogicalKeyboardKey.gameButtonA): const ActivateIntent(),
      },
      child: MaterialApp(
        title: 'गणित सोपे',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4F46E5),
            brightness: Brightness.light,
          ),
          focusColor: Colors.amber.withValues(alpha: 0.28),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4F46E5),
            brightness: Brightness.dark,
          ),
          focusColor: Colors.amber.withValues(alpha: 0.32),
        ),
        home: const _BootstrapScreen(),
      ),
    );
  }
}

class _BootstrapScreen extends StatefulWidget {
  const _BootstrapScreen();

  @override
  State<_BootstrapScreen> createState() => _BootstrapScreenState();
}

class _BootstrapScreenState extends State<_BootstrapScreen> {
  Curriculum? _curriculum;
  final ProgressStore _progress = ProgressStore();
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await DeviceMode.detect();
      final raw = await rootBundle.loadString('assets/data/curriculum.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      await _progress.load();
      setState(() => _curriculum = Curriculum.fromJson(json));
    } catch (e) {
      setState(() => _error = 'अभ्यासक्रम लोड करताना अडचण आली: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_error!, textAlign: TextAlign.center),
          ),
        ),
      );
    }
    if (_curriculum == null) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('गणित सोपे सुरू होत आहे...', style: TextStyle(fontSize: 15)),
            ],
          ),
        ),
      );
    }
    return HomeScreen(curriculum: _curriculum!, progress: _progress);
  }
}
