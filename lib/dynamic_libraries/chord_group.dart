import 'package:charachanger/dynamic_libraries/chord_spec.dart';
import 'package:charachanger/hashing.dart';
import 'package:charachanger/model/classification.dart';

sealed class Library{

  final List<ChordSpec> specs;

  Library({required this.specs});
}
class BaseLibrary extends Library{

  BaseLibrary({required super.specs});
}

class DynamicLibrary extends Library {
  final ChordHash tag;
  final List<CharClassification> name;

  DynamicLibrary({required this.tag, required this.name, required super.specs});

}
