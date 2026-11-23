# MyPortfolio Mobile

Aplikasi portofolio pribadi berbasis Flutter untuk menampilkan identitas pemilik dan mengisi formulir proyek.

## Fitur

- Menampilkan NPM, nama lengkap, dan kelas pemilik portofolio.
- Menampilkan tiga kartu aksi: Lihat Proyek, Tambah Proyek, dan Logout.
- Menggunakan warna latar yang berbeda untuk setiap kartu aksi.
- Menampilkan `SnackBar` yang menyebut nama kartu ketika kartu aksi ditekan.
- Menyediakan drawer untuk berpindah ke halaman utama atau formulir tambah proyek.
- Menavigasikan kartu Tambah Proyek ke formulir dengan `Navigator.push()`.
- Memvalidasi nama, deskripsi, dan tautan proyek, lalu menampilkan ringkasan isian pada dialog.
- Memisahkan halaman di `lib/screens/` dan widget bersama di `lib/widgets/`.

## Menjalankan aplikasi

Pastikan Flutter SDK sudah terpasang dan tersedia di `PATH`. Jalankan perintah berikut dari direktori proyek:

```bash
flutter pub get
flutter run
```

Jalankan analisis statis dari direktori utama proyek:

```bash
flutter analyze
```

## Struktur proyek

```text
lib/
├── main.dart                  # bootstrap MyApp dan konfigurasi MaterialApp
├── screens/
│   ├── menu.dart              # halaman utama dan InfoCard
│   └── project_form.dart      # formulir proyek dan dialog konfirmasi
└── widgets/
    ├── left_drawer.dart       # navigasi halaman utama dan formulir
    └── project_card.dart     # model ItemHomepage dan kartu aksi
```

`MyApp` mengatur tema dan halaman awal. `MyHomePage` menyusun informasi profil dan kartu aksi. `ProjectFormPage` menangani input dan validasi proyek. `LeftDrawer` menyediakan navigasi dari kedua halaman.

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

Saya menggunakan ChatGPT Codex untuk membaca ketentuan Tugas 8 dan membantu meninjau validasi, navigasi kartu, serta tampilan formulir. Prompt yang digunakan meminta Codex mengerjakan tugas sesuai ketentuan dalam empat commit, dengan README sebagai commit terakhir. Formulir menampilkan ringkasan isian dan belum menyimpan proyek ke database.
