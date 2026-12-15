import 'dart:async';

import 'package:flutter_voximplant/flutter_voximplant.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _initLogging() async {
  await VICore.logging.configureLogger(level: LogLevel.debug);
  await VICore.logging.configureFileLogger(FileLoggerConfiguration());
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(_initLogging());
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_voximplant example',
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('flutter_voximplant 4.0.0-dev')),
      body: const Center(
        child: Text('Core plugin attached (native initialize on load).'),
      ),
    );
  }
}
