# LAPORAN PENGUJIAN SISTEM APLIKASI HOAXCHECK
**Sistem Deteksi Awal Hoaks Berbahasa Indonesia Berbasis Machine Learning & Cek Fakta**  
**Jurusan Teknologi Informasi — Program Studi D4 Teknik Informatika**  
**Politeknik Negeri Malang**

---

## 1. Pendahuluan dan Lingkungan Pengujian

Dokumen ini memuat dokumentasi resmi pelaksanaan pengujian perangkat lunak untuk aplikasi **HoaxCheck** (Aplikasi Mobile Flutter). Pengujian dilaksanakan menggunakan tiga metode utama:
1. **Black Box Testing** (Pengujian Fungsionalitas Berbasis Skenario Pengguna)
2. **Automated Testing** (Unit Testing, Widget Component Testing, dan Mock Integration Testing)
3. **End-to-End (E2E) Testing** (Pengujian Alur Pengguna Utuh Lintas Halaman & Fitur)

### 1.1 Lingkungan Pengujian (Test Environment)
* **Framework:** Flutter 3.29.0 / Dart SDK 3.7.0
* **Platform Target:** Android 14 (API 34), Emulator Android Pixel 6 Pro, Small Device (320x568, 360x480), Landscape (640x360), Mobile Viewport E2E (412x915)
* **Database & Auth:** Supabase Cloud (PostgreSQL 15, Supabase Auth, Supabase Storage, Realtime)
* **ML API:** Flask REST API HoaxCheckML (Model: Bernoulli Naive Bayes)
* **Eksternal API:** Google Fact Check Tools API (Claims Search Endpoint v1alpha1)
* **Automated & E2E Runner:** `flutter test` dan `flutter test integration_test/app_e2e_test.dart -d flutter-tester` (`integration_test` SDK) via GitHub Actions CI/CD & Local Runner

### 1.2 Perintah Eksekusi Pengujian (Test Commands)
Seluruh pengujian otomatis dan analisis kode statis pada proyek ini dapat dijalankan langsung melalui terminal di root direktori `hoaxcheck_app`:

```powershell
# 1. Unduh & sinkronisasi dependensi (termasuk integration_test)
flutter pub get

# 2. Analisis kode statis (linting & type checking)
flutter analyze

# 3. Menjalankan seluruh Unit, Widget, & Mock Integration Test (66 test cases)
flutter test
flutter test --reporter expanded

# 4. Menjalankan satu file uji tertentu (contoh)
flutter test test/features/splash/splash_routing_test.dart

# 5. Menjalankan End-to-End (E2E) Test secara headless (6 skenario)
flutter test integration_test/app_e2e_test.dart -d flutter-tester --reporter expanded

# 6. Menjalankan E2E Test pada Emulator Android / Perangkat Fisik
flutter devices
flutter test integration_test/app_e2e_test.dart -d <device_id>
```

---

## 2. METODE 1: BLACK BOX TESTING

Pengujian Black Box dilakukan tanpa melihat struktur kode internal, berfokus pada masukan (*input*) dan keluaran (*output*) serta kepatuhan sistem terhadap spesifikasi kebutuhan fungsional (SRS). Teknik pengujian yang diterapkan mencakup **Equivalence Partitioning** dan **Boundary Value Analysis (BVA)**.

### 2.1 Ringkasan Kasus Uji Black Box
* **Total Skenario Uji:** 27 Kasus Uji
* **Status Lulus (Valid):** 27 Kasus Uji (100%)
* **Status Gagal:** 0 Kasus Uji

---

### 2.2 Tabel Kasus Uji Fungsional

#### A. Modul Autentikasi & Akun Pengguna (TC-AUTH)

