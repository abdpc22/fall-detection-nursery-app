import 'package:flutter/material.dart';
import 'package:senior/pages/CalendarPage.dart';
import 'package:senior/pages/ChatPage.dart';
import '../../style/AppColors.dart';
import '../ProfilePage.dart';

class Mpatient extends StatefulWidget {
  const Mpatient({super.key});

  @override
  State<Mpatient> createState() => _DoctorPageState();
}

class _DoctorPageState extends State<Mpatient> {
  int selectedIndex = 2;

  final List<Widget> pages = [
    const ChatPage(),
    const CalendarPage(),
    const ProfilePage(),
  ];

  void onItemTapped(int index) {
    if (index != selectedIndex) {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: false,
        showSelectedLabels: false,
        unselectedItemColor: AppColors.grayy,
        selectedItemColor: AppColors.bt,
        backgroundColor:AppColors.primary,
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'AI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'caretaker',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_pin),
            label: 'profile',
          ),

        ],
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

