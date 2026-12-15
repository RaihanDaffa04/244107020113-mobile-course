# AI Challenge: Review Fitur Pencarian

## Prompt

```text
Review kode fitur search Flutter ini sebagai senior developer.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, SQLite + Dio. Fokus pada kebenaran, arsitektur, dan test; abaikan
style. Berikan 3 temuan dengan level blocker/saran, alasan teknis, dan bukti
file atau test. Jangan mengusulkan perubahan di luar fitur pencarian.
```

## Output review AI

1. **Saran — aturan filter sebaiknya tidak berada di SearchDelegate.**
   Filter adalah aturan domain dan perlu dapat diuji tanpa widget.
2. **Saran — tambahkan unit test untuk query kosong.** Perilaku ini penting
   karena query kosong seharusnya mempertahankan semua catatan dan urutannya.
3. **Saran — pencarian sebaiknya mencocokkan body juga.** Ini dapat menemukan
   catatan berdasarkan kata kunci yang tidak ada pada judul.

## Verifikasi dan keputusan

| Temuan | Bukti | Keputusan |
|---|---|---|
| Aturan filter berada di presentation | Sebelum refactor, pencarian dijalankan di `NotesSearchDelegate`; test domain merah karena `SearchNotes` belum tersedia. Saat ini `rg` menunjukkan delegate memanggil `SearchNotes`, dan use case hanya mengimpor entity `Note`. | **Diterima dan diperbaiki.** Aturan trim, lowercase, dan pencocokan judul dipindahkan ke domain use case. |
| Query kosong belum diuji langsung pada use case | Sebelum tes query kosong ditambahkan, `search_notes_test.dart` hanya menguji matching dan no-match. Widget test memeriksa tampilan awal, tetapi belum menguji kontrak use case serta urutan hasil secara langsung. | **Diterima dan diperbaiki.** Ditambahkan unit test yang memastikan query whitespace mengembalikan semua catatan dalam urutan asal; file test kemudian dinamai `search_filter_test.dart`. |
| Pencarian harus mencakup body | Spesifikasi fitur menetapkan pencarian judul saja; widget test memasukkan `urgent` hanya di body dan mengharapkan empty state. | **Ditolak.** Mencocokkan body akan mengubah cakupan fitur dan membuat hasil tidak sesuai spesifikasi serta test penerimaan. |

## Keputusan per file

| File | Keputusan |
|---|---|
| `lib/features/notes/domain/usecases/search_notes.dart` | Terima + refactor: simpan aturan filter murni di domain dan hanya bergantung pada entity `Note`. |
| `lib/features/notes/presentation/pages/notes_page.dart` | Terima + refactor: UI mempertahankan query dan navigasi; delegate meneruskan notes/query ke use case, tanpa aturan filter inline. |
| `lib/features/notes/presentation/providers/notes_providers.dart` | Terima: sediakan use case melalui provider yang sudah digunakan presentation. |
| `test/search_filter_test.dart` | Terima + test: tambahkan tes query kosong dan urutan hasil; tes matching dan no-match tetap dipertahankan. |
| `test/note_test.dart` | Terima: pertahankan widget test untuk query awal, matching judul, dan body-only no-match. |
| `README.md` | Terima: tautkan laporan review yang tersimpan di `docs/`. |
| `docs/ai-search-code-review.md` | Tulis manual: catat prompt, output, bukti, alasan keputusan, dan keputusan per file. |

## Bukti mesin

Dijalankan dari `07-week-7-clean-architecture/week5_offline_notes`:

```text
rg -n "SearchNotes|where" lib/features/notes/domain/usecases/search_notes.dart lib/features/notes/presentation/pages/notes_page.dart
lib/features/notes/domain/usecases/search_notes.dart:3:class SearchNotes {
lib/features/notes/domain/usecases/search_notes.dart:4:  const SearchNotes();
lib/features/notes/domain/usecases/search_notes.dart:9:        .where((note) => note.title.toLowerCase().contains(normalizedQuery))
lib/features/notes/presentation/pages/notes_page.dart:172:  final SearchNotes searchNotes;

flutter analyze
No issues found!

dart format --output=none --set-exit-if-changed lib test
Formatted 25 files (0 changed)

flutter test
All tests passed! (12 tests)
```

`flutter test test/search_filter_test.dart` juga lulus dengan 3 test. Widget
test menguji query kosong, `BEL`, dan `urgent` secara otomatis. Sesi manual
pada emulator dan screenshot belum dilakukan.