| ID Uji | Fitur / Skenario | Langkah Pengujian & Data Masukan | Hasil yang Diharapkan | Hasil Pengamatan | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-AUTH-01** | Registrasi Akun Baru (Valid) | Masukkan Nama Lengkap, Email belum terdaftar, Password $\ge$ 6 karakter, Konfirmasi Password sama | Akun berhasil dibuat di Supabase Auth, otomatis trigger profil, diarahkan ke halaman login/beranda | Akun terdaftar dan sesi tersimpan | **Valid** |
| **TC-AUTH-02** | Validasi Email Tidak Standar | Masukkan email tanpa domain/simbol `@` (misal: `userbukanemail`) | Sistem menampilkan pesan validasi "Format email tidak valid" dan tombol tidak memproses | Validasi muncul di bawah text field | **Valid** |
| **TC-AUTH-03** | Validasi Password Pendek | Masukkan password kurang dari 6 karakter (misal: `12345`) | Muncul pesan peringatan "Password minimal 6 karakter" | Tombol diblokir dengan pesan peringatan | **Valid** |
| **TC-AUTH-04** | Validasi Konfirmasi Password Beda | Password utama diisi `secret123`, konfirmasi diisi `secret456` | Muncul pesan peringatan "Konfirmasi password tidak cocok" | Form menolak submit data | **Valid** |
| **TC-AUTH-05** | Login Email & Password Benar | Masukkan email dan password yang telah terdaftar | Autentikasi berhasil, token disimpan, navigasi ke Beranda (Main Navigation) | Masuk ke antarmuka utama aplikasi | **Valid** |
| **TC-AUTH-06** | Login Password Salah | Masukkan email terdaftar dengan password keliru | Muncul notifikasi error "Email atau kata sandi salah" | Notifikasi snackbar/banner peringatan muncul | **Valid** |
| **TC-AUTH-07** | Login Google OAuth SSO | Tekan tombol "Lanjutkan dengan Google" | Membuka webview Google Sign-In, verifikasi akun, dan otomatis sinkronisasi nama serta foto Google | Pengguna berhasil masuk dengan akun Google | **Valid** |
| **TC-AUTH-08** | Logout / Keluar Akun | Tekan tombol Keluar Akun pada tab Profil | Token sesi dihapus, state pengguna dibersihkan, navigasi kembali ke Login | Berhasil logout dan kembali ke halaman login | **Valid** |

---

#### B. Modul Deteksi Hoaks & NLP (TC-DET)

| ID Uji | Fitur / Skenario | Langkah Pengujian & Data Masukan | Hasil yang Diharapkan | Hasil Pengamatan | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-DET-01** | Validasi Input Teks Kosong | Mengosongkan kolom input lalu menekan tombol "Periksa Sekarang" | Sistem menolak proses, tombol tidak aktif atau memunculkan peringatan "Masukkan teks terlebih dahulu" | Tombol tidak dapat ditekan saat input kosong | **Valid** |
| **TC-DET-02** | Deteksi Pesan Terindikasi Hoaks | Memasukkan teks provokatif dengan ajakan viral & iming-iming hadiah: *"Awas gawat! Pemerintah bagikan saldo dana gratis klik bit.ly/dana-gratis sebarkan!"* | Sistem mengembalikan status **"Terindikasi Hoaks"**, skor keyakinan tinggi ($>80\%$), serta menampilkan indikator pola kata provokatif/phishing | Status merah "Terindikasi Hoaks" (Confidence 96%), indikator pola tertera | **Valid** |
| **TC-DET-03** | Deteksi Teks Berita Valid | Memasukkan teks berita objektif: *"Kementerian Keuangan merilis laporan realisasi APBN kuartal ketiga melalui siaran pers resmi di Jakarta."* | Sistem mengembalikan status **"Informasi Valid"**, label hijau, dengan skor kepercayaan tinggi ($>85\%$) | Status hijau "Informasi Valid" (Confidence 92%), indikator struktur objektif | **Valid** |
| **TC-DET-04** | Pembatasan Karakter (Boundary Value) | Mengetik/menempel teks melebihi 2000 karakter | Counter karakter menampilkan batas (misal: 2000/2000) dan teks berlebih terpotong secara rapi | Teks dibatasi tepat 2000 karakter, counter akurat | **Valid** |
| **TC-DET-05** | Fitur Tempel Cepat (Clipboard) | Menyalin teks dari aplikasi lain, membuka tab Deteksi | Banner deteksi clipboard muncul di bagian atas, menawarkan tombol "Tempel Cepat" | Teks otomatis tersalin ke input text field saat ditekan | **Valid** |
| **TC-DET-06** | Tombol Bersihkan Kolom Input | Menekan ikon tong sampah / tombol "Bersihkan" | Kolom teks dikosongkan seketika, counter kembali ke 0/2000, state kembali netral | Form input langsung bersih | **Valid** |

---

#### C. Modul Validasi Aturan Bisnis 30 Hari (TC-RULE)

