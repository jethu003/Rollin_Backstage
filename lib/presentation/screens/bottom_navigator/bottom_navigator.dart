import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/bookings/bookings.dart';
import 'package:rollin_backstage/presentation/screens/profile/profile.dart';
import 'package:rollin_backstage/presentation/screens/theatre_screen/add_screens_layout.dart';
import 'package:rollin_backstage/presentation/screens/theatre_screen/theatre_screens.dart';


import '../movies/movies.dart';


class BottomNavigator extends StatefulWidget {
  const BottomNavigator({super.key});

  @override
  _BottomNavigatorState createState() => _BottomNavigatorState();
}

class _BottomNavigatorState extends State<BottomNavigator> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const TheatreMovies(),
     TheatreScreensPage(),
   TheatreScreensPage(),
    const Profile(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColours.shineBlack,
      body: _screens[_currentIndex],
     bottomNavigationBar: BottomNavigationBar(
  currentIndex: _currentIndex,
  onTap: _onTabTapped,
  elevation: 20,
  backgroundColor: AppColours.shineBlack,
  type: BottomNavigationBarType.fixed,
  showSelectedLabels: true, 
  showUnselectedLabels: true, 
  selectedItemColor: AppColours.primaryColor,
  unselectedItemColor: AppColours.shineWhite,
  items: const [
    BottomNavigationBarItem(
      icon: ImageIcon(AssetImage('assets/movies.jpg')),  
      label: "Movies",
    ),
    BottomNavigationBarItem(
      icon: ImageIcon(AssetImage('assets/screens.png')),  
      label: "Screens",
    ),
    BottomNavigationBarItem(
      icon: ImageIcon(AssetImage('assets/screens.png')),  
      label: "Bookings",
    ),
    BottomNavigationBarItem(
      icon: ImageIcon(AssetImage('assets/person.png')),  
      label: "Profile",
    ),
  ],
),

    );
  }
}
