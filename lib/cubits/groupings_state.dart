part of 'groupings_cubit.dart';

sealed class GroupingsState extends Equatable {
  get props => [layout, grouping];
  final Layout layout;
  final Classification Function(ChordSpec c, Layout layout) grouping;

  GroupingsState({required this.layout, required this.grouping});

  GroupingsState withLayout(Layout layout);

  GroupingsState withGrouping(Grouping grouping);

}

class NoGrouping extends GroupingsState {
  NoGrouping({required super.layout, required super.grouping});

  @override
  GroupingsState withLayout(Layout layout) => NoGrouping(layout: layout, grouping: grouping);

  @override
  GroupingsState withGrouping(Grouping grouping) => NoGrouping(layout: layout, grouping: grouping);

}

class HasGrouping extends GroupingsState {
  get props => [layout,grouping,file];

  final BackupFile file;
  late final List<ChordTab> chordTabs;

  HasGrouping({required super.grouping, required this.file, required super.layout}){
    var chordGroups = file.chordList?.groupListsBy((c) => grouping(c,layout)).entries.sortedBy((e) => e.key).toList();
    file.chordList?.map((c) => byChords(c, layout));
    chordTabs = chordGroups?.fold((acc: <ChordTab>[],curr: null as ChordTab?),(acct,b) {
      var (:acc, :curr) = acct;
      return switch(curr){
        (spec: var prevSpec, tab: var prevTab) when prevTab.length > 10 || b.value.length > 10 =>
        (
        acc:[...acc,(tab: prevTab, spec: prevSpec)],
        curr: (tab: [b.key],spec: b.value)
        ),
        (spec: var prevSpec, tab: var prevTab)  =>
        (
        acc:acc,
        curr: (tab: [...prevTab,b.key],spec: [...prevSpec,...b.value])
        ),
        null =>
        (
        acc: acc,
        curr: (tab: [b.key], spec: b.value)
        ),
      };
    }).acc ?? [];
  }

  @override
  GroupingsState withLayout(Layout layout) => HasGrouping(layout: layout, grouping: grouping, file: file);

  @override
  GroupingsState withGrouping(Grouping grouping) => HasGrouping(layout: layout, grouping: grouping, file: file);

}