| ID Uji | Fitur / Skenario | Langkah Pengujian & Data Masukan | Hasil yang Diharapkan | Hasil Pengamatan | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-RULE-01** | Pencegahan Duplikasi Pengujian (< 30 Hari) | Memasukkan berita yang persis sama dengan yang pernah diuji 3 hari lalu dan masih ada di riwayat | Deteksi ditolak dengan pesan peringatan: *"Berita ini sudah pernah diperiksa X hari yang lalu"* serta menampilkan tombol jalan pintas ke hasil lama | Dialog peringatan 30 hari muncul, mencegah pemborosan komputasi | **Valid** |
| **TC-RULE-02** | Pengujian Ulang Setelah Item Riwayat Dihapus | Menghapus berita dari tab Riwayat, lalu memasukkan kembali teks berita yang sama ke form deteksi | Sistem mengizinkan pengujian baru karena riwayat terkait telah dihapus pengguna | Deteksi berjalan lancar tanpa peringatan duplikasi | **Valid** |
| **TC-RULE-03** | Pengujian Berita yang Sudah Lewat 30 Hari | Memasukkan berita yang tercatat pernah diuji > 30 hari lalu | Aturan batas 30 hari berakhir, sistem melakukan analisis komputasi baru | Analisis berhasil dijalankan | **Valid** |

---

#### D. Modul Cek Fakta Google & Ketahanan Jaringan (TC-FACT & TC-OFFL)

| ID Uji | Fitur / Skenario | Langkah Pengujian & Data Masukan | Hasil yang Diharapkan | Hasil Pengamatan | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-FACT-01** | Pencarian Klaim Faktual Terverifikasi | Memasukkan kata kunci klaim viral (misal: *"Kenaikan Gaji Pensiunan 2026"*) di halaman Cek Fakta | Menampilkan daftar kartu verifikasi klaim resmi dari lembaga fact-checking (Dewan Pers, Mafindo, Kompas, dll) | Menampilkan rujukan verifikasi artikel dan kesimpulan jurnalis | **Valid** |
| **TC-FACT-02** | Mekanisme Cache Pencarian (5 Menit) | Melakukan pencarian kata kunci yang sama dalam waktu kurang dari 5 menit | Hasil pencarian diambil langsung dari in-memory cache tanpa memicu request HTTP baru | Latensi pencarian 0 ms, kuota API hemat | **Valid** |
| **TC-FACT-03** | Graceful Fallback saat API Eksternal Down | Memutuskan koneksi server ML / API Google (simulasi timeout) | Aplikasi tidak crash; otomatis beralih (*graceful fallback*) ke mesin analisis heuristik berbasis aturan offline terlatih | Aplikasi tetap menampilkan hasil analisis dan notifikasi peringatan cadangan | **Valid** |

---

#### E. Modul Riwayat, Notifikasi, & Profil (TC-HIST, TC-NOTIF, TC-PROF)

| ID Uji | Fitur / Skenario | Langkah Pengujian & Data Masukan | Hasil yang Diharapkan | Hasil Pengamatan | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-HIST-01** | Pencarian & Filter Riwayat | Mengetikkan kata kunci tertentu pada kolom cari di tab Riwayat | Daftar riwayat memfilter item secara dinamis sesuai judul atau cuplikan snippet | Menampilkan daftar riwayat yang cocok secara instan | **Valid** |
| **TC-HIST-02** | Hapus Item Riwayat | Menekan tombol hapus pada salah satu kartu riwayat | Item terhapus dari tabel `user_histories` Supabase dan daftar riwayat lokal terupdate | Data terhapus dan UI diperbarui tanpa refresh manual | **Valid** |
| **TC-NOTIF-01** | Pembuatan Notifikasi Otomatis | Menyelesaikan pemeriksaan teks pada halaman Deteksi | Muncul notifikasi push di status bar Android dan tercatat di pusat notifikasi aplikasi | Notifikasi masuk dengan tag 'Verifikasi Teks' | **Valid** |
| **TC-NOTIF-02** | Tandai Notifikasi Dibaca | Membuka tab Notifikasi dan menekan notifikasi yang belum dibaca | Indikator *unread* (titik merah/tebal) berubah menjadi terbaca (*read*) | State `is_unread` di Supabase berubah menjadi false | **Valid** |
| **TC-PROF-01** | Perbarui Nama Pengguna | Mengubah nama di halaman Edit Profil lalu klik "Simpan Perubahan" | Nama berhasil diperbarui di database Supabase `profiles` dan di antarmuka aplikasi | Nama profil terupdate seketika | **Valid** |
| **TC-PROF-02** | Unggah Foto Profil (Avatar) | Memilih foto dari galeri/kamera dan menekan "Simpan Perubahan" | Foto terunggah ke bucket `avatars` Supabase dan URL baru tersimpan di profil | Avatar baru tampil pada header dan profil | **Valid** |
| **TC-PROF-03** | Pelaporan Masalah (Feedback) | Mengisi jenis kategori dan deskripsi masalah di halaman Laporkan Masalah | Data tersimpan ke tabel `problem_reports` Supabase dengan status 'Menunggu Review' | Muncul dialog konfirmasi bahwa laporan berhasil dikirim | **Valid** |

---

## 3. METODE 2: AUTOMATED TESTING (UNIT & WIDGET TESTING)

Automated Testing dijalankan secara terotomatisasi menggunakan test runner Flutter (`flutter test`). Pengujian ini mencakup unit pengujian logika bisnis murni, pengujian rendering komponen widget UI, serta verifikasi tata letak layar (*layout responsiveness / overflow tests*).

### 3.1 Ringkasan Hasil Eksekusi Automated Tests
* **Total File Pengujian:** 16 File
* **Total Test Cases:** **66 Test Cases**
* **Lulus (Passed):** **66 Tests (100%)**
* **Gagal (Failed):** **0 Tests (0%)**
* **Durasi Eksekusi Total:** **7 Detik**
* **Analisis Kode Statis (`flutter analyze`):** **No issues found! (Clean)**
* **Perintah Eksekusi:** `flutter test` dan `flutter analyze`

---

### 3.2 Matriks Inventaris 66 Automated Tests

| No | Modul / Lokasi File Uji | Jenis Uji | Deskripsi Skenario Uji | Status |
| :---: | :--- | :---: | :--- | :---: |
| 1 | `test/widget_test.dart` | Widget Test | `HoaxCheckApp displays splash page` | **PASS** |
| 2 | `test/features/auth/user_avatar_test.dart` | Unit Test | UserModel Avatar Parsing mengambil avatar dari metadata `avatar_url` | **PASS** |
| 3 | `test/features/auth/user_avatar_test.dart` | Unit Test | UserModel Avatar Parsing mengambil avatar dari `picture` (Google OAuth) | **PASS** |
| 4 | `test/features/auth/user_avatar_test.dart` | Unit Test | UserModel menghasilkan `avatarUrl` null jika register biasa tanpa foto | **PASS** |
| 5 | `test/features/auth/user_avatar_test.dart` | Widget Test | UserAvatar menampilkan default icon jika `avatarUrl` null | **PASS** |
| 6 | `test/features/auth/user_avatar_test.dart` | Widget Test | UserAvatar menampilkan default icon jika `avatarUrl` string kosong | **PASS** |
| 7 | `test/features/auth/user_avatar_test.dart` | Widget Test | UserAvatar merender `Image.network` jika URL avatar valid | **PASS** |
| 8 | `test/features/auth/user_avatar_test.dart` | Widget Test | UserAvatar merender `Image.memory` saat preview upload lokal | **PASS** |
| 9 | `test/features/auth/user_avatar_test.dart` | Widget Test | AppHeader Widget merender judul dan UserAvatar dengan rapi | **PASS** |
| 10 | `test/features/auth/user_avatar_test.dart` | Widget Test | Mengetuk UserAvatar pada AppHeader di dalam `MainNavigation` berpindah ke tab Profile | **PASS** |
| 11 | `test/features/auth/user_avatar_test.dart` | Widget Test | Mengetuk UserAvatar pada AppHeader standalone membuka `ProfilePage` | **PASS** |
| 12 | `test/features/detection/detection_duplicate_validation_test.dart` | Unit Test | Menolak deteksi jika berita sudah diuji < 30 hari yang lalu | **PASS** |
| 13 | `test/features/detection/detection_duplicate_validation_test.dart` | Unit Test | Mengizinkan deteksi jika berita sudah lewat > 30 hari | **PASS** |
| 14 | `test/features/detection/detection_duplicate_validation_test.dart` | Unit Test | Mengizinkan deteksi jika berita sudah dihapus dari riwayat | **PASS** |
| 15 | `test/features/detection/detection_duplicate_validation_test.dart` | Unit Test | Mengizinkan deteksi ulang setelah user menghapus item terkait | **PASS** |
| 16 | `test/features/detection/detection_overflow_test.dart` | Widget Test | `DetectionPage` tidak overflow pada layar mobile 360x640 | **PASS** |
| 17 | `test/features/detection/detection_overflow_test.dart` | Widget Test | `DetectionPage` tidak overflow pada layar kecil 320x568 | **PASS** |
| 18 | `test/features/detection/detection_remote_data_source_test.dart` | Integration | Integrasi respon label HOAKS dari HoaxCheckML REST API | **PASS** |
| 19 | `test/features/detection/detection_remote_data_source_test.dart` | Integration | Integrasi respon label VALID dari HoaxCheckML REST API | **PASS** |
| 20 | `test/features/detection/detection_remote_data_source_test.dart` | Resilience | Graceful fallback ke analisis cerdas offline saat endpoint ML timeout | **PASS** |
| 21 | `test/features/detection/google_fact_check_test.dart` | Unit Test | FactCheckModel parsing respon JSON Google Fact Check API | **PASS** |
| 22 | `test/features/detection/google_fact_check_test.dart` | Integration | FactCheckRemoteDataSource parsing daftar klaim HTTP 200 | **PASS** |
| 23 | `test/features/detection/google_fact_check_test.dart` | Resilience | Graceful fallback rujukan arsip saat Google API tidak terjangkau | **PASS** |
| 24 | `test/features/detection/google_fact_check_test.dart` | Unit Test | `SearchFactCheckUseCase` mengeksekusi repository secara sukses | **PASS** |
| 25 | `test/features/detection/google_fact_check_test.dart` | Widget Test | `GoogleFactCheckCard` merender kartu rujukan klaim terverifikasi | **PASS** |
| 26 | `test/features/detection/google_fact_check_test.dart` | Widget Test | `GoogleFactCheckPage` merender search bar & topik saran klaim | **PASS** |
| 27 | `test/features/history/history_deduplication_test.dart` | Unit Test | Deduplikasi membersihkan riwayat kembar dalam waktu bersamaan | **PASS** |
| 28 | `test/features/home/tips_section_test.dart` | Unit Test | `TipModel.fromJson` memparsing field data edukasi secara benar | **PASS** |
| 29 | `test/features/home/tips_section_test.dart` | Widget Test | `TipsSection` merender tips dinamis dari sumber data Supabase | **PASS** |
| 30 | `test/features/home/tips_section_test.dart` | Widget Test | `TipsSection` fallback ke default tips saat data cloud kosong | **PASS** |
| 31 | `test/features/notification/notification_detection_sync_test.dart` | Integration | `saveDetection` menyimpan notifikasi hasil deteksi & menginvalidasi cache notifikasi | **PASS** |
| 32 | `test/features/notification/notification_detection_sync_test.dart` | Unit Test | `markAsRead` & `markAllAsRead` memperbarui status baca persisten di penyimpanan lokal | **PASS** |
| 33 | `test/features/notification/notification_detection_sync_test.dart` | Widget Test | `NotificationPage` menampilkan hasil deteksi yang baru disimpan | **PASS** |
| 34 | `test/features/notification/notification_test.dart` | Unit Test | `NotificationModel` parsing JSON dan tag kategori dengan benar | **PASS** |
| 35 | `test/features/notification/notification_test.dart` | Unit Test | Parsing tag 'Verifikasi Teks' menghasilkan ikon ceklis terverifikasi | **PASS** |
| 36 | `test/features/notification/notification_test.dart` | Unit Test | Parsing tag 'Tanggapan Tim' menghasilkan ikon customer support | **PASS** |
| 37 | `test/features/notification/notification_test.dart` | Unit Test | Parsing tag 'Literasi Digital' menghasilkan ikon tips edukasi | **PASS** |
| 38 | `test/features/notification/notification_test.dart` | Unit Test | Parsing tag 'Update Sistem' menghasilkan ikon fitur sistem AI | **PASS** |
| 39 | `test/features/notification/notification_test.dart` | Widget Test | `NotificationPage` merender daftar kartu notifikasi dari repo | **PASS** |
| 40 | `test/features/notification/notification_test.dart` | Widget Test | `NotificationPage` merender empty state saat belum ada notifikasi | **PASS** |
| 41 | `test/features/notification/notification_test.dart` | Widget Test | Popup menu uji coba notifikasi HP merender opsi simulasi | **PASS** |
| 42 | `test/features/panduan/guide_detail_test.dart` | Unit Test | `GuidePrincipleModel` & `GuideContentModel` parse JSON benar | **PASS** |
| 43 | `test/features/panduan/guide_detail_test.dart` | Widget Test | `GuideDetailPage` merender prinsip & checklist literasi digital | **PASS** |
| 44 | `test/features/profile/edit_profile_test.dart` | Widget Test | `EditProfilePage` merender komponen edit profil & avatar | **PASS** |
| 45 | `test/features/profile/edit_profile_test.dart` | Widget Test | Membuka modal bottom sheet saat tombol ganti avatar ditekan | **PASS** |
| 46 | `test/features/profile/edit_profile_test.dart` | Widget Test | Memilih gambar dan menyimpannya ke storage Supabase | **PASS** |
| 47 | `test/features/profile/laporkan_masalah_test.dart` | Widget Test | `LaporkanMasalahPage` merender form pelaporan kendala/bug | **PASS** |
| 48 | `test/features/profile/laporkan_masalah_test.dart` | Widget Test | Menampilkan validasi saat form disubmit dalam keadaan kosong | **PASS** |
| 49 | `test/features/profile/tentang_hoaxcheck_test.dart` | Unit Test | `AppInfoModel.fromJson` memparsing info visi aplikasi | **PASS** |
| 50 | `test/features/profile/tentang_hoaxcheck_test.dart` | Widget Test | `TentangHoaxCheckPage` merender konten tentang & disclaimer | **PASS** |
| 51 | `test/features/splash/splash_overflow_test.dart` | Widget Test | `SplashFooter` tidak overflow pada lebar layar 360 px | **PASS** |
| 52 | `test/features/splash/splash_overflow_test.dart` | Widget Test | `SplashFooter` tidak overflow pada lebar layar sempit 320 px | **PASS** |
| 53 | `test/features/splash/splash_overflow_test.dart` | Widget Test | `SplashLoading` tidak overflow pada lebar layar 320 px | **PASS** |
| 54 | `test/features/splash/splash_overflow_test.dart` | Widget Test | `SplashPage` animasi tidak overflow pada resolusi 360x640 | **PASS** |
| 55 | `test/features/splash/splash_overflow_test.dart` | Widget Test | `SplashPage` tidak overflow pada resolusi sempit 320x568 | **PASS** |
| 56 | `test/features/splash/splash_overflow_test.dart` | Widget Test | `SplashPage` tidak overflow pada orientasi *landscape* (640x360) | **PASS** |
| 57 | `test/features/splash/splash_overflow_test.dart` | Widget Test | `SplashPage` tidak overflow pada tinggi layar terbatas (360x480) | **PASS** |
| 58 | `test/features/splash/splash_overflow_test.dart` | Widget Test | `SplashPage` tidak overflow saat font HP diperbesar (skala 1.4x) | **PASS** |
| 59 | `test/features/splash/splash_routing_test.dart` | Unit Test | `StorageService` mengembalikan `false` untuk flag onboarding & login pada install baru | **PASS** |
| 60 | `test/features/splash/splash_routing_test.dart` | Unit Test | `StorageService.markUserEnteredApp` menyimpan flag onboarding & login secara persisten | **PASS** |
| 61 | `test/features/splash/splash_routing_test.dart` | Widget Test | `SplashPage` menampilkan `OnboardingPage` saat instalasi pertama kali | **PASS** |
| 62 | `test/features/splash/splash_routing_test.dart` | Widget Test | `SplashPage` melewati onboarding dan membuka `LoginPage` bila sudah melihat onboarding | **PASS** |
| 63 | `test/features/splash/splash_routing_test.dart` | Widget Test | `SplashPage` melewati onboarding dan membuka `LoginPage` bila pernah login | **PASS** |
| 64 | `test/features/splash/splash_routing_test.dart` | Widget Test | `SplashPage` tetap melewati onboarding saat Supabase belum terinisialisasi jika user sudah pernah masuk | **PASS** |
| 65 | `test/features/splash/splash_routing_test.dart` | Widget Test | `SplashPage` membuka `MainNavigation` dan menyimpan flag saat sesi aktif tersedia | **PASS** |
| 66 | `test/features/splash/splash_routing_test.dart` | Widget Test | Mengetuk `Lewati` pada `OnboardingPage` menyimpan `has_seen_onboarding` sebelum ke `LoginPage` | **PASS** |

