import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../screens/proposals_list_screen.dart';
import '../../screens/proposal_edit_screen.dart';
import '../../screens/catalog_screen.dart';
import '../../screens/catalog_select_screen.dart';
import '../../screens/clients_screen.dart';
import '../../screens/settings_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/proposals',
    debugLogDiagnostics: true,
    routes: [
      // Главный экран - список коммерческих предложений
      GoRoute(
        path: '/proposals',
        name: 'proposals',
        builder: (context, state) => const ProposalsListScreen(),
      ),
      
      // Экран редактирования/создания КП
      GoRoute(
        path: '/proposal-edit',
        name: 'proposal-edit',
        builder: (context, state) {
          final proposalIdStr = state.uri.queryParameters['id'];
          final proposalId = proposalIdStr != null ? int.tryParse(proposalIdStr) : null;
          return ProposalEditScreen(proposalId: proposalId);
        },
      ),
      
      // Экран каталога
      GoRoute(
        path: '/catalog',
        builder: (context, state) => const CatalogScreen(),
      ),
      
      // Экран выбора из каталога
      GoRoute(
        path: '/catalog-select',
        builder: (context, state) => const CatalogSelectScreen(),
      ),
      
      // Экран клиентов
      GoRoute(
        path: '/clients',
        name: 'clients',
        builder: (context, state) => const ClientsScreen(),
      ),
      
      // Экран настроек
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    
    // Обработка ошибок навигации
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(
        title: const Text('Ошибка'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Страница не найдена',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Путь: ${state.uri.toString()}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/proposals'),
              child: const Text('На главную'),
            ),
          ],
        ),
      ),
    ),
  );
}
