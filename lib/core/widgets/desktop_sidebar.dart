import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:window_manager/window_manager.dart';
import 'dart:io';

class DesktopSidebar extends StatelessWidget {
  final String currentRoute;
  final int itemCount;
  final String? additionalStats;

  const DesktopSidebar({
    super.key,
    required this.currentRoute,
    this.itemCount = 0,
    this.additionalStats,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Заголовок боковой панели
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
          ),
          child: Row(
            children: [
              Icon(
                Icons.business,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 12),
              Text(
                'PotolokForLife',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        
        // Навигация
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              _buildSidebarItem(
                context: context,
                icon: Icons.description,
                title: 'Коммерческие предложения',
                isSelected: currentRoute == '/proposals',
                onTap: () => context.go('/proposals'),
              ),
              _buildSidebarItem(
                context: context,
                icon: Icons.category,
                title: 'Каталог товаров',
                isSelected: currentRoute == '/catalog',
                onTap: () => context.go('/catalog'),
              ),
              _buildSidebarItem(
                context: context,
                icon: Icons.add_circle,
                title: 'Создать КП',
                isSelected: currentRoute == '/proposal-edit',
                onTap: () => context.go('/proposal-edit'),
              ),
              _buildSidebarItem(
                context: context,
                icon: Icons.people,
                title: 'Клиенты',
                isSelected: currentRoute == '/clients',
                onTap: () => context.go('/clients'),
              ),
              _buildSidebarItem(
                context: context,
                icon: Icons.settings,
                title: 'Настройки',
                isSelected: currentRoute == '/settings',
                onTap: () => context.go('/settings'),
              ),
            ],
          ),
        ),
        
        // Статистика
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Статистика',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Элементов: $itemCount',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              if (additionalStats != null) ...[
                const SizedBox(height: 2),
                Text(
                  additionalStats!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        
        // Управление окном
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.fullscreen),
                onPressed: () async {
                  final isMaximized = await windowManager.isMaximized();
                  if (isMaximized) {
                    await windowManager.unmaximize();
                  } else {
                    await windowManager.maximize();
                  }
                },
                tooltip: 'Развернуть',
                iconSize: 20,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () async {
                  await windowManager.close();
                },
                tooltip: 'Закрыть',
                iconSize: 20,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSidebarItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected 
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurface,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: onTap,
      selected: isSelected,
      selectedTileColor: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
    );
  }
}
