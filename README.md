# Kopilihku ☕

> **Pilih kopimu, temukan suasana.**

Kopilihku adalah aplikasi Flutter bertema coffee shop yang membantu pengguna memilih minuman berdasarkan **suasana hati (mood)**, lengkap dengan katalog menu dari REST API publik, pencarian, favorit, keranjang, checkout, riwayat pesanan, dan kode QR pesanan.

Proyek ini dibuat untuk **Ujian Tengah Praktikum (UTP) Mobile Programming**.

| | |
|---|---|
| Nama | Abdurrohman Arrozi |
| NPM | 065124066 |
| Kelas | C |

---

## ✨ Fitur

- **Splash & Welcome** dengan foto coffee shop dan identitas aplikasi.
- **Login / Register simulasi lokal** — password **tidak pernah disimpan**, hanya username dan email.
- **Home**
  - Sapaan sesuai waktu (pagi/siang/sore/malam).
  - Pencarian menu berdasarkan nama, deskripsi, dan bahan.
  - Filter kategori **Hot / Cold / Others**.
  - Filter berbasis **mood** (Fokus, Santai, Hangat, Manis, Segar).
  - Section **Best Product** dan daftar **Menu Pilihan**.
- **Detail Produk** — deskripsi, bahan, rating, pilihan ukuran (S/M/L), gula, es, catatan, jumlah, dan total harga otomatis.
- **Favorit** — simpan/hapus menu, tersimpan permanen di perangkat.
- **Keranjang** — ubah jumlah, hapus item, subtotal otomatis, data tersimpan saat aplikasi ditutup.
- **Checkout** — data pemesan, **Pickup / Delivery**, pembayaran **Cash / QRIS (simulasi)**, validasi form, dan ringkasan.
- **Pesanan Berhasil** — kode pesanan + **QR Code** yang bisa ditunjukkan ke barista.
- **Riwayat Pesanan** — daftar pesanan tersimpan beserta detail item dan total.
- **Profil** — statistik pesanan/favorit, mode gelap, tentang aplikasi, reset data, dan logout.
- **Mode offline** — cache menu tersimpan + menu cadangan bawaan (`assets/data/fallback_menu.json`).
- **Format Rupiah** (`Rp 22.000`), font **Poppins**, tema **light & dark**.
- **Penanganan loading, error, dan retry** pada pengambilan data API.

## 🔌 Sumber Data

- **API publik:** [TheCocktailDB](https://www.thecocktaildb.com/api.php)
- Endpoint yang digunakan: `lookup.php?i={id}` untuk 10 menu kurasi non-alkohol (kopi, teh, cokelat).
- Harga, rating, dan status pesanan merupakan **simulasi** karena API tidak menyediakan data harga.
- Jika API gagal dimuat, aplikasi otomatis memakai cache lokal; jika cache kosong pengguna dapat memilih **Gunakan Menu Offline**.

## 💾 Penyimpanan Lokal

Menggunakan **SharedPreferences** (JSON):

| Key | Isi |
|---|---|
| `kopilihku_session` | Sesi login (username, email) |
| `kopilihku_favorites` | Daftar menu favorit |
| `kopilihku_cart` | Isi keranjang |
| `kopilihku_orders` | Riwayat pesanan (maks. 30) |
| `kopilihku_menu_cache` | Cache menu dari API |
| `kopilihku_theme` | Preferensi tema |

## 🧱 Teknologi

- Flutter (Material 3)
- `provider` — state management
- `http` — REST API
- `shared_preferences` — penyimpanan lokal
- `google_fonts` — Poppins
- `intl` — format Rupiah & tanggal Indonesia
- `qr_flutter` — QR code pesanan

## 📁 Struktur Proyek

```
lib/
├── core/
│   ├── constants/       # aset & konfigurasi API
│   ├── theme/           # palet & tema light/dark
│   └── utils/           # harga, validasi, snackbar
├── models/              # Product, CartItem, Order, UserSession
├── providers/           # Auth, Theme, Favorite, Cart, Order, Menu
├── services/            # CoffeeApiService, LocalStorageService
├── screens/
│   ├── auth/            # login & register
│   ├── cart/            # keranjang
│   ├── checkout/        # konfirmasi pesanan
│   ├── favorites/       # favorit
│   ├── home/            # beranda
│   ├── order/           # sukses + riwayat
│   ├── product/         # detail produk
│   └── profile/         # profil & pengaturan
├── widgets/             # komponen reusable
├── app.dart
└── main.dart
```

## 🚀 Menjalankan

```bash
flutter pub get
flutter run
```

Build web:

```bash
flutter build web --release
```

Build Android (membutuhkan Android SDK):

```bash
flutter build apk --release
```

## ✅ Checklist Pengujian

- `flutter analyze` — tidak ada issue.
- `flutter test` — 2 unit test lulus.
- `flutter build web --release` — berhasil.
- Alur utama diuji di browser: welcome → register → home → detail → keranjang → checkout → QR sukses → riwayat → favorit → profil → logout → login.
- Persistensi sesi, favorit, keranjang, dan riwayat diverifikasi setelah reload halaman.
- Mode offline diverifikasi dengan memblokir domain API, lalu memakai menu cadangan.

## 📸 Tangkapan Layar

| Welcome | Login / Register | Home |
|---|---|---|
| ![](docs/screenshots/01-welcome.png) | ![](docs/screenshots/02-auth.png) | ![](docs/screenshots/03-home.png) |

| Detail Produk | Keranjang | Checkout |
|---|---|---|
| ![](docs/screenshots/05-product-detail.png) | ![](docs/screenshots/06-cart.png) | ![](docs/screenshots/07-checkout.png) |

| Pesanan Berhasil | Riwayat | Favorit |
|---|---|---|
| ![](docs/screenshots/08-order-success.png) | ![](docs/screenshots/09-order-history.png) | ![](docs/screenshots/11-favorites.png) |

| Home (Dark) | Profil (Dark) | Mode Offline |
|---|---|---|
| ![](docs/screenshots/04-home-dark.png) | ![](docs/screenshots/12-profile-dark.png) | ![](docs/screenshots/13-offline-error.png) |

## 📄 Lisensi & Catatan

Proyek ini dibuat untuk keperluan pembelajaran. Foto coffee shop berasal dari Unsplash dan data menu dari TheCocktailDB. Seluruh transaksi, pembayaran, dan status pesanan adalah simulasi.
