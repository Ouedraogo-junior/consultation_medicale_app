import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/utilisateur.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final RoleUtilisateur? role;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.role,
  });

  List<_NavItemData> _items() {
    return [
      _NavItemData(
        icon: Icons.dashboard_outlined,
        filledIcon: Icons.dashboard,
        label: 'Dashboard',
      ),
      if (role != RoleUtilisateur.patient) ...[
        _NavItemData(
          icon: Icons.group_outlined,
          filledIcon: Icons.group,
          label: 'Patients',
        ),
        _NavItemData(
          icon: Icons.event_note_outlined,
          filledIcon: Icons.event_note,
          label: 'Consultations',
        ),
      ] else ...[
        // Patient uniquement
        _NavItemData(
          icon: Icons.medical_information_outlined,
          filledIcon: Icons.medical_information,
          label: 'Mes soins',
        ),
      ],
      _NavItemData(
        icon: Icons.calendar_month_outlined,
        filledIcon: Icons.calendar_month,
        label: 'RDV',
      ),
      _NavItemData(
        icon: Icons.person_outlined,
        filledIcon: Icons.person,
        label: 'Profil',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _items();

    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.asMap().entries.map((e) {
          final i = e.key;
          final item = e.value;
          final isActive = currentIndex == i;

          return GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.secondaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isActive ? item.filledIcon : item.icon,
                    color: isActive
                        ? AppColors.onSurface
                        : AppColors.onSurfaceVariant,
                    size: 22,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.label,
                    style: AppTextStyles.labelSm.copyWith(
                      color: isActive
                          ? AppColors.onSurface
                          : AppColors.onSurfaceVariant,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final IconData filledIcon;
  final String label;

  _NavItemData({
    required this.icon,
    required this.filledIcon,
    required this.label,
  });
}