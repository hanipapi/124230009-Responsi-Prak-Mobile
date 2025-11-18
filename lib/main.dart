import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latihanresponsi/pages/splash_page.dart';
import 'models/user_model.dart'; // Import model Anda
 // Import halaman login (kita buat setelah ini)

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi HIVE
  await Hive.initFlutter();
  
  // Daftarkan Adapter
  Hive.registerAdapter(UserAdapter());
  
  // Buka Box untuk User
  await Hive.openBox<User>('users');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // ... (kode tema lainnya)
      debugShowCheckedModeBanner: false,
      // Ganti 'home' dari LoginPage ke SplashPage
      home: SplashPage(), 
    );
  }
}