import 'package:appointments_projects_app/Helpers/Theme/app_colors.dart';
import 'package:flutter/material.dart';

class CustomNavBar extends StatelessWidget {
  int selectedIndex;
  Function(int) onTapChange;
  CustomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTapChange,
  });

  List<_NavItem> _NavItems = [
    _NavItem(icon: Icons.home, title: "Home"),
    _NavItem(icon: Icons.calendar_month, title: "Appointment"),
    _NavItem(icon: Icons.group, title: "Team"),
    _NavItem(icon: Icons.flag, title: "Project"),
    _NavItem(icon: Icons.person_outline, title: "Profile"),
  ];
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardsColor,
          borderRadius: BorderRadius.circular(12),
        ),
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_NavItems.length, (index) {
              final bool isSelected = selectedIndex == index;
              return Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  IconButton(
                    onPressed: () => onTapChange(index),
                    icon: Icon(
                      _NavItems[index].icon,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant,

                    ),
                  ),
                  Text(
                    _NavItems[index].title,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected
                    ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String title;

  _NavItem({required this.icon, required this.title});
}
