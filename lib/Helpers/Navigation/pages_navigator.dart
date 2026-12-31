import 'package:appointments_projects_app/Auth/presentation/screens/new_user_type_screen.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await FirebaseAuth.instance.signOut();

    // Once Firebase has signed out, the protected pages must be removed
    // even if cleaning up the cached uid fails.
    bool cleared = false;
    try {
      cleared = await prefs.remove('uid');
    } catch (_) {
      debugPrint('Could not remove the cached user id.');
    }

    if (!mounted) return;
    if (!cleared) {
      AppSnackBar.warning(context, 'Could not clear saved login data.');
    }

    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const NewUserTypeScreen()),
      (route) => false,
    );
  }

  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = widget.userType == enUserType.guest;
    final signedInUser = FirebaseAuth.instance.currentUser;
    final pages = [
      HomeScreen(
        userId: widget.userId,
        userType: widget.userType,
        isActive: _selectedIndex == 0,
        onViewAll: () => _pageController.jumpToPage(1),
        onViewTeams: isGuest ? null : () => _pageController.jumpToPage(2),
        onViewProjects: isGuest ? null : () => _pageController.jumpToPage(3),
        userName: signedInUser?.uid == widget.userId
            ? signedInUser?.displayName
            : null,
      ),
      AppointmentScreen(userType: widget.userType, userId: widget.userId),
      if (!isGuest) ...[
        TeamScreen(userId: widget.userId, userType: widget.userType),
        ProjectScreen(userId: widget.userId, userType: widget.userType),
      ],
      ProfileScreen(userType: widget.userType, onLogout: _logout),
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
