import 'package:appointments_projects_app/Appointment/View/Screens/appointment_screen.dart';
import 'package:appointments_projects_app/Helpers/Navigation/custom_nav_bar.dart';
import 'package:appointments_projects_app/Home/View/Screens/home_screen.dart';
import 'package:appointments_projects_app/Profile/View/Screens/profile_screen.dart';
import 'package:appointments_projects_app/Project/View/Screens/project_screen.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Team/View/Screens/team_screen.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PagesNavigator extends StatefulWidget {
  const PagesNavigator({super.key});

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
    // Guests have no teams and no projects.
    final isGuest =
        context.read<SettingsBloc>().state.userType == enUserType.guest;
    const List<Widget> teamPages = [TeamScreen(), ProjectScreen()];
    final pages = [
      const HomeScreen(),
      const AppointmentScreen(),
      if (!isGuest) ...teamPages,
      const ProfileScreen(),
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        children: [
          ...pages
              .take(pages.length - 1)
              .map(
                (page) => Padding(
                  padding: const EdgeInsets.only(top: 10, right: 16, left: 16),
                  child: page,
                ),
              ),
          pages.last,
        ],
        onPageChanged: (index) => setState(() {
          _selectedIndex = index;
        }),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: CustomNavBar(
          selectedIndex: _selectedIndex,
          showTeamAndProject: !isGuest,
          onTapChange: (index) {
            _pageController.jumpToPage(index);
          },
        ),
      ),
    );
  }
}
