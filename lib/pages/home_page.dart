// ...existing code...
import 'package:flutter/material.dart';
import '../models/anime_model.dart';
import '../services/api_service.dart';
import 'detail_page.dart'; // Kita buat halaman ini setelah ini

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Variabel untuk menyimpan data dari API
  late Future<List<AnimeModel>> _animeFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    // Panggil API saat halaman pertama kali dibuka
    _animeFuture = _apiService.fetchTopAnime();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('MyToko'), //
      ),
      body: FutureBuilder<List<AnimeModel>>(
        future: _animeFuture,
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
            List<AnimeModel> animeList = snapshot.data!;

            // GridView: 2 kolom di layar kecil, lebih banyak di layar lebar
            final crossAxisCount = MediaQuery.of(context).size.width > 600 ? 4 : 2;

            return GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.65, // sesuaikan tinggi/lebarnya
              ),
              itemCount: animeList.length,
              itemBuilder: (context, index) {
                final anime = animeList[index];

                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(anime: anime),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Gambar (mengisi ruang atas)
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                            child: Image.network(
                              anime.imageUrl.isNotEmpty ? anime.imageUrl : 'https://via.placeholder.com/150',
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: Colors.grey[200],
                                alignment: Alignment.center,
                                child: Icon(Icons.broken_image, color: Colors.grey[600]),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                anime.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Harga ${anime.price}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          // 4. Jika data kosong
          return Center(child: Text('No data found.'));
        },
      ),
    );
  }
}
// ...existing code...