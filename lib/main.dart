import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';
import 'screens/converter_screen.dart';
import 'utils/constants.dart';

void main() {
  runApp(const CurrencyXchangeApp());
}

class CurrencyXchangeApp extends StatelessWidget {
  const CurrencyXchangeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(AppConstants.primaryColor),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: const MaterialColor(
            AppConstants.primaryColor,
            <int, Color>{
              50: Color(0xFFE8EAF6),
              100: Color(0xFFC5CAE9),
              200: Color(0xFF9FA8DA),
              300: Color(0xFF7986CB),
              400: Color(0xFF5C6BC0),
              500: Color(AppConstants.primaryColor),
              600: Color(0xFF3949AB),
              700: Color(0xFF303F9F),
              800: Color(0xFF283593),
              900: Color(0xFF1A237E),
            },
          ),
        ).copyWith(
          tertiary: const Color(AppConstants.accentColor),
          surface: const Color(AppConstants.backgroundColor),
        ),
        fontFamily: GoogleFonts.poppins().fontFamily,
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(AppConstants.primaryColor),
          elevation: 0,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _screens = <Widget>[
    const HomeScreen(),
    const ConverterScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.currency_exchange),
            label: 'Conversor',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(AppConstants.primaryColor),
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        backgroundColor: Colors.white,
        elevation: 8,
      ),
    );
  }
}