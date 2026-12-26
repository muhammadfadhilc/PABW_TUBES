# RoadWatch • Kelompok 5
Versi demonstrasi menggunakan SQLite lokal. Web dan emulator membaca data dari satu API. Folder vendor, node_modules dan Android dihasilkan saat instalasi.

## Contoh penjelasan saat demo
1. Fadhil (M1) mendaftarkan warga di web. PengaduanPage.jsx mengirim isian melalui src/api/client.js ke routes/api.php. AuthController menyimpan hash sandi. Login menghasilkan token Sanctum selama 12 jam. AuthContext menyimpan status masuk. ProtectedRoute mengatur navigasi web. Hak akses tetap diperiksa di server karena permintaan dapat berasal dari Flutter. PenggunaController membatasi pembuatan akun internal untuk Super Admin.
2. Warga mengirim foto, koordinat dan keterangan. POST /api/reports membuat pengaduan. PengaduanController memakai model Pengaduan. Relasi pelapor menghubungkan owner ke rw_users.id. DELETE hanya tersedia untuk laporan milik sendiri yang masih Diajukan.
3. Rania (M2) masuk di peramban lain sebagai administrator. Tunjukkan verifikasi, prioritas, pencatatan penerusan dan penugasan. PATCH /api/reports/{id} membawa action dan version. Jika dua admin mengubah versi yang sama, server menolak perubahan kedua dengan 409. Transaksi menyatukan perubahan laporan dan riwayat.
4. Rousyan (M3) masuk sebagai petugas di Flutter. Buka pages/pengaduan_page.dart. Navigator.push membuka formulir. Navigator.pop mengembalikan hasil. setState memperbarui tampilan setelah data dimuat ulang. services/pengaduan_api.dart menggunakan HTTP dan JSON. models/pengaduan.dart menyaring laporan. Tunjukkan progres dan cek kembali riwayat dari akun warga setelah memuat ulang. Kepala desa hanya membaca.

## Kaitan dengan praktikum
PABW Blog Post Modul 11 memakai controller, model, Sanctum dan rute per metode. React menggunakan useState, useEffect, AuthContext dan Navbar. Flutter Pekan 11 memisahkan halaman dan model. Pembatasan lima peran, bukti foto, versi laporan dan dukungan unik ditambahkan untuk kebutuhan RoadWatch. Login dan formulir React masih berada dalam PengaduanPage. Penugasan menggunakan worker dan riwayat, tanpa tabel penugasan terpisah.


## Menjelaskan tampilan saat presentasi

- Mengapa jumlah laporan bisa berbeda antar pengguna? Laravel memilih data sesuai peran. Di React, daftar dihitung ulang saat tab berubah. Flutter menggunakan daftar dari API dan menyaring berdasarkan kepemilikan. Laporan aktif mencakup semua tahap kecuali Selesai dan Ditolak. Pencarian hanya mengubah daftar hasil, bukan total pada ringkasan.
- Dari mana persentase berasal? Petugas memasukkan angka kemajuan dan bukti. React memakai elemen progress dengan maksimum 100. LinearProgressIndicator di Flutter menerima nilai 0 sampai 1, jadi 65 persen dibagi 100 menjadi 0,65.
- Kenapa tampilan web dan HP mirip? Palet warna dan ilustrasi sama. Web memakai CSS dan gambar SVG, Android memakai Image.asset dari pubspec.yaml. Ilustrasi adalah dekorasi, bukan titik GPS.
- Apa yang terjadi saat membuka laporan? ExpansionTile membuka rincian, sedangkan tombol aksi membuka Editor melalui Navigator.push. Setelah simpan berhasil, Navigator.pop mengembalikan true agar daftar dimuat ulang.
- Bagaimana aplikasi membaca lokasi? Koordinat disimpan pada laporan. Tombol peta membuka satu lokasi di OpenStreetMap. Flutter memasukkan koordinat manual. Browser bisa meminta lokasi jika diizinkan.
- Apa fungsi Sanctum? Token mengenali akun yang mengirim permintaan. Controller tetap memeriksa apakah akun tersebut boleh melakukan tindakan. Token disimpan di rw_tokens. Tabel rw_sessions berasal dari rancangan awal dan tidak lagi dipakai untuk autentikasi.
- Apakah data lama Supabase otomatis tampil? Tidak. Model memakai tabel rw_ yang terpisah. Data lama perlu dipetakan ke pemilik yang benar sebelum dipindahkan.

## Dasar pemilihan teknik

Contoh PABW praktikum React memakai halaman, Navbar dan React Router. Blog Post Modul 11 memakai controller dan Sanctum. DPPB pekan 11 menjadi contoh pemisahan models dan pages serta sumber folder Android. Warna, ilustrasi, ringkasan, validasi alur peran, dukungan unik dan versi laporan adalah adaptasi untuk RoadWatch. Tidak semua detail tersebut tercantum dalam contoh praktikum. Belum ada bukti uji terpadu dengan akun dan perangkat asli.
