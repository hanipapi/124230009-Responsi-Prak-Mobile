import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'register_page.dart';
import 'main_wrapper.dart'; // Import MainWrapper

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  final Box<User> _userBox = Hive.box<User>('users');

  void _login() async {
    final username = _usernameController.text;
    final password = _passwordController.text;

    // 1. Cari user di HIVE
    User? userFound;
    for (var user in _userBox.values) {
      if (user.username == username && user.password == password) {
        userFound = user;
        break;
      }
    }

    // 2. Jika user ditemukan
    if (userFound != null) {
      // 3. Simpan sesi ke Shared Preferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', userFound.username);


      // 4. Arahkan ke Halaman Utama
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainWrapper()),
      );
    } else {
      // 5. Jika tidak ditemukan, tampilkan error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Username atau Password salah!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.store, size: 100,color: Colors.deepPurple,),
              Text(
                'Welcome To MyToko',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 40),
              TextField(
                controller: _usernameController, // Tambahkan controller
                decoration: InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _passwordController, // Tambahkan controller
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _login, // Panggil fungsi _login
                child: Text('Login'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
              SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisterPage()),
                  );
                },
                child: Text('Belum punya akun? Register'),
              )
            ],
          ),
        ),
      ),
    );
  }
}