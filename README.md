# MyPortfolio Mobile

Aplikasi portofolio pribadi berbasis Flutter untuk menampilkan identitas pemilik dan mengisi formulir proyek.

## Fitur

- Menampilkan NPM, nama lengkap, dan kelas pemilik portofolio.
- Menampilkan tiga kartu aksi: Lihat Proyek, Tambah Proyek, dan Logout.
- Menggunakan warna latar yang berbeda untuk setiap kartu aksi.
- Menampilkan `SnackBar` yang menyebut nama kartu ketika kartu aksi ditekan.
- Menyediakan drawer untuk berpindah ke halaman utama atau formulir tambah proyek.
- Menavigasikan kartu Tambah Proyek ke formulir dengan `Navigator.push()`.
- Memvalidasi data proyek sebelum mengirimkannya ke backend.
- Memisahkan halaman di `lib/screens/` dan widget bersama di `lib/widgets/`.
- Memuat daftar dan detail proyek dari Django REST Framework.
- Login dan logout menggunakan token DRF, serta melindungi aksi tambah proyek.
- Mengirim proyek baru ke API dengan header autentikasi token.
- Menyediakan GitHub Actions untuk analisis, pemeriksaan format, dan build APK.

## Menjalankan aplikasi

Pastikan Flutter SDK sudah terpasang dan tersedia di `PATH`. Jalankan perintah berikut dari direktori proyek:

```bash
flutter pub get
dart run build_runner build
flutter run
```

Secara default, aplikasi mengakses backend Django di `http://10.0.2.2:8000` (alamat localhost dari Android Emulator). Untuk Chrome/Web, jalankan dengan URL backend lokal berikut:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Untuk backend yang sudah di-deploy, ganti URL dengan HTTPS backend tersebut. Di GitHub, tambahkan repository variable `API_BASE_URL` pada **Settings → Secrets and variables → Actions → Variables** agar workflow build mengarah ke backend deployment.

Jalankan analisis statis dari direktori utama proyek:

```bash
flutter analyze
```

## Struktur proyek

```text
lib/
├── main.dart                  # bootstrap dan penyedia dependency aplikasi
├── config.dart                # URL dasar API yang dapat dioverride
├── models/
│   └── project.dart           # model JSON proyek
├── services/
│   ├── api_client.dart        # HTTP client dan endpoint DRF
│   └── auth_state.dart        # state token login/logout
├── screens/
│   ├── menu.dart              # halaman utama dan InfoCard
│   ├── login_screen.dart      # form autentikasi token
│   ├── project_list_screen.dart # daftar proyek dari API
│   ├── project_detail_screen.dart # detail proyek
│   └── project_form.dart      # form POST proyek terautentikasi
└── widgets/
    ├── auth_guard.dart        # meminta login untuk aksi terlindungi
    ├── left_drawer.dart       # navigasi dan aksi login/logout
    └── project_card.dart      # model ItemHomepage dan kartu aksi
```

`MyApp` menyediakan `ApiClient` dan `AuthState` melalui Provider. `ProjectListScreen` meminta daftar proyek publik; `LoginScreen` memperoleh token DRF; dan `ProjectFormPage` mengirim proyek dengan token tersebut. Token hanya disimpan di memori dan hilang saat aplikasi dimulai ulang.

## Tutorial 10: Networking, Authentication, and Integration

Implementasi Flutter mengikuti kontrak API Tutorial 07: `GET /api/v1/projects/`, `POST /api/v1/projects/`, `POST /api/v1/auth/token/`, dan `POST /api/v1/auth/logout/`. Backend Django tidak termasuk repo mobile ini, sehingga endpoint perlu tersedia secara terpisah. Untuk emulator Android, backend lokal harus menerima koneksi pada `10.0.2.2:8000` dan mengizinkan host tersebut. Trafik HTTP lokal diizinkan pada konfigurasi Android debug tutorial; produksi sebaiknya menggunakan HTTPS.

Model `Project` memakai `json_serializable`. File hasil generate `*.g.dart` tidak disimpan di Git; buat ulang setelah `flutter pub get` dengan:

```bash
dart run build_runner build
```

Workflow `.github/workflows/main.yaml` berjalan saat push ke `main` dan pull request. Workflow Very Good memeriksa format, analisis, dan widget test; job berikutnya membangun APK release lalu mengunggah `app-release-apk` sebagai artifact. Jika belum mengatur variable `API_BASE_URL`, build memakai URL default emulator.

## Jawaban reflektif

### Tugas 7

1. **Apa itu widget tree dan bagaimana hubungan induk-anak bekerja?**

   Widget tree adalah susunan widget Flutter yang saling membungkus dan memiliki hubungan parent-child. Pada aplikasi ini, `MyApp` membangun `MaterialApp`, yang menampilkan `MyHomePage`. Di dalam halaman tersebut, `Scaffold` menjadi kerangka layar dan memiliki `AppBar` serta `body`. `body` berisi `SafeArea`, `SingleChildScrollView`, dan `Column`; kolom itu menyusun kartu profil serta `GridView` kartu aksi. Parent menentukan tata letak dan menyediakan konteks bagi child, sementara child membentuk bagian antarmuka yang lebih kecil.

