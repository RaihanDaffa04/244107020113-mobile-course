# AI Review vs. Keputusan Akhir

## Konteks

Review dilakukan pada perubahan `feat/notes-validation` terhadap `develop`
untuk validasi judul catatan, test, dan workflow CI.

## Prompt

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

## Output awal AI

1. **Blocker — halaman catatan melewati validasi domain.** `NotesPage` memanggil
   repository langsung, sehingga aturan use case `AddNote` dapat dilewati.
   Usulan:
   ```dart
   final result = await ref.read(addNoteProvider).call(title: draft.title);
   if (result.failure != null) throw result.failure!;
   ```
2. **Saran — CI belum memeriksa format Dart.** Workflow hanya menjalankan
   `flutter analyze` dan `flutter test`. Usulan:
   ```yaml
   - run: dart format --output=none --set-exit-if-changed <file Dart yang diubah>
   ```
3. **Saran — jalur error provider kurang teruji.** Unit test domain memeriksa
   kegagalan `GetNotes`, tetapi belum ada test stabil yang membuktikan error
   dari `notesProvider` sampai ke UI. Usulan awal:
   ```dart
   final subscription = container.listen(notesProvider, (_, _) {});
   await expectLater(container.read(notesProvider.future), throwsA(isA<LocalFailure>()));
   ```
4. **Saran — pindahkan `ValidationFailure` keluar dari `core`.** AI
   mengkhawatirkan dependency domain ke core. Usulan:
   ```dart
   // Definisikan ValidationFailure di folder domain feature notes.
   ```
5. **Saran — validasi judul di dialog saja sudah cukup.** AI mengusulkan
   menghapus pemeriksaan dari use case. Usulan:
   ```dart
   // Hapus validasi title di AddNote; pertahankan validator dialog.
   ```

## Verifikasi dan keputusan

| Temuan | Bukti | Keputusan akhir |
|---|---|---|
| `NotesPage` melewati `AddNote` | Pencarian pemanggilan `addNote` dan pembacaan [notes_page.dart](../07-week-7-clean-architecture/week5_offline_notes/lib/features/notes/presentation/pages/notes_page.dart) menunjukkan UI memanggil repository secara langsung. | **Diterima dan diperbaiki.** UI sekarang menggunakan `addNoteProvider`; use case menolak judul kosong dan test memastikan repository tidak dipanggil pada input invalid. |
| CI tidak menjalankan formatter | Workflow awal hanya memiliki langkah analyze dan test. Pemeriksaan formatter menyeluruh awalnya menemukan 18 file; setelah file yang disentuh diformat, masih ada 16 file lain yang perlu diformat. | **Diterima dan diperbaiki secara terarah.** CI memeriksa format file Dart yang disentuh, tanpa memformat ulang 16 file lain di luar perubahan. |
| Error `notesProvider` belum tercakup secara integration test | [note_test.dart](../07-week-7-clean-architecture/week5_offline_notes/test/note_test.dart) memiliki test provider sukses; [get_notes_test.dart](../07-week-7-clean-architecture/week5_offline_notes/test/get_notes_test.dart) menguji failure use case. Percobaan test provider-error berakhir timeout saat provider disposed, bukan assertion yang stabil. | **Valid, ditunda.** Tidak mengklaim jalur provider-error sudah teruji; perlu pola test Riverpod yang stabil sebelum menambahkannya. |
| `ValidationFailure` dari `core` melanggar dependency rule | [note_repository.dart](../07-week-7-clean-architecture/week5_offline_notes/lib/features/notes/domain/repositories/note_repository.dart) juga memakai `Failure` dari `core` sebagai kontrak domain yang sudah ada. | **Ditolak.** Memindahkan hanya failure validasi akan memecah kontrak failure yang sudah dipakai. |
| Validasi domain duplikat karena dialog juga memvalidasi judul | [note_editor_dialog.dart](../07-week-7-clean-architecture/week5_offline_notes/lib/widgets/note_editor_dialog.dart) memvalidasi input UI, tetapi validasi UI saja dapat dilewati oleh pemanggil lain—seperti jalur repository langsung yang ditemukan. | **Ditolak.** Validasi dialog menjaga UX; use case tetap menjadi penjaga aturan bisnis. |

## Bukti pemeriksaan

Dijalankan dari `07-week-7-clean-architecture/week5_offline_notes` setelah
perbaikan:

```text
dart format --output=none --set-exit-if-changed lib/core/failures.dart lib/features/notes/domain/usecases/add_note.dart lib/features/notes/presentation/pages/notes_page.dart lib/features/notes/presentation/providers/notes_providers.dart test/get_notes_test.dart test/note_test.dart
Formatted 6 files (0 changed)

flutter analyze
No issues found!

flutter test
All tests passed! (8 tests)
```

Pemeriksaan format menyeluruh pertama pada `lib` dan `test` melaporkan 18 file.
Dua file yang disentuh dalam perubahan ini kemudian diformat; pemeriksaan ulang
masih melaporkan 16 file lain yang tidak diubah. Gate CI dibatasi pada file Dart
yang disentuh.

## Keputusan akhir

Perbaikan jalur `NotesPage` ke `AddNote` dan pemeriksaan format CI diterapkan.
`flutter analyze`, format file terkait, dan seluruh 8 test lulus. Jalur
provider-error masih dicatat sebagai celah test yang belum terselesaikan.
