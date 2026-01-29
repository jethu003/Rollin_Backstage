import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/bookings/revenue_screen.dart';
import 'package:rollin_backstage/presentation/screens/movies/movies.dart';
import 'package:rollin_backstage/presentation/screens/profile/profile.dart';
import 'package:rollin_backstage/presentation/screens/theatre_screen/theatre_screens.dart';

class BottomNavigator extends StatefulWidget {
  const BottomNavigator({super.key});

  @override
  State<BottomNavigator> createState() => _BottomNavigatorState();
}

class _BottomNavigatorState extends State<BottomNavigator> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    TheatreMovies(),
    TheatreScreensPage(),
    RevenueDashboardScreen(),
    UserProfileScreen(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Widget _navIcon(String assetPath) {
    return SizedBox(
      width: 22,
      height: 22,
      child: ImageIcon(
        AssetImage(assetPath),
      ),
    );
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
        items: [
          BottomNavigationBarItem(
            icon: _navIcon('assets/home.png'),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: _navIcon('assets/movie-theatre.png'),
            label: "Screens",
          ),
          BottomNavigationBarItem(
            icon: _navIcon('assets/ticket.png'),
            label: "Bookings",
          ),
          BottomNavigationBarItem(
            icon: _navIcon('assets/user.png'),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
