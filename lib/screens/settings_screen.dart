import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../core/providers/app_settings_provider.dart';
import '../core/utils/error_handler.dart';
import '../core/utils/logger.dart';
import '../core/widgets/adaptive_sidebar.dart';
import '../data/services/database_service.dart';
import 'pdf_template_settings_screen.dart';
import 'sync_settings_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _currentIndex = 3;

  void _onBottomNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
    switch (index) {
      case 0:
        context.go('/proposals');
        break;
      case 1:
        context.go('/catalog');
        break;
      case 2:
        context.go('/clients');
        break;
      case 3:
        // Уже находимся на экране настроек
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final settingsNotifier = ref.read(appSettingsProvider.notifier);
    final isDesktop = Platform.isWindows || Platform.isLinux || Platform.isMacOS;
    final isTablet = MediaQuery.of(context).size.width >= 768 && MediaQuery.of(context).size.width < 1024;
    final currentRoute = GoRouterState.of(context).uri.toString();
    
    if (isDesktop) {
      // Desktop версия с боковой панелью
      return Scaffold(
        appBar: AppBar(
          title: const Text('Настройки'),
        ),
        body: Row(
          children: [
            // Боковая панель для desktop
            AdaptiveSidebar(
              currentRoute: currentRoute,
              itemCount: 0,
            ),
            // Основной контент
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Профиль компании
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: const Icon(
                          Icons.business,
                          color: Colors.white,
                        ),
                      ),
                      title: const Text('Профиль компании'),
                      subtitle: Text(
                        settings.companyProfile.name.isEmpty
                            ? 'Информация о вашей компании'
                            : settings.companyProfile.name,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _showCompanyProfileDialog({
                          'name': settings.companyProfile.name,
                          'phone': settings.companyProfile.phone,
                          'address': settings.companyProfile.address,
                          'email': '', // email нет в CompanyProfile
                        });
                      },
                    ),
                  ),
          
                  const SizedBox(height: 8),
          
                  // Шаблоны PDF
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.picture_as_pdf),
                      title: const Text('Шаблоны PDF'),
                      subtitle: const Text('Настройка шапки и футера документов'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const PdfTemplateSettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (isTablet) {
      // Tablet версия с боковой панелью
      return Scaffold(
        appBar: AppBar(
          title: const Text('Настройки'),
          actions: [
            IconButton(
              icon: Icon(Platform.isAndroid ? Icons.menu : Icons.list),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              tooltip: 'Меню',
            ),
          ],
        ),
        drawer: AdaptiveSidebar(
          currentRoute: currentRoute,
          itemCount: 0,
          onMenuTap: () => Scaffold.of(context).openDrawer(),
        ),
        body: Row(
          children: [
            // Боковая панель для tablet (уже)
            SizedBox(
              width: 200,
              child: AdaptiveSidebar(
                currentRoute: currentRoute,
                itemCount: 0,
              ),
            ),
            // Основной контент
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Профиль компании
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: const Icon(
                          Icons.business,
                          color: Colors.white,
                        ),
                      ),
                      title: const Text('Профиль компании'),
                      subtitle: Text(
                        settings.companyProfile.name.isEmpty
                            ? 'Информация о вашей компании'
                            : settings.companyProfile.name,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _showCompanyProfileDialog({
                          'name': settings.companyProfile.name,
                          'phone': settings.companyProfile.phone,
                          'address': settings.companyProfile.address,
                          'email': '', // email нет в CompanyProfile
                        });
                      },
                    ),
                  ),
          
                  const SizedBox(height: 8),
          
                  // Шаблоны PDF
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.picture_as_pdf),
                      title: const Text('Шаблоны PDF'),
                      subtitle: const Text('Настройка шапки и футера документов'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const PdfTemplateSettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      // Mobile версия
      return Scaffold(
        appBar: AppBar(
          title: const Text('Настройки'),
          actions: [
            IconButton(
              icon: Icon(Platform.isAndroid ? Icons.menu : Icons.list),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              tooltip: 'Меню',
            ),
          ],
        ),
        drawer: AdaptiveSidebar(
          currentRoute: currentRoute,
          itemCount: 0,
          onMenuTap: () => Scaffold.of(context).openDrawer(),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Профиль компании
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(
                    Icons.business,
                    color: Colors.white,
                  ),
                ),
                title: const Text('Профиль компании'),
                subtitle: Text(
                  settings.companyProfile.name.isEmpty
                      ? 'Информация о вашей компании'
                      : settings.companyProfile.name,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showCompanyProfileDialog({
                    'name': settings.companyProfile.name,
                    'phone': settings.companyProfile.phone,
                    'address': settings.companyProfile.address,
                    'email': '', // email нет в CompanyProfile
                  });
                },
              ),
            ),
    
            const SizedBox(height: 8),
    
            // Шаблоны PDF
            Card(
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf),
                title: const Text('Шаблоны PDF'),
                subtitle: const Text('Настройка шапки и футера документов'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const PdfTemplateSettingsScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onBottomNavTap,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.description),
              label: 'КП',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category),
              label: 'Каталог',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Клиенты',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Настройки',
            ),
          ],
        ),
      );
    }
  }

  void _showCompanyProfileDialog(Map<String, dynamic> profile) {
    final nameController = TextEditingController(text: profile['name'] ?? '');
    final phoneController = TextEditingController(text: profile['phone'] ?? '');
    final addressController = TextEditingController(text: profile['address'] ?? '');
    final emailController = TextEditingController(text: profile['email'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Профиль компании'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Название компании',
                  prefixIcon: Icon(Icons.business),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Телефон',
                  prefixIcon: Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Адрес',
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                enabled: false, // Email не сохраняется в CompanyProfile
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newProfile = CompanyProfile(
                name: nameController.text.trim(),
                phone: phoneController.text.trim(),
                address: addressController.text.trim(),
              );
              await ref.read(appSettingsProvider.notifier).setCompanyProfile(newProfile);
              if (!mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Профиль компании обновлен')),
              );
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}
