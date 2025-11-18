import 'package:flutter/material.dart';
import 'home_page.dart';
import 'favorites_page.dart'; // Pastikan ini di-import
import 'profile_page.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0;

  // Ganti _FavoritesPageState menjadi FavoritesPageState
  final GlobalKey<FavoritesPageState> _favoritesPageKey = GlobalKey<FavoritesPageState>();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = <Widget>[
      HomePage(),
      // Beri key ke FavoritesPage
      FavoritesPage(key: _favoritesPageKey), 
      ProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    // Jika user mengklik tab Favorites (index 1)
    if (index == 1 && _selectedIndex != 1) {
      // Ganti _loadFavorites menjadi loadFavorites
      _favoritesPageKey.currentState?.loadFavorites();
    }
    
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ... (sisa build method tetap sama)
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        onTap: _onItemTapped,
      ),
    );
  }
}