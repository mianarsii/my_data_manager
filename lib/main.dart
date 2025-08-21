import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:my_data_manager/screens/home_screen.dart';
import 'package:my_data_manager/services/local_storage_service.dart';
import 'package:my_data_manager/firebase_options.dart'; // Import the generated file

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}


class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isLoggedIn = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final email = await LocalStorageService.getUserEmail();
    setState(() {
      _isLoggedIn = email != null;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Data Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: Colors.blueAccent[400],
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[200],
        ),
      ),
      home: _isLoading
          ? const Center(child: CircularProgressIndicator()) // Initial loading
          : _isLoggedIn
          ? const HomeScreen()
          : const LoginScreen(), // Redirect to login if not logged in
      routes: {
        '/home': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
      },
    );
  }
}

// lib/screens/login_screen.dart (A simple placeholder for demonstration)
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // In a real app, this would involve Firebase Authentication
    // and storing user email/UID locally after successful login.
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            // Simulate a successful login
            await LocalStorageService.saveUserData(email: 'test@example.com', name: 'Test User');
            Navigator.of(context).pushReplacementNamed('/home');
          },
          child: const Text('Simulate Login'),
        ),
      ),
    );
  }
}