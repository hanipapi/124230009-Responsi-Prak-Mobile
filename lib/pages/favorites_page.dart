import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/anime_model.dart';
import 'detail_page.dart';

class FavoritesPage extends StatefulWidget {
  // Pastikan Anda menambahkan 'key' di constructor
  const FavoritesPage({Key? key}) : super(key: key);

  @override
  // Ganti _FavoritesPageState menjadi FavoritesPageState
  State<FavoritesPage> createState() => FavoritesPageState();
}

// Ganti _FavoritesPageState menjadi FavoritesPageState
class FavoritesPageState extends State<FavoritesPage> {
  // Variabel untuk menampung data favorit
  late Future<List<AnimeModel>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    loadFavorites(); // Panggil fungsi public
  }

  // Ganti _loadFavorites menjadi loadFavorites (public)
  // Ini penting agar bisa dipanggil dari main_wrapper
  void loadFavorites() {
    setState(() {
      _favoritesFuture = _getFavorites();
    });
  }

  // Fungsi internal untuk mengambil data
  Future<List<AnimeModel>> _getFavorites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> favoritesString = prefs.getStringList('favorites') ?? [];

    // Ubah List<String> (JSON) menjadi List<AnimeModel>
    return favoritesString.map((fav) {
      // Decode string JSON menjadi Map, lalu buat objek AnimeModel
      Map<String, dynamic> jsonMap = jsonDecode(fav) as Map<String, dynamic>;
      return AnimeModel.fromJson(jsonMap);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Card'),
      ),
      body: FutureBuilder<List<AnimeModel>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          // 1. Saat sedang loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          // 2. Jika ada error
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          // 3. Jika data berhasil didapat
          if (snapshot.hasData) {
            List<AnimeModel> favoriteList = snapshot.data!;

            // Jika daftar favorit kosong
            if (favoriteList.isEmpty) {
              return Center(child: Text('Anda belum punya produk dikeranjang.'));
            }

            // Tampilkan list (minimal poster, judul, score)
            return ListView.builder(
              itemCount: favoriteList.length,
              itemBuilder: (context, index) {
                AnimeModel anime = favoriteList[index];

                return ListTile(
                  leading: Image.network(
                    anime.imageUrl,
                    width: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.error),
                  ),
                  title: Text(anime.title),
                  subtitle: Text('Score: ${anime.price.toString()}'),
                  onTap: () {
                    // Arahkan ke Halaman Detail
                    // Kita tambahkan .then() agar list di-refresh saat kita kembali
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(anime: anime),
                      ),
                    ).then((_) {
                      // Ini akan dijalankan saat user kembali dari DetailPage
                      loadFavorites();
                    });
                  },
                );
              },
            );
          }
          // 4. Jika data kosong (seharusnya sudah ditangani 'isEmpty' di atas)
          return Center(child: Text('Tidak ada data.'));
        },
      ),
    );
  }
}