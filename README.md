# MyPortfolio Mobile

[![Flutter CI/CD](https://github.com/faatirrachmad/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/faatirrachmad/myportofolio_mobile/actions/workflows/main.yaml)

Aplikasi portofolio pribadi berbasis Flutter untuk menampilkan identitas pemilik, proyek, dan pengalaman (experience) yang datanya diambil langsung dari backend Django REST Framework.

- Backend Django: [github.com/faatirrachmad/my-portofolio](https://github.com/faatirrachmad/my-portofolio)
- Backend deploy (PWS): [faatir-wibowo-myportofolio.pws.cs.ui.ac.id](https://faatir-wibowo-myportofolio.pws.cs.ui.ac.id)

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
- Menampilkan daftar dan detail **Experience** dari `GET /api/v1/experiences/` (publik, tanpa login).
- Menambah Experience lewat form yang cuma bisa dibuka setelah login, lalu dikirim ke `POST /api/v1/experiences/` pakai token.
- Kalau token udah nggak valid (HTTP 401), token lokal langsung dihapus dan user diminta login ulang.
- Unit test `ApiClient` pakai `MockClient` dan widget test untuk daftar, detail, dan form Experience.

## Menjalankan aplikasi

Pastikan Flutter SDK sudah terpasang dan tersedia di `PATH`. Jalankan perintah berikut dari direktori proyek:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Langkah `build_runner` wajib dijalankan dulu, soalnya file `*.g.dart` (hasil generate `json_serializable`) sengaja nggak di-commit. Tanpa langkah ini, `flutter run` bakal error karena `project.g.dart` dan `experience.g.dart` belum ada.

Secara default, aplikasi mengakses backend Django di `http://10.0.2.2:8000` (alamat localhost dari Android Emulator). Untuk Chrome/Web, jalankan dengan URL backend lokal berikut:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Untuk backend yang sudah di-deploy, ganti URL dengan HTTPS backend tersebut. Di GitHub, tambahkan repository variable `API_BASE_URL` pada **Settings → Secrets and variables → Actions → Variables** agar workflow build mengarah ke backend deployment.

Jalankan analisis statis, cek format, dan test dari direktori utama proyek:

```bash
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
```

### Menjalankan bareng backend Django lokal

1. Jalankan backend dari repo [my-portofolio](https://github.com/faatirrachmad/my-portofolio):

   ```bash
   python manage.py runserver
   ```

2. Jalankan Flutter dan arahkan ke backend tersebut:

   ```bash
   # Chrome
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

   # Android Emulator (default-nya udah http://10.0.2.2:8000)
   flutter run
   ```

3. Kalau pakai emulator Android, pastikan `10.0.2.2` ada di `ALLOWED_HOSTS` Django. Kalau pakai Chrome, backend perlu mengizinkan CORS dari origin Flutter web.

Endpoint yang dipakai aplikasi ini:

| Method | Endpoint | Auth | Dipakai untuk |
| --- | --- | --- | --- |
| `GET` | `/api/v1/projects/` | - | daftar proyek |
| `POST` | `/api/v1/projects/` | `Token` | tambah proyek |
| `GET` | `/api/v1/experiences/` | - | daftar experience |
| `POST` | `/api/v1/experiences/` | `Token` | tambah experience |
| `POST` | `/api/v1/auth/token/` | - | login, dapetin token |
| `POST` | `/api/v1/auth/logout/` | `Token` | logout, hapus token di server |

Untuk endpoint yang butuh auth, header-nya `Authorization: Token <key>`.

## Struktur proyek

```text
lib/
├── main.dart                  # bootstrap dan penyedia dependency aplikasi
├── config.dart                # URL dasar API yang dapat dioverride
├── models/
│   ├── project.dart           # model JSON proyek
│   └── experience.dart        # model JSON experience
├── services/
│   ├── api_client.dart        # HTTP client dan endpoint DRF
│   └── auth_state.dart        # state token login/logout
├── screens/
│   ├── menu.dart              # halaman utama dan InfoCard
│   ├── login_screen.dart      # form autentikasi token
│   ├── project_list_screen.dart # daftar proyek dari API
│   ├── project_detail_screen.dart # detail proyek
│   ├── project_form.dart      # form POST proyek terautentikasi
│   ├── experience_list_screen.dart   # daftar experience (FutureBuilder)
│   ├── experience_detail_screen.dart # detail experience
│   └── experience_form.dart   # form POST experience terautentikasi
└── widgets/
    ├── auth_guard.dart        # meminta login untuk aksi terlindungi
    ├── date_text.dart         # format tanggal/periode experience
    ├── left_drawer.dart       # navigasi dan aksi login/logout
    ├── project_card.dart      # model ItemHomepage dan kartu aksi
    └── validators.dart        # validator form yang dipakai bersama
test/
├── api_client_test.dart       # unit test ApiClient + model pakai MockClient
├── experience_screens_test.dart # widget test daftar & detail experience
├── experience_form_test.dart  # widget test form, validasi, dan 401
└── widget_test.dart           # smoke test halaman utama
```

`MyApp` menyediakan `ApiClient` dan `AuthState` melalui Provider. `ProjectListScreen` meminta daftar proyek publik; `LoginScreen` memperoleh token DRF; dan `ProjectFormPage` mengirim proyek dengan token tersebut. Token hanya disimpan di memori dan hilang saat aplikasi dimulai ulang.

## Tutorial 10: Networking, Authentication, and Integration

Implementasi Flutter mengikuti kontrak API Tutorial 07: `GET /api/v1/projects/`, `POST /api/v1/projects/`, `POST /api/v1/auth/token/`, dan `POST /api/v1/auth/logout/`. Backend Django tidak termasuk repo mobile ini, sehingga endpoint perlu tersedia secara terpisah. Untuk emulator Android, backend lokal harus menerima koneksi pada `10.0.2.2:8000` dan mengizinkan host tersebut. Trafik HTTP lokal diizinkan pada konfigurasi Android debug tutorial; produksi sebaiknya menggunakan HTTPS.

Model `Project` memakai `json_serializable`. File hasil generate `*.g.dart` tidak disimpan di Git; buat ulang setelah `flutter pub get` dengan:

```bash
dart run build_runner build
```

Workflow `.github/workflows/main.yaml` berjalan saat push ke `main` dan pull request. Workflow Very Good memeriksa format, analisis, dan widget test; job berikutnya membangun APK release lalu mengunggah `app-release-apk` sebagai artifact. Jika belum mengatur variable `API_BASE_URL`, build memakai URL default emulator.

## Assignment 9: Flutter Backend Integration, Authentication, and CI/CD

Di tugas ini aku nambahin satu section portofolio selain `Project`, yaitu **Experience**. Field-nya ngikutin model `Experience` di backend Django: `id`, `title`, `description`, `category`, `thumbnail`, `started_at`, dan `ended_at`.

### Yang dikerjain

- **Model + code generation.** `lib/models/experience.dart` pakai `@JsonSerializable(fieldRename: FieldRename.snake)`, jadi `startedAt` otomatis jadi `started_at`. `id` dan `started_at` dikasih `@JsonKey(includeToJson: false)` karena dua-duanya diisi server (UUID dan `auto_now_add`). `category` punya default `full-time` biar sama kayak default di Django. File `*.g.dart` tetap di-ignore di `.gitignore` dan di `analysis_options.yaml`.
- **Integrasi `GET`.** `ApiClient.getExperiences()` manggil `GET /api/v1/experiences/` tanpa token. `ExperienceListScreen` nyimpen `Future`-nya di `initState()`, terus `FutureBuilder` nampilin state loading (`CircularProgressIndicator`), error (pesan + tombol **Retry**), dan kosong ("Belum ada pengalaman."). Bisa juga pull-to-refresh.
- **Detail screen.** Item di daftar bisa di-tap buat buka `ExperienceDetailScreen` yang nampilin semua field: thumbnail, judul, kategori, status (masih berjalan/selesai), tanggal mulai & selesai, dan deskripsi.
- **Navigasi.** Daftar Experience bisa dibuka dari kartu **Lihat Pengalaman** di home dan menu **Experiences** di `LeftDrawer`.
- **Form terautentikasi.** Form dari Assignment 8 di-refactor jadi `ExperienceFormPage`. Form-nya dibuka lewat `openExperienceForm()`, yang manggil `ensureLoggedIn(context)` dulu. Pintu masuknya ada tiga: kartu **Tambah Pengalaman**, menu **Add Experience** di drawer, dan tombol **Tambah** di daftar. Pas tombol **Save** ditekan dan input valid, data dikirim ke `POST /api/v1/experiences/` pakai token dari `AuthState`.
- **Error handling.** Kalau `ApiClient` ngelempar `ApiException`, pesan error-nya ditampilin di `SnackBar`. Khusus status `401`, token lokal dihapus lewat `AuthState.clearSession()` (tanpa manggil logout ke server, soalnya token-nya udah nggak valid) lalu user diarahin ke halaman login lagi. Kalau berhasil, muncul konfirmasi dan user balik ke daftar yang langsung refresh, jadi entri barunya kelihatan.
- **CI/CD.** `.github/workflows/main.yaml` pakai `very_good_workflows` buat cek format, analyze, dan test, lalu job `build_apk` bikin APK release dan upload artifact `app-release-apk`. `build_runner` di CI sekarang pakai `--delete-conflicting-outputs`. Badge status CI ada di bagian atas README.

### Ekstra

- Unit test `ApiClient` pakai `MockClient` dari `package:http/testing.dart`. Yang dites: URL, header `Authorization`, body JSON, field yang nggak boleh ikut ke-POST, dan parsing `ApiException` (termasuk `detail` dari DRF dan error per field).
- Widget test untuk daftar (data, kosong, error + Retry), detail, dan form (wajib login, validasi, POST sukses, dan alur 401).
- Nemu dan benerin bug di `ProjectListScreen`: tombol **Coba lagi** manggil `setState(() => _future = future)`, yang ternyata nge-return `Future` dan bikin Flutter ngelempar assertion. Inisialisasi `Future`-nya juga dipindah dari `didChangeDependencies()` ke `initState()`.
- Validator URL yang tadinya dobel di form Project dipindah ke `lib/widgets/validators.dart` biar bisa dipakai bareng form Experience.

### Catatan buat backend

Biar bisa dites end-to-end, backend Django harus punya:

- `ExperienceSerializer` dan route `experiences/` di `main/api_urls.py` (`GET` publik, `POST` cuma buat user yang login).
- `TokenAuthentication` (`rest_framework.authtoken`) di samping `SessionAuthentication`, plus endpoint `auth/token/` dan `auth/logout/` dari Tutorial 10.
- `10.0.2.2` di `ALLOWED_HOSTS` kalau ngetes pakai emulator Android.

### Cara ngetes manual

1. Jalankan `python manage.py runserver` di repo backend, lalu `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000`.
2. Buka **Lihat Pengalaman**. Daftar harus kelihatan walaupun belum login.
3. Tekan **Tambah Pengalaman**. Aplikasi bakal minta login dulu. Setelah login, isi form dan tekan **Save**, terus cek data barunya di Django Admin dan di daftar Flutter.
4. Buat ngetes 401: login di Flutter, hapus token user tersebut lewat Django Admin, terus kirim form lagi. Aplikasi harus nampilin "Sesi berakhir. Silakan login kembali." dan buka halaman login.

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

### Assignment 9

1. **Kenapa pakai `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` alih-alih langsung kirim `Map<String, dynamic>` dari widget?**

   Kalau widget langsung bikin atau baca `Map<String, dynamic>`, semua key-nya cuma string biasa, jadi typo atau beda gaya penulisan nggak ketahuan sampai runtime, dan itu pun sering diem-diem jadi `null`. Django pakai snake_case (`started_at`, `ended_at`), sementara Dart pakai camelCase. Dengan `fieldRename: FieldRename.snake`, konversi itu ditulis sekali di model dan di-generate otomatis. Widget cukup kerja sama objek `Experience` yang tipenya jelas (`DateTime?`, `String`). `@JsonKey(includeToJson: false)` di `id` dan `started_at` mastiin field yang diisi server nggak ikut kekirim pas `POST`.

   Contoh bug yang kecegah di modelku: misalnya di widget aku nulis `item['endedAt']` (camelCase) buat nentuin status "Masih berjalan". Karena server ngirimnya `ended_at`, hasilnya selalu `null`, jadi **semua** experience bakal kelihatan masih berjalan, tanpa error sama sekali. Selain itu, tanggal dari server masih berupa string, jadi kalau langsung dipakai sebagai `DateTime` bakal crash. Dengan model yang di-generate, key dan parsing `DateTime`-nya udah pasti benar, dan perilaku ini dicek di `test/api_client_test.dart`.

2. **Kenapa `Future` buat `FutureBuilder` harus dibuat di `initState()`, dan kenapa `ApiClient` lebih baik ngelempar `ApiException` daripada nge-return `null`?**

   `build()` bisa kepanggil berkali-kali, misalnya karena `setState`, keyboard muncul, rotasi layar, atau parent-nya rebuild. Kalau `getExperiences()` dipanggil langsung di `build()`, tiap rebuild bakal bikin request HTTP baru dan `FutureBuilder` balik lagi ke state loading. Akibatnya layar kedip-kedip, server kena spam request, dan bisa sampai loop kalau ada yang memicu rebuild terus. Di `initState()`, `Future`-nya cuma dibuat sekali per `State`, dan request ulang cuma terjadi kalau memang diminta (tombol Retry / pull-to-refresh). Aku juga mindahin `ProjectListScreen` dari `didChangeDependencies()` ke `initState()`, soalnya `didChangeDependencies()` juga bisa kepanggil lebih dari sekali.

   Soal `null` vs exception: `null` nggak bawa informasi apa-apa, jadi UI nggak bisa bedain antara 400 (input salah), 401 (token kadaluarsa), 500 (server error), atau memang datanya kosong. Pemanggil juga gampang lupa ngecek `null`. `ApiException` bawa `statusCode` dan pesan dari DRF, jadi form bisa nanganin `401` secara khusus (hapus token, minta login ulang) dan nampilin error validasi per field untuk `400`. Di `FutureBuilder`, exception otomatis masuk ke `snapshot.hasError`, jadi state error + Retry langsung jalan tanpa kode tambahan.

3. **Bandingin `SessionAuthentication` dan `TokenAuthentication`. Kenapa mobile pakai token, padahal session tetap aktif di backend?**

   `SessionAuthentication` ngandelin cookie `sessionid` yang disimpan dan dikirim otomatis sama browser, plus CSRF token untuk request yang ngubah data. Ini cocok buat halaman web Django yang satu origin (template, fetch/AJAX di Assignment 5–6, Django Admin, dan browsable API). `TokenAuthentication` cuma butuh header `Authorization: Token <key>` di tiap request. Package `http` di Flutter nggak nyimpen cookie dan nggak ngurus CSRF secara otomatis, jadi token jauh lebih simpel dan konsisten di Android, iOS, maupun web. Token juga nggak butuh CSRF, karena header-nya ditambahin secara eksplisit sama aplikasi, bukan dikirim otomatis kayak cookie. Session tetap aktif karena halaman web portofolio dan admin masih pakai login berbasis session. DRF nyobain authentication class satu per satu sesuai urutan, jadi endpoint yang sama bisa dipakai browser (session) maupun aplikasi mobile (token).

4. **Peran job `build` (`very_good_workflows`) dan `build_apk`, dan kenapa `*.g.dart` di-ignore padahal CI butuh file itu?**

   Job `build` manggil reusable workflow `flutter_package.yml` dari `very_good_workflows`. Di balik layar, workflow ini checkout repo, setup Flutter, `flutter pub get`, jalanin perintah `setup` kita (`dart run build_runner build --delete-conflicting-outputs`), cek format pakai `dart format --set-exit-if-changed`, jalanin `flutter analyze`, terus jalanin test dengan coverage dan ngecek batas `min_coverage`. Job ini jadi quality gate. Job `build_apk` punya `needs: build`, jadi cuma jalan kalau semua cek itu lolos. Isinya: checkout, setup Flutter, `pub get`, generate model lagi, `flutter build apk --release` dengan `--dart-define=API_BASE_URL` dari repository variable, lalu upload APK sebagai artifact `app-release-apk` yang bisa didownload.

   `*.g.dart` itu hasil turunan dari `experience.dart`/`project.dart`, bukan source asli. Kalau di-commit, file-nya gampang basi (model udah diubah tapi lupa generate ulang), sering bikin konflik merge, dan bikin diff jadi ribet. Karena CI selalu generate ulang lewat `build_runner` sebelum analyze, test, dan build, file yang dipakai CI pasti sinkron sama model terbaru. `--delete-conflicting-outputs` mastiin sisa output lama nggak bikin build gagal.

## Disclosure penggunaan AI

Saya menggunakan ChatGPT Codex untuk membaca ketentuan tutorial dan mengimplementasikan integrasi jaringan, autentikasi token, tampilan proyek, workflow CI/CD, serta dokumentasi repo.

**Assignment 9.** Aku pakai Claude Code (model Claude Opus 5.5) di VS Code. Prompt-ku isinya halaman soal Assignment 9 dan permintaan buat ngerjain tugas berdasarkan repo ini, dibagi jadi 4 commit, dengan commit terakhir khusus README. Biar field-nya cocok, AI juga baca model Django `Experience` dari repo backend. Bagian yang dibantu AI:

- model `Experience` + `ApiClient.getExperiences()`/`createExperience()` dan `AuthState.clearSession()`;
- `ExperienceListScreen`, `ExperienceDetailScreen`, `ExperienceFormPage`, dan navigasi dari home/drawer;
- unit test dan widget test pakai `MockClient`;
- update workflow (`--delete-conflicting-outputs`), README ini, dan draf jawaban reflektif.

Yang perlu dicatat soal keterbatasan AI:

- AI nggak bisa ngetes ke backend asli. Yang dicek cuma lewat `flutter analyze`, `dart format`, dan `flutter test` dengan response palsu dari `MockClient`.
- Dari baca repo backend, ternyata endpoint `experiences/` dan `TokenAuthentication` belum ada di sana (lihat bagian *Catatan buat backend*), jadi bagian itu masih harus dikerjain di repo Django.
- Waktu nulis widget test, ketahuan kalau pola `setState(() => _future = future)` (yang juga ada di kode lama) bikin tombol Retry crash. Bug ini udah dibenerin di dua layar.
