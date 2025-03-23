import 'package:flutter_test/flutter_test.dart';
import 'package:charachanger/model/classification.dart';
import 'package:charachanger/utils/hashing.dart';

void main() {
  group('Hashing Tests', () {
    test('serializeActions and deserializeActions', () {
      List<int> actions = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
      BigInt serialized = serializeActions(actions);
      List<int> deserialized = deserializeActions(serialized);
      expect(deserialized, equals(actions));
    });

    test('hashChord', () {
      List<int> actions = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
      int hash = hashChord(actions);
      expect(hash, isNotNull);
    });

    test('hashChordToBytes', () {
      List<int> actions = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
      List<int> bytes = hashChordToBytes(actions);
      expect(bytes.length, equals(4));
    });

    test('hashChordTo10BitValues', () {
      List<int> actions = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
      List<int> tenBitValues = hashChordTo10BitValues(actions);
      expect(tenBitValues.length, equals(3));
    });

    test('hashToList and listToHash', () {
      int hash = 123456789;
      List<int> nBitValues = hashToList(hash);
      int reconstructedHash = listToHash(nBitValues);
      expect(reconstructedHash, equals(hash));
    });

    test('ChordHash.fromChord', () {
      List<CharClassification> chord = [
        CharClassification.parse(1),
        CharClassification.parse(2),
        CharClassification.parse(3)
      ];
      ChordHash chordHash = ChordHash.fromChord(chord);
      expect(chordHash.hash, hashChord([1, 2, 3]));
    });

    test('ChordHash.fromChordStart', () {
      List<CharClassification> chord = [
        CharClassification.parse(1),
        CharClassification.parse(2),
        CharClassification.parse(0),
        CharClassification.parse(3)
      ];
      ChordHash chordHash = ChordHash.fromChordStart(chord);
      expect(chordHash.hash, listToHash( [ 1, 2, ]));
    });

    test('ChordHash.cleanChordStart', () {
      List<CharClassification> chord = [
        CharClassification.parse(1),
        CharClassification.parse(2),
        CharClassification.parse(0),
        CharClassification.parse(3)
      ];
      List<CharClassification> cleanedChord = ChordHash.cleanChordStart(chord);
      expect(cleanedChord[0].value, equals(0));
      expect(cleanedChord[1].value, equals(0));
      expect(cleanedChord[2].value, equals(0));
      expect(cleanedChord[3].value, equals(3));
    });
  });
}