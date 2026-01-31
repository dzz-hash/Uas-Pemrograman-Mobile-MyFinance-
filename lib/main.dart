import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/login_page.dart';

void main() async {
  // Pastikan inisialisasi dilakukan di dalam main
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ihcgwqgpbjbdaxsfpnel.supabase.co', 
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImloY2d3cWdwYmpiZGF4c2ZwbmVsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgyODE3NDUsImV4cCI6MjA4Mzg1Nzc0NX0.tM9zJLWzv05LMrCOm3Mw7JVAv7xG5DmE6R80CZFs75c',     // Masukkan anon public key
  );

  runApp(const MyApp());
}

// Inisialisasi client agar bisa dipanggil di halaman lain dengan kata 'supabase'
final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyFinance UAS',
      theme: ThemeData(primarySwatch: Colors.blue),
      routes: {
        '/login': (context) => const LoginPage(),
      },
      home: const LoginPage(),
    );
  }
}