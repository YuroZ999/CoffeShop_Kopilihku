# LAPORAN UJIAN TENGAH PRAKTIKUM
## APLIKASI MOBILE “KOPILIHKU” — COFFEE SHOP BERBASIS MOOD

| | |
|---|---|
| **Nama** | Abdurrohman Arrozi |
| **NPM** | 065124066 |
| **Kelas** | C |
| **Mata Kuliah** | Praktikum Mobile Programming |
| **Tanggal** | 1 Desember 2026 |
| **Nama Aplikasi** | Kopilihku |
| **Tagline** | *Pilih kopimu, temukan suasana.* |

---

## 1. Pendahuluan

### 1.1 Latar Belakang
Memilih menu kopi sering kali membingungkan karena banyaknya pilihan. Kopilihku menghadirkan pendekatan yang berbeda: pengguna memilih minuman berdasarkan **suasana hati (mood)** — misalnya sedang butuh fokus, ingin santai, atau mencari minuman segar. Aplikasi ini menggabungkan katalog menu dari REST API publik, penyimpanan lokal, dan alur pemesanan yang lengkap namun tetap sederhana.

### 1.2 Tujuan
1. Membangun aplikasi Flutter dengan minimal **tiga halaman yang saling terhubung**.
2. Mengimplementasikan **REST API publik** beserta penanganan loading, error, dan retry.
3. Mengimplementasikan **penyimpanan lokal** untuk sesi login, favorit, keranjang, dan riwayat pesanan.
4. Menghasilkan antarmuka bertema coffee shop yang hangat, konsisten, dan mudah digunakan.
5. Menyiapkan aplikasi agar dapat dipublikasikan pada repositori GitHub.

### 1.3 Batasan
- Autentikasi bersifat **simulasi lokal**; password tidak disimpan.
- Harga, pembayaran, ongkir, dan status pesanan merupakan **simulasi**.
- Data menu berasal dari TheCocktailDB; aplikasi hanya menampilkan minuman non-alkohol.

---

## 2. Konsep dan Desain Aplikasi

### 2.1 Konsep
Nama **Kopilihku** berasal dari gabungan “kopi” dan “pilihku”. Konsep utamanya adalah **mood-based coffee picker**: pengguna tidak hanya melihat daftar menu, tetapi dipandu memilih minuman yang sesuai dengan suasana hati.

### 2.2 Palet Warna
| Warna | Kode | Penggunaan |
|---|---|---|
| Espresso | `#3B2314` | Teks utama, elemen gelap |
| Coffee | `#6F4E37` | Tombol utama, ikon |
| Caramel | `#C47A3D` | Aksen, harga, highlight |
| Gold | `#E3A15B` | Rating, aksen tema gelap |
| Cream | `#F7EFE5` | Latar utama |
| Milk | `#FFF9F2` | Kartu dan permukaan |

Tipografi menggunakan **Poppins** melalui `google_fonts`. Aplikasi mendukung **mode terang dan gelap** yang tersimpan di perangkat.

### 2.3 Navigasi
Halaman utama menggunakan **bottom navigation** dengan empat tab:
**Home • Order (keranjang) • Favorites • Profile**.

Alur keseluruhan:

```
Splash → Welcome → Login/Register → Home
Home → Detail Produk → Keranjang → Checkout → Pesanan Berhasil (QR) → Riwayat
Home ↔ Favorites ↔ Profile
Profile → Logout → Welcome
```

---

## 3. Fitur dan Alur Aplikasi

### 3.1 Daftar Fitur
1. **Splash & Welcome** — branding aplikasi dengan foto coffee shop.
2. **Login / Register** — validasi nama, email, password, dan konfirmasi password.
3. **Home** — sapaan waktu, pencarian, filter kategori, filter mood, Best Product.
4. **Detail Produk** — deskripsi, bahan, rating, ukuran, gula, es, catatan, jumlah.
5. **Favorit** — simpan/hapus menu dengan ikon hati.
6. **Keranjang** — ubah jumlah, hapus item, subtotal otomatis.
7. **Checkout** — data pemesan, pickup/delivery, cash/QRIS, validasi form.
8. **Pesanan Berhasil** — kode pesanan dan QR code.
9. **Riwayat Pesanan** — daftar dan detail pesanan.
10. **Profil** — statistik, mode gelap, tentang, reset data, logout.
11. **Mode Offline** — cache menu dan menu cadangan.

