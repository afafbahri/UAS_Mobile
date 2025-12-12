import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';
import '../services/book_service.dart';

class BookDetailPage extends StatefulWidget {
  final String bookId;
  final bool isSaved;
  final VoidCallback? onToggleSaved;

  const BookDetailPage({
    super.key,
    required this.bookId,
    required this.isSaved,
    this.onToggleSaved,
  });

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  late Future<Book> futureDetail;
  String currentUserEmail = "";
  Set<String> wishlist = {};

  @override
  void initState() {
    super.initState();
    futureDetail = BookService.fetchBookDetail(widget.bookId);
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("currentUserEmail") ?? "";
    final list = prefs.getStringList("wishlist_$email") ?? [];

    setState(() {
      currentUserEmail = email;
      wishlist = list.toSet();
    });
  }

  Future<void> _toggleWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final key = "wishlist_$currentUserEmail";
    final list = prefs.getStringList(key) ?? [];

    setState(() {
      if (wishlist.contains(widget.bookId)) {
        wishlist.remove(widget.bookId);
        list.remove(widget.bookId);
      } else {
        wishlist.add(widget.bookId);
        list.add(widget.bookId);
      }
    });

    await prefs.setStringList(key, list);

    if (widget.onToggleSaved != null) {
      widget.onToggleSaved!();
    }
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0A2647);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Buku"),
        backgroundColor: navy,
        actions: [
          IconButton(
            icon: Icon(
              wishlist.contains(widget.bookId)
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: Colors.white,
            ),
            onPressed: _toggleWishlist,
          ),
        ],
      ),

      body: FutureBuilder<Book>(
        future: futureDetail,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 40),
                  const SizedBox(height: 10),
                  Text("Gagal memuat detail buku."),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        futureDetail = BookService.fetchBookDetail(widget.bookId);
                      });
                    },
                    child: const Text("Coba Lagi"),
                  )
                ],
              ),
            );
          }

          final book = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // COVER BUKU
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    book.thumbnail,
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                    const Icon(Icons.book, size: 100),
                  ),
                ),

                const SizedBox(height: 20),

                // JUDUL
                Text(
                  book.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // PENULIS
                Text(
                  book.author,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 20),

                // KATEGORI
                if (book.category.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      book.category,
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                const SizedBox(height: 25),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Deskripsi",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // DESKRIPSI
                Text(
                  book.description.isNotEmpty
                      ? book.description
                      : "Tidak ada deskripsi.",
                  textAlign: TextAlign.justify,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}
