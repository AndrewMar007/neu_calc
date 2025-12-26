import 'package:flutter/material.dart';
import 'package:flutter_application_2/view/pages/calc_page.dart';
import 'package:hidden_drawer_menu/hidden_drawer_menu.dart';

class HiddenDrawer extends StatefulWidget {
  const HiddenDrawer({super.key});

  @override
  State<HiddenDrawer> createState() => _HiddenDrawerState();
}

class _HiddenDrawerState extends State<HiddenDrawer> {
  List<ScreenHiddenDrawer> _pages = [];
  Color selectedColor = Color.fromARGB(255, 28, 70, 163);
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _pages = [
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: 'Standart calculator',
          baseStyle: TextStyle(fontFamily: "Meow"),
          selectedStyle: TextStyle(fontSize: 18),
          colorLineSelected: selectedColor,
        ),
        CalcPage(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "Sience calculator",
          baseStyle: TextStyle(fontFamily: "Meow"),
          selectedStyle: TextStyle(fontSize: 18),
          colorLineSelected: selectedColor,
        ),
        CalcPage(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "History",
          baseStyle: TextStyle(fontFamily: "Meow"),
          selectedStyle: TextStyle(fontSize: 18),
          colorLineSelected: selectedColor,
        ),
        CalcPage(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: "About",
          baseStyle: TextStyle(fontFamily: "Meow"),
          selectedStyle: TextStyle(fontSize: 18),
          colorLineSelected: selectedColor,
        ),
        CalcPage(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return HiddenDrawerMenu(
      disableAppBarDefault: true,
      screens: _pages,
      initPositionSelected: 0,

      backgroundColorMenu: Color.fromARGB(255, 211, 224, 255),
    );
  }
}
