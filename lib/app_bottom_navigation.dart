import 'package:flutter/material.dart';
import 'app_settings.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onSelected,
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Color(0xFF3478F6),
      indicatorColor: Color(0xFF3478F6).withValues(alpha: 0.2),
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home),
          label: tr('Главная'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.event),
          label: tr('События'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.menu_book_outlined),
          label: tr('Инструкция'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.person),
          label: tr('Профиль'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.settings),
          label: tr('Настройки'),
        ),
      ],
    );
  }
}
