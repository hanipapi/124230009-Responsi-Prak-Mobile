import 'dart:io'; // Import 'dart:io' untuk File
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Import image_picker
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _username = '...';
  String _nama = '...';
  String _nim = '...';
  
  // Variabel untuk menyimpan path gambar
  String? _imagePath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadProfileImage(); // Panggil fungsi load gambar
  }

  // Ambil data user dari SharedPreferences
  void _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? 'Tidak Ditemukan';
      _nama = prefs.getString('nama') ?? 'Hanif Afifudin';
      _nim = prefs.getString('nim') ?? '124230009';
    });
  }

  // Ambil path gambar dari SharedPreferences
  void _loadProfileImage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _imagePath = prefs.getString('profile_image');
    });
  }

  // Fungsi untuk mengambil gambar (dari galeri/kamera)
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);

      if (pickedFile != null) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        // Simpan path file ke SharedPreferences
        await prefs.setString('profile_image', pickedFile.path);
        
        setState(() {
          _imagePath = pickedFile.path;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil gambar: $e')),
      );
    }
  }

  // Fungsi untuk menampilkan pilihan (Kamera atau Galeri)
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Pilih dari Galeri'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_camera),
                title: Text('Ambil Foto (Kamera)'),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Fungsi Logout
  void _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');
    await prefs.remove('nama');
    await prefs.remove('nim');
    await prefs.remove('favorites');
    // Hapus foto profil saat logout (opsional)
    // await prefs.remove('profile_image');

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Tampilkan gambar profil
              Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    // Tampilkan gambar dari file jika ada, jika tidak, tampilkan ikon
                    backgroundImage: _imagePath != null
                        ? FileImage(File(_imagePath!)) as ImageProvider
                        : null,
                    child: _imagePath == null 
                        ? Icon(Icons.person, size: 50) 
                        : null,
                  ),
                  // Tombol 'edit'
                  Positioned(
                    bottom: 0,
                    right: -10,
                    child: IconButton(
                      onPressed: _showImagePickerOptions,
                      icon: Icon(Icons.edit_square, color: Colors.deepPurple),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Text(_nama, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text(_nim, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
              SizedBox(height: 16),
              Divider(),
              SizedBox(height: 16),
              Text(
                'Logged in as: $_username',
                style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
              ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: _logout,
                child: Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  minimumSize: Size(double.infinity, 50),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}