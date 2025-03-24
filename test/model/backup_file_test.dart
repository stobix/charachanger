import 'package:flutter_test/flutter_test.dart';
import 'dart:convert';
import 'package:charachanger/storage/data/backup_file.dart';

void main() {
  group('BackupFile Tests', () {
    test('FullBackupFile save and restore', () {
      // Create a FullBackupFile instance
      var fullBackup = FullBackupFile.fromJson({
        "history": [
          [
            {
              "type": "chords",
              "chords": [
                [
                  [1, 2, 3],
                  [4, 5, 6]
                ]
              ]
            },
            {
              "type": "layout",
              "layout": {"key": "value"},
              "device": {"name": "device1"}
            },
            {
              "type": "settings",
              "settings": {"theme": "dark"}
            }
          ]
        ]
      });

      // Convert to JSON string
      var jsonString = jsonEncode(fullBackup.toJson());

      // Restore from JSON string
      var restoredBackup = BackupFile.fromStr(jsonString);

      // Verify the restored object matches the original
      expect(restoredBackup is FullBackupFile, true);
      expect((restoredBackup as FullBackupFile).chords.jsonProps, fullBackup.chords.jsonProps);
      expect(restoredBackup.layout.jsonProps, fullBackup.layout.jsonProps);
      expect(restoredBackup.settings.jsonProps, fullBackup.settings.jsonProps);
    });

    test('ChordsBackupFile save and restore', () {
      // Create a ChordsBackupFile instance
      var chordsBackup = ChordsBackupFile.fromJson({
        "type": "chords",
        "chords": [
          [
            [1, 2, 3],
            [4, 5, 6]
          ]
        ]
      });

      // Convert to JSON string
      var jsonString = jsonEncode(chordsBackup.toJson());

      // Restore from JSON string
      var restoredBackup = BackupFile.fromStr(jsonString);

      // Verify the restored object matches the original
      expect(restoredBackup is ChordsBackupFile, true);
      expect((restoredBackup as ChordsBackupFile).jsonProps, chordsBackup.jsonProps);
    });

  });
}
