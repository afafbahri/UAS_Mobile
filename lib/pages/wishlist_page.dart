import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import 'book_detail_page.dart';

class WishlistPage extends StatefulWidget {
  final List<Book> books;
  final String userEmail;
  const WishlistPage({super.key, required this.books, required this.userEmail});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  String currentUserEmail = "";
  List<String> wishlistIds = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("currentUserEmail") ?? "";
    final list = prefs.getStringList("wishlist_$email") ?? [];

    setState(() {
      currentUserEmail = email;
      wishlistIds = list;
      loading = false;
    });
  }

  Future<void> _removeFromWishlist(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final key = "wishlist_$currentUserEmail";

    wishlistIds.remove(id);
    await prefs.setStringList(key, wishlistIds);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0A2647);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Wishlist"),
        backgroundColor: navy,
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : wishlistIds.isEmpty
          ? const Center(
        child: Text(
          "Wishlist kamu masih kosong.",
          style: TextStyle(color: Colors.grey),
        ),
      )

          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: wishlistIds.length,
        itemBuilder: (context, index) {
          final bookId = wishlistIds[index];

          return FutureBuilder<Book>(
            future: BookService.fetchBookDetail(bookId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 85,
                        color: Colors.blue.shade100,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 20,
                          color: Colors.blue.shade100,
                        ),
                      )
                    ],
                  ),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return ListTile(
                  title: Text("Gagal memuat data buku ($bookId)"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _removeFromWishlist(bookId),
                  ),
                );
              }

              final book = snapshot.data!;

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      book.thumbnail,
                      width: 55,
                      height: 85,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const Icon(Icons.book, size: 45),
                    ),
                  ),
                  title: Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _removeFromWishlist(book.id),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDetailPage(
                          bookId: book.id,
                          isSaved: true,
                          onToggleSaved: () => _removeFromWishlist(book.id),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
