# ResepKu 🍳

Aplikasi resep masakan berbasis Flutter yang terintegrasi dengan TheMealDB API.

## Fitur

### Autentikasi (15%)
- ✅ **Register** — Form username, password, konfirmasi password dengan validasi lengkap
- ✅ **Login** — Form username & password
- ✅ **SharedPreferences** — Data akun disimpan lokal
- ✅ **Logout** — Tombol logout di AppBar, menghapus sesi dan redirect ke Login

### Home Page (35%)
- ✅ **GridView** — Menampilkan daftar resep dalam 2 kolom
- ✅ **Gambar & nama resep** — Setiap item menampilkan gambar dan nama
- ✅ **Loading indicator (Shimmer)** — Indikator loading saat fetch data
- ✅ **BottomNavigationBar** — 2 tab: Home & Favorit
- ✅ **Filter kategori** — Chip horizontal untuk filter berdasarkan kategori
- ✅ **Search** — Pencarian resep berdasarkan nama

### Detail Page (25%)
- ✅ **Fetch by ID** — Data diambil dari endpoint `/lookup.php?i={id}`
- ✅ **Detail lengkap** — Foto, nama, kategori, asal negara, instruksi, bahan-bahan
- ✅ **Tombol favorit** — Berubah tampilan sesuai state (favorit/tidak)
- ✅ **ID dipassing** — ID resep dipassing saat navigasi

### Favorite Page (25%)
- ✅ **Hive** — Data favorit tersimpan persistent dengan Hive
- ✅ **Hapus favorit** — Setiap item bisa dihapus dengan konfirmasi
- ✅ **Navigasi ke Detail** — Klik item favorit → Detail Page
- ✅ **Persistent storage** — Data tetap ada meski aplikasi ditutup

## Tech Stack

| Package | Versi | Kegunaan |
|---------|-------|---------|
| `http` | ^1.2.1 | HTTP request ke TheMealDB API |
| `hive` + `hive_flutter` | ^2.2.3 | Persistent local storage favorit |
| `shared_preferences` | ^2.2.3 | Simpan data autentikasi |
| `cached_network_image` | ^3.3.1 | Cache gambar resep |
| `shimmer` | ^3.0.0 | Loading skeleton UI |
| `google_fonts` | ^6.2.1 | Font Poppins + Playfair Display |

## Cara Menjalankan

```bash
# Clone repo
git clone https://github.com/[username]/TugasResep_[NIM]_[Nama]

# Install dependencies
flutter pub get

# Run app
flutter run
```

## Struktur Proyek

```
lib/
├── main.dart                          # Entry point
├── models/
│   ├── meal.dart                      # Model Meal
│   └── meal.g.dart                    # Hive adapter (generated)
├── services/
│   ├── api_service.dart               # TheMealDB API service
│   ├── auth_service.dart              # Autentikasi (SharedPreferences)
│   └── favorite_service.dart          # Manajemen favorit (Hive)
├── utils/
│   └── app_theme.dart                 # Theme, warna, typography
└── screens/
    ├── splash_screen.dart             # Splash screen + auth check
    ├── auth/
    │   ├── login_screen.dart          # Halaman Login
    │   └── register_screen.dart       # Halaman Register
    ├── home/
    │   ├── main_screen.dart           # Shell dengan BottomNav
    │   └── home_screen.dart           # Halaman Home (GridView resep)
    ├── detail/
    │   └── detail_screen.dart         # Halaman Detail Resep
    └── favorite/
        └── favorite_screen.dart       # Halaman Favorit
```

## API Endpoints yang Digunakan

| Endpoint | Kegunaan |
|----------|---------|
| `/categories.php` | Ambil daftar kategori |
| `/filter.php?c={category}` | Filter resep per kategori |
| `/search.php?s={query}` | Cari resep berdasarkan nama |
| `/lookup.php?i={id}` | Detail resep berdasarkan ID |

---
*Dibuat untuk Tugas Praktikum Mobile IF-B*
