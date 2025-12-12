import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import 'book_detail_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  final List<Book> books; // trending default
  const HomePage({super.key, required this.books});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String currentUserName = "";
  String currentUserEmail = "";
  Set<String> wishlist = {};

  late Future<List<Book>> allBooksFuture;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadWishlist();

    allBooksFuture = BookService.fetchBooks("fiction");
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentUserName = prefs.getString("currentUserName") ?? "";
      currentUserEmail = prefs.getString("currentUserEmail") ?? "";
    });
  }

  Future<void> _loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList("wishlist_$currentUserEmail") ?? [];
    setState(() {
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

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("loggedIn");
    await prefs.remove("currentUserEmail");
    await prefs.remove("currentUserName");

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color navy = Color(0xFF0A2647);
    const Color softBlue = Color(0xFFF5F9FF);

    final trending = widget.books;

    return Scaffold(
      backgroundColor: softBlue,

      appBar: AppBar(
        title: const Text("PageUp"),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            allBooksFuture = BookService.fetchBooks("fiction");
          });
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (currentUserName.isNotEmpty)
              Text(
                "Halo, $currentUserName 👋",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

            const SizedBox(height: 20),

            // -------- TRENDING -------- //
            const Text(
              "Trending",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: trending.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) {
                  final b = trending[i];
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
                    child: Container(
                      width: 140,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Stack(
                        children: [
                          Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(14),
                                  ),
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
                                child: Text(
                                  b.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),

                          // Bookmark icon
                          Positioned(
                            right: 8,
                            top: 8,
                            child: GestureDetector(
                              onTap: () => _toggleWishlist(b.id),
                              child: Icon(
                                saved ? Icons.bookmark : Icons.bookmark_border,
                                color: saved ? Colors.red : Colors.white,
                                shadows: const [
                                  Shadow(
                                    color: Colors.black45,
                                    blurRadius: 4,
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 28),

            // -------- ALL BOOKS -------- //
            const Text(
              "All Books",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            FutureBuilder<List<Book>>(
              future: allBooksFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return Column(
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 38),
                      const SizedBox(height: 10),
                      Text(
                        "Gagal memuat data buku.",
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            allBooksFuture = BookService.fetchBooks("fiction");
                          });
                        },
                        child: const Text("Coba Lagi"),
                      ),
                    ],
                  );
                }

                final books = snapshot.data ?? [];

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: books.length,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.64,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                  ),
                  itemBuilder: (context, i) {
                    final b = books[i];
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 3,
                        child: Stack(
                          children: [
                            Column(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(14),
                                    ),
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
                              top: 8,
                              right: 8,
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
          ],
        ),
      ),
    );
  }
}
