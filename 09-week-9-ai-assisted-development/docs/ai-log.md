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
- Cari secara case-insensitive pada judul saja.
- Tampilkan pesan khusus saat tidak ada judul yang cocok.
- Tambahkan widget test untuk hasil yang cocok dan hasil kosong.
- Jangan mengubah repository, SQLite, atau menambah package.

## Verifikasi dan keputusan

| Saran | Bukti / pemeriksaan | Keputusan |
|---|---|---|
| Filter hanya berdasarkan judul | Widget test: query `BEL` menemukan `Belanja`, bukan `Kampus`; query `urgent` (hanya ada di body) menunjukkan empty state. | Diterima |
| Pencarian memakai state lokal UI | `NotesSearchDelegate` memiliki `query`; filter tinggal di presentation dan data repository tidak berubah. | Diterima |
| Hasil dapat membuka detail | Tap pada hasil menutup pencarian dengan `Note`; halaman memanggil route detail yang sudah ada. | Diterima |
| Tambahkan pencarian ke query SQLite | Tidak diperlukan untuk fitur kecil ini dan akan memperluas perubahan ke data layer. | Ditolak |
| Tambahkan package/state management baru | `SearchDelegate` sudah menyediakan state query; dependency tambahan tidak diperlukan. | Ditolak |

## Bukti mesin

Dijalankan dari `07-week-7-clean-architecture/week5_offline_notes`:

```text
flutter analyze
No issues found!

dart format --output=none --set-exit-if-changed lib test
Formatted 23 files (0 changed)

flutter test
All tests passed! (9 tests)
```

## Pemeriksaan manual

1. Buka Catatan dan pilih ikon pencarian.
2. Cari sebagian judul dengan kombinasi huruf besar/kecil.
3. Cari teks yang hanya ada pada isi catatan; hasil harus kosong.
4. Pilih hasil untuk membuka detail, atau hapus query untuk melihat semua judul.
