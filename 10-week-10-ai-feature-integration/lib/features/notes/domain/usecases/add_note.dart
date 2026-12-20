import '../repositories/note_repository.dart';
import '../../../../core/failures.dart';

class AddNote {
  const AddNote(this._repository);

  final NoteRepository _repository;

  Future<AddNoteResult> call({required String title, String body = ''}) async {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) {
      return (
        note: null,
        failure: const ValidationFailure('Judul catatan tidak boleh kosong'),
      );
    }

    return _repository.addNote(title: normalizedTitle, body: body.trim());
  }
}
