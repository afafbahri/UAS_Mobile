```markdown
# 📚 PageUp — Aplikasi Katalog Buku (Flutter + REST API)

PageUp adalah aplikasi katalog buku digital yang dikembangkan menggunakan **Flutter** dan terintegrasi dengan **Google Books API** sebagai sumber data utama. Aplikasi ini memungkinkan pengguna untuk mencari buku, melihat detail informasi, serta menyimpan buku favorit ke dalam wishlist pribadi.

Aplikasi ini merupakan pengembangan lanjutan dari proyek UTS, di mana seluruh data kini diambil secara real-time dari internet menggunakan protokol HTTP.

---

## 🚀 Fitur Utama

### 🔐 Autentikasi
- **Register**: Membuat akun baru (disimpan lokal via SharedPreferences).
- **Login**: Autentikasi sederhana tanpa backend server.
- **Logout**: Menghapus session pengguna.

### 🏠 Home Page
- Menampilkan **buku best seller** (diambil dari Google Books API).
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

---

## 🌐 API yang Digunakan
Aplikasi ini menggunakan API publik berikut:

### **Google Books API**
Base URL:
```

[https://www.googleapis.com/books/v1/volumes](https://www.googleapis.com/books/v1/volumes)

```

Endpoint yang digunakan:
| Kebutuhan | Endpoint |
|----------|----------|
| Search buku | `GET /?q={query}` |
| Best seller | `GET /?q=bestseller` |
| Detail buku | `GET /{id}` |

---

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
│    ├── explore_page.dart
│    ├── wishlist_page.dart
│    └── book_detail_page.dart
└── services/
└── book_service.dart

```

---

## ⚙️ Cara Menjalankan Aplikasi

1. **Clone repository**
```

git clone [https://github.com/username/pageup.git](https://github.com/username/pageup.git)

```
2. **Masuk ke folder proyek**
```

cd pageup

```
3. **Install dependencies**
```

flutter pub get

```
4. **Jalankan aplikasi**
```

flutter run

```

---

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

---

## 🛠 Teknologi yang Digunakan

- **Flutter 3.x**
- **Dart**
- **HTTP package (`http`)**
- **SharedPreferences**
- **Google Books API**
- **State Management: setState() + FutureBuilder**

Jika kamu ingin aku buatkan **laporan UAS versi PDF**, **diagram arsitektur**, atau **alur data API**, tinggal bilang saja!