---

## 4. METODE 3: END-TO-END (E2E) TESTING

Pengujian *End-to-End* (E2E) dijalankan menggunakan paket resmi `integration_test` (`IntegrationTestWidgetsFlutterBinding`) pada berkas `integration_test/app_e2e_test.dart`. Berbeda dengan *unit* dan *widget test* yang menguji komponen secara terisolasi, E2E Testing menjalankan root aplikasi `HoaxCheckApp` secara utuh pada viewport mobile (`412x915`) untuk memverifikasi kesinambungan alur pengguna (*user journey*) lintas halaman, navigasi, penyimpanan preferensi lokal, proses deteksi teks, hingga sinkronisasi antar fitur.

### 4.1 Ringkasan Hasil Eksekusi E2E Testing
* **Berkas Pengujian:** `integration_test/app_e2e_test.dart` (1 File)
* **Total Skenario E2E:** **6 Skenario**
* **Lulus (Passed):** **6 Tests (100%)**
* **Gagal (Failed):** **0 Tests (0%)**
* **Durasi Eksekusi Total:** **27 Detik**
* **Perintah Eksekusi:** `flutter test integration_test/app_e2e_test.dart -d flutter-tester`

---

### 4.2 Matriks Skenario End-to-End Testing (E2E)

| ID E2E | Alur Pengguna (User Journey) | Langkah & Interaksi Sistem | Hasil yang Diharapkan & Verifikasi | Status |
| :--- | :--- | :--- | :--- | :---: |
| **E2E-01** | Alur Pengguna Baru: Splash → Onboarding → Lewati → Login & Validasi | Menjalankan `HoaxCheckApp` tanpa flag onboarding → menunggu animasi `SplashPage` → mengetuk **Lewati** → menekan **Masuk** dalam kondisi form kosong | Berpindah otomatis ke `OnboardingPage`, menyimpan flag `has_seen_onboarding`, masuk ke `LoginPage`, dan menampilkan pesan validasi *"Email tidak boleh kosong"* & *"Password tidak boleh kosong"* | **PASS** |
| **E2E-02** | Alur Navigasi Autentikasi: Returning User → Login → Register → Lupa Password | Menjalankan `HoaxCheckApp` dengan `has_seen_onboarding = true` → masuk ke `LoginPage` → mengetuk **Daftar sekarang** → kembali via **Masuk** → mengetuk **Lupa password?** | Melewati `OnboardingPage` secara langsung, membuka `RegisterPage` (*Daftar Akun*), kembali ke `LoginPage`, lalu membuka `ForgotPasswordPage` tanpa kendala navigasi | **PASS** |
| **E2E-03** | Alur Navigasi Utama Lintas Tab & Aksi Cepat Panduan | Masuk ke `MainNavigation` (`Beranda`) → mengetuk kartu Aksi Cepat **Panduan** → kembali → mengetuk tab **Deteksi** → **Riwayat** → **Profile** | `HomePage` dan `GuideDetailPage` terbuka lengkap, tombol kembali `AppBar` mengembalikan ke Beranda, dan seluruh tab navigasi (`DetectionPage`, `HistoryPage`, `ProfilePage`) berpindah mulus | **PASS** |
| **E2E-04** | Alur Deteksi Hoaks Utuh → Detail Analisis → Sinkronisasi Notifikasi | Dari `Beranda` pindah ke tab **Deteksi** → memasukkan teks hoaks provokatif dengan tautan phishing → memverifikasi counter karakter → menekan **Periksa Sekarang** → kembali dan mengetuk ikon lonceng notifikasi | `AnalysisDetailPage` terbuka menampilkan status **"Terindikasi Hoaks"**, dan `NotificationPage` otomatis merekam serta menampilkan kartu **"Hasil Analisis: Terindikasi Hoaks"** dengan tag **Verifikasi Teks** | **PASS** |
| **E2E-05** | Alur Validasi Input Kosong, Tombol Bersihkan, dan Deteksi Berita Valid | Pada tab **Deteksi** menekan **Periksa Sekarang** saat kosong → mengetik teks lalu menekan **Bersihkan** → memasukkan teks berita objektif → menekan **Periksa Sekarang** | Muncul SnackBar *"Masukkan teks berita atau pesan terlebih dahulu."*, tombol **Bersihkan** mereset counter ke `0 / 2000`, dan berita valid menghasilkan `AnalysisDetailPage` berstatus **"Informasi Valid"** (`92%`) | **PASS** |
| **E2E-06** | Alur Halaman Profile: Toggle Mode Gelap & Navigasi Sub-Halaman | Pada tab **Profile** mengetuk **Mode Gelap** dua kali → membuka **Tentang HoaxCheck** → membuka **Kebijakan Privasi** → membuka **Laporkan Masalah** & menekan **Kirim Laporan** kosong | `themeNotifier` berganti ke `ThemeMode.dark` dan kembali ke `ThemeMode.light`, ketiga sub-halaman terbuka & kembali dengan benar, serta form laporan kosong menampilkan *"Harap pilih jenis masalah terlebih dahulu"* | **PASS** |

