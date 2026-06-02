import 'package:flutter/material.dart';
import 'package:ricoins/ui/cabinet_page.dart';
import 'package:ricoins/ui/home_page.dart';
import 'package:ricoins/ui/info_page.dart';
import 'package:ricoins/ui/market_page.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    HomePage(),
    MarketPage(),
    CabinetPage(),
    InfoPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Color(0xFFE94560),
          unselectedItemColor: Colors.grey[400],
          selectedFontSize: 12,
          unselectedFontSize: 11,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.cottage_rounded),
              activeIcon: Icon(Icons.cottage_rounded),
              label: 'Главная',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.candlestick_chart_rounded),
              activeIcon: Icon(Icons.candlestick_chart_rounded),
              label: 'Рынок',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.folder_special_rounded),
              activeIcon: Icon(Icons.folder_special_rounded),
              label: 'Кабинет',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.help_center_rounded),
              activeIcon: Icon(Icons.help_center_rounded),
              label: 'Помощь',
            ),
          ],
        ),
      ),
    );
  }
}
