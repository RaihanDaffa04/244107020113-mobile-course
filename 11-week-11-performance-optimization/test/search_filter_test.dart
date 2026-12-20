import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/domain/usecases/search_notes.dart';

void main() {
  const searchNotes = SearchNotes();
  final notes = [
    Note(title: 'Belanja', body: 'kampus', updatedAt: DateTime(2026)),
    Note(title: 'Kampus', body: 'urgent', updatedAt: DateTime(2026)),
  ];

  test('matches title case-insensitively and ignores surrounding spaces', () {
    final result = searchNotes(notes, ' BEL ');

    expect(result, hasLength(1));
    expect(result.single.title, 'Belanja');
  });

  test('returns all notes in their original order for a blank query', () {
    expect(searchNotes(notes, '  '), orderedEquals(notes));
  });

  test('returns empty when query only matches a note body', () {
    expect(searchNotes(notes, 'urgent'), isEmpty);
  });
}
