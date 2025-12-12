import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class BookService {
  static const String baseUrl = "https://www.googleapis.com/books/v1/volumes";

  /// Fetch buku berdasarkan query pencarian
  static Future<List<Book>> fetchBooks(String query) async {
    final url = Uri.parse("$baseUrl?q=$query");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      if (jsonData["items"] == null) return [];

      final List items = jsonData["items"];
      return items.map((item) => Book.fromJson(item)).toList();
    } else {
      throw Exception("Gagal memuat data. Status code: ${response.statusCode}");
    }
  }

  /// Fetch detail buku berdasarkan ID
  static Future<Book> fetchBookDetail(String id) async {
    final url = Uri.parse("$baseUrl/$id");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return Book.fromJson(jsonData);
    } else {
      throw Exception("Gagal memuat detail buku. Status: ${response.statusCode}");
    }
  }

  /// Fetch rekomendasi top / best seller (untuk halaman Home)
  /// Search berdasarkan keyword umum.
  static Future<List<Book>> fetchBestSeller() async {
    final url = Uri.parse("$baseUrl?q=bestseller");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      if (jsonData["items"] == null) return [];

      final List items = jsonData["items"];
      return items.map((item) => Book.fromJson(item)).toList();
    } else {
      throw Exception("Gagal memuat best seller.");
    }
  }
}