### 3.2 Alur Pemesanan
1. Pengguna memilih menu di Home atau melalui filter mood.
2. Pengguna membuka detail, mengatur ukuran/gula/es/jumlah, lalu menambah ke keranjang.
3. Keranjang menampilkan item, jumlah, dan subtotal.
4. Checkout mengisi data pemesan dan memilih metode pengambilan serta pembayaran.
5. Pesanan disimpan ke riwayat lokal, keranjang dikosongkan, dan halaman sukses menampilkan **QR code** berisi kode pesanan.
6. Pengguna dapat membuka riwayat untuk melihat detail pesanan.

### 3.3 Tangkapan Layar

| Welcome | Login / Register | Home |
|---|---|---|
| ![](screenshots/01-welcome.png) | ![](screenshots/02-auth.png) | ![](screenshots/03-home.png) |

| Detail Produk | Keranjang | Checkout |
|---|---|---|
| ![](screenshots/05-product-detail.png) | ![](screenshots/06-cart.png) | ![](screenshots/07-checkout.png) |

| Pesanan Berhasil | Riwayat Pesanan | Favorit |
|---|---|---|
| ![](screenshots/08-order-success.png) | ![](screenshots/09-order-history.png) | ![](screenshots/11-favorites.png) |

| Home (Dark Mode) | Profil (Dark Mode) | Error & Mode Offline |
|---|---|---|
| ![](screenshots/04-home-dark.png) | ![](screenshots/12-profile-dark.png) | ![](screenshots/13-offline-error.png) |

---

## 4. Arsitektur dan Implementasi Teknis

### 4.1 Teknologi
| Komponen | Teknologi |
|---|---|
| Framework | Flutter (Material 3) |
| Bahasa | Dart |
| State management | Provider |
| HTTP client | `http` |
| Penyimpanan lokal | `shared_preferences` |
| Font | `google_fonts` (Poppins) |
| Format angka & tanggal | `intl` |
| QR code | `qr_flutter` |

### 4.2 Struktur Folder
```
lib/
├── core/        # konstanta, tema, utilitas (harga, validasi, snackbar)
├── models/      # Product, CartItem, Order, UserSession
├── providers/   # Auth, Theme, Favorite, Cart, Order, Menu
├── services/    # CoffeeApiService, LocalStorageService
├── screens/     # auth, cart, checkout, favorites, home, order, product, profile
├── widgets/     # komponen reusable
├── app.dart
└── main.dart
```

### 4.3 Integrasi REST API
- **Sumber:** TheCocktailDB (`https://www.thecocktaildb.com/api/json/v1/1`).
- **Endpoint:** `lookup.php?i={id}` untuk 10 menu kurasi (kopi, teh, cokelat) yang terbukti non-alkohol.
- **Pengolahan:** nama, deskripsi (instruksi), gambar, dan bahan diambil dari respons JSON. Kategori, harga, rating, dan mood ditentukan secara deterministik di aplikasi.
- **Ketahanan:** timeout 10 detik, penanganan kegagalan sebagian, penyimpanan cache, serta tombol **Coba Lagi** dan **Gunakan Menu Offline**.
- **Fallback:** `assets/data/fallback_menu.json` berisi enam menu cadangan; gambar produk memakai aset lokal bila gambar jaringan gagal dimuat.

Contoh pemetaan harga:

```dart
int basePriceFor(int id) => 18000 + (id % 8) * 2000;
int unitPriceFor(int basePrice, String size) =>
    basePrice + switch (size) { 'M' => 5000, 'L' => 9000, _ => 0 };
```