---

## 5. Analisis dan Pembahasan Hasil Pengujian

1. **Efektivitas Validasi Bisnis (Aturan 30 Hari):**
   * Pengujian `TC-RULE-01` s/d `TC-RULE-03` dan Unit Test `test/features/detection/detection_duplicate_validation_test.dart` membuktikan bahwa aturan 30 hari berhasil mencegah kalkulasi ganda dan penumpukan beban server. Berita yang sama langsung diarahkan ke riwayat tersimpan, kecuali jika pengguna telah menghapus riwayat tersebut.
2. **Ketahanan dan Skalabilitas Responsivitas UI:**
   * Melalui Widget Test pada resolusi ekstrem (lebar 320 px, tinggi 480 px, orientasi horizontal 640x360 px, serta faktor aksesibilitas font 1.4x), seluruh antarmuka aplikasi terbukti **bebas dari bug visual `RenderFlex overflowed`**.
3. **Keandalan Integrasi & Ketahanan Terhadap Gangguan Jaringan (*Fault Tolerance*):**
   * Pengujian `TC-FACT-03` dan `detection_remote_data_source_test.dart` membuktikan aplikasi memiliki mekanisme *graceful degradation*. Jika endpoint ML atau Google API mengalami *down* atau *timeout*, aplikasi secara cerdas tetap menyajikan estimasi analisis berbasis kamus heuristik offline sehingga pengguna tidak pernah mengalami aplikasi *stuck* atau *force close*.
