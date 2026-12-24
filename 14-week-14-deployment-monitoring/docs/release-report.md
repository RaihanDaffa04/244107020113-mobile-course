# Laporan Kandidat Beta - Minggu 14

## Status

Kandidat beta sudah didistribusikan melalui Firebase App Distribution. Bukti
terbaru menunjukkan 1 tester diundang, menerima undangan, dan mengunduh build;
automated tester berstatus **Passed**. Pengguna juga melaporkan uji manual pada
HP berjalan aman.

## Kandidat

- Aplikasi: Catatan (folder `12-week-12-testing-quality-assurance`)
- Versi: `1.0.2`
- Build number: `3`
- AAB lokal: build berhasil, 53,1 MB, di
  `12-week-12-testing-quality-assurance/build/app/outputs/bundle/release/app-release.aab`
- Firebase App Distribution: release `1.0.2 (3)`; screenshot terbaru
  menunjukkan 1 tester invited, accepted, dan downloaded. Format artefak yang
  diunggah belum dicatat terpisah di laporan ini

## Distribusi dan pengujian

- Layanan: Firebase App Distribution
- Status undangan pada screenshot terbaru: 1 tester diundang, 1 menerima,
  1 mengunduh
- Uji manual: pengguna melaporkan pengujian pada HP berjalan aman.
- Automated Tester: **Passed** pada Medium Phone (ARM), API 30, portrait,
  English; durasi 7 menit 39 detik, 222 aksi, 20 layar, dan tidak ada test
  issues pada hasil yang ditampilkan.

### Bukti

- [Status distribusi tester terbaru](<../screenshots/Screenshot 2026-12-24 195825.png>)
- [Hasil automated test](<../screenshots/Screenshot 2026-12-24 195150.png>)
- [Screenshot dari perangkat](<../screenshots/Screenshot_2026-12-24-19-47-28-049_com.android.vending.jpg>)

Screenshot console menampilkan alamat email tester. Redaksi alamat itu sebelum
menyimpan screenshot ke GitHub atau membagikannya secara publik. Screenshot
automated test yang lebih lama masih menampilkan hitungan tester sebelum
undangan diterima; gunakan screenshot distribusi terbaru untuk status terkini.

## Temuan, dampak, dan keputusan

Automated Tester tidak menemukan test issues, uji manual dilaporkan aman, dan
tester sudah mengunduh build. Keputusan: hasil ini mendukung beta terbatas
untuk pengumpulan umpan balik; jangan menganggapnya sebagai persetujuan rilis
publik.

## Refleksi

- Sebelum memperluas beta, bukti yang dibutuhkan meliputi build/version yang
  jelas, pemeriksaan otomatis lulus, tester menerima dan memasang build, uji
  alur utama di perangkat, serta umpan balik tester. Untuk kandidat ini,
  automated test lulus, satu tester mengunduh build, dan uji manual dilaporkan
  aman; umpan balik tester masih perlu dikumpulkan.
- Distribusi dapat dilanjutkan secara terbatas karena hasil awal tidak
  menunjukkan masalah. Perluasan ditahan jika muncul crash, kehilangan data,
  masalah privasi, atau masalah alur utama; keputusan berikutnya didasarkan
  pada umpan balik dan hasil uji, bukan hanya status build.
- Data yang tidak perlu dikirim ke layanan monitoring mencakup isi/judul
  catatan, prompt AI, API key, token, kredensial, email, dan pengenal pribadi.
  Event yang dikirim sebaiknya tetap minimal dan tanpa parameter sensitif.

## Langkah berikutnya

1. Kumpulkan dan catat umpan balik tester sebelum memutuskan perluasan beta.

## Penggunaan AI

- Penggunaan: bantuan implementasi integrasi Firebase dan penyusunan laporan.
- Konteks log yang diberikan ke AI: tidak ada log produksi atau data pengguna.
- Verifikasi saran AI: pemeriksaan lokal lulus; hasil automated test dan status
  unduhan tester terlihat di Firebase App Distribution. Uji manual dilaporkan
  pengguna.
