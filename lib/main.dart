import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'views/auth/welcome_page.dart'; // Imports your welcome page from the views folder

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://qanyxgrhahtxjdbcmqvo.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFhbnl4Z3JoYWh0eGpkYmNtcXZvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTMxNzgyODIsImV4cCI6MjEwODc1NDI4Mn0.eFJhwx4y_eMcRQes2BSbCpDGihUvvXjDzqrnUni7O10',
  );
  
  runApp(const MyApp());
}

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ServiceHub',
      debugShowCheckedModeBanner: false, // Hides the debug banner in the corner
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const WelcomePage(), // Sets WelcomePage as the first screen
    );
  }
}