# Minggu 13 - Otomatisasi CI/CD

## Alur CI/CD

Workflow GitHub Actions di [`.github/workflows/ci.yml`](../.github/workflows/ci.yml)
menjalankan pemeriksaan pada aplikasi Flutter di `12-week-12-testing-quality-assurance`.
Workflow berjalan saat ada pull request menuju `main` atau perubahan di-push
ke `main`, jika perubahan mencakup aplikasi tersebut atau file workflow.

Job menggunakan Flutter 3.47.2 dan Java 17, lalu:

1. mengambil dependensi sesuai lockfile yang tersimpan di repositori;
2. memeriksa format Dart, menjalankan `flutter analyze`, serta tes unit dan widget;
3. membangun APK dan Android App Bundle untuk release;
4. mengunggah kedua file sebagai artifact GitHub Actions yang disimpan selama 14 hari.

Tes integrasi memerlukan emulator Android, sehingga dijalankan secara lokal:

```powershell
Set-Location '12-week-12-testing-quality-assurance'
flutter test integration_test/app_test.dart -d emulator-5554
```

## Versi dan keamanan

Versi aplikasi dinaikkan dari `1.0.0+1` menjadi `1.0.1+2`: versi patch
`1.0.1` dan nomor build Android `2`. Untuk release berikutnya, perbarui
`pubspec.yaml` dan pastikan nomor build terus bertambah.

Workflow hanya memiliki izin baca pada repositori dan tidak menggunakan API
key atau secret lainnya. APK/AAB yang dihasilkan saat ini menggunakan
konfigurasi penandatanganan debug proyek. Keduanya adalah **artifact CI untuk
pemeriksaan/pengujian, bukan release produksi**. Sebelum didistribusikan,
atur penandatanganan release dengan keystore yang disimpan di GitHub Actions
Secrets. Jangan pernah menyimpan keystore, kata sandi, atau API key di repositori.

## Menjalankan dan memeriksa CI

Push perubahan ke `main` atau buat pull request menuju `main` yang mengubah
aplikasi Minggu 12 atau file workflow. Di GitHub, buka **Actions**, pilih
**Flutter CI**, lalu periksa hasilnya:

- pastikan pemeriksaan format, analyze, tes, dan kedua proses build berhasil;
- jika job gagal, buka langkah pertama yang gagal dan periksa log-nya;
- unduh `android-release-<commit-sha>` untuk memeriksa artifact APK/AAB;
- catat commit SHA dan hasil workflow untuk laporan tugas.

## Hasil pemeriksaan lokal

- `flutter analyze`: berhasil.
- `flutter test`: berhasil (28 tes).
- `flutter test --coverage`: berhasil (cakupan baris 72,2%).
- `flutter test integration_test/app_test.dart -d emulator-5554`: berhasil.
- `dart format --output=none --set-exit-if-changed lib test integration_test`:
  berhasil.
- `flutter build apk --release`: berhasil secara lokal (52,5 MB).
- `flutter build appbundle --release`: menghasilkan exit code 1 saat proses
  stripping simbol native. File AAB berukuran 51,2 MB tetap terbentuk, tetapi
  build ini dicatat gagal sampai berhasil divalidasi di runner CI.
  `flutter doctor -v` melaporkan bahwa path Android SDK di Windows mengandung
  spasi.
- Workflow GitHub Actions dan unggahan artifact: menunggu perubahan di-push.

Kegagalan AAB terjadi di lingkungan Windows lokal; `flutter doctor -v`
melaporkan path Android SDK mengandung spasi. Workflow menggunakan runner
Ubuntu, tetapi hasil build AAB dan unggahan artifact tetap perlu dikonfirmasi
di GitHub Actions setelah perubahan di-push.
