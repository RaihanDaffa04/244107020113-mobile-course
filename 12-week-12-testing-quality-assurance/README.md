# Week 12 - Testing dan Quality Assurance

Week 12 melanjutkan fitur Catatan dari Week 11. Suite menguji perilaku penting
dan jalur kegagalan, bukan mengejar persentase coverage setinggi mungkin.

## Cakupan tes

- **Unit:** `GetNotes` untuk data sukses, hasil kosong, dan kegagalan
  repository; `AddNote` untuk judul kosong, whitespace, normalisasi, dan
  kegagalan penyimpanan. Repository dipalsukan agar hasil konsisten.
- **Widget:** tampilan kosong, kegagalan memuat, validasi judul, pembuatan
  catatan sukses, serta error saat repository gagal menyimpan.
- **Integrasi:** membuat catatan, membuka detail, lalu menghapusnya melalui UI
  dan SQLite sungguhan. Catatan tes dihapus kembali setelah skenario.

Skenario tes tidak memanggil layanan Gemini atau jaringan.

## Menjalankan pemeriksaan

Jalankan dari folder ini:

```powershell
flutter pub get
flutter test
flutter test --coverage
flutter test integration_test/app_test.dart -d emulator-5554
flutter analyze
dart format --output=none --set-exit-if-changed lib test integration_test
```

Tes unit dan widget tidak memerlukan perangkat. Tes integrasi memerlukan
emulator Android yang aktif; ganti ID perangkat sesuai output `flutter devices`.
Coverage disimpan di `coverage/lcov.info` dan digunakan untuk melihat
bagian kode yang perlu diperiksa, bukan sebagai target angka.

## Hasil pemeriksaan

- `flutter test`: lulus, 28 tes.
- `flutter test --coverage`: lulus, 441 dari 611 baris terukur (72,2% line
  coverage).
- `flutter test integration_test/app_test.dart -d emulator-5554`: lulus, 1
  skenario integrasi.
- `flutter analyze`: lulus, tidak ada isu.
- Format check: lulus.
- Build integrasi menampilkan peringatan toolchain Java/Gradle non-blocking;
  tidak menggagalkan tes.

Coverage membantu menunjukkan bagian yang belum dijalankan, tetapi tidak
membuktikan bahwa semua perilaku sudah benar.

## Refleksi

- Validasi judul kosong dan error repository adalah kasus yang mudah terlewat
  bila hanya menguji alur sukses manual.
- Fake repository membuat unit/widget tests deterministik tanpa SQLite atau
  jaringan; integrasi memakai SQLite agar alur nyata tetap diuji.
- Widget tests memeriksa tampilan dan interaksi terisolasi, sedangkan tes
  integrasi memeriksa hubungan editor, repository, daftar, dan halaman detail.
- Risiko yang belum dicakup penuh: perilaku SQLite pada variasi perangkat dan
  kegagalan platform yang jarang terjadi.
