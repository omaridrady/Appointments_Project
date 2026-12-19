import 'package:appointments_projects_app/Appointment/View/Screens/appointment_screen.dart';
import 'package:appointments_projects_app/Helpers/Navigation/custom_nav_bar.dart';
import 'package:appointments_projects_app/Home/View/Screens/home_screen.dart';
import 'package:appointments_projects_app/Profile/View/Screens/profile_screen.dart';
import 'package:appointments_projects_app/Project/View/Screens/project_screen.dart';
import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:flutter/material.dart';

class PagesNavigator extends StatefulWidget {
  PagesNavigator({super.key});

  @override
  State<PagesNavigator> createState() => _PagesNavigatorState();
}

class _PagesNavigatorState extends State<PagesNavigator> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  List<Widget> pages = [
    HomeScreen(),
    AppointmentScreen(),
    TeamScreen(),
    ProjectScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 10.0, right: 16, left: 16),
        child: PageView(
          controller: _pageController,

          children: pages,
          onPageChanged: (index) => setState(() {
            _selectedIndex = index;
          }),
        ),
      ),
      bottomNavigationBar: CustomNavBar(
        selectedIndex: _selectedIndex,
        onTapChange: (index) => setState(() {
          _pageController.jumpToPage(index);
        }),
      ),
    );
  }
}
