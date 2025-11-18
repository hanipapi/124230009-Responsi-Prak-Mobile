// ...existing code...
import 'dart:convert';

/// Model fleksibel untuk berbagai bentuk response JSON.
/// Menangani:
/// - root List atau {"data": [...] } atau {"data": {...}} atau single object
/// - id sebagai int atau string
/// - price sebagai num atau string
/// - image dalam beberapa bentuk (image, image_url, images.{jpg,png}.image_url)
/// - rating sebagai object {rate, count} atau sebagai angka
class AnimeModel {
  final int id;
  final String title;
  final String imageUrl;
  final double price;
  final String description;
  final String category;
  final double ratingRate;
  final int ratingCount;

  AnimeModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.description,
    required this.category,
    required this.ratingRate,
    required this.ratingCount,
  });

  // Helper parsing yang aman
  static int _parseInt(dynamic v, {int fallback = 0}) {
    if (v == null) return fallback;
    if (v is int) return v;
    final s = v.toString();
    return int.tryParse(s) ?? fallback;
  }

  static double _parseDouble(dynamic v, {double fallback = 0.0}) {
    if (v == null) return fallback;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    final s = v.toString();
    return double.tryParse(s) ?? fallback;
  }

  static String _parseString(dynamic v, {String fallback = ''}) {
    if (v == null) return fallback;
    return v.toString();
  }

  // Factory constructor untuk parsing JSON yang bervariasi
  factory AnimeModel.fromJson(Map<String, dynamic> json) {
    // id bisa di beberapa key berbeda
    final idRaw = json['id'] ?? json['mal_id'] ?? json['anime_id'] ?? json['productId'];
    final id = _parseInt(idRaw, fallback: 0);

    final title = _parseString(json['title'] ?? json['name'] ?? json['product'] ?? '');

    // Cari image dari beberapa shape umum
    String imageUrl = '';
    if (json['images'] is Map) {
      final images = json['images'] as Map;
      imageUrl = _parseString(
        images['jpg']?['image_url'] ??
            images['png']?['image'] ??
            images['jpg']?['small_image_url'] ??
            images['image_url'] ??
            images['image'],
      );
    }
    imageUrl = imageUrl.isEmpty
        ? _parseString(json['image_url'] ?? json['image'] ?? json['thumbnail'] ?? '')
        : imageUrl;

    // price bisa bernama price atau harga dan bisa string/number
    final priceRaw = json['price'] ?? json['harga'];
    final price = _parseDouble(priceRaw, fallback: 0.0);

    final description = _parseString(json['description'] ?? json['synopsis'] ?? json['detail'] ?? 'No description');

    final category = _parseString(json['category'] ?? json['type'] ?? '');

    // rating bisa nested {rate, count} atau number
    double ratingRate = 0.0;
    int ratingCount = 0;
    final ratingRaw = json['rating'] ?? json['ratings'] ?? json['score'];
    if (ratingRaw is Map) {
      ratingRate = _parseDouble(ratingRaw['rate'] ?? ratingRaw['score'], fallback: 0.0);
      ratingCount = _parseInt(ratingRaw['count'] ?? ratingRaw['total'], fallback: 0);
    } else if (ratingRaw is num || ratingRaw is String) {
      ratingRate = _parseDouble(ratingRaw, fallback: 0.0);
      ratingCount = _parseInt(json['rating_count'] ?? json['count'] ?? 0, fallback: 0);
    } else {
      // fallback ke fields lain jika ada
      ratingRate = _parseDouble(json['rate'] ?? json['score'], fallback: 0.0);
      ratingCount = _parseInt(json['count'] ?? json['rating_count'] ?? 0, fallback: 0);
    }

    return AnimeModel(
      id: id,
      title: title,
      imageUrl: imageUrl,
      price: price,
      description: description,
      category: category,
      ratingRate: ratingRate,
      ratingCount: ratingCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image': imageUrl,
      'price': price,
      'description': description,
      'category': category,
      'rating': {
        'rate': ratingRate,
        'count': ratingCount,
      }
    };
  }
}

/// Parse JSON string menjadi List<AnimeModel>
/// Menerima array di root, atau object dengan key "data", atau single object.
List<AnimeModel> animeModelFromJson(String str) {
  final decoded = json.decode(str);

  List<dynamic> items;
  if (decoded is List) {
    items = decoded;
  } else if (decoded is Map && decoded['data'] is List) {
    items = decoded['data'];
  } else if (decoded is Map && decoded['data'] is Map) {
    items = [decoded['data']];
  } else if (decoded is Map) {
    // single object at root
    items = [decoded];
  } else {
    throw FormatException('Unexpected JSON structure: ${decoded.runtimeType}');
  }

  return items.map((x) {
    if (x is Map<String, dynamic>) return AnimeModel.fromJson(x);
    if (x is Map) return AnimeModel.fromJson(Map<String, dynamic>.from(x));
    throw FormatException('Each item must be a JSON object.');
  }).toList();
}

/// Convert List<AnimeModel> menjadi JSON string
String animeModelToJson(List<AnimeModel> list) {
  final mapped = list.map((e) => e.toJson()).toList();
  return json.encode(mapped);
}
// ...existing code...