// lib/main.dart
import 'package:flutter/material.dart';
import 'theme.dart';

// import the real screens
import 'screens/assets_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const FinaxisApp());
}

class FinaxisApp extends StatelessWidget {
  const FinaxisApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finaxis',
      debugShowCheckedModeBanner: false,
      theme: finaxisTheme,
      home: const HomeScaffold(),
    );
  }
}

class HomeScaffold extends StatefulWidget {
  const HomeScaffold({Key? key}) : super(key: key);
  @override
  State<HomeScaffold> createState() => _HomeScaffoldState();
}

class _HomeScaffoldState extends State<HomeScaffold> {
  int _selectedIndex = 2; // open Wallet by default

  // Put the actual screen widgets here:
  static final List<Widget> _pages = <Widget>[
    const HomeScreen(), // keep Home placeholder if not implemented
    const AssetsScreen(),     // <-- real Assets screen
    const WalletScreen(),     // <-- real Portfolio / Wallet screen
    const ProfileScreen(),    // <-- real Profile screen
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages.elementAt(_selectedIndex)),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border(top: BorderSide(color: Colors.grey.shade900, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.black,
          selectedItemColor: kGold,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Assets'),
            BottomNavigationBarItem(icon: Icon(Icons.pie_chart_outline), label: 'Portfolio'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
