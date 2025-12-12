import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';
import '../services/book_service.dart';
import 'home_page.dart';
import 'explore_page.dart';
import 'wishlist_page.dart';

class HomeWrapper extends StatefulWidget {
  const HomeWrapper({super.key});

  @override
  State<HomeWrapper> createState() => _HomeWrapperState();
}

class _HomeWrapperState extends State<HomeWrapper> {
  int currentIndex = 0;
  List<Book> books = [];
  bool isLoading = true;
  String userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchBooks();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userEmail = prefs.getString('currentUserEmail') ?? '';
    });
  }

  Future<void> _fetchBooks() async {
    try {
      final fetchedBooks = await BookService.fetchBooks("bestseller");
      setState(() {
        books = fetchedBooks;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color navy = Color(0xFF0A2647);

    final pages = [
      HomePage(books: books),
      ExplorePage(books: books),
      WishlistPage(books: books, userEmail: userEmail),
    ];

    return Scaffold(
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          strokeWidth: 3,
        ),
      )
          : pages[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (i) => setState(() => currentIndex = i),

        // UI diperbaiki — warna mengikuti style PageUp
        selectedItemColor: navy,
        unselectedItemColor: Colors.grey,

        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: "Explore",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: "Wishlist",
          ),
        ],
      ),
    );
  }
}
