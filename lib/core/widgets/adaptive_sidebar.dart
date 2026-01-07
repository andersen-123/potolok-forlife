import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:window_manager/window_manager.dart';
import 'dart:io';

class AdaptiveSidebar extends StatelessWidget {
  final String currentRoute;
  final int itemCount;
  final String? additionalStats;
  final VoidCallback? onMenuTap;

  const AdaptiveSidebar({
    super.key,
    required this.currentRoute,
    this.itemCount = 0,
    this.additionalStats,
    this.onMenuTap,
  });

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 768;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);
    
    if (isMobile) {
      // Mobile версия - выдвижная панель
      return Drawer(
        child: _buildSidebarContent(context),
      );
    } else {
      // Desktop версия - фиксированная боковая панель
      return Container(
        width: 250,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            right: BorderSide(
              color: Theme.of(context).dividerColor,
              width: 1,
            ),
          ),
        ),
        child: _buildSidebarContent(context),
      );
    }
  }

  Widget _buildSidebarContent(BuildContext context) {
    final isMobile = _isMobile(context);
    
    return Column(
      children: [
        // Заголовок боковой панели
        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            border: isMobile ? Border(
              bottom: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ) : null,
          ),
          child: Row(
            children: [
              Icon(
                Icons.business,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                size: isMobile ? 20 : 24,
              ),
              SizedBox(width: isMobile ? 8 : 12),
              Expanded(
                child: Text(
                  'PotolokForLife',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                    fontSize: isMobile ? 14 : 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isMobile && onMenuTap != null)
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
            ],
          ),
        ),
        
        // Навигация
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(vertical: isMobile ? 4 : 8),
            children: [
              _buildNavItem(
                context: context,
                icon: Icons.description,
                title: 'Коммерческие предложения',
                isSelected: currentRoute == '/proposals',
                onTap: () => _navigate(context, '/proposals'),
              ),
              _buildNavItem(
                context: context,
                icon: Icons.category,
                title: 'Каталог товаров',
                isSelected: currentRoute == '/catalog',
                onTap: () => _navigate(context, '/catalog'),
              ),
              _buildNavItem(
                context: context,
                icon: Icons.add_circle,
                title: 'Создать КП',
                isSelected: currentRoute == '/proposal-edit',
                onTap: () => _navigate(context, '/proposal-edit'),
              ),
              _buildNavItem(
                context: context,
                icon: Icons.people,
                title: 'Клиенты',
                isSelected: currentRoute == '/clients',
                onTap: () => _navigate(context, '/clients'),
              ),
              _buildNavItem(
                context: context,
                icon: Icons.settings,
                title: 'Настройки',
                isSelected: currentRoute == '/settings',
                onTap: () => _navigate(context, '/settings'),
              ),
            ],
          ),
        ),

        // Статистика
        Container(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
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
                  fontSize: isMobile ? 12 : 14,
                ),
              ),
              SizedBox(height: isMobile ? 4 : 8),
              Text(
                'Элементов: $itemCount',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: isMobile ? 10 : 12,
                ),
              ),
              if (additionalStats != null) ...[
                SizedBox(height: isMobile ? 2 : 4),
                Text(
                  additionalStats!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: isMobile ? 10 : 12,
                  ),
                ),
              ],
            ],
          ),
        ),

        // Управление окном (только для desktop)
        if (!isMobile && Platform.isWindows || Platform.isLinux || Platform.isMacOS)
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

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isMobile = _isMobile(context);
    
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurface,
        size: isMobile ? 20 : 24,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: isMobile ? 14 : 16,
        ),
      ),
      onTap: () {
        onTap();
        if (isMobile) {
          Navigator.of(context).pop(); // Закрываем drawer после навигации
        }
      },
      selected: isSelected,
      selectedTileColor: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
      contentPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 16,
        vertical: isMobile ? 4 : 0,
      ),
    );
  }

  void _navigate(BuildContext context, String route) {
    context.go(route);
  }
}
