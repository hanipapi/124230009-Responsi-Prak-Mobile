import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:latihanresponsi/pages/login_page.dart';
import '../models/user_model.dart'; // Import model

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Buat controller untuk setiap field
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  // Buka box HIVE
  final Box<User> _userBox = Hive.box<User>('users');

  void _register() {
    final username = _usernameController.text;
    final password = _passwordController.text;

    // Validasi sederhana
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Semua field wajib diisi!')),
      );
      return;
    }

    // Cek jika username sudah ada
    bool userExists = _userBox.values.any((user) => user.username == username);

    if (userExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Username sudah terdaftar!')),
      );
    } else {
      // Simpan user baru ke HIVE
      final newUser = User(
        username: username,
        password: password, // Note: di aplikasi nyata, password harus di-hash!
      );
      _userBox.add(newUser);

      // Tampilkan notifikasi sukses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registrasi berhasil! Silakan login.')),
      );

      // Arahkan kembali ke halaman login [cite: 17]
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Register'), // [cite: 56]
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView( // Agar bisa di-scroll jika keyboard muncul
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Daftar Akun Baru',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 40),
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'Username', // [cite: 14]
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password', // [cite: 14]
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _register, // Panggil fungsi register
                  child: Text('Register'), // [cite: 15]
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                  ),
                ),
                TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                  );
                },
                child: Text('Sudah punya akun? Masuk'),
              )
              ],
            ),
          ),
        ),
        
      ),
    );
  }
}