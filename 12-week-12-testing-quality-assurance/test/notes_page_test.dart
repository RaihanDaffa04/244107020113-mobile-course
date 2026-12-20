import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/failures.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/domain/repositories/note_repository.dart';
import 'package:week5_offline_notes/features/notes/presentation/pages/notes_page.dart';
import 'package:week5_offline_notes/features/notes/presentation/providers/notes_providers.dart';

class _MemoryNoteRepository implements NoteRepository {
  _MemoryNoteRepository({
    List<Note> notes = const [],
    this.failFetch = false,
    this.failAdd = false,
  }) : _notes = List.of(notes);

  final List<Note> _notes;
  final bool failFetch;
  final bool failAdd;
  var _nextId = 1;
  var addCalls = 0;

  @override
  Future<FetchNotesResult> fetchNotes() async {
    if (failFetch) {
      return (
        notes: const <Note>[],
        failure: const LocalFailure('database unavailable'),
      );
    }
    return (notes: List<Note>.unmodifiable(_notes), failure: null);
  }

  @override
  Future<AddNoteResult> addNote({
    required String title,
    String body = '',
  }) async {
    addCalls++;
    if (failAdd) {
      return (note: null, failure: const LocalFailure('write failed'));
    }

    final note = Note(
      id: _nextId++,
      title: title,
      body: body,
      updatedAt: DateTime(2026),
      dirty: true,
    );
    _notes.insert(0, note);
    return (note: note, failure: null);
  }

  @override
  Future<void> deleteNote(int id) async {
    _notes.removeWhere((note) => note.id == id);
  }

  @override
  Future<int> countDirty() async => _notes.where((note) => note.dirty).length;

  @override
  Future<Note?> fetchNoteById(int id) async {
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  @override
  Future<void> updateNote(
    int id, {
    required String title,
    required String body,
  }) async {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    _notes[index] = Note(
      id: id,
      title: title,
      body: body,
      updatedAt: DateTime(2026),
      dirty: true,
    );
  }

  @override
  Future<void> markAllSynced() async {
    for (var index = 0; index < _notes.length; index++) {
      final note = _notes[index];
      _notes[index] = Note(
        id: note.id,
        title: note.title,
        body: note.body,
        updatedAt: note.updatedAt,
      );
    }
  }
}

Future<void> _pumpNotesPage(
  WidgetTester tester,
  _MemoryNoteRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [noteRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: NotesPage()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('NotesPage', () {
    testWidgets('shows an empty state when there are no notes', (tester) async {
      await _pumpNotesPage(tester, _MemoryNoteRepository());

      expect(find.text('Belum ada catatan.'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('shows an error when notes cannot be loaded', (tester) async {
      await _pumpNotesPage(tester, _MemoryNoteRepository(failFetch: true));

      expect(find.textContaining('Gagal memuat catatan'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    });

    testWidgets('shows a validation message for an empty title', (
      tester,
    ) async {
      final repository = _MemoryNoteRepository();
      await _pumpNotesPage(tester, repository);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Judul wajib diisi'), findsOneWidget);
      expect(repository.addCalls, 0);
    });

    testWidgets('adds a valid note and displays it in the list', (
      tester,
    ) async {
      final repository = _MemoryNoteRepository();
      await _pumpNotesPage(tester, repository);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        'Catatan dari widget test',
      );
      await tester.enterText(
        find.byKey(const ValueKey('note-body-field')),
        'Isi catatan',
      );
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Catatan dari widget test'), findsOneWidget);
      expect(repository.addCalls, 1);
    });

    testWidgets('shows an error when the repository cannot save', (
      tester,
    ) async {
      final repository = _MemoryNoteRepository(failAdd: true);
      await _pumpNotesPage(tester, repository);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        'Catatan gagal',
      );
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Gagal menyimpan catatan'), findsOneWidget);
      expect(repository.addCalls, 1);
    });
  });
}