4. **Kontinuitas Alur Pengguna Utuh (*End-to-End Flow*):**
   * Pengujian `E2E-01` s/d `E2E-06` membuktikan seluruh perjalanan pengguna dari *cold start* aplikasi (`SplashPage` → `OnboardingPage` → `LoginPage`) hingga fitur inti (`Deteksi` → `Detail Analisis` → `Notifikasi` dan pengaturan `Profile`) berjalan sinkron, persisten, dan tanpa *exception* navigasi lintas modul.

---

## 6. Kesimpulan

Berdasarkan hasil pelaksanaan **Black Box Testing (27 Kasus Uji)**, **Automated Testing (66 Test Cases)**, dan **End-to-End Testing (6 Skenario E2E)**:
1. Seluruh fitur utama (Autentikasi, Deteksi ML, Validasi Duplikasi 30 Hari, Cek Fakta Google, Riwayat Pemeriksaan, Notifikasi, dan Profil) **dinyatakan VALID dan memenuhi seluruh spesifikasi kebutuhan perangkat lunak**.
2. Automated Test Suite mencatat tingkat kelulusan **100% (66/66 Passed)** dan End-to-End Test Suite mencatat tingkat kelulusan **100% (6/6 Passed)** — total **72 pengujian otomatis lulus tanpa kegagalan regresi maupun kendala layout visual**.
3. Aplikasi **HoaxCheck** berada dalam kondisi stabil, andal, dan siap untuk dipresentasikan serta diuji coba lebih lanjut pada tahap *User Acceptance Testing (UAT)*.

