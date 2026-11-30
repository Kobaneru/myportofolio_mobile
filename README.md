# Personal Portfolio Mobile - PBP

[![CI](https://github.com/Kobaneru/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/Kobaneru/myportofolio_mobile/actions/workflows/main.yaml)

Repositori ini berisi proyek **MyPortfolio Mobile**, aplikasi portofolio pribadi berbasis Flutter dan Dart yang dikembangkan untuk mata kuliah **Pemrograman Berbasis Platform (CSGE602022)**, Fakultas Ilmu Komputer, Universitas Indonesia.

* **Nama:** Jonathan Sebastian Sindhu
* **NPM:** 2506619650
* **Kelas:** PBP B / Gasal 2026/2027

---

## 🚀 Panduan Menjalankan Proyek Secara Lokal

Pastikan Anda telah menginstal Git dan Flutter SDK **3.47.9** yang menyertakan Dart **3.13.7**, sesuai dengan konfigurasi pada `pubspec.yaml`. Tambahkan direktori `flutter/bin` ke `PATH`; Dart SDK sudah disertakan dalam Flutter SDK.

Siapkan **Google Chrome** sebagai target eksekusi awal. Untuk menjalankan aplikasi di Android, siapkan Android Studio beserta Android SDK, Command-line Tools, Build-Tools, dan Platform-Tools, lalu gunakan emulator Android atau perangkat fisik dengan USB debugging aktif. Anda dapat menggunakan VS Code dengan ekstensi Flutter dan Dart sebagai editor.

1. **Kloning Repositori:**
   ```bash
   git clone https://github.com/Kobaneru/myportofolio_mobile.git
   cd myportofolio_mobile
   ```

2. **Periksa Konfigurasi Flutter:**
   ```bash
   flutter --version
   flutter doctor
   ```
   Selesaikan konfigurasi yang diperlukan untuk platform tujuan berdasarkan hasil pemeriksaan tersebut.

   Jika memilih Android dan lisensinya belum disetujui, jalankan:
   ```bash
   flutter doctor --android-licenses
   ```
   Ikuti proses persetujuan lisensi, lalu periksa kembali dengan `flutter doctor`.

3. **Instal dependensi dan hasilkan kode model**
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```
   Jalankan kembali generator setelah mengubah model di `lib/models/`. Versi `build_runner` yang terkunci di proyek ini mengabaikan opsi lama `--delete-conflicting-outputs` dan tetap menghasilkan berkas model.

4. **Siapkan backend Django**

   Untuk pengujian lokal, kloning repositori Django dan jalankan perintah berikut dari direktori backend setelah mengaktifkan virtual environment Python. [Repositori backend dan panduan setup](https://github.com/Kobaneru/myportofolio)

   ```bash
   python -m pip install -r requirements.txt
   python manage.py migrate
   python manage.py createsuperuser
   python manage.py runserver
   ```

   Daftar Pendidikan dan Pengalaman dapat diakses tanpa akun. Gunakan akun superuser lokal untuk menguji penambahan entri karena endpoint POST membatasi aksi ini kepada pemilik portofolio. Backend lokal mengizinkan CORS dalam mode pengembangan. [API Pendidikan di PWS](https://jonathan-sebastian52-myportofolio.pws.cs.ui.ac.id/api/v1/educations/) · [API Pengalaman di PWS](https://jonathan-sebastian52-myportofolio.pws.cs.ui.ac.id/api/v1/experiences/)

5. **Jalankan aplikasi Flutter**

   Periksa perangkat yang tersedia dengan `flutter devices`. Untuk Chrome dengan Django lokal, jalankan perintah berikut.

   ```bash
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
   ```

   Untuk emulator Android, gunakan `flutter run -d <device_id>`. URL bawaan `http://10.0.2.2:8000` mengarah ke Django di komputer host. Untuk perangkat Android fisik dengan backend PWS, jalankan perintah berikut.

   ```bash
   flutter run -d <device_id> --dart-define=API_BASE_URL=https://jonathan-sebastian52-myportofolio.pws.cs.ui.ac.id
   ```

6. **Jalankan pemeriksaan lokal**
   ```bash
   dart format --output=none --set-exit-if-changed lib test
   flutter analyze
   flutter test
   ```

7. **Unduh APK dari GitHub Actions**

   Buka run yang lulus untuk commit yang ingin diperiksa lalu unduh dan ekstrak artefak **app-release-apk**. APK CI memakai URL HTTPS PWS secara bawaan. Variabel repositori `API_BASE_URL` dapat digunakan untuk mengganti URL saat workflow berjalan. [Workflow CI](https://github.com/Kobaneru/myportofolio_mobile/actions/workflows/main.yaml)

---

## 📌 Log Perkembangan Proyek

### Minggu 11 (Tutorial 08 & Individual Assignment 7)
* Mengembangkan aplikasi `myportofolio_mobile` berbasis Flutter dan Dart sebagai antarmuka mobile portofolio pribadi, melanjutkan fondasi Tutorial 08 untuk Tugas 7.
* Memisahkan titik masuk dan konfigurasi aplikasi pada `lib/main.dart` dari halaman utama serta komponen antarmuka pada `lib/menu.dart`.
* Menggunakan `StatelessWidget` untuk `MyApp`, `MyHomePage`, `InfoCard`, dan `ItemCard`, serta mengatur tema Material 3 dengan warna dasar indigo dan warna sekunder amber.
* Menampilkan identitas pemilik (NPM, nama lengkap, dan kelas PBP) melalui tiga komponen `InfoCard` yang disusun secara horizontal.
* Menyusun halaman utama menggunakan `Scaffold`, `AppBar`, `Padding`, `Column`, dan `Row`, serta menampilkan pesan sambutan dan menu dalam `GridView.count` dengan tiga kolom.
* Mendefinisikan model `ItemHomepage` dengan atribut nama, ikon, dan warna untuk membuat tombol **Lihat Pengalaman** (biru), **Tambah Pengalaman** (hijau), dan **Logout** (merah).
* Mengimplementasikan respons sentuhan melalui `InkWell` dan `ScaffoldMessenger` untuk menampilkan SnackBar bertuliskan “Kamu telah menekan tombol [Nama Tombol]!”. Pada tahap ini, ketiga tombol memberikan umpan balik SnackBar; navigasi, penambahan data, autentikasi, dan integrasi REST API Django belum diimplementasikan.

---

### Tugas 7

1. Pada Flutter, widget tree adalah representasi logika dari semua susunan widget tampilan. Flutter menggunakan element tree untuk mengelola instans widget dan render tree untuk layout, painting, serta hit testing. Dalam tree, setiap node merepresentasikan widget yang konfigurasinya bersifat immutable. Pada StatefulWidget, state yang dapat berubah dikelola melalui objek State terpisah. Widget bisa memiliki hubungan dengan parent atau childnya, seperti Scaffold dengan AppBar. Setiap perubahan yang terjadi pada state bisa menyebabkan rebuild pada widget yang bersangkutan dan widget anak-anaknya yang diperlukan.

2. Terdapat beberapa widget yang saya gunakan dalam proyek kali ini yang terbagi menjadi widget kustom dan bawaan Flutter yaitu sebagai berikut.

   Widget Kustom:
   * MyApp (turunan StatelessWidget) berfungsi sebagai root widget aplikasi yang dijalankan pertama kali oleh fungsi runApp(), bertugas mengatur konfigurasi tema global (indigo & amber) dan menentukan halaman awal aplikasi (MyHomePage).
   * MyHomePage (turunan StatelessWidget) berfungsi sebagai widget halaman utama (home screen) yang menyusun keseluruhan tampilan antarmuka awal, mulai dari bilah judul, kartu informasi profil (NPM, Nama, Kelas), pesan sambutan, hingga kisi tombol menu portofolio.
   * InfoCard (turunan StatelessWidget) berfungsi sebagai widget kartu yang dapat digunakan kembali (reusable) untuk menampilkan pasangan informasi singkat berupa judul (title) dan isi data (content) secara vertikal di dalam kotak berbayang.
   * ItemCard (turunan StatelessWidget) berfungsi sebagai widget tombol interaktif berbentuk kartu berwarna yang merepresentasikan setiap item menu pada GridView, lengkap dengan ikon, label teks, dan respons sentuhan untuk menampilkan SnackBar.
   
      Nb: ItemHomepage merupakan model data, bukan widget.

   Widget Bawaan Flutter:
   * MaterialApp berfungsi untuk membungkus seluruh aplikasi dengan sistem desain Material Design, mengatur tema warna global (ThemeData), judul aplikasi (MyPortfolio), serta sistem navigasi dan rute awal (home).
   * Scaffold berfungsi untuk menyediakan kerangka tata letak dasar satu halaman penuh yang memisahkan area bilah atas (appBar) dan konten utama (body), serta menyediakan dukungan konteks untuk menampilkan SnackBar.
   * AppBar berfungsi untuk menampilkan bilah navigasi di bagian paling atas halaman yang memuat judul aplikasi (MyPortfolio) dengan warna latar sesuai tema utama (colorScheme.primary).
   * Padding berfungsi untuk memberikan ruang jarak (margin bagian dalam) di sekeliling child widget-nya agar konten tidak menempel langsung ke tepi layar atau elemen lain.
   * Column berfungsi untuk menyusun daftar child widget secara vertikal dari atas ke bawah (digunakan pada kerangka utama body, InfoCard, dan isi ItemCard).
   * Row berfungsi untuk menyusun daftar child widget secara horizontal dari kiri ke kanan (digunakan untuk mensejajarkan tiga InfoCard secara merata dengan MainAxisAlignment.spaceEvenly).
   * Center berfungsi untuk memposisikan child widget di dalamnya tepat di bagian tengah ruang yang tersedia secara horizontal maupun vertikal.
   * SizedBox berfungsi untuk membuat kotak kosong dengan ukuran tetap (tinggi 16.0 dan 8.0) yang difungsikan sebagai pemisah jarak (spacer) antar-widget.
   * GridView.count (GridView) berfungsi untuk menampilkan kumpulan widget (ItemCard) dalam tata letak kisi (grid) berjumlah 3 kolom (crossAxisCount: 3) dengan ukuran tinggi yang menyesuaikan isi kontennya (shrinkWrap: true).
   * Container berfungsi sebagai kotak pembungkus serbaguna yang digunakan untuk mengatur ukuran lebar proporsional (MediaQuery.of(context).size.width / 3.5) dan padding bagian dalam pada InfoCard maupun ItemCard.
   * Card berfungsi untuk menampilkan kontainer bergaya Material Design dengan sudut membulat dan efek bayangan (elevation: 2.0) pada setiap InfoCard.
   * Material berfungsi untuk menyediakan permukaan kanvas Material untuk ItemCard agar mendukung pewarnaan latar (item.color), sudut melengkung (borderRadius), serta efek visual sentuhan dari InkWell.
   * Text berfungsi untuk menampilkan seluruh string teks ke layar dengan pengaturan gaya huruf (TextStyle) dan perataan (TextAlign).
   * Icon berfungsi untuk menampilkan ikon grafis vektor bawaan Material Icons (Icons.folder, Icons.add_circle, Icons.logout) dengan ukuran dan warna putih di dalam tombol menu.
   * InkWell berfungsi untuk menjadikan area ItemCard responsif terhadap sentuhan pengguna (onTap) sekaligus memberikan animasi efek riak air (ripple effect) khas Material Design saat ditekan.
   * SnackBar berfungsi untuk menampilkan bilah notifikasi singkat di bagian bawah layar (melalui ScaffoldMessenger) sebagai umpan balik interaktif setiap kali pengguna menekan salah satu tombol menu.

3. MaterialApp adalah widget pembungkus tingkat aplikasi di Flutter yang berfungsi sebagai pusat konfigurasi untuk membangun antarmuka berbasis sistem desain Material Design. Fungsi utama dari MaterialApp ialah menyediakan tema dan gaya visual global untuk aplikasi kita, serta mengatur halaman pertama yang dibuka dalam aplikasi. MaterialApp umum dijadikan root widget karena menyediakan konfigurasi dan dukungan untuk aplikasi Material Design, seperti tema, navigasi, dan lokalisasi. Widget turunannya dapat mengakses tema melalui Theme.of(context).

4. StatelessWidget tidak menyimpan state internal yang dapat berubah, sedangkan StatefulWidget memiliki objek State terpisah untuk mengelola state yang dapat berubah selama widget digunakan. Kita sebaiknya memilih StatelessWidget ketika widget yang ingin kita tampilkan tidak perlu menyimpan state, sedangkan kita sebaiknya memilih StatefulWidget ketika widget yang ingin kita tampilkan perlu menyimpan state. StatelessWidget dapat dibangun ulang ketika konfigurasi dari parent atau inherited widget yang diaksesnya berubah. Pada StatefulWidget, state yang dapat berubah disimpan dalam objek State terpisah, kemudian pemanggilan setState() menjadwalkan rebuild. Keduanya tetap memiliki konfigurasi widget yang immutable.

5. BuildContext adalah abstraksi lokasi/posisi suatu widget dalam widget tree yang umumnya digunakan sebagai parameter ketika ingin build suatu widget. Fungsinya ialah Flutter bisa mengetahui posisinya di widget tree dan semua ancestornya yang berguna untuk prinsip InheritedWidget dalam Flutter. Dalam build(BuildContext context), context digunakan untuk mengakses informasi dari ancestor yang sesuai, misalnya Theme.of(context) untuk tema, MediaQuery.of(context) untuk informasi tampilan, dan ScaffoldMessenger.of(context) untuk menampilkan SnackBar.

6. Hot reload di Flutter adalah konsep memperbarui widget setelah adanya perubahan kode melalui mekanisme penyuntikan file kode sumber Dart ke dalam Dart Virtual Machine (VM) yang sedang berjalan, lalu framework Flutter memperbarui widget tree (rebuild) dengan tidak menjalankan ulang main() atau initState() sehingga perubahan langsung terlihat dalam milidetik tanpa menghilangkan state aplikasi, sedangkan hot restart di Flutter adalah konsep memperbarui widget setelah adanya perubahan kode melalui mekanisme penyuntikan file kode sumber Dart ke dalam Dart Virtual Machine (VM) yang sedang berjalan, lalu dilakukan restart aplikasi Flutter (menjalankan ulang fungsi main()) sehingga menghilangkan state aplikasi. Salah satu contoh kita tidak bisa hanya mengandalkan hot reload dan harus melakukan hot restart atau full restart ialah ketika kita mengubah nilai awal variabel di statefulwidget karena hot reload mempertahankan state lama sehingga ketika kita mengubah nilai, nilai terbaru tidak berubah di flutter app.

---

## 🤖 Pernyataan Penggunaan AI (AI Disclosure)

Dalam penyusunan dan peninjauan dokumentasi Tugas 7 ini, saya memanfaatkan asisten kecerdasan buatan dengan rincian sebagai berikut. Catatan ini mencakup bantuan yang tercatat dalam percakapan penyusunan README.

* **Alat yang Digunakan:** Codex
* **Strategi Prompting:**
  * Memberikan README proyek Django sebagai referensi format, lalu meminta dokumentasi untuk proyek Flutter dengan identitas pemilik, panduan setup, dan log pengembangan.
  * Memberikan PDF Tutorial 08 dan Tugas 7 agar dokumentasi disesuaikan dengan konteks tugas.
  * Meminta pembaruan log sesuai implementasi aktual dan peninjauan jawaban reflektif, dengan saran jawaban disampaikan di percakapan tanpa mengubah jawaban di README.
* **Bagian Spesifik yang Dibantu:**
  * Menyusun dan menyesuaikan deskripsi proyek, identitas pemilik, serta panduan menjalankan aplikasi Flutter di Chrome atau Android.
  * Memperbarui log Minggu 11 berdasarkan kode `lib/main.dart` dan `lib/menu.dart`.
  * Meninjau ketepatan konsep Flutter pada jawaban reflektif dan memberikan saran perbaikan di percakapan.
* **Log Obrolan / Riwayat:** [Tautan log chat atau ringkasan obrolan](https://chatgpt.com/s/cx_6afad543c9d081919a669e6dd0f69ad1)

### Analisis Kritis Keterbatasan AI & Perbaikan Manual
Dokumentasi yang dibantu AI perlu diperiksa terhadap spesifikasi tugas dan kode aktual. Panduan awal README berfokus pada Android, lalu disesuaikan setelah membaca Tutorial 08 yang mengutamakan Chrome untuk sesi lab. Log Django/HTML/CSS dan disclosure Tugas 1 yang terbawa dari referensi juga diganti agar sesuai dengan proyek Flutter minggu ini. Keberadaan nama tombol tidak membuktikan bahwa fiturnya sudah lengkap: berdasarkan kode saat ini, tombol hanya menampilkan SnackBar. Jawaban reflektif tetap dipertahankan untuk ditinjau dan diperbaiki sendiri berdasarkan saran di percakapan. Pembacaan kode untuk dokumentasi ini belum membuktikan aplikasi bebas masalah saat dijalankan atau bahwa hasil `flutter analyze` sudah bersih.

---

### Minggu 12 (Tutorial 09 & Individual Assignment 8)

* Menerapkan pola navigasi Tutorial 09 dan memisahkan halaman di `lib/screens/` dari komponen di `lib/widgets/`. Kartu **Tambah Pengalaman** dan **Tambah Pendidikan** membuka formulir dengan `Navigator.push()`. Kedua formulir juga bisa dibuka dari `LeftDrawer`, dan opsi **Home** memakai `Navigator.pushReplacement()`.
* Membuat formulir Pengalaman dan Pendidikan menggunakan `StatefulWidget`, `Form`, dan satu `GlobalKey<FormState>` per formulir. Halaman utama dan kedua formulir menggunakan warna `AppBar` dari tema aplikasi. Isi formulir dapat digulir dengan `SingleChildScrollView`.
* Menyesuaikan input dengan model portofolio Django. Form Pengalaman menyediakan pilihan kategori dan URL thumbnail opsional. Form Pendidikan menyediakan gelar atau program studi dan deskripsi opsional. Nama pengalaman, nama institusi, dan gelar atau program studi dibatasi hingga 255 karakter. URL thumbnail yang diisi diperiksa formatnya dan dibatasi hingga 200 karakter.
* Menggunakan `showDatePicker()` untuk memilih tanggal dan menampilkannya dalam format `dd/mm/yyyy`. Tanggal mulai wajib untuk kedua formulir. Tanggal selesai wajib untuk Pendidikan dan opsional untuk Pengalaman. Jika diisi, tanggal selesai harus sama dengan atau sesudah tanggal mulai.
* Menampilkan ringkasan seluruh isian dalam `AlertDialog` setelah **Save** lolos validasi. Tombol **OK** menutup dialog dan mereset formulir. Alur ini berjalan secara lokal di Flutter tanpa mengirim data ke Django.
* Menambahkan tes widget yang memeriksa tanggal selesai wajib pada Pendidikan, batas panjang teks, dan validasi URL thumbnail opsional pada Pengalaman.

---

### Tugas 8

1. Navigator.push() bertujuan untuk menambahkan suatu route ke dalam stack Navigator sehingga route tersebut berada di paling atas, sedangkan Navigator.pushReplacement() bertujuan untuk mengganti route teratas di stack Navigator saat ini dengan suatu route baru yang ingin ditambahkan, serta Navigator.pop() bertujuan untuk menghapus route teratas di stack Navigator saat ini. Metode yang digunakan untuk membuka formulir dari kartu aksi ialah Navigator.push() yang berarti menambahkan route baru ke stack Navigator, tanpa menghapus route teratas saat ini. Opsi Home di drawer membawa pengguna ke halaman utama dengan cara Navigator.pushReplacement(), yaitu dengan mengganti route teratas stack saat ini dengan route Home sehingga yang ditampilkan di layar adalah Home.

2. Susunan Scaffold, AppBar, dan Drawer membantu menjaga struktur halaman tetap konsisten melalui pendefinisian parameter atau atribut yang sama pada setiap halaman/route. Scaffold menyediakan kerangka halaman yang menempatkan AppBar, Drawer, dan isi halaman. Contohnya, penggunaan `backgroundColor: Theme.of(context).colorScheme.primary` di AppBar halaman utama, tambah pengalaman, dan tambah pendidikan menghasilkan warna AppBar yang konsisten, atau penggunaan LeftDrawer pada ketiga halaman.

3. Tata letak tersebut dipilih untuk formulir karena formulir untuk suatu model bisa memiliki field yang banyak sehingga penggunaan `SingleChildScrollView` meningkatkan fleksibilitas tampilan ketika field tidak cukup ditampilkan dalam satu layar, maka layar dapat digulir sehingga field akan dilanjutkan untuk ditampilkan di bawahnya dan pengguna tetap dapat mengaksesnya. Tanpa hal tersebut, konten bisa meluap yang menyebabkan tampilan field akan terpotong di mobile. Fungsi dari widget pengatur jarak adalah memberikan ruang di antara 2 widget agar tampilannya tidak terlalu sesak, sedangkan widget penggulir fungsinya ialah supaya layar dapat digulir untuk melihat field lanjutan di bawah ketika ruang layar terbatas. Column menyusun input secara vertikal, Padding memberi jarak di sekitar field, dan SizedBox memberi jarak antara label tanggal dan kotak input. SingleChildScrollView membuat field terakhir dan tombol Save tetap bisa dijangkau saat keyboard mengurangi ruang layar.

4. Saat tombol simpan ditekan, GlobalKey<FormState> bertujuan sebagai key yang digunakan untuk mengakses FormState oleh parent widget form supaya dapat mengenali state form saat ini, validator bertujuan sebagai metode validasi yang akan dipanggil untuk setiap field. Ketika tombol Save ditekan, _formKey.currentState!.validate() menjalankan validator setiap field dan mengembalikan true jika semuanya valid, dan validate() adalah fungsi yang dipanggil ketika kita menekan save supaya Flutter langsung otomatis memanggil semua validator field yang ada dan mengembalikan true jika semua field valid. Contoh nilai yang ditolak ketika validasi ialah nama experience yang diisi '   '. Artinya, Flutter akan menganggapnya sebagai '' karena Validator memanggil value.trim() sehingga nama yang hanya berisi spasi menghasilkan string kosong dan ditolak. Jenis input/papan ketik saja belum cukup untuk pengecekan karena bisa jadi user tidak mengisi input atau melakukan input di luar batas, misal maksimal 255 karakter sehingga diperlukan validasi lanjut agar memenuhi semua syarat yang telah ditetapkan.

---

## 🤖 Pernyataan Penggunaan AI (AI Disclosure)

Dalam pengerjaan Tugas 8, saya memanfaatkan asisten kecerdasan buatan untuk mendiskusikan formulir, meninjau implementasi terhadap rubrik, serta memperbarui dokumentasi dengan rincian berikut.

* **Alat yang Digunakan:** Codex
* **Strategi Prompting:**
  * Memberikan contoh formulir website dan meminta penjelasan tentang input tanggal, penggunaan satu `_formKey`, serta cara menampilkan dan mereset tanggal pada ringkasan.
  * Meminta perbandingan form Pendidikan dengan form Pengalaman dan menetapkan bahwa tanggal selesai wajib untuk Pendidikan serta opsional untuk Pengalaman.
  * Memberikan PDF Tugas 8 dan Tutorial 09 sebagai acuan audit. Setelah meninjau hasilnya, meminta penerapan validasi lokal dan meminta saran layout serta navigasi dijelaskan untuk ditinjau secara manual.
  * Meminta pembaruan log Minggu 12 berdasarkan implementasi aktual dan pengecekan jawaban reflektif dengan penjelasan di percakapan.
* **Bagian Spesifik yang Dibantu:**
  * Menjelaskan `FormField<DateTime>`, `showDatePicker()`, reset nilai tanggal, dan cara menampilkan isian opsional dalam ringkasan.
  * Menambahkan aturan tanggal selesai wajib pada Pendidikan, validasi batas panjang teks dan URL thumbnail, serta tes widget untuk memeriksa perilaku tersebut.
  * Meninjau kesesuaian aplikasi dengan rubrik, memperbarui log Minggu 12, dan memberi masukan atas empat jawaban reflektif.
* **Log Obrolan / Riwayat:** [Tautan log chat atau ringkasan obrolan](https://chatgpt.com/s/cx_6b04d462409c81918a8751200c0ac6e3)

### Analisis Kritis Keterbatasan AI & Perbaikan Manual

Usulan awal Codex memakai dua key tambahan untuk membaca nilai tanggal. Setelah saya menanyakan alasan penggunaan key terpisah, implementasi disesuaikan agar satu `_formKey` cukup untuk validasi formulir, dengan nilai tanggal disimpan di state halaman untuk ringkasan. Saya juga mengoreksi hasil audit yang semula menganggap opsi **Add Project** harus dipulihkan. Asisten dosen mengizinkan opsi tersebut diganti dengan **Experiences** pada proyek ini.

Saya memeriksa saran layout dan navigasi terhadap Tutorial 09, lalu memilih mempertahankan pola yang dipakai tutorial. Saya juga menyamakan warna `AppBar` kedua formulir dengan halaman utama. Untuk validasi, model Django dipakai sebagai acuan aturan. Karena ringkasan dibuat di Flutter, pemeriksaan yang saya setujui dijalankan di form Flutter. Tes widget dipakai untuk memeriksa pesan validasi dan beberapa nilai batas.

---

### Minggu 13 (Tutorial 10 & Individual Assignment 9)

* Melanjutkan integrasi Pengalaman dari Tutorial 10 dengan menambahkan Pendidikan sebagai bagian baru untuk Assignment 9. `ApiClient` mengambil daftar dari `GET /api/v1/educations/` tanpa token. Kartu **Lihat Pendidikan** dan opsi **Education** di `LeftDrawer` membuka daftar yang mendukung tarik untuk memuat ulang, indikator proses, kondisi kosong, dan tombol **Retry**. Ketuk entri untuk melihat institusi, gelar, deskripsi, kedua tanggal, UUID, dan informasi bintang.
* Membuat model `Education` dengan `@JsonSerializable` untuk memetakan JSON snake_case. UUID dan informasi bintang dibaca dari respons server dan dikecualikan dari payload tulis. Gelar dan deskripsi menggunakan string kosong saat respons memuat JSON `null`. Kedua tanggal wajib diisi dan dikirim dalam format `yyyy-MM-dd`.
* Melindungi pembukaan dan pengiriman form Pendidikan dengan `ensureLoggedIn()`. `ApiClient` memakai token dari `AuthState` untuk POST. Respons 401 menghapus sesi dan meminta login ulang sambil mempertahankan isian, sehingga pengguna bisa menekan **Save** lagi. Respons 403 memberi umpan balik tentang izin akun. Setelah simpan berhasil, konfirmasi ditampilkan dan daftar menampilkan entri terbaru.
* Menambahkan pengujian `MockClient` untuk GET publik, serialisasi payload POST, dan penolakan izin. Tes widget Pendidikan mencakup navigasi dari Home dan drawer, kondisi kosong, **Retry**, refresh, login ulang setelah 401, dan detail entri yang baru tersimpan. Tes Pengalaman tetap memeriksa alur Tutorial 10.
* Menambahkan badge CI dan menetapkan URL HTTPS PWS sebagai default untuk APK dari GitHub Actions. Build lokal untuk pengembangan menggunakan alamat emulator secara bawaan.

---

### Assignment 9

1. `@JsonSerializable(fieldRename: FieldRename.snake)` menempatkan aturan konversi di model bertipe kuat. Form cukup membuat objek `Education`, sedangkan generator memetakan `institutionName` ke `institution_name`. Jika widget mengirim map dengan kunci `institutionName`, serializer tidak menemukan field wajib `institution_name` dan menolak POST dengan 400. `@JsonKey(includeToJson: false)` mempertahankan UUID serta informasi bintang untuk pembacaan sambil mengeluarkannya dari JSON tulis. Model menerima `null` pada gelar dan deskripsi dengan nilai bawaan string kosong. Tanggal mulai dan selesai merupakan field wajib di Django, sehingga form memastikan keduanya terisi sebelum mencoba POST.

2. `initState()` membuat satu `Future` untuk setiap pembukaan list screen. `build()` dapat dipanggil ulang ketika ukuran layar, tema, atau state berubah. Membuat `Future` baru setiap kali `build()` dipanggil dapat memicu GET berulang, mengulang tampilan loading, dan membuat respons datang dalam urutan yang berbeda. Tombol **Retry**, tarikan untuk refresh, dan penyimpanan yang berhasil secara sengaja mengganti `Future`. `ApiException` mempertahankan status HTTP dan isi respons sehingga aplikasi dapat membedakan daftar kosong yang valid, 401 yang membutuhkan login ulang, dan 403 yang menunjukkan akun tidak punya izin. Jika semua kegagalan direpresentasikan dengan `null`, informasi untuk memilih respons UI tersebut hilang.

3. `SessionAuthentication` membangun identitas dari sesi Django yang dirujuk oleh cookie browser. Permintaan yang mengubah data juga membutuhkan perlindungan CSRF. Pada Flutter, login ke `/api/v1/auth/token/` menghasilkan token yang disimpan di memori. Aplikasi menyertakannya lewat header `Authorization: Token <key>` pada operasi yang memerlukan autentikasi, dan Django mencabutnya saat logout berhasil. Aplikasi tidak perlu bergantung pada cookie sesi dan token CSRF dari halaman web. Django tetap mengaktifkan `SessionAuthentication` untuk pengguna website dan browsable API yang sudah login lewat browser. Sesudah autentikasi, aturan izin backend tetap menentukan siapa yang boleh melakukan POST.

4. Job `build` memanggil reusable workflow `flutter_package.yml@v2`. Workflow memasang Flutter dan dependensi, menjalankan `build_runner` lewat input `setup`, memeriksa format dan hasil static analysis di `lib` serta `test`, lalu menjalankan tes dengan laporan coverage. `min_coverage: 0` tidak menetapkan ambang cakupan di atas nol, tetapi tes yang gagal tetap menggagalkan job. Job `build_apk` menunggu job itu lulus, memasang dependensi, menghasilkan ulang kode model, dan membangun APK release dengan `API_BASE_URL` sebelum mengunggahnya sebagai `app-release-apk`. Berkas `*.g.dart` diabaikan Git dan dikecualikan dari analisis langsung karena dapat dihasilkan kembali dari model dan versi dependensi yang dikunci. Kedua job menjalankan generator agar berkas `part` tersedia saat kode aplikasi diperiksa atau dikompilasi.

---

## 🤖 Pernyataan Penggunaan AI (AI Disclosure)

* **Alat yang Digunakan:** Codex
* **Strategi Prompting:**
  * Memberikan PDF Individual Assignment 9 dan Tutorial 10, lalu meminta implementasi yang menargetkan nilai 4 dan dapat ditinjau secara lokal.
  * Mengoreksi cakupan implementasi karena Pengalaman sudah dikerjakan di Tutorial 10 dan meminta Pendidikan sebagai bagian tambahan untuk Assignment 9.
  * Meminta Codex mengikuti pola kode yang sudah dipakai dan format README minggu sebelumnya, serta melarang staging, commit, dan push.
* **Bagian Spesifik yang Dibantu:**
  * Memeriksa rubrik terhadap implementasi Tutorial 10 dan mencocokkan model `Education` serta payload Flutter dengan serializer dan aturan perizinan Django.
  * Menambahkan daftar publik, detail, pengiriman form Pendidikan, penanganan 401, tes unit dan widget, serta draf jawaban reflektif. Menyesuaikan workflow artefak agar APK memakai URL PWS.
* **Log Obrolan / Riwayat:** [Tautan log chat atau ringkasan obrolan](https://chatgpt.com/s/cx_6b0d6280e43c8191970d4a9236a315c1)

### Analisis Kritis Keterbatasan AI & Perbaikan Manual

Codex awalnya berfokus pada Pengalaman karena bagian tersebut memenuhi checklist minimum di PDF. Setelah saya menunjukkan bahwa integrasi itu sudah ada di commit Tutorial 10, cakupan dikoreksi menjadi Pendidikan. Skema `EducationSerializer` dipakai untuk memeriksa pemetaan nama institusi, field opsional, dan metadata bintang. Aturan tanggal juga diperiksa pada model Django karena tanggal selesai wajib pada Pendidikan.

Aturan izin diperiksa di Django karena login yang sah belum cukup untuk menambah entri. Form membedakan 401 dari 403 dan meminta pengguna menekan **Save** lagi setelah login ulang agar POST tidak terkirim otomatis. Uji HTTP dengan `ApiClient` dan Django lokal pada database sementara mengonfirmasi GET publik, penyimpanan oleh superuser, 403 untuk akun tanpa izin, dan 401 setelah logout mencabut token. Tes dengan respons tiruan memeriksa payload, navigasi, dan kondisi layar yang dapat diulang. Status badge dan artefak GitHub ditentukan oleh run pada commit yang diperiksa.
