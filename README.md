# MyPortfolio Mobile

[![Flutter CI/CD](https://github.com/faatirrachmad/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/faatirrachmad/myportofolio_mobile/actions/workflows/main.yaml)

Aplikasi portofolio pribadi berbasis Flutter yang menampilkan proyek dan pengalaman dari backend Django REST Framework.

## Fitur

- Menampilkan identitas pemilik dan kartu aksi portofolio.
- Menampilkan daftar dan detail proyek serta pengalaman.
- Menambahkan proyek dan pengalaman setelah login.
- Menggunakan token untuk autentikasi dan menangani sesi yang kedaluwarsa.
- Menyediakan navigasi melalui drawer dan GitHub Actions untuk pemeriksaan serta build APK.

## Menjalankan aplikasi

Pastikan Flutter SDK tersedia di `PATH`, lalu jalankan dari direktori proyek:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Aplikasi memakai `http://10.0.2.2:8000` sebagai URL backend default untuk Android Emulator. Untuk Chrome dengan backend lokal:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

## Struktur proyek

```text
lib/
├── main.dart       # bootstrap aplikasi dan dependency
├── models/         # model Project dan Experience
├── services/       # API client dan state autentikasi
├── screens/        # halaman utama, daftar, detail, login, dan formulir
└── widgets/        # drawer, kartu, guard autentikasi, dan validator
```

`MyApp` menyediakan `ApiClient` dan `AuthState`. File model hasil generate (`*.g.dart`) dibuat dengan `build_runner` saat menyiapkan aplikasi.

## Jawaban reflektif

### Tugas 7

1. **Apa itu widget tree dan bagaimana hubungan induk-anak bekerja?**

   Widget tree adalah susunan widget Flutter yang saling membungkus dan memiliki hubungan parent-child. Pada aplikasi ini, `MyApp` membangun `MaterialApp`, yang menampilkan `MyHomePage`. Di dalam halaman tersebut, `Scaffold` menjadi kerangka layar dan memiliki `AppBar` serta `body`. Parent menentukan tata letak dan menyediakan konteks bagi child, sementara child membentuk bagian antarmuka yang lebih kecil.

2. **Widget apa saja yang digunakan dan apa fungsinya?**

   `MaterialApp` mengatur tema dan halaman awal. `Scaffold` menyediakan struktur halaman, `SafeArea` menjaga konten dari area sistem, dan `Column`, `Row`, serta `GridView` mengatur tata letak. `Card`, `Text`, `Icon`, dan `InkWell` membentuk kartu informasi dan aksi. `SnackBar` memberi umpan balik saat kartu ditekan. `ItemHomepage` adalah model data, bukan widget.

3. **Apa fungsi `MaterialApp` dan mengapa digunakan sebagai root widget?**

   `MaterialApp` menyiapkan fitur tingkat aplikasi seperti tema dan navigator. Sebagai root, pengaturannya tersedia bagi halaman turunannya. `MyApp` mengatur tema melalui `ThemeData` dan menentukan halaman awal.

4. **Apa perbedaan `StatelessWidget` dan `StatefulWidget`, dan kapan digunakan?**

   `StatelessWidget` digunakan ketika tampilan berasal dari konfigurasi yang tidak berubah di dalam widget. `StatefulWidget` digunakan ketika tampilan perlu mengikuti state yang berubah, yang dapat diperbarui dengan `setState()`. Formulir dan halaman yang memuat data dinamis memakai state, sedangkan komponen tampilan sederhana dapat memakai `StatelessWidget`.

5. **Apa itu `BuildContext` dan bagaimana digunakan di `build`?**

   `BuildContext` menunjukkan posisi widget dalam widget tree dan dipakai untuk mencari konfigurasi atau layanan dari ancestor. Contohnya, `Theme.of(context)` membaca tema dan `ScaffoldMessenger.of(context)` menampilkan `SnackBar` pada scaffold terdekat.

6. **Apa perbedaan hot reload dan hot restart? Kapan perlu restart penuh?**

   Hot reload menerapkan perubahan kode Dart sambil mempertahankan state bila memungkinkan. Hot restart menjalankan ulang aplikasi dari awal dan membuat ulang state. Restart penuh berguna untuk perubahan kode native, konfigurasi plugin, atau inisialisasi yang hanya berjalan saat aplikasi dimulai.

### Tugas 8

1. `Navigator.push()` menambahkan halaman formulir ke atas stack, sehingga tombol kembali membawa pengguna ke halaman utama. `Navigator.pushReplacement()` mengganti halaman aktif; opsi Home di drawer menggunakannya untuk kembali ke halaman utama. `Navigator.pop()` menutup dialog ringkasan.

2. `Scaffold` menyediakan kerangka halaman, termasuk `AppBar`, drawer, dan konten. Drawer yang sama dipakai di halaman utama dan formulir. Keduanya mengambil warna `AppBar` dari `Theme.of(context).colorScheme.primary`, sehingga tema portofolio tetap konsisten.

3. Formulir memakai `Column` dan `Padding` untuk menyusun serta memberi jarak antarinput. `SingleChildScrollView` memungkinkan formulir digulir ketika layar sempit atau keyboard terbuka, sedangkan `SafeArea` menjaga konten dari area sistem.

4. `GlobalKey<FormState>` memberi tombol Simpan akses ke `FormState`. Tombol memanggil `validate()` sebelum menyimpan nilai dan menampilkan dialog. Validator menolak nama atau deskripsi kosong maupun berisi spasi saja, serta tautan yang bukan URL HTTP/HTTPS dengan host. `TextInputType.url` membantu memilih keyboard URL, tetapi validator tetap diperlukan untuk memeriksa nilainya.

### Assignment 9

1. **Kenapa model memakai `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)`?**

   Backend Django memakai snake_case, sedangkan Dart memakai camelCase. `fieldRename` menangani konversi nama field secara konsisten, sementara `includeToJson: false` mencegah field server seperti `id` dan `started_at` ikut dikirim saat membuat Experience. Model bertipe juga membantu parsing tanggal dan mengurangi kesalahan key dibanding mengolah `Map` langsung di widget.

2. **Kenapa `Future` dibuat di `initState()`, dan kenapa API memakai `ApiException`?**

   `build()` dapat dipanggil berulang kali, jadi membuat request di sana bisa mengulang pemanggilan API tanpa perlu. `initState()` membuat request awal sekali; Retry dan pull-to-refresh dapat meminta ulang secara sengaja. `ApiException` membawa status dan pesan server sehingga UI bisa membedakan error validasi, sesi kedaluwarsa, dan kegagalan lain. Nilai `null` tidak menyampaikan informasi tersebut.

3. **Apa perbedaan `SessionAuthentication` dan `TokenAuthentication`, dan kenapa aplikasi mobile memakai token?**

   Session umumnya memakai cookie browser dan perlindungan CSRF, cocok untuk halaman web Django. Aplikasi Flutter mengirim token secara eksplisit melalui header `Authorization`, sehingga autentikasi konsisten di Android, iOS, dan web. Session tetap dapat digunakan oleh situs dan Django Admin.

4. **Apa peran job `build` dan `build_apk`, dan kenapa file `*.g.dart` tidak disimpan di Git?**

   Job `build` menjalankan pemeriksaan format, analisis, dan test. Setelah pemeriksaan berhasil, `build_apk` membuat APK release dan mengunggahnya sebagai artifact. File `*.g.dart` merupakan hasil generate dari model, sehingga CI menjalankan `build_runner` agar file tersebut dibuat dari source terbaru.

## Disclosure penggunaan AI

Claude Code membantu implementasi Assignment 9, termasuk integrasi Experience, autentikasi, test, workflow, dan draf dokumentasi. ChatGPT Codex membantu merapikan README ini. Saya meninjau hasilnya dan menyesuaikannya dengan proyek.
