import 'package:flutter/material.dart';
import 'package:senior/pages/Admin/AddUserPage.dart';
import 'package:senior/pages/doctor/DocGridView.dart';
import 'package:senior/style/AppColors.dart';
import '../ProfilePage.dart';
import '../patient/PatientGridView.dart';

class Madmin extends StatefulWidget {
  const Madmin({super.key});

  @override
  State<Madmin> createState() => _MadminState();
}

class _MadminState extends State<Madmin> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    DocGridView(),
    const Placeholder(),
    PatientGridView(),
    AddUserPage(),
    const ProfilePage(),
  ];

  void _onItemTapped(int index) {
    if (index == 1) {
      // If the second item (Page 2) is tapped
      setState(() {
        _selectedIndex = index;
      });
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          showUnselectedLabels: false,
          showSelectedLabels: false,
          unselectedItemColor: Colors.grey,
          selectedItemColor: Colors.amberAccent,
          backgroundColor: AppColors.primary,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.chat),
              label: 'doc',
            ),
            BottomNavigationBarItem(
                icon: Icon(Icons.chat),
                label: 'careTaker',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'patient',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add),
              label: 'add user',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_pin),
              label: 'profile',
            ),
          ]
      ),
    );
  }
}
class CustomSearchDelegate extends SearchDelegate {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () => query = '', // Clear the search query
        icon: const Icon(Icons.clear),
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    // Implement the search results here
    return Center(
      child: Text('Search Results for: $query'),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // Implement the search suggestions here
    return const Center(
      child: Text('Search Suggestions'),
    );
  }
}













