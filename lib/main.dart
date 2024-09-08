import 'dart:convert';
import 'dart:io';


import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:keychorder/layout.dart';

import 'classification.dart';

void main() {
  runApp(const MyApp());
}




class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'keychorder'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List l = [];
  Layout layout = ccQwerty;
  var d = false;
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(

        backgroundColor: Theme.of(context).colorScheme.inversePrimary,

        title: Text(widget.title),
        actions: [
          TextButton(onPressed: () async {
            var f = await FilePicker.platform.pickFiles();
            if(f != null){
              var fil = File(f.files.single.path!).readAsStringSync();
              switch(jsonDecode(fil)){
                case {"chords": var chords} :
                  setState(() {
                    l = chords;
                  });
              }
            }
          }, child: const Text("Fil")),
          IconButton(
            tooltip: "qwerty",
            icon: Icon(Icons.keyboard_alt_outlined),
            selectedIcon: Icon(Icons.keyboard),
            isSelected: layout==ccQwerty,
            onPressed: (){
              setState(() {
                layout = ccQwerty;
              });
            },),
          IconButton(
            tooltip: "dvorak",
            icon: Icon(Icons.keyboard_alt_outlined),
            selectedIcon: Icon(Icons.keyboard),
            isSelected: layout==dvorak,
            onPressed: (){
              setState(() {
                layout = dvorak;
              });
            },),
          DropdownButton(
            value: layout,
            icon: Icon(Icons.abc),
            items: [
              for(var layout in layouts)
                DropdownMenuItem(
                  value: layout,
                  enabled: true,
                  child: Text(layout.name),
                )
            ],
            onChanged: (l) {
              if(l!=null) setState(() {layout = l;});
              },
          ),
          /*
          IconButton(
            tooltip: "none",
            icon: Icon(Icons.location_disabled_outlined),
            selectedIcon: Icon(Icons.location_disabled),
            isSelected: conv==Conv.raw,
            onPressed: (){
              setState(() {
                conv = Conv.raw;
              });
            },),

           */
          IconButton(
            tooltip: "sev",
            icon: Icon(Icons.save),
            onPressed: () async {
              /*

              var path = await FilePicker.platform.saveFile();
              if(path != null){
                var elems = {
                  "charaVersion":1,
                  "type": "chords",
                  "chords": <List<List<int>>>[
                    ...l.map((cv) {
                      var [chod, elem] = cv;
                      return <List<int>>[
                        [ for(int c in chod)
                          c.asChar.toQwerty.toKeyCode
                        ],
                        [ for(int e in elem)
                          e.asChar.toQwerty
                        ]
                      ];
                    }).toList()
                  ]
                };
                print("$elems");
                var jsonStr = jsonEncode(elems);
                File(path).writeAsString(jsonStr);
              }
                */
            },),
        ],
      ),
      body:
            ListView.builder(
              itemCount: l.length,
              itemBuilder: (ctx, i ) => switch (i){
                _ => (){
                  var [chord, str] = l[i];
                  d=true;
                  return Row(
                      children: [
                          Row(children: [
                            ...chord.whereType<int>().map(
                                    (int c) => formatIn(Classification.parse(c))
                            ),
                          ]),
                        /*
                        const Icon(Icons.arrow_right_alt),
                        ...chord.whereType<int>().map(
                                (int c) => formatIn(c)
                        ),
                        const Icon(Icons.arrow_right_alt),
                        ...chord.whereType<int>().map(
                                (int c) => formatIn(c.toQwerty.toKeyCode)
                        ),
                        const Icon(Icons.arrow_right_alt),
                        ...chord.whereType<int>().map(
                                (int c) => formatIn(c.toQwerty.toKeyCode.fromKeyCode)
                        ),
                        const Icon(Icons.arrow_right_alt),
                        ...chord.whereType<int>().map(
                                (int c) => formatIn(c.toQwerty.toKeyCode.fromKeyCode.toDvorak)
                        ),

                         */
                        const Icon(Icons.arrow_right_alt),
                        ...str.map((c) => formatOut(Classification.parse(c))),
                      ]);
                }(),
              }
            ),
    );
  }
  Widget formatIn(Classification c) => switch(c){
    Character() =>
        Tooltip(
          message: "${c.value}",
          child: ActionChip(
            label: Text(c.char,
                style: const TextStyle(color: Colors.red)),
            // tooltip: "$c.value",
          ),
        ),
    InvalidKeycode(:var invalidChar) =>
        Text(invalidChar, style: TextStyle(color: Colors.redAccent, backgroundColor: Colors.red.shade900)),
    Keycode k =>
        ActionChip(
          label: Text(layout.characterFor(k)),
          labelStyle: const TextStyle(color: Colors.green),
          tooltip: "${k.value}",
          onPressed: (){},

        ),
    Ignored() => Text("${c.value}", style: const TextStyle(color: Colors.yellow)),
    Special() => Icon(c.icon),
    ZERO() => Text("0"),
    SomeChordMagic() => Icon(Icons.upcoming_sharp),
    CharaChommand() => Icon(Icons.abc),
    Mouse() => Icon(Icons.mouse),
  };
  Widget formatOut(Classification c) => formatIn(c);
}

const split = 240;

extension Trans on int {
  int get toKeyCode => switch(corrected){
    0 => 0,
    var x when x < split => x + 163,
    var x => x,
  };
  int get fromKeyCode => switch(this){
    0 => 0,
    var x when x >= 195 && x <= split + 163=> x - 163,
    var x => x,
  }.uncorrected;

  int get uncorrected => switch(this){
    193 => 246,
    _ => this,
  };
  int get corrected => switch(this){
    246 => 193,
    _ => this,
  };
  String get asChar => String.fromCharCode(this);
}

extension Convers on String {
  static const qwerty = ["q","w","e","r","t","y","u","i","o","p","å","^","a","s","d","f","g","h","j","k","l","ö","ä","'","<","z","x","d","v","b","n","m",",",".","-"];
  static const dvorak = ["å",",",".","p","y","f","g","c","r","l","/","=","a","o","e","u","i","d","h","t","n","s","-",";","ö","ä","q","j","k","x","b","m","w","v","z"];

  String get toDvorak => switch(this) {
    String s when qwerty.any((l) => l == s) => dvorak[qwerty.indexWhere((l) => l == s)],
    // String s when s.codeUnitAt(0) == 246 => "s",
    _ => this,
  };
  // String get toDvorak => switch(qwerty.indexOf(this)) {
  //   int i when i >= 0 => dvorak[i],
  //   _ => this
  // };
  String get toQwerty => switch(this) {
     String s when dvorak.any((l) => l == s) => qwerty[dvorak.indexWhere((l) => l == s)],
    _ => this
  };

}