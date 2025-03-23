import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/repos/groupings_repo.dart';
import 'package:charachanger/model/chord_spec.dart';
import 'package:charachanger/ui/char_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// ignore: unused_import
import 'package:collection/collection.dart';

import '../cubits/layout_cubit.dart';
import '../model/layout.dart';

class ChordLibrariesBar extends StatelessWidget {
  final bool shouldCopy;
  const ChordLibrariesBar({
    super.key,
    required this.shouldCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Flexible(
      flex: 1,
      child: BlocBuilder<GroupingsCubit, GroupingsState>(
          builder: (context, state) => switch (state) {
                NoChords() => Container(),
                HasGrouping(:var libraryNames) => Wrap(
                  
                    children: [
                      ...libraryNames.map(
                        (group) => DragTarget<List<ChordSpec>>(
                          onWillAcceptWithDetails: (details) => details.data.every((chord) => switch (chord) { 
                            ChordSpecLibraryAndMember(:var libraryTag, :var ownTag) => libraryTag != group.ownTag && ownTag != group.ownTag, 
                            ChordSpecLibraryMember(:var libraryTag) => libraryTag != group.ownTag, 
                            ChordSpecLibrary(: var ownTag) => ownTag != group.ownTag, 
                            ChordSpecBase() => true 
                            }),
                          onAcceptWithDetails: (details) {
                            context.read<GroupingsRepo>().setLibraryFor(details.data, group);
                          },
                          builder: (context, candidate, rejected) => ActionChip.elevated(
                            label: 
                            
                            BlocBuilder<LayoutCubit, Layout>(
                              builder: (context, layout) =>
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                              for (var c in group.chord)
                                CharButton(
                                  layout: layout,
                                  c: c,
                                  charToKey: (char) => context.read<GroupingsRepo>().selectLibrary(group),
                                  keyToChar: (key) => context.read<GroupingsRepo>().selectLibrary(group),
                                ),
                            ]),
                            ),
                            onPressed: () => context.read<GroupingsRepo>().selectLibrary(group),
                          ),
                        ),
                      ),
                      DragTarget<List<ChordSpec>>(
                        onWillAcceptWithDetails: (details) => details.data.every((chord) => switch (chord) {
                              ChordSpecLibraryAndMember() => true,
                              ChordSpecLibraryMember() => true,
                              ChordSpecLibrary() => true,
                              ChordSpecBase() => true
                            }),
                        onAcceptWithDetails: (details) {
                          context.read<GroupingsRepo>().setLibraryFor(details.data, null);
                        },
                        builder: (context, candidate, rejected) => ActionChip.elevated(
                          label: Text("None"),
                          onPressed: () => context.read<GroupingsRepo>().selectLibrary(null),
                        ),
                      )
                    ],
                  )
              }),
    );
  }
}
