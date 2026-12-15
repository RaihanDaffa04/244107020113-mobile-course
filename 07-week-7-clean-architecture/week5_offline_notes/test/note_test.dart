import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/failures.dart';
import 'package:week5_offline_notes/features/notes/data/repositories/note_repository_impl.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/presentation/providers/notes_providers.dart';
import 'package:week5_offline_notes/features/notes/presentation/pages/notes_page.dart';

class FakeNoteRepository extends NoteRepositoryImpl {
  FakeNoteRepository({this.items = const [], this.throwError = false})
    : super(openDb: () => throw UnimplementedError());

  final List<Note> items;
  final bool throwError;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    if (throwError) {
      return (
        notes: const <Note>[],
        failure: const LocalFailure('db locked (simulasi)'),
      );
    }
    return (notes: items, failure: null);
  }

  @override
  Future<int> countDirty() => Future.value(items.where((n) => n.dirty).length);
}

void main() {
  test('fromMap aman terhadap field yang hilang', () {
    final note = Note.fromMap({'title': 'Belanja'});
    expect(note.title, 'Belanja');
    expect(note.body, '');
    expect(note.dirty, isFalse);
  });

  test('flag dirty bertahan pada serialisasi', () {
    final note = Note(
      title: 'a',
      updatedAt: DateTime(2026, 9, 18),
      dirty: true,
    );
    final restored = Note.fromMap(note.toMap());
    expect(restored.dirty, isTrue);
  });

  test('provider sukses dengan repository palsu', () async {
    final container = ProviderContainer(
      overrides: [
        noteRepositoryProvider.overrideWithValue(
          FakeNoteRepository(
            items: [Note(title: 'Tes', updatedAt: DateTime.now())],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final notes = await container.read(notesProvider.future);
    expect(notes, isA<List<Note>>());
    expect(notes, hasLength(1));
    expect(notes.first.title, 'Tes');
  });

  testWidgets('search matches titles and shows an empty state', (tester) async {
    final repository = FakeNoteRepository(
      items: [
        Note(title: 'Belanja', body: 'kampus', updatedAt: DateTime(2026)),
        Note(title: 'Kampus', body: 'urgent', updatedAt: DateTime(2026)),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [noteRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notes-search-button')));
    await tester.pumpAndSettle();
    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Kampus'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'BEL');
    await tester.pumpAndSettle();
    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Kampus'), findsNothing);
    await tester.enterText(find.byType(TextField), 'urgent');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada catatan yang cocok.'), findsOneWidget);
  });
}
