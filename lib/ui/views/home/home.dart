import 'package:flutter/material.dart';
import 'package:verger/ui/views/home/widgets/fruits_list.dart';
import 'package:verger/ui/views/home/widgets/orchard_list.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _selectedIndex = 0;

  final List<Widget> pages = [OrchardList(), FruitsList()];

  void _onRequestPageChange(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Color(0xFF3F7D58),
        selectedItemColor: Color(0xFF3F7D58),
        unselectedItemColor: Colors.white,
        selectedLabelStyle: TextStyle(color: Colors.white),
        unselectedLabelStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        iconSize: 35,
        items: [
          BottomNavigationBarItem(
            icon: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _selectedIndex == 0 ? Colors.white : Colors.transparent,
              ),
              child: Padding(
                padding: EdgeInsetsGeometry.all(4),
                child: Icon(Icons.list_rounded),
              ),
            ),
            label: "Mes vergers",
          ),
          BottomNavigationBarItem(
            icon: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _selectedIndex == 1 ? Colors.white : Colors.transparent,
              ),
              child: Padding(
                padding: EdgeInsetsGeometry.all(4),
                child: Icon(
                  _selectedIndex == 1
                      ? Icons.article_rounded
                      : Icons.article_outlined,
                ),
              ),
            ),
            label: "Mes fiches",
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onRequestPageChange,
      ),
    );
  }
}
