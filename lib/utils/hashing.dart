import 'dart:typed_data';

import 'package:charachanger/model/classification.dart';
import 'package:equatable/equatable.dart';

BigInt serializeActions(List<int> actions) {
  BigInt native = BigInt.zero;
  for (int i = 1; i <= actions.length; i++) {
    native |= (BigInt.from(actions[actions.length - i] & 0x3ff) << ((12 - i) * 10));
  }
  return native;
}

List<int> deserializeActions(BigInt native) {
  List<int> actions = [];
  for (int i = 0; i < 12; i++) {
    int action = (native & BigInt.from(0x3ff)).toInt();
    actions.add(action);
    native >>= 10;
  }
  return actions;
}

int hashChord(List<int> actions) {
  final chord = Uint8List(16);
  final view = ByteData.sublistView(chord);
  final serialized = serializeActions(actions);
  view.setUint64(0, serialized.toUnsigned(64).toInt(), Endian.little);
  view.setUint64(8, (serialized >> 64).toUnsigned(64).toInt(), Endian.little);
  int hash = 2166136261;
  for (int i = 0; i < 16; i++) {
    hash = (hash ^ view.getUint8(i)) * 16777619;
  }
  return hash & 0x3fffffff;
}

List<int> hashChordToBytes(List<int> actions) {
  int hash = hashChord(actions);
  return [
    (hash >> 24) & 0x2FF,
    (hash >> 16) & 0xFF,
    (hash >> 10) & 0x3FF,
    hash & 0x3FF
  ];
}

List<int> hashChordTo10BitValues(List<int> actions, ) {
  int hash = hashChord(actions);
  List<int> tenBitValues = [];
  for (int i = 0; i < 30; i += 10) {
    tenBitValues.add((hash >> i) & 0x3ff);
  }
  return tenBitValues;
}

List<int> hashToList(int hash, [int n=10]) {
  List<int> nBitValues = [];
  int mask = (1 << n) - 1;
  for (int i = 0; i < 32; i += n) {
    nBitValues.add((hash >> i) & mask);
  }
  return nBitValues;
}

int listToHash(List<int> nBitValues, [int n=10]) {
  int hash = 0;
  for (int i = 0; i < nBitValues.length; i++) {
    hash |= (nBitValues[i] & ((1 << n) - 1)) << (i * n);
  }
  return hash;
}

class ChordHash with EquatableMixin  implements Comparable<ChordHash> {
  late final int hash;

  get props => [hash];

  List<int> get asList => hashToList(hash);

  ChordHash.fromChord(List<CharClassification> chord){
    var values = [ for(var CharClassification(:value) in chord) value ?? 0 ];
    hash = hashChord(values);
  }

  ChordHash.fromChordStart(List<CharClassification> chord){
    var values = [ for(var CharClassification(:value) in chord) value ?? 0 ];
    var firstValues = [...values.takeWhile((e)=> e!=0)];
    hash = listToHash(firstValues);
  }

  static List<CharClassification> prepend(ChordHash? hash, List<CharClassification> chord) {
    var cleanedChord = cleanChordStart(chord);
    for (var (i, c) in (hash?.asList ?? []).indexed) cleanedChord[i] = CharClassification.parse(c);
    return cleanedChord;
  }

  static List<CharClassification> cleanChordStart(List<CharClassification> chord){
    var reachedMidpoint = false;
    var acc = <CharClassification>[];
    for(CharClassification e in chord){
      if(e.value == 0) reachedMidpoint = true;
      if(reachedMidpoint) acc.add(e);
      else acc.add(CharClassification.parse(0));
    }
    return acc;
  }

  @override
  int compareTo(ChordHash other) {
    return hash.compareTo(other.hash);
  }}

