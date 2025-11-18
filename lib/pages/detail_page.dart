import 'dart:convert'; // Import json converter
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/anime_model.dart';

class DetailPage extends StatefulWidget {
  final AnimeModel anime;

  const DetailPage({super.key, required this.anime});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  // Cek apakah anime ini sudah ada di favorit
  void _checkIfFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList('favorites') ?? [];

    // Cek apakah ada anime dengan mal_id yang sama di list
    setState(() {
      _isFavorite = favorites.any((fav) => 
        (jsonDecode(fav) as Map<String, dynamic>)['id'] == widget.anime.id
      );
    });
  }

  // Fungsi untuk menambah/menghapus favorit
  void _toggleFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> favorites = prefs.getStringList('favorites') ?? [];
    
    // Gunakan method toJson() yang sudah kita buat di anime_model.dart
    String animeJson = jsonEncode(widget.anime.toJson());

    setState(() {
      if (_isFavorite) {
        // Hapus dari favorit
        // Cari string json yang mengandung mal_id yang sama
        favorites.removeWhere((fav) => 
          (jsonDecode(fav) as Map<String, dynamic>)['id'] == widget.anime.id
        );
      } else {
        // Tambah ke favorit
        favorites.add(animeJson);
      }
      
      // Simpan list baru ke SharedPreferences
      prefs.setStringList('favorites', favorites);
      // Update status ikon
      _isFavorite = !_isFavorite;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isFavorite ? 'Ditambahkan ke keranjang!' : 'Dihapus dari keranjang.'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.anime.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // (Isi body sama seperti sebelumnya)
            Center(
              child: Image.network(
                widget.anime.imageUrl,
                height: 300,
                errorBuilder: (context, error, stackTrace) => 
                  Icon(Icons.error, size: 300),
              ),
            ),
            SizedBox(height: 16),
            Text(
              widget.anime.title,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Score: ${widget.anime.price.toString()}',
              style: TextStyle(fontSize: 18, color: Colors.grey[700]),
            ),
            SizedBox(height: 16),
            Text(
              'Synopsis',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              widget.anime.description,
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
            ElevatedButton(
                  onPressed: _toggleFavorite, // Panggil cart
                  child: Text('masukan keranjang'),  // [cite: 15]
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                  ),
            )
          ],
        ),
      ),
    );
  }
}