# Lembar

Aplikasi pencatat keuangan pribadi, dibuat dengan Flutter sebagai proyek portofolio. Semua data adalah data contoh; tidak ada server, akun, atau koneksi internet.

![Cuplikan aplikasi: tumpukan dompet, catat transaksi, grafik, dan target](docs/preview.webp)

[Unduh videonya (MP4, 4 MB, tanpa suara)](docs/preview.mp4?raw=true)

| Beranda dan dompet | Catat dan transaksi |
| --- | --- |
| ![Beranda, tumpukan dompet, dan pindah dana](docs/beranda.webp) | ![Daftar transaksi, catat transaksi, dan detailnya](docs/catat.webp) |
| **Analitik** | **Anggaran dan target** |
| ![Bagian per kategori, laju pengeluaran, dan kalender belanja](docs/analitik.webp) | ![Anggaran, detail target, dan daftar target](docs/target.webp) |

![Analitik, beranda, dan anggaran dalam mode gelap](docs/gelap.webp)

## Isi aplikasi

- Pembuka, perkenalan tiga halaman, dan kunci PIN (versi demo menerima 6 angka apa saja).
- **Beranda**: total saldo, tumpukan empat dompet yang bisa ditukar, batas belanja aman per hari, pengeluaran tujuh hari.
- **Transaksi**: pencarian, saringan, detail, dan ubah transaksi.
- **Catat**: pengeluaran atau pemasukan, dengan pilihan dompet, kategori, dan tanggal.
- **Analitik**: laju pengeluaran dibanding bulan lalu, bagian per kategori, masuk dan keluar enam bulan, kalender belanja.
- **Rencana**: anggaran per kategori dan target tabungan.
- Tagihan, dompet dan pindah dana, notifikasi, profil, mode gelap.

Setiap angka dihitung dari satu buku catatan contoh, jadi transaksi baru langsung mengubah saldo, anggaran, dan grafik. Data kembali ke awal saat aplikasi ditutup.

## Menjalankan

Butuh Flutter 3.50 atau lebih baru.

```sh
flutter pub get
flutter run
```

APK untuk dipasang di HP Android (7.0 ke atas):

```sh
tool/build_apk.sh C:/lembar-apk
```

Skrip itu membangun dari folder berjalur pendek karena beberapa alat Android di Windows gagal pada jalur lebih dari 260 karakter. Hasilnya `dist/lembar.apk`, ditandatangani dengan kunci debug: cukup untuk dipasang sendiri, bukan untuk Play Store.

## Susunan kode

| Folder | Isi |
| --- | --- |
| `lib/data` | Model, data contoh, dan `LembarStore` yang menghitung semua angka |
| `lib/screens` | Satu berkas per layar |
| `lib/charts` | Grafik, digambar sendiri dengan `CustomPainter` |
| `lib/guilloche` | Pola garis pengaman uang kertas pada dompet dan target |
| `lib/icons` | Keluarga ikon dan logo buatan sendiri |
| `lib/widgets`, `lib/theme`, `lib/core` | Komponen bersama, warna dan huruf, format angka dan gerak |

Tidak ada paket pihak ketiga untuk grafik, ikon, atau pengelolaan state. Animasi mengikuti pengaturan "kurangi gerakan" di perangkat.

## Tes

```sh
flutter test
```

Mencakup kecocokan angka, alur pemakaian, gambar acuan tiap layar (terang dan gelap), serta tampilan di HP kecil, HP besar, dan teks besar. Gambar acuan dibuat di Windows; di sistem lain perbedaan kecil pada tepi huruf bisa muncul, perbarui dengan `flutter test --update-goldens`.

## Video cuplikan

```sh
tool/preview/render.sh C:/lembar-preview
```

Butuh `ffmpeg`. Skrip menjalankan aplikasi sungguhan di `flutter test`, merekamnya per frame, lalu menggabungkan enam adegan menjadi video dan gambar di `docs`.

## Lisensi huruf

Archivo dan Plus Jakarta Sans, keduanya SIL Open Font License. Teks lisensinya ada di `assets/fonts`.
