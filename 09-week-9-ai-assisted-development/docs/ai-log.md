# AI Log: Search Judul Catatan

## Tujuan dan privasi

Melanjutkan aplikasi catatan minggu 5–7 dengan satu fitur kecil: mencari
berdasarkan judul, menampilkan empty state, dan membuktikannya dengan satu
widget test. Tidak membuat project baru. Tidak memberikan token, API key,
password, atau secret kepada AI.

## Prompt 5-slot

```text
Peran: senior Flutter developer.
Konteks: aplikasi notes feature-first; presentation -> domain <- data,
Riverpod, SQLite + Dio. Gunakan NotesPage, Note, provider notes, dan test yang
ada. Jangan meminta atau menyalin secret.
Tugas: tambahkan pencarian judul catatan yang case-insensitive, empty state
untuk hasil yang tidak ditemukan, dan satu widget test.
Batas: jangan ubah arsitektur, repository, database, atau dependency; batasi
implementasi fitur maksimal 80 baris, di luar satu widget test, dan pertahankan
perilaku yang ada.
Output: patch minimal, test yang membuktikan matching dan empty state, serta
langkah verifikasi flutter analyze, dart format, dan flutter test.
```

## Prompt buruk vs. baik

**Buruk**

```text
Buat search notes yang keren.
```

Prompt tersebut tidak menentukan lokasi pencarian, perilaku empty state,
batas arsitektur, ataupun bukti pengujian.

**Baik**

Prompt 5-slot di atas memberi peran, konteks project yang relevan, tugas,
batasan, dan bentuk output/verifikasi.

## Output awal AI

- Tambahkan ikon pencarian di halaman Catatan yang membuka `SearchDelegate`.
- Filter judul secara case-insensitive.
- Tampilkan pesan khusus saat tidak ada judul yang cocok.
- Tambahkan widget test untuk hasil yang cocok dan hasil kosong.
- Jangan mengubah repository, SQLite, atau menambah package.

## Debug dan refactor

**Temuan:** output awal menaruh aturan `.where(...)` di `NotesSearchDelegate`
(presentation). Pencarian terlihat bekerja, tetapi aturan filter belum berada
di domain dan sulit diuji sebagai use case murni.

**Bukti:** sebelum refactor, aturan filter pencarian berada di
`notes_page.dart`; belum ada `SearchNotes`. Tes domain ditulis terlebih dahulu
dan dijalankan dalam keadaan merah:

```text
Error: .../domain/usecases/search_notes.dart: The system cannot find the file
Method not found: 'SearchNotes'.
```

Ini adalah temuan arsitektur/testability, bukan klaim bahwa pengguna mengalami
bug runtime.

**Akar masalah:** prompt awal menyebut fitur dan batas arsitektur, tetapi
implementasi pertama belum mengecek posisi aturan filter terhadap dependency
rule. Aturan bisnis ikut tertulis di widget pencarian.

**Perbaikan kecil:** ekstrak normalisasi query dan filter judul ke use case
`SearchNotes`. Use case hanya mengimpor entity `Note`; `NotesSearchDelegate`
menyimpan query UI dan meneruskan notes/query ke use case. Repository dan
database tidak berubah.

Implementasi khusus pencarian tetap kecil: use case filter murni berisi 12
baris, tanpa framework, database, atau import dari layer lain.

**Enam langkah verifikasi**

1. Baca halaman, provider, entity, repository, dan test yang terlibat.
2. Cari dependency framework dan import lintas-layer di domain:
   `rg "package:flutter|package:dio|package:sqflite|features/notes/(data|presentation)|widgets/" lib/features/notes/domain`
   tidak menghasilkan match.
3. API yang digunakan (`String.trim`, `toLowerCase`, `contains`, dan
   `SearchDelegate`) tersedia; tidak ada package/API eksternal baru.
4. Jalankan `flutter analyze`; hasil akhir nol issue.
5. Tambahkan test sukses dan hasil kosong pada use case, serta widget test.
6. Widget test mensimulasikan query kosong, match judul case-insensitive, dan
   no-match (termasuk kata yang hanya muncul di body). Sesi emulator/manual
   terpisah belum dijalankan.

## Verifikasi dan keputusan

| Saran | Bukti / pemeriksaan | Keputusan |
|---|---|---|
| Filter hanya berdasarkan judul | Test use case: `BEL` menemukan `Belanja`; `urgent` yang hanya ada di body menghasilkan list kosong. | Diterima |
| Aturan filter ada di domain | Bukti merah menunjukkan `SearchNotes` belum ada; setelah dibuat, test use case dan widget lulus. | Diterima |
| Query disimpan di `SearchDelegate` | `SearchDelegate` sudah mengelola query UI; menambah notifier lain akan menggandakan state untuk fitur ini. | Diterima dengan penyederhanaan |
| Hasil dapat membuka detail | Tap pada hasil menutup pencarian dengan `Note`; halaman memanggil route detail yang sudah ada. | Diterima |
| Tambahkan pencarian ke query SQLite | Tidak diperlukan untuk fitur kecil ini dan akan memperluas perubahan ke data layer. | Ditolak |
| Tambahkan package baru | API Flutter yang tersedia sudah cukup; dependency tambahan tidak diperlukan. | Ditolak |

## Bukti mesin

Dijalankan dari `07-week-7-clean-architecture/week5_offline_notes`:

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

## Pemeriksaan manual

Widget test menjalankan tiga keadaan query: kosong, `BEL` (match judul), dan
`urgent` (body-only, no-match). Sesi manual emulator dan screenshot belum
dilakukan. Checklist untuk sesi manual:

1. Buka Catatan dan pilih ikon pencarian.
2. Kosongkan query; semua judul harus terlihat.
3. Cari sebagian judul dengan kombinasi huruf besar/kecil.
4. Cari teks yang hanya ada pada isi catatan; empty state harus tampil.
5. Pilih hasil untuk membuka detail, atau hapus query untuk melihat semua judul.
