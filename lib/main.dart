import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/login_page.dart';
import 'pages/home_wrapper.dart';

void main() {
  runApp(const PageUpApp());
}

class PageUpApp extends StatelessWidget {
  const PageUpApp({super.key});

  Future<bool> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('loggedIn') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    const Color navy = Color(0xFF0A2647);        // Navy utama
    const Color blueSoft = Color(0xFFE3F2FD);    // Biru lembut (BG card/input)

    return MaterialApp(
      title: "PageUp",
      debugShowCheckedModeBanner: false,

      // THEME FIX — membuat UI sama seperti UTS
      theme: ThemeData(
        useMaterial3: false,

        // Warna utama aplikasi
        primaryColor: navy,
        scaffoldBackgroundColor: Colors.white,

        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
          secondary: Colors.lightBlue,
          brightness: Brightness.light,
        ),

        // AppBar global (Home, Explore, Wishlist)
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),

        // Input TextField (login & search)
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: blueSoft,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),

        // BottomNavigationBar style
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: navy,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          type: BottomNavigationBarType.fixed,
        ),
      ),

      // CEK LOGIN
      home: FutureBuilder<bool>(
        future: checkLogin(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data! ? const HomeWrapper() : const LoginPage();
        },
      ),
    );
  }
}
