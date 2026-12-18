import 'package:appointments_projects_app/Appointment/View/Screens/appointment_screen.dart';
import 'package:appointments_projects_app/Helpers/Navigation/custom_nav_bar.dart';
import 'package:appointments_projects_app/Home/View/Screens/home_screen.dart';
import 'package:appointments_projects_app/Profile/View/Screens/profile_screen.dart';
import 'package:appointments_projects_app/Project/View/Screens/project_screen.dart';
import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class PagesNavigator extends StatefulWidget {
  final enUserType userType;
  final String userId;

  const PagesNavigator({
    super.key,
    required this.userType,
    required this.userId,
  });

  @override
  State<PagesNavigator> createState() => _PagesNavigatorState();
}

class _PagesNavigatorState extends State<PagesNavigator> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        userType: widget.userType,
        userId: widget.userId,
        isActive: _selectedIndex == 0,
        onViewAll: () => _pageController.jumpToPage(1),
      ),
      AppointmentScreen(userType: widget.userType, userId: widget.userId),
      TeamScreen(),
      ProjectScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 10, right: 16, left: 16),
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
        onTapChange: (index) {
          _pageController.jumpToPage(index);
        },
      ),
    );
  }
}
