# Script Konten Slide PPT — HoaxCheck (Mobile, Machine Learning & Web Admin)

Dokumen ini berisi naskah konten **13 slide presentasi** untuk proyek **HoaxCheck** (Aplikasi Mobile Flutter) dan **HoaxCheckML** (Machine Learning & Web Admin), disesuaikan dengan gaya desain template Canva **Purple Modern Launching Digital Product**.

---

## Panduan Gaya Desain (Canva: Purple Modern Launching Digital Product)

- **Latar Belakang:** Putih bersih (`#FFFFFF` / `#F8F9FC`) dengan aksen gradasi pastel (ungu muda, biru muda, dan pink lembut) di sudut slide.
- **Warna Utama & Aksen:** Teks judul abu-abu gelap (`#1E1B2E`), sedangkan *badge*, tombol, dan grafik memakai warna ungu (`#6C47FF` / `#7C3AED`).
- **Elemen Visual:** Pasang **mockup HP dan laptop** berisi tangkapan layar asli aplikasi HoaxCheck dan Web Admin HoaxCheckML, ditambah grafik sederhana untuk data model dan hasil pengujian.

---

## Slide 1: Cover

- **Referensi Layout:** Slide *Cover ("Digital Product Launch Blueprint")* di template Canva.
- **Konten Teks:**
  - **Badge:** `Pitch Deck — Project-Based Learning`
  - **Judul Utama:** `HoaxCheck: Aplikasi Mobile untuk Deteksi Dini Hoaks Berbahasa Indonesia`
  - **Subjudul:** `Program Studi D4 Teknik Informatika — Jurusan Teknologi Informasi`
  - **Institusi & Tahun:** `Politeknik Negeri Malang | Kelas TI-3H — Desember 2026`
- **Visual / Mockup:**
  - Kanan: Mockup Laptop (tampilan Web Admin HoaxCheckML) + Mockup HP (halaman Login/Beranda HoaxCheck).
  - Pojok atas: Logo Polinema & JTI.

---

## Slide 2: Daftar Anggota

- **Referensi Layout:** Slide *"Target Audience & Personas"* (kartu bernomor 2×2) atau kartu profil tim.
- **Konten Teks:**
  - **Badge:** `Tim Pengembang`
  - **Judul:** `Tim HoaxCheck — Kelas TI-3H`
  - **Subjudul:** `Pembagian fokus pengerjaan Aplikasi Mobile, Machine Learning, Web Admin, dan Pengujian`
  - **4 Kartu Anggota:**
    1. **Qulbi Khutsi Azzumi** — `244107020050`
    2. **Muhammad Aqil Azami** — `244107020128`
    3. **Dimas Handarhesky Irianto** — `244107020209`
    4. **Alexsa Fitria Ayu S.** — `244107020020`
- **Visual:** Foto anggota dalam bingkai lingkaran/kartu ungu muda.

---

## Slide 3: Latar Belakang

- **Referensi Layout:** Slide *"Identifying the Market Gap"* di template Canva.
- **Konten Teks:**
  - **Badge:** `Latar Belakang`
  - **Judul:** `Mengapa kita butuh alat penyaring hoaks?`
  - **Kartu Sorotan / Grafik (Kiri):**
    - Label: `Fakta di Media Digital`
    - Angka Besar: `16.672+` *(Temuan konten hoaks dalam arsip Komdigi/Kominfo)*
    - Keterangan: `Informasi palsu menyebar sangat cepat lewat media sosial dan grup chat, sering kali lebih cepat daripada klarifikasi resmi.`
  - **3 Poin Masalah (Kanan):**
    1. **Sulit Dibedakan Sekilas:** `Pesan hoaks sering memakai kalimat heboh, singkatan sehari-hari, atau tautan mencurigakan agar terlihat meyakinkan.`
    2. **Cek Manual Memakan Waktu:** `Mengecek kebenaran berita satu per satu ke situs resmi tidak praktis saat kita menerima puluhan pesan setiap hari.`
    3. **Butuh Alat Praktis di Ponsel:** `Masyarakat perlu aplikasi di HP yang bisa memberi peringatan awal dengan cepat, bahkan saat sinyal internet lemah.`
  - **Catatan Kaki:** `Sumber data: Arsip Klarifikasi Hoaks Komdigi/Kominfo & Portal Berita Resmi.`

---

## Slide 4: Solusi

- **Referensi Layout:** Slide *"The Solution: Product Introduction"* di template Canva.
- **Konten Teks:**
  - **Badge:** `Solusi`
  - **Judul:** `HoaxCheck: Mobile, Machine Learning, & Web Admin`
  - **Subjudul:** `Satu sistem terpadu untuk membantu pengguna menyaring berita sebelum ikut menyebarkannya`
  - **3 Poin Solusi:**
    - **1. Deteksi Cepat dengan AI:** `Teks berita diperiksa otomatis oleh model Machine Learning di server. Jika server tidak terjangkau (> 5 detik), aplikasi tetap berjalan memakai pengecekan offline.`
    - **2. Aplikasi Mobile & Cek Fakta (Flutter):** `Pengguna bisa menempel teks, mencocokkan klaim ke Google Fact Check, menyimpan riwayat, dan membaca panduan anti-hoaks.`
    - **3. Portal Web Admin (HoaxCheckML):** `Admin bisa memperbarui konten panduan aplikasi mobile, mengambil berita terbaru via RSS, dan melatih ulang model ML dengan 1 klik.`
- **Visual:** Mockup Tablet/HP menampilkan beranda aplikasi HoaxCheck di sisi kanan.

---

## Slide 5: Proses Machine Learning (1/2) — Data & Alur Pemrosesan

- **Referensi Layout:** Slide *"Critical Launch Timeline"* (alur bertahap dengan ikon) di template Canva.
- **Konten Teks:**
  - **Badge:** `Machine Learning (1/2)`
  - **Judul:** `Dari Data Mentah ke Model Siap Pakai`
  - **Subjudul:** `Input teks bahasa Indonesia diproses 5 tahap sebelum menghasilkan prediksi`
  - **5 Tahap Alur:**
    1. **Kumpulkan Data (86.381 Teks):** `16.672 teks hoaks (Komdigi/Kominfo & Kaggle) dan 69.709 berita asli (RSS media resmi Dewan Pers & Kaggle 2025).`
    2. **Seimbangkan Jumlah Data (33.344 Teks):** `Dibuat imbang 1:1 (16.672 Hoaks & 16.672 Valid) lalu dibagi 80% data latih (26.675) dan 20% data uji (6.669).`
    3. **Bersihkan Teks:** `Hapus label bawaan seperti [HOAKS] atau [SALAH] agar model tidak curang menghafal tag, hapus link/HTML, lalu ubah 23 kata singkatan (seperti 'wa', 'yg', 'bansos') ke bentuk baku.`
    4. **Ubah Teks Jadi Angka (TF-IDF):** `Mengambil 1.500 kata dan pasangan kata penting agar pola kalimat bisa dihitung oleh model.`
    5. **Pasang ke Server API:** `Model disimpan sebagai file .pkl dan dijalankan lewat Flask + Gunicorn (Docker), ditambah pengecekan 6 pola kalimat hoaks.`

---

## Slide 6: Proses Machine Learning (2/2) — Pemilihan Model Terbaik

- **Referensi Layout:** Slide *"Competitive Landscape Analysis"* (grafik batang perbandingan + kartu angka) di template Canva.
- **Konten Teks:**
  - **Badge:** `Machine Learning (2/2)`
  - **Judul:** `Mengapa Memilih Bernoulli Naive Bayes?`
  - **Subjudul:** `Tim menguji 9 model Machine Learning klasik serta membandingkannya dengan IndoBERT`
  - **Alasan Pemilihan (Kiri):**
    - `Lebih cocok untuk teks dengan panjang berbeda-beda (pesan chat pendek vs berita panjang), unggul +4,96% dibanding Multinomial Naive Bayes.`
    - `Hasilnya stabil antara data latih (97,47%) dan data uji (97,66%), tidak sekadar menghafal data.`
    - `Bisa menunjukkan kata pemicu di layar HP sehingga pengguna tahu alasan teks dicurigai hoaks.`
  - **Performa Model Terpilih (Kanan — Grafik):**
    - **Akurasi Data Uji:** `97,66%`
    - **Precision / Recall / F1-Score:** `97,70% / 97,66% / 97,66%`
    - **Ukuran & Kecepatan:** `Hanya 0,39 MB | Waktu latih 19,5 ms | Proses prediksi 2,72 ms (tanpa butuh GPU)`

---

## Slide 7: Fitur Aplikasi Mobile (1/2) — Cek Hoaks & Cek Fakta

- **Referensi Layout:** Slide *"Key Features & Value Proposition"* (mockup HP + 4 poin fitur) di template Canva.
- **Konten Teks:**
  - **Badge:** `Fitur Aplikasi (1/2)`
  - **Judul:** `Periksa Teks dan Cocokkan ke Sumber Resmi`
  - **Subjudul:** `Alur utama pengguna di aplikasi Android HoaxCheck`
  - **4 Fitur Utama:**
    1. **Deteksi Teks Hoaks (Maks. 2.000 Karakter):** `Menampilkan status ("Terindikasi Hoaks" atau "Informasi Valid"), tingkat keyakinan model, dan tanda-tanda kalimat yang mencurigakan.`
    2. **Tempel Cepat (Clipboard):** `Jika pengguna baru menyalin pesan dari WhatsApp atau media sosial, aplikasi langsung menawarkan tombol tempel cepat.`
    3. **Tetap Jalan Saat Offline:** `Jika server sedang sibuk atau sinyal hilang (> 5 detik), aplikasi otomatis memakai mode cadangan offline agar tidak error.`
    4. **Cek Fakta Google:** `Pengguna bisa langsung mencari apakah klaim tersebut sudah pernah diperiksa oleh media resmi seperti Mafindo, Kompas, atau Tempo.`
- **Visual:** 2 Mockup HP menampilkan layar **Deteksi Teks**, **Hasil Analisis**, dan **Cek Fakta**.

---

## Slide 8: Fitur Aplikasi Mobile (2/2) — Riwayat, Notifikasi & Profil

- **Referensi Layout:** Kartu Fitur 2 Kolom + Mockup HP di template Canva.
- **Konten Teks:**
  - **Badge:** `Fitur Aplikasi (2/2)`
  - **Judul:** `Riwayat Tersimpan, Notifikasi & Mode Gelap`
  - **Subjudul:** `Dibangun dengan Flutter 3.29 dan terhubung ke database cloud Supabase`
  - **4 Fitur Pendukung:**
    1. **Login Mudah & Profil:** `Bisa masuk memakai Email/Password atau akun Google, lengkap dengan ubah nama dan foto profil.`
    2. **Riwayat & Aturan 30 Hari:** `Semua hasil cek tersimpan aman di riwayat. Jika teks yang sama dicek lagi sebelum 30 hari, aplikasi mengingatkan agar tidak cek berulang.`
    3. **Notifikasi Real-Time:** `Memberi pemberitahuan langsung di HP setiap kali pemeriksaan selesai.`
    4. **Panduan Anti-Hoaks, Lapor Masalah & Tema:** `Berisi tips literasi digital, form laporan kendala pengguna, serta pilihan Mode Terang dan Mode Gelap.`
- **Visual:** Mockup HP menampilkan layar **Riwayat**, **Notifikasi**, atau **Mode Gelap**.

---

## Slide 9: Fitur Web Admin (HoaxCheckML)

- **Referensi Layout:** Mockup Laptop besar + 4 kartu fitur di template Canva.
- **Konten Teks:**
  - **Badge:** `Web Admin`
  - **Judul:** `Portal Web Admin HoaxCheckML`
  - **Subjudul:** `Dibangun dengan Python Flask dan Docker untuk mengatur isi aplikasi mobile sekaligus melatih model`
  - **4 Fitur Web Admin:**
    1. **Atur Konten Aplikasi Mobile:** `Admin bisa menambah atau mengubah tips literasi digital, panduan cek fakta, dan kebijakan privasi tanpa harus update aplikasi di Play Store.`
    2. **Latih Ulang Model 1 Klik:** `Tersedia simulasi pembersihan teks dan tombol latih ulang model Bernoulli Naive Bayes yang selesai dalam ~19,5 ms.`
    3. **Ambil Berita Resmi Otomatis (RSS Scraper):** `Mengumpulkan berita terbaru dari portal media tepercaya untuk memperbarui bahan latih model.`
    4. **Aman & Nyaman di HP/Laptop:** `Sudah dilengkapi perlindungan dari brute-force, CSRF, dan XSS, serta tampil rapi saat dibuka di browser HP.`
- **Visual:** Mockup Laptop menampilkan halaman **Web Admin HoaxCheckML**.

---

## Slide 10: Hasil Pengujian (1/2) — Pengujian Aplikasi Mobile & Web