---

## 7. Lampiran: Skrip Tambahan Otomasi Black Box APK (Appium UiAutomator2)

Sebagai opsi tambahan apabila pengujian *Black Box* akan diotomatiskan langsung pada file `.apk` di emulator Android atau perangkat fisik melalui protokol WebDriver, repositori ini telah dilengkapi skrip Appium berbasis Python (`UiAutomator2`) pada folder `appium_test/`:
* **Berkas Skrip:** `appium_test/test_hoaxcheck_e2e.py` dan `appium_test/requirements.txt`
* **Target Package / Activity:** `com.example.hoaxcheck_app` / `com.example.hoaxcheck_app.MainActivity`
* **Cakupan Skrip:** `test_01_onboarding_lewati_navigates_to_login`, `test_02_login_empty_form_shows_validation`, `test_03_login_and_navigate_tabs`, dan `test_04_hoax_detection_end_to_end`.
* **Status:** **Skrip Siap Eksekusi** (telah lolos pemeriksaan sintaks Python; memerlukan Appium Server dan emulator/perangkat Android aktif untuk dijalankan).

```powershell
# 1. Instalasi dependensi Python Appium (sekali saja)
pip install -r appium_test/requirements.txt

# 2. Pastikan Appium Server & driver UiAutomator2 aktif di terminal terpisah
appium

# 3. Pastikan perangkat/emulator Android terdeteksi serta APK terpasang
adb devices
flutter build apk --debug

# 4. Jalankan suite Appium E2E (opsional isi kredensial untuk skenario login penuh)
$env:ANDROID_DEVICE_NAME="emulator-5554"
$env:HOAXCHECK_APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"
pytest appium_test/test_hoaxcheck_e2e.py -v
```
