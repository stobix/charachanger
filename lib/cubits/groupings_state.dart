part of 'groupings_cubit.dart';

sealed class GroupingsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class NoChords extends GroupingsState {
  NoChords();

  HasGrouping toEmptyGrouping() => 
  HasGrouping(
    chordTabs: [], 
    currentLibrary: BaseLibrary(specs: []), 
    libraryNames: []
  );
}

class HasGrouping extends GroupingsState {
  @override
  List<Object?> get props => [currentLibrary, chordTabs, libraryNames];

  final List<ChordTab> chordTabs;

  final Library currentLibrary;

  final List<ChordSpecLibrary> libraryNames;

  HasGrouping({required this.chordTabs, required this.currentLibrary, required this.libraryNames}) {
    print("current: ${currentLibrary}");
  }


  HasGrouping copy({
    final List<ChordTab>? chordTabs,
    final Library? currentLibrary,
    final List<ChordSpecLibrary>? libraryNames,
  }) =>
      HasGrouping(
          currentLibrary: currentLibrary ?? this.currentLibrary,
          libraryNames: libraryNames ?? this.libraryNames,
          chordTabs: chordTabs ?? this.chordTabs,
  );
}
