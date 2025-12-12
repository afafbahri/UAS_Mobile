#  PageUp — Aplikasi Katalog Buku (Flutter + REST API)

PageUp adalah aplikasi katalog buku digital yang dikembangkan menggunakan Flutter dan terintegrasi dengan Google Books API sebagai sumber data utama. Aplikasi ini memungkinkan pengguna untuk mencari buku, melihat detail informasi, serta menyimpan buku favorit ke dalam wishlist pribadi.

## 🚀 Fitur Utama

### 🔐 Autentikasi
- **Register**: Membuat akun baru (disimpan lokal via SharedPreferences).
- **Login**: Autentikasi sederhana tanpa backend server.
- **Logout**: Menghapus session pengguna.

### 🏠 Home Page
- Menampilkan buku best seller (diambil dari Google Books API).
- Tautan cepat menuju halaman Explore & Wishlist.

### 🔍 Explore Page (Search)
- Pencarian buku berdasarkan judul, pengarang, atau kategori.
- Data realtime dari Google Books API.
- Loading state & error handling menggunakan FutureBuilder.

### ❤️ Wishlist
- Buku favorit dapat disimpan dan dihapus kapan saja.
- Data disimpan secara lokal (`SharedPreferences`).

### 📖 Detail Buku
- Menampilkan informasi lengkap buku (judul, penulis, deskripsi, gambar).
- Dapat menambahkan/hapus buku dari wishlist.

## 🌐 API yang Digunakan
Aplikasi ini menggunakan API publik berikut:

### **Google Books API**
Base URL:
```bash
https://www.googleapis.com/books/v1/volumes
```
Endpoint yang digunakan:
- **Search buku**:
```bash
https://www.googleapis.com/books/v1/volumes?q={query}
```
- **Best seller**:
```bash
https://www.googleapis.com/books/v1/volumes?q=fiction
```
- **Detail buku**: GET /{id}
```bash
https://www.googleapis.com/books/v1/volumes?q={id}
```

## 📁 Struktur Folder

```
lib/
├── main.dart
├── models/
│    └── book.dart
├── pages/
│    ├── login_page.dart
│    ├── register_page.dart
│    ├── home_page.dart
│    ├── home_wrapper.dart
│    ├── explore_page.dart
│    ├── wishlist_page.dart
│    └── book_detail_page.dart
├── services/
│    └── book_service.dart
├── widgets/
     └── book_cards.dart
```

## ⚙️ Cara Menjalankan Aplikasi

### Prasyarat
- Flutter SDK (>= 3.10.0)
- Dart SDK
- Android Studio / VS Code dengan Flutter plugin

1. **Clone atau download project**

2. **Install dependencies**
```bash
flutter pub get
```
3. **Jalankan aplikasi**
```bash
flutter run
```

## 📱 Cara Menggunakan Aplikasi

1. **Buka aplikasi**
2. **Register** akun baru (pertama kali).
3. **Login** menggunakan email dan password.
4. Masuk ke **Home**, lihat rekomendasi *best seller*.
5. Masuk ke **Explore** untuk mencari buku:
- Ketik judul / pengarang.
- Data akan muncul realtime.
6. Tap salah satu buku untuk melihat **Detail Buku**.
7. Tekan ikon **bookmark** untuk menambahkan ke **Wishlist**.
8. Masuk ke halaman **Wishlist** untuk melihat buku favorit Anda.

## 🛠 Teknologi yang Digunakan

- **Flutter**
- **Dart**
- **HTTP package (`http`)**
- **SharedPreferences**
- **Google Books API**
- **State Management: setState() + FutureBuilder**
