import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../routes/app_routes.dart';

/// Bottom navigation of the Home screen, with the Pets, Family and History
/// links from the flow diagram. The other screens go back to Home instead.
class HomeNavigationBar extends StatelessWidget {
  const HomeNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String route) => Navigator.pushNamed(context, route);
    return Material(
      color: AppColors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              const _NavItem(
                  icon: Icons.home_outlined, label: 'Home', selected: true),
              _NavItem(
                  icon: Icons.pets,
                  label: 'Pets',
                  onTap: () => open(AppRoutes.petList)),
              _NavItem(
                  icon: Icons.group_outlined,
                  label: 'Family',
                  onTap: () => open(AppRoutes.familyMembers)),
              _NavItem(
                  icon: Icons.history,
                  label: 'History',
                  onTap: () => open(AppRoutes.history)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? AppColors.peach : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: AppColors.navy),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: AppText.badge.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
