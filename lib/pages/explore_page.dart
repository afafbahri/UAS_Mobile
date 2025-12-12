import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import 'book_detail_page.dart';

class ExplorePage extends StatefulWidget {
  final List<Book> books;
  const ExplorePage({super.key, required this.books});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String query = "";
  Future<List<Book>>? searchFuture;
  String currentUserEmail = "";
  Set<String> wishlist = {};

  @override
  void initState() {
    super.initState();
    _loadUserWishlist();
  }

  Future<void> _loadUserWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("currentUserEmail") ?? "";
    final list = prefs.getStringList("wishlist_$email") ?? [];

    setState(() {
      currentUserEmail = email;
      wishlist = list.toSet();
    });
  }

  Future<void> _toggleWishlist(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final key = "wishlist_$currentUserEmail";
    final list = prefs.getStringList(key) ?? [];

    setState(() {
      if (wishlist.contains(id)) {
        wishlist.remove(id);
        list.remove(id);
      } else {
        wishlist.add(id);
        list.add(id);
      }
    });

    await prefs.setStringList(key, list);
  }

  void _startSearch(String text) {
    setState(() {
      query = text;

      if (query.isNotEmpty) {
        searchFuture = BookService.fetchBooks(query);
      } else {
        searchFuture = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0A2647);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Explore"),
        backgroundColor: navy,
      ),

      body: Column(
        children: [
          // SEARCH INPUT
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search books...",
                filled: true,
                fillColor: Colors.blue.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: _startSearch,
            ),
          ),

          // HASIL SEARCH
          Expanded(
            child: query.isEmpty
                ? const Center(
              child: Text(
                "Cari buku berdasarkan judul, penulis, atau kategori.",
                style: TextStyle(color: Colors.grey),
              ),
            )

                : FutureBuilder<List<Book>>(
              future: searchFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 40, color: Colors.red),
                      const SizedBox(height: 10),
                      Text(
                        "Terjadi kesalahan saat memuat data.\n${snapshot.error}",
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => _startSearch(query),
                        child: const Text("Coba Lagi"),
                      ),
                    ],
                  );
                }

                final results = snapshot.data ?? [];

                if (results.isEmpty) {
                  return const Center(
                    child: Text("No books found."),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: results.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.63,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemBuilder: (context, i) {
                    final b = results[i];
                    final saved = wishlist.contains(b.id);

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookDetailPage(
                              bookId: b.id,
                              isSaved: saved,
                              onToggleSaved: () => _toggleWishlist(b.id),
                            ),
                          ),
                        );
                      },
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Column(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(12)),
                                    child: Image.network(
                                      b.thumbnail,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.book, size: 60),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    children: [
                                      Text(
                                        b.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        b.author,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            Positioned(
                              right: 8,
                              top: 8,
                              child: GestureDetector(
                                onTap: () => _toggleWishlist(b.id),
                                child: Icon(
                                  saved
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  color: saved ? Colors.red : Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
