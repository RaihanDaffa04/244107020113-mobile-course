# Minggu 14 - Deployment dan Monitoring

## Tujuan

Menyiapkan kandidat beta terbatas aplikasi Catatan, mencatat penggunaan event
non-sensitif, mengirim laporan crash ke Firebase Crashlytics, lalu mengevaluasi
bukti sebelum memutuskan apakah rilis dapat dilanjutkan.

## Persiapan aplikasi

Aplikasi yang digunakan adalah `12-week-12-testing-quality-assurance`.
Versinya dinaikkan menjadi `1.0.2+3`. Firebase Android ditambahkan ke project
khusus Week 14 dengan `google-services.json` lokal di
`android/app/`; jangan salin file konfigurasi itu ke laporan.
File tersebut diabaikan oleh Git. Versi plugin Google Services dan Crashlytics
ditetapkan di `android/settings.gradle.kts`, lalu diterapkan di modul app;
dependensi SDK Firebase untuk Flutter dikelola melalui `pubspec.yaml`.

Saat berjalan di Android, aplikasi:

- menginisialisasi Firebase;
- mencatat event Analytics `beta_app_started` tanpa parameter atau data pribadi;
- meneruskan error Flutter dan error tak tertangani ke Crashlytics.

Release `1.0.2 (3)` sudah didistribusikan melalui Firebase App Distribution;
tester telah menerima undangan dan mengunduh build, dan automated tester
berstatus Passed. Uji manual dilaporkan aman. Rincian hasil dan bukti ada di
[`docs/release-report.md`](docs/release-report.md).

## Pemeriksaan lokal

Jalankan dari folder aplikasi:

```powershell
Set-Location '12-week-12-testing-quality-assurance'
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter build appbundle --release
```

Untuk tes integrasi UI/SQLite:

```powershell
flutter test integration_test/app_test.dart -d emulator-5554
```

Gunakan perangkat Android atau emulator untuk menjalankan aplikasi dan
memastikan inisialisasi Firebase tidak menghasilkan error. Periksa Firebase
Analytics DebugView untuk event `beta_app_started`. Untuk Crashlytics, kirim
crash uji hanya dari build debug, buka kembali aplikasi, lalu pastikan laporan
muncul di dashboard Crashlytics. Jangan menambahkan data pengguna, isi catatan,
prompt AI, token, atau informasi rahasia sebagai event maupun log.

## Distribusi beta dan keputusan rilis

Distribusi dilakukan melalui Firebase App Distribution. Pastikan tester
menerima undangan dan menginstal build, verifikasi hasil Analytics dan
Crashlytics di dashboard, lalu catat bukti serta keputusan rilis di
[`docs/release-report.md`](docs/release-report.md). Jangan menyatakan telemetry
terverifikasi sebelum event atau laporan benar-benar terlihat di dashboard.

## Laporan rilis

Catat versi/build, commit, tautan atau bukti distribusi, perangkat yang diuji,
hasil Analytics/Crashlytics, temuan, dampak, keputusan lanjut/tahan, langkah
berikutnya, serta penggunaan AI pada
[`docs/release-report.md`](docs/release-report.md).