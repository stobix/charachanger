import 'dart:convert';
import 'dart:io';
import 'data/backup_file.dart';
import '../model/tree_structure.dart';
import '../model/chord_spec.dart';

abstract class StorageInterface<T, U> {
  Future<U?> load(T source);
  Future<void> save(T destination, U data);
}

class BackupFileStorage implements StorageInterface<File, TreeStructure<String, ChordSpecLibrary, ChordSpec>> {
  BackupFile? _backend;

  BackupFileStorage();

  @override
  Future<TreeStructure<String, ChordSpecLibrary, ChordSpec>?> load(File source) async {
    var contents = await source.readAsString();
    _backend = BackupFile.fromStr(contents); // Initialize here
    return _backend?.chordsTree;
  }

  @override
  Future<void> save(File destination, TreeStructure<String, ChordSpecLibrary, ChordSpec> data) async {
    if (_backend == null) {
      throw StateError("Cannot save without loading a backup file first.");
    }
    _backend!.chordsTree = data;
    var jsonStr = jsonEncode(_backend!.toJson());
    await destination.writeAsString(jsonStr);
  }
}
