import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/failures.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/domain/repositories/note_repository.dart';
import 'package:week5_offline_notes/features/notes/domain/usecases/add_note.dart';
import 'package:week5_offline_notes/features/notes/domain/usecases/get_notes.dart';

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository({
    this.items = const [],
    this.failFetch = false,
    this.failAdd = false,
  });

  final List<Note> items;
  final bool failFetch;
  final bool failAdd;
  int addNoteCalls = 0;

  @override
  Future<FetchNotesResult> fetchNotes() async {
    if (failFetch) {
      return (
        notes: const <Note>[],
        failure: const LocalFailure('db locked (simulasi)'),
      );
    }
    return (notes: items, failure: null);
  }

  @override
  Future<AddNoteResult> addNote({
    required String title,
    String body = '',
  }) async {
    addNoteCalls++;
    if (failAdd) {
      return (
        note: null,
        failure: const LocalFailure('write failed (simulasi)'),
      );
    }
    return (
      note: Note(title: title, body: body, updatedAt: DateTime.now()),
      failure: null,
    );
  }

  @override
  Future<void> deleteNote(int id) async {}

  @override
  Future<int> countDirty() async => 0;

  @override
  Future<Note?> fetchNoteById(int id) async => null;

  @override
  Future<void> updateNote(
    int id, {
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> markAllSynced() async {}
}

void main() {
  group('GetNotes', () {
    test('mengembalikan catatan dari repository', () async {
      final repo = FakeNoteRepository(
        items: [Note(title: 'A', updatedAt: DateTime(2026, 9, 27))],
      );

      final result = await GetNotes(repo).call();

      expect(result.failure, isNull);
      expect(result.notes, hasLength(1));
      expect(result.notes.first.title, 'A');
    });

    test('mengembalikan daftar kosong jika belum ada catatan', () async {
      final result = await GetNotes(FakeNoteRepository()).call();

      expect(result.failure, isNull);
      expect(result.notes, isEmpty);
    });

    test('meneruskan kegagalan repository tanpa melempar', () async {
      final result = await GetNotes(FakeNoteRepository(failFetch: true)).call();

      expect(result.failure, isA<LocalFailure>());
      expect(result.notes, isEmpty);
    });
  });

  group('AddNote validation', () {
    test('menolak judul kosong sebelum memanggil repository', () async {
      final repo = FakeNoteRepository();

      final result = await AddNote(repo).call(title: '   ');

      expect(result.note, isNull);
      expect(result.failure, isA<ValidationFailure>());
      expect(repo.addNoteCalls, 0);
    });

    test('menolak judul yang hanya berisi tab dan newline', () async {
      final repo = FakeNoteRepository();

      final result = await AddNote(repo).call(title: '\t\n');

      expect(result.note, isNull);
      expect(result.failure, isA<ValidationFailure>());
      expect(repo.addNoteCalls, 0);
    });

    test('memangkas spasi judul dan body sebelum disimpan', () async {
      final repo = FakeNoteRepository();

      final result = await AddNote(repo)
          .call(title: '  Catatan baru  ', body: '  Isi catatan  ');

      expect(result.failure, isNull);
      expect(result.note?.title, 'Catatan baru');
      expect(result.note?.body, 'Isi catatan');
      expect(repo.addNoteCalls, 1);
    });

    test('meneruskan kegagalan repository saat menyimpan', () async {
      final result = await AddNote(FakeNoteRepository(failAdd: true))
          .call(title: 'Catatan');

      expect(result.note, isNull);
      expect(result.failure, isA<LocalFailure>());
    });
  });
}
