// lib/main.dart
import 'package:flutter/material.dart';
import 'package:finaxis_app/theme.dart';
import 'package:provider/provider.dart';

import 'screens/auth/auth_controller.dart';
import 'screens/auth/auth_landing_screen.dart';
import 'screens/auth/kyc_upload_screen.dart';

import 'screens/assets_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FinaxisApp());
}

class FinaxisApp extends StatelessWidget {
  const FinaxisApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthController(),
      child: MaterialApp(
        title: 'Finaxis',
        debugShowCheckedModeBanner: false,
        theme: finaxisTheme,
        home: const SplashScreen(),
        routes: {
          '/auth': (_) => const AuthLandingScreen(), // ✅ FIXED
          '/home': (_) => const HomeScaffold(),
          '/assets': (_) => const AssetsScreen(),
          '/wallet': (_) => const WalletScreen(),
          '/profile': (_) => const ProfileScreen(),
          '/kyc': (_) => const KycUploadScreen(), // ✅ REAL KYC
        },
      ),
    );
  }
}

/// Home scaffold with bottom navigation
class HomeScaffold extends StatefulWidget {
  const HomeScaffold({Key? key}) : super(key: key);

  @override
  State<HomeScaffold> createState() => _HomeScaffoldState();
}

class _HomeScaffoldState extends State<HomeScaffold> {
  int _selectedIndex = 2; // Portfolio default

  static final List<Widget> _pages = <Widget>[
    const HomeScreen(),
    const AssetsScreen(),
    const WalletScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_selectedIndex]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border(
            top: BorderSide(color: Colors.grey.shade900, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.black,
          selectedItemColor: kGold,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              label: 'Assets',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart_outline),
              label: 'Portfolio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