### 4.4 Penyimpanan Lokal
| Key | Data |
|---|---|
| `kopilihku_session` | Sesi login (username, email, waktu) |
| `kopilihku_favorites` | Daftar produk favorit |
| `kopilihku_cart` | Item keranjang beserta opsi |
| `kopilihku_orders` | Riwayat pesanan (maks. 30) |
| `kopilihku_menu_cache` | Cache menu + waktu simpan |
| `kopilihku_theme` | Preferensi tema |

Seluruh data disimpan sebagai JSON melalui `LocalStorageService`, sehingga favorit, keranjang, dan riwayat tetap ada setelah aplikasi ditutup.

### 4.5 Keamanan
- Password hanya digunakan untuk validasi form dan **tidak disimpan**.
- Sesi hanya menyimpan username dan email.
- Data sensitif tidak dikirim ke server mana pun.

---

## 5. Pengujian dan Hasil

### 5.1 Pengujian Statis dan Unit
| Pengujian | Perintah | Hasil |
|---|---|---|
| Analisis kode | `flutter analyze` | **No issues found** |
| Unit test | `flutter test` | **2 tests passed** |
| Build web | `flutter build web --release` | **Berhasil** |
| Build Android | `flutter build apk --debug` | Belum dapat dijalankan (Android SDK tidak tersedia di lingkungan pengujian) |

Unit test mencakup perhitungan harga deterministik, format Rupiah, dan serialisasi/deserialisasi model `Product`.

### 5.2 Pengujian Fungsional (Web)
| Skenario | Hasil |
|---|---|
| Register akun baru | Berhasil, masuk ke Home |
| Login dan sesi tersimpan | Berhasil setelah reload |
| Menu API dimuat | Berhasil (10 menu) |
| Pencarian & filter kategori/mood | Berfungsi |
| Tambah ke keranjang & ubah jumlah | Berfungsi, badge keranjang diperbarui |
| Checkout pickup + QRIS | Berhasil membuat pesanan |
| QR code pesanan | Tampil sesuai kode pesanan |
| Riwayat & detail pesanan | Tersimpan dan tampil |
| Favorit | Tersimpan setelah reload |
| Mode gelap | Berfungsi dan tersimpan |
| Logout | Kembali ke Welcome |
| API diblokir | Menampilkan error, retry, dan opsi menu offline |
| Menu offline | Menampilkan enam menu cadangan dengan gambar lokal |

### 5.3 Catatan Pengujian
Pengujian antarmuka dilakukan pada build web melalui browser Chromium/Edge headless dengan ukuran viewport ponsel (492 × 752). Build Android belum diuji karena lingkungan tidak memiliki Android SDK/emulator. Tidak ada error kompilasi maupun exception pada alur utama.

---

## 6. Kesimpulan dan Saran

### 6.1 Kesimpulan
Aplikasi **Kopilihku** berhasil dibangun dengan Flutter dan memenuhi kebutuhan UTP:
- Memiliki lebih dari tiga halaman yang saling terhubung.
- Menggunakan REST API publik dengan penanganan loading, error, retry, dan fallback offline.
- Menggunakan penyimpanan lokal untuk sesi, favorit, keranjang, riwayat, dan tema.
- Menghadirkan konsep yang unik (mood-based picker) dengan antarmuka coffee shop yang konsisten.

### 6.2 Saran Pengembangan
1. Menambahkan backend nyata dan autentikasi aman (misalnya token) bila aplikasi dikembangkan lebih lanjut.
2. Menambahkan integrasi pembayaran dan pelacakan pesanan secara real-time.
3. Menambahkan notifikasi status pesanan.
4. Menambahkan pengujian widget/integration test yang lebih lengkap.
5. Menyiapkan build Android (APK) dan iOS setelah SDK tersedia.

---

## Lampiran — Cara Menjalankan

```bash
flutter pub get
flutter run          # menjalankan aplikasi
flutter test         # menjalankan unit test
flutter build web --release
```

Repositori: `https://github.com/<username>/<nama-repo>` (isi setelah publikasi).

---

*Laporan ini disusun untuk UTP Praktikum Mobile Programming — Abdurrohman Arrozi (065124066), Kelas C.*
