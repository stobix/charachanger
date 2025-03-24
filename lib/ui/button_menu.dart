import 'dart:io';

import 'package:charachanger/cubits/group_by_cubit.dart';
import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/cubits/layout_cubit.dart';
import 'package:charachanger/model/ordering.dart';
import 'package:charachanger/repos/group_by_repository.dart';
import 'package:charachanger/repos/groupings_repo.dart';
import 'package:charachanger/model/library.dart';
import 'package:charachanger/repos/layout_repository.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/groupings.dart';
import '../model/layout.dart';
import 'char_button.dart';

class ButtonMenu extends StatelessWidget {

  const ButtonMenu({
    super.key,
  });


  @override
  Widget build(BuildContext context) {

    return BlocBuilder<GroupingsCubit,GroupingsState>(
      builder: (context, state) => Row(
        children: [
          ...switch(state){
            NoChords() => [],
            HasGrouping g => [
              if(g.currentLibrary case DynamicLibrary(:var name) )
                Row(
                    children: [
                      for(var c in name)
                      BlocBuilder<LayoutCubit, Layout>(builder: (context, layout) =>
                        CharButton(layout: layout, c: c,
                          charToKey: (char){ },
                          keyToChar: (key){ },
                        ),
                      ),
                    ]),
                ...conversionButtons(context)
            ],
          }
          ,
            IconButton(
              icon: const Icon(Icons.upload),
              onPressed: () async {
                var f = await FilePicker.platform.pickFiles();
                if(f != null){
                  var file = File(f.files.single.path!);
                  context.read<LibrariesRepo>().loadFile(file);
                }
              },
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: BlocBuilder<GroupByCubit, GroupByOrdering>(
                builder: (context, ordering) => DropdownButton(
                  icon: Icon(Icons.sort),
                  value: ordering,
                  items: [
                    for (var g in groupings.entries)
                      DropdownMenuItem(
                        value: g.value,
                        enabled: true,
                        child: Text(g.key),
                      )
                  ],
                  onChanged: (g) {
                    if (g != null)
                      context.read<GroupByRepository>().selectOrdering(g);
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: BlocBuilder<LayoutCubit, Layout>(
                builder: (context, layout) => DropdownButton(
                  value: layout,
                  icon: Icon(Icons.keyboard),
                  items: [
                    for (var layout in layouts)
                      DropdownMenuItem(
                        value: layout,
                        enabled: true,
                        child: Text(layout.name),
                      )
                  ],
                  onChanged: (l) {
                    if (l != null) context.read<LayoutRepository>().updateLayout(l);
                  },
                ),
              ),
            ),
            IconButton(
              tooltip: "save",
              icon: const Icon(Icons.save),
              onPressed: () async {
                var path = await FilePicker.platform.saveFile();
                print("savepath: $path");
                if(path != null){
                  context.read<LibrariesRepo>().saveFile(File(path));
                }
              },
            ),
          ]
      ),
    );
  }



  List<Widget> conversionButtons(BuildContext context) => [
        BlocBuilder<LayoutCubit, Layout>(
          builder: (context, layout) => TextButton(child: const Text("chords to keycodes"), onPressed: () => context.read<LibrariesRepo>().convertAllChordsToKeycodes(layout)),
        ),
        BlocBuilder<LayoutCubit, Layout>(
          builder: (context, layout) => TextButton(child: const Text("chords to characters"), onPressed: () => context.read<LibrariesRepo>().convertAllChordsToCharacters(layout)),
        ),
        BlocBuilder<LayoutCubit, Layout>(
          builder: (context, layout) => TextButton(child: const Text("output to keycodes"), onPressed: () => context.read<LibrariesRepo>().convertAllChordsToKeycodes(layout)),
        ),
        BlocBuilder<LayoutCubit, Layout>(
          builder: (context, layout) => TextButton(child: const Text("output to characters"), onPressed: () => context.read<LibrariesRepo>().convertAllChordsToKeycodes(layout)),
        ),
      ];
}
