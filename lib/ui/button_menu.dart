import 'dart:convert';
import 'dart:io';

import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/cubits/groupings_repo.dart';
import 'package:charachanger/dynamic_libraries/chord_group.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/groupings.dart';
import '../grouping.dart';
import '../model/backup_file.dart';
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
            // TODO: Handle this case.
            HasGrouping g => [
              if(g.currentLibrary case DynamicLibrary(:var name) )
                Row(
                    children: [
                      for(var c in name)
                        CharButton(layout: state.layout, c: c,
                          charToKey: (char){ },
                          keyToChar: (key){ },
                        ),
                    ]),
                ...conversionButtons(context, state.layout)
            ],
          }
          ,
            IconButton(
              icon: const Icon(Icons.upload),
              onPressed: () async {
                var f = await FilePicker.platform.pickFiles();
                if(f != null){
                  var file = File(f.files.single.path!);
                  context.read<GroupingsRepo>().loadFile(file);
                }
              },
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: DropdownButton(
                icon: Icon(Icons.sort),
                value: state.grouping,
                items: [
                  for(var g in groupings.entries)
                    DropdownMenuItem(
                      value: g.value,
                      enabled: true,
                      child: Text(g.key),
                    )
                ],
                onChanged: (g) {
                  if(g!=null)
                    context.read<GroupingsCubit>().setGrouping(g);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: DropdownButton(
                value: state.layout,
                icon: Icon(Icons.keyboard),
                items: [
                  for(var layout in layouts)
                    DropdownMenuItem(
                      value: layout,
                      enabled: true,
                      child: Text(layout.name),
                    )
                ],
                onChanged: (l) {
                  if(l!=null)
                    context.read<GroupingsCubit>().setLayout(l);
                },
              ),
            ),
            IconButton(
              tooltip: "save",
              icon: const Icon(Icons.save),
              onPressed: () async {
                var path = await FilePicker.platform.saveFile();
                print("savepath: $path");
                if(path != null){
                  context.read<GroupingsRepo>().saveFile(File(path));
                }
              },
            ),
          ]
      ),
    );
  }



  List<Widget> conversionButtons(BuildContext context, Layout layout, ) => [
    TextButton(
      child: const Text("chords to keycodes"),
      onPressed: ()=> context.read<GroupingsRepo>().convertAllChordsToKeycodes(layout)
    ),
    TextButton(
      child: const Text("chords to characters"),
        onPressed: ()=> context.read<GroupingsRepo>().convertAllChordsToCharacters(layout)
    ),
    TextButton(
      child: const Text("output to keycodes"),
        onPressed: ()=> context.read<GroupingsRepo>().convertAllChordsToKeycodes(layout)
    ),
    TextButton(
      child: const Text("output to characters"),
        onPressed: ()=> context.read<GroupingsRepo>().convertAllChordsToKeycodes(layout)
    ),
  ];
}