- **Referensi Layout:** Slide *"Indicators of Success: KPIs"* (3 angka besar + rincian singkat) di template Canva.
- **Konten Teks:**
  - **Badge:** `Hasil Pengujian (1/2)`
  - **Judul:** `Semua Skenario Uji Lulus 100% (167/167 Kasus)`
  - **Subjudul:** `Aplikasi mobile, server API, dan web admin sudah diuji secara manual maupun otomatis`
  - **3 Ringkasan Hasil Uji:**
    - **`28 / 28` Uji Fungsional Mobile (Valid):** `Seluruh fitur mulai dari login, deteksi hoaks, aturan 30 hari, cek fakta, mode offline, hingga ganti foto profil berjalan sesuai harapan.`
    - **`53 / 53` Tes Otomatis Flutter (Lulus):** `Kode bersih tanpa error (flutter analyze), serta tampilan aman diuji pada layar HP kecil (320×568 px) hingga ukuran huruf besar 1,4×.`
    - **`86 / 86` Tes Otomatis Server & Web (Lulus):** `Mencakup tes keamanan (anti brute-force/XSS/CSRF), tes beban akses, dan 9 skenario uji browser otomatis (Playwright).`

---

## Slide 11: Hasil Pengujian (2/2) — Evaluasi Model Machine Learning

- **Referensi Layout:** Slide Grafik/KPI + ringkasan hasil uji per kelas di template Canva.
- **Konten Teks:**
  - **Badge:** `Hasil Pengujian (2/2)`
  - **Judul:** `Hasil Uji Model pada 6.669 Data Baru`
  - **Subjudul:** `Performa model jauh melampaui target minimal proyek (Akurasi ≥ 80% dan F1 ≥ 75%)`
  - **3 Angka Utama:**
    - **`97,66%`** — **Akurasi Keseluruhan** *(Lebih tinggi +17,66% dari target awal)*
    - **`99,01%`** — **Ketepatan Menangkap Hoaks** *(Dari 3.334 berita hoaks uji, hanya 33 yang lolos)*
    - **`2,72 ms`** — **Kecepatan Prediksi** *(Sangat ringan dijalankan di server tanpa GPU)*
  - **Detail Per Kelas & Catatan:**
    - **Berita Asli (3.335 data):** `Presisi 98,98% | Recall 96,31% | F1-Score 97,63%`
    - **Berita Hoaks (3.334 data):** `Presisi 96,41% | Recall 99,01% | F1-Score 97,69%`
    - **Catatan:** `Untuk kalimat pendek yang bahasanya sangat formal atau berita asli dengan judul clickbait, aplikasi membantu pengguna lewat fitur Cek Fakta Google.`

---

## Slide 12: Kesimpulan

- **Referensi Layout:** Slide 10 TiramSehat (3 poin ringkas dengan aksen ungu) di template Canva.
- **Konten Teks:**
  - **Badge:** `Kesimpulan`
  - **Judul:** `Apa yang Berhasil Dicapai Tim HoaxCheck?`
  - **Subjudul:** `Aplikasi mobile, model Machine Learning, dan Web Admin sudah saling terhubung dan siap digunakan`
  - **3 Poin Kesimpulan:**
    - **Sistem Berjalan Lancar:** `Aplikasi Flutter berhasil terhubung ke server ML, database Supabase, dan Google Fact Check, serta tetap aman dipakai saat koneksi bermasalah.`
    - **Model Akurat dan Ringan:** `Data yang bersih dan seimbang (33.344 sampel) membuat Bernoulli Naive Bayes mencapai akurasi 97,66% dengan waktu respon hanya 2,72 ms.`
    - **Teruji Menyeluruh:** `Total 167 skenario pengujian di mobile, backend, dan web lulus 100%, lengkap dengan build otomatis lewat GitHub Actions.`

---

## Slide 13: Penutup

- **Referensi Layout:** Slide *"Thank You!"* (2 mockup HP di kiri, teks penutup di kanan) di template Canva.
- **Konten Teks:**
  - **Badge:** `HoaxCheck`
  - **Judul Besar:** `Terima Kasih`
  - **Subjudul:** `Sesi Tanya Jawab & Demo Aplikasi`
  - **Info Tim:**
    - `Tim HoaxCheck — Kelas TI-3H`
    - `D4 Teknik Informatika, Politeknik Negeri Malang`
    - `Web Admin & API: hoaxcheck.me`
- **Visual:** 2 Mockup HP di sebelah kiri menampilkan halaman **Splash / Onboarding** dan **Halaman Login** HoaxCheck.

---

## Tips Pemakaian di Canva

1. Pada template **"Purple Modern Launching Digital Product"**, klik **"Terapkan semua 10 halaman"**, lalu duplikat 3 halaman hingga menjadi **13 slide** sesuai urutan di atas.
2. Ganti mockup laptop dan HP bawaan template dengan *screenshot* asli aplikasi **HoaxCheck** dan **Web Admin HoaxCheckML**.
