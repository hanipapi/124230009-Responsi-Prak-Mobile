import 'package:http/http.dart' as http;
import '../models/anime_model.dart';

class ApiService {
  // URL dari API Jikan
  static const String _baseUrl = 'https://fakestoreapi.com/products';

  // Fungsi untuk mengambil data anime
  Future<List<AnimeModel>> fetchTopAnime() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        // Jika sukses, parse JSON menggunakan model kita
        return animeModelFromJson(response.body);
      } else {
        // Jika gagal, lempar error
        throw Exception('Failed to load product list');
      }
    } catch (e) {
      throw Exception('Failed to connect to the server: $e');
    }
  }
}