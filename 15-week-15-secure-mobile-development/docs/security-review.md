# Security Review - Aplikasi Catatan

## Cakupan dan batasan

Ditinjau: penyimpanan API key, alur request Gemini, penanganan exception,
penyimpanan catatan, Android manifest, dan aturan backup. Review ini berbasis
source serta build lokal; bukan penetration test. Saat pemeriksaan, `flutter
devices` hanya menemukan Windows, Chrome, dan Edge. Tidak ada uji runtime Android
atau screenshot perangkat pada sesi ini.

## Temuan

| ID | Prioritas | Temuan dan dampak | Perbaikan / status |
|---|---|---|---|
| W15-01 | Tinggi | Manifest sebelumnya tidak menonaktifkan backup, sementara SQLite memuat catatan pengguna. | Ditambahkan `android:allowBackup="false"` dan aturan pengecualian cloud/device-transfer. Build AAB berhasil; backup/restore belum diuji pada perangkat. |
| W15-02 | Sedang | Kebijakan cleartext tidak dinyatakan eksplisit, sehingga keamanan bergantung pada default platform. | Ditambahkan `android:usesCleartextTraffic="false"`. Endpoint yang ditinjau menggunakan HTTPS; build Android berhasil. |
| W15-03 | Sedang | Exception jaringan dan penyimpanan sebelumnya dapat menyertakan detail internal pada UI. | UI kini menampilkan pesan generik. Dua tes regresi memastikan detail exception tidak terlihat. |
| W15-04 | Sedang, residual | Gemini API key berada di client saat runtime; secure storage melindungi penyimpanan, bukan memori proses. | Tidak ada key bersama yang ditanam dalam source. Risiko runtime diterima hanya untuk prototipe dengan key milik pengguna; jangan gunakan key bersama untuk rilis publik. |
| W15-05 | Sedang, residual | Catatan berada di SQLite tanpa enkripsi tingkat database. | Backup dinonaktifkan dan database berada di sandbox aplikasi. Risiko akses root/perangkat kompromi tetap ada; SQLCipher dan migrasi belum diterapkan. |
| W15-06 | Sedang, residual | Prompt yang dikirim ke Gemini diproses layanan eksternal. | UI memberi peringatan privasi; event Analytics tidak membawa prompt. Pengguna tetap harus menghindari data sensitif. |

Tidak ditemukan pemanggilan `print`/`debugPrint` pada source `lib/` yang ditinjau.
Laporan Crashlytics tetap dapat memuat stack trace error; jangan menaruh prompt,
key, atau data catatan ke dalam exception maupun custom log.

## Bukti verifikasi

- `flutter analyze`: lulus, tidak ada isu.
- `flutter test`: lulus, 29 tes; termasuk tes bahwa pesan error tidak memuat
  detail storage atau koneksi.
- `flutter build appbundle --release`: lulus; AAB 53,1 MB. Build memvalidasi
  parsing manifest dan resource Android, tetapi bukan pengujian backup runtime.
- `flutter devices`: tidak menemukan perangkat Android/emulator. Uji runtime,
  backup/restore, dan screenshot perangkat tidak dilakukan.

## Dampak dan keputusan

Kontrol backup, cleartext, dan error-message mengurangi risiko lokal tanpa
menambah dependency. Risiko key client-side, SQLite tanpa enkripsi, dan
pemrosesan prompt oleh Gemini diterima hanya untuk prototipe pendidikan dengan
data uji/non-sensitif. Keputusan ini tidak menyatakan aplikasi siap menyimpan
data rahasia atau siap rilis produksi.

## Refleksi

- Dampak terbesar berasal dari bocornya isi catatan atau Gemini API key:
  catatan dapat memuat informasi pribadi, sedangkan key dapat disalahgunakan
  untuk menghabiskan kuota. Karena itu backup dimatikan dan key tidak ditanam di
  source.
- Kontrol yang belum ada adalah enkripsi database dan backend perantara untuk
  menyimpan kredensial bersama. Perbaikan berprioritas segera adalah mencegah
  backup dan membatasi kebocoran detail error; enkripsi/migrasi dan backend
  ditunda karena lingkup prototipe. Jangan gunakan data nyata yang sensitif.
- Saran AI untuk mempertimbangkan certificate pinning tidak diterapkan.
  Endpoint memakai infrastruktur Google yang sertifikatnya dapat berubah;
  pin yang usang dapat memutus koneksi. Keputusan saat ini mengandalkan HTTPS,
  validasi sertifikat platform, dan larangan cleartext.
- Risiko yang diterima adalah database SQLite tanpa enkripsi tingkat database,
  ekstraksi key dari perangkat yang sudah dikompromikan, dan pemrosesan prompt
  oleh Gemini. Penerimaan ini hanya berlaku untuk demonstrasi dengan data uji,
  bukan aplikasi produksi.
