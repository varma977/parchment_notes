import 'package:taskee/features/note/data/model/note_hive_model.dart';
import 'package:taskee/features/note/domain/entities/note.dart';

extension NoteHiveModelToDomain on NoteHiveModel {
  Note toDomain() {
    return Note(
      id: id,
      title: title ?? '',
      note: note,
      createdAt: createdAt,
      styleIndex: styleIndex ?? 0,
      category: category ?? 'Personal',
    );
  }
}

extension NoteDomainToHiveModel on Note {
  NoteHiveModel toHiveModel() {
    return NoteHiveModel(
      id: id,
      title: title,
      note: note,
      createdAt: createdAt,
      styleIndex: styleIndex,
      category: category,
    );
  }
}
