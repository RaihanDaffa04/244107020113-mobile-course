# Week 9 - AI-Assisted Development

## Tujuan

Melanjutkan aplikasi catatan offline minggu 5–7 dengan satu fitur kecil, memakai
AI sebagai asisten yang hasilnya tetap diverifikasi dan diputuskan oleh penulis.

## Fitur: pencarian judul catatan

- Ikon pencarian membuka pencarian pada halaman Catatan.
- Pencarian tidak membedakan huruf besar/kecil dan hanya memeriksa judul.
- Aturan filter berada di use case domain `SearchNotes`; UI hanya mengelola
  query dan hasil navigasi.
- Pesan hasil kosong berbeda dari keadaan belum ada catatan.
- Memilih hasil membuka detail catatan.
- Repository, database, dan dependency tidak diubah.

## Stack dan menjalankan

- Flutter/Dart, Riverpod, GoRouter, Sqflite, dan Dio.
- Feature-first Clean Architecture: `presentation -> domain <- data`.

Jalankan dari folder aplikasi:

```powershell
cd 07-week-7-clean-architecture/week5_offline_notes
flutter pub get
flutter run
```

Prompt, output AI, keputusan review, dan alasan teknis:
[`docs/ai-log.md`](docs/ai-log.md) dan
[`docs/ai-search-code-review.md`](docs/ai-search-code-review.md).

Widget test menguji query kosong, `BEL`, dan `urgent`. Screenshot sesi manual
emulator belum tersedia dan masih perlu ditambahkan ke `screenshots/`.

## Bukti

Dari `07-week-7-clean-architecture/week5_offline_notes`:

```text
flutter analyze
No issues found!

dart format --output=none --set-exit-if-changed lib test
Formatted 25 files (0 changed)

flutter test test/search_filter_test.dart
All tests passed! (3 tests)

flutter test
All tests passed! (12 tests)
```

## Refleksi

- **Temuan AI yang keliru:** implementasi awal menaruh filter di
  `NotesSearchDelegate`. Tes domain merah membuktikan `SearchNotes` belum ada;
  aturan filter kemudian dipindah ke use case domain dan diuji terpisah.
- **Prompt paling membantu:** prompt 5-slot di `docs/ai-log.md`, karena
  menyebut konteks arsitektur, perilaku yang diminta, batas perubahan, dan
  bukti verifikasi.
- **Refactor:** normalisasi query dan filter judul dipindah dari presentation
  ke use case Dart murni; query UI tetap dikelola `SearchDelegate`.
- **Keputusan paling sulit:** menolak saran mencari di body. Walaupun lebih
  luas, itu bertentangan dengan spesifikasi judul-saja dan test penerimaan.

## Referensi

- [Flutter: Code analysis](https://docs.flutter.dev/tools/analysis)
- [Dart: Linter rules](https://dart.dev/tools/linter-rules)
- [Riverpod: Getting started](https://riverpod.dev/docs/introduction/getting_started)
- [GitHub Copilot: Best practices](https://docs.github.com/en/copilot/using-github-copilot/best-practices-for-using-github-copilot)
- [Dart Language Tour](https://dart.dev/language)