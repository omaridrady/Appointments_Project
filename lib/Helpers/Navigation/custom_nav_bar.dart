import 'package:flutter/material.dart';

class CustomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTapChange;

  const CustomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTapChange,
  });

  static const List<_NavItem> _navItems = [
    _NavItem(icon: Icons.home, title: "Home"),
    _NavItem(icon: Icons.calendar_month, title: "Appointment"),
    _NavItem(icon: Icons.group, title: "Team"),
    _NavItem(icon: Icons.flag, title: "Project"),
    _NavItem(icon: Icons.person_outline, title: "Profile"),
  ];

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: color.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_navItems.length, (index) {
              final bool isSelected = selectedIndex == index;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => onTapChange(index),
                    icon: Icon(
                      _navItems[index].icon,
                      color: isSelected
                          ? color.primary
                          : color.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    _navItems[index].title,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected
                          ? color.primary
                          : color.onSurfaceVariant,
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

  const _NavItem({required this.icon, required this.title});
}