2. **Widget apa saja yang digunakan dan apa fungsinya?**

   `MyApp`, `MyHomePage`, `InfoCard`, dan `ItemCard` adalah widget buatan aplikasi. `MaterialApp` mengatur tema dan halaman awal. `Scaffold` menyediakan struktur halaman, `AppBar` menampilkan judul, dan `SafeArea` menjaga konten dari area sistem. `SingleChildScrollView` memungkinkan halaman digulir; `Column` dan `Row` mengatur susunan vertikal dan horizontal. `GridView.count` menata kartu aksi dalam grid. `InfoCard` membungkus informasi profil dengan `Card`, `SizedBox`, `Padding`, dan `Text`. `ItemCard` memakai `Material`, `InkWell`, `Container`, `Center`, `Column`, `Icon`, dan `Text` untuk kartu aksi yang dapat ditekan. `SizedBox` juga dipakai untuk memberi jarak. `SnackBar` menampilkan umpan balik melalui `ScaffoldMessenger` saat kartu ditekan. `ItemHomepage` adalah model data, bukan widget.

3. **Apa fungsi `MaterialApp` dan mengapa digunakan sebagai root widget?**

   `MaterialApp` menyiapkan fitur tingkat aplikasi untuk antarmuka bergaya Material, termasuk tema dan navigator. Widget ini menjadi root agar pengaturan tersebut tersedia bagi halaman-halaman turunannya. Di aplikasi ini, `MyApp` mengatur `ColorScheme` melalui `ThemeData` dan menunjuk `MyHomePage` sebagai halaman awal. Dengan begitu, widget anak dapat memakai tema yang sama melalui `Theme.of(context)`.

4. **Apa perbedaan `StatelessWidget` dan `StatefulWidget`, dan kapan digunakan?**

   `StatelessWidget` menggambarkan antarmuka dari konfigurasi yang diberikan dan tidak mengelola state yang berubah di dalam widget tersebut. `StatefulWidget` dipakai ketika tampilan perlu berubah selama widget hidup, dengan state yang dikelola oleh objek `State` dan diperbarui, misalnya, menggunakan `setState()`. Halaman dan kartu pada proyek ini menggunakan `StatelessWidget` karena tidak menyimpan data yang berubah. Saat kartu ditekan, `ScaffoldMessenger` menampilkan `SnackBar`; aplikasi tidak perlu mengubah state halaman untuk itu.

5. **Apa itu `BuildContext` dan bagaimana digunakan di `build`?**

   `BuildContext` menunjukkan posisi sebuah widget di dalam widget tree dan memungkinkan widget mencari layanan atau konfigurasi dari ancestor-nya. Pada `build`, context digunakan untuk membaca warna tema melalui `Theme.of(context)` dan ukuran layar melalui `MediaQuery.of(context)`. Context pada `ItemCard` juga dipakai oleh `ScaffoldMessenger.of(context)` untuk menemukan scaffold terdekat dan menampilkan `SnackBar`. Karena itu context harus berasal dari bagian tree yang berada di bawah layanan yang ingin digunakan.

6. **Apa perbedaan hot reload dan hot restart? Kapan perlu restart penuh?**

   Hot reload memasukkan perubahan kode Dart ke aplikasi yang sedang berjalan dan mempertahankan state saat ini bila memungkinkan. Hot restart menjalankan ulang kode aplikasi dari awal sehingga state di memori dibuat ulang. Restart penuh diperlukan jika perubahan tidak dapat diterapkan oleh hot reload, misalnya perubahan kode native/platform, konfigurasi plugin, atau inisialisasi yang hanya berjalan saat aplikasi mulai. Untuk perubahan tampilan Dart biasa, hot reload biasanya cukup; untuk memeriksa alur inisialisasi dari keadaan awal, gunakan hot restart.

### Tugas 8

1. `Navigator.push()` menambahkan halaman formulir ke atas stack, sehingga tombol kembali membawa pengguna ke halaman utama. `Navigator.pushReplacement()` mengganti halaman aktif; opsi Home di drawer menggunakannya untuk kembali ke halaman utama. `Navigator.pop()` menutup dialog ringkasan.

2. `Scaffold` menyediakan kerangka halaman, termasuk `AppBar`, drawer, dan konten. Drawer yang sama dipakai di halaman utama dan formulir. Keduanya mengambil warna `AppBar` dari `Theme.of(context).colorScheme.primary`, sehingga tema portofolio tetap konsisten.

3. Formulir memakai `Column` dan `Padding` untuk menyusun serta memberi jarak antarinput. `SingleChildScrollView` memungkinkan formulir digulir ketika layar sempit atau keyboard terbuka, sedangkan `SafeArea` menjaga konten dari area sistem.

4. `GlobalKey<FormState>` memberi tombol Simpan akses ke `FormState`. Tombol memanggil `validate()` sebelum menyimpan nilai dan menampilkan dialog. Validator menolak nama atau deskripsi kosong maupun berisi spasi saja, serta tautan yang bukan URL HTTP/HTTPS dengan host. `TextInputType.url` membantu memilih keyboard URL, tetapi validator tetap diperlukan untuk memeriksa nilainya.

## Disclosure penggunaan AI

Saya menggunakan ChatGPT Codex untuk membaca ketentuan tutorial dan mengimplementasikan integrasi jaringan, autentikasi token, tampilan proyek, workflow CI/CD, serta dokumentasi repo.
