import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/utils/error_handler.dart';
import '../core/utils/logger.dart';
import '../core/utils/validators.dart';
import '../core/widgets/loading_widget.dart';
import '../core/widgets/adaptive_sidebar.dart';
import '../data/services/database_service.dart';

class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  int _currentIndex = 2;
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _clients = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClients({String? query}) async {
    try {
      AppLogger.info('Loading clients', tag: 'Clients');
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final clients = await DatabaseService().getClients(query: query);
      if (!mounted) return;
      setState(() {
        _clients = clients;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'Clients.Load');
      AppLogger.error('Failed to load clients: ${appError.message}',
          tag: 'Clients', error: e, stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _error = appError.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _addOrEditClient({Map<String, dynamic>? client}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: client?['name'] ?? '');
    final phoneController = TextEditingController(text: client?['phone'] ?? '');
    final noteController = TextEditingController(text: client?['note'] ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(client == null ? 'Добавить клиента' : 'Редактировать клиента'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Имя клиента',
                      hintText: 'Иван Иванов',
                    ),
                    validator: (value) => FormValidator.validateName(value, fieldName: 'Имя клиента'),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Телефон',
                      hintText: '+7 (999) 123-45-67',
                    ),
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    onChanged: (v) {
                      final formatted = InputFormatters.formatPhone(v);
                      if (formatted != v) {
                        phoneController.value = TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(offset: formatted.length),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'Комментарий',
                      hintText: 'Например: предпочитает звонки вечером',
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(context).pop(true);
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );

    if (saved != true) {
      nameController.dispose();
      phoneController.dispose();
      noteController.dispose();
      return;
    }

    try {
      final data = {
        'name': nameController.text.trim(),
        'phone': phoneController.text.trim().isEmpty ? null : phoneController.text.trim(),
        'note': noteController.text.trim().isEmpty ? null : noteController.text.trim(),
      };

      if (client == null) {
        await DatabaseService().insertClient(data);
        AppLogger.info('Client inserted', tag: 'Clients');
      } else {
        data['id'] = client['id'].toString();
        await DatabaseService().updateClient(data);
        AppLogger.info('Client updated id=${client['id']}', tag: 'Clients');
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(client == null ? 'Клиент добавлен' : 'Клиент обновлён'),
          backgroundColor: Colors.green,
        ),
      );
      await _loadClients(query: _searchController.text.trim());
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'Clients.Save');
      AppLogger.error('Failed to save client: ${appError.message}',
          tag: 'Clients', error: e, stackTrace: stackTrace);
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    }
  }

  Future<void> _deleteClient(Map<String, dynamic> client) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удаление клиента'),
        content: Text('Удалить "${client['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await DatabaseService().deleteClient(client['id'] as int);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Клиент удалён'),
          backgroundColor: Colors.green,
        ),
      );
      await _loadClients(query: _searchController.text.trim());
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'Clients.Delete');
      AppLogger.error('Failed to delete client: ${appError.message}',
          tag: 'Clients', error: e, stackTrace: stackTrace);
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    }
  }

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
        // Уже находимся на экране клиентов
        break;
      case 3:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Platform.isWindows || Platform.isLinux || Platform.isMacOS;
    final isTablet = MediaQuery.of(context).size.width >= 768 && MediaQuery.of(context).size.width < 1024;
    final currentRoute = GoRouterState.of(context).uri.toString();
    
    if (isDesktop) {
      // Desktop версия с боковой панелью
      return Scaffold(
        appBar: AppBar(
          title: const Text('Клиенты'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                _addOrEditClient();
              },
              tooltip: 'Добавить клиента',
            ),
          ],
        ),
        body: Row(
          children: [
            // Боковая панель для desktop
            AdaptiveSidebar(
              currentRoute: currentRoute,
              itemCount: _clients.length,
            ),
            // Основной контент
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Поиск по имени или телефону',
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadClients();
                                  setState(() {});
                                },
                              ),
                      ),
                      onChanged: (value) {
                        setState(() {});
                      },
                      onSubmitted: (value) {
                        _loadClients(query: value);
                      },
                    ),
                  ),
                  Expanded(
                    child: _buildBody(),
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
          title: const Text('Клиенты'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                _addOrEditClient();
              },
              tooltip: 'Добавить клиента',
            ),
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
          itemCount: _clients.length,
          onMenuTap: () => Scaffold.of(context).openDrawer(),
        ),
        body: Row(
          children: [
            // Боковая панель для tablet (уже)
            SizedBox(
              width: 200,
              child: AdaptiveSidebar(
                currentRoute: currentRoute,
                itemCount: _clients.length,
              ),
            ),
            // Основной контент
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Поиск по имени или телефону',
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadClients();
                                  setState(() {});
                                },
                              ),
                      ),
                      onChanged: (value) {
                        setState(() {});
                      },
                      onSubmitted: (value) {
                        _loadClients(query: value);
                      },
                    ),
                  ),
                  Expanded(
                    child: _buildBody(),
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
          title: const Text('Клиенты'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                _addOrEditClient();
              },
              tooltip: 'Добавить клиента',
            ),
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
          itemCount: _clients.length,
          onMenuTap: () => Scaffold.of(context).openDrawer(),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Поиск по имени или телефону',
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _loadClients();
                            setState(() {});
                          },
                        ),
                ),
                onChanged: (value) {
                  setState(() {});
                },
                onSubmitted: (value) {
                  _loadClients(query: value);
                },
              ),
            ),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            _addOrEditClient();
          },
          child: const Icon(Icons.add),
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

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Загрузка клиентов...');
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadClients(query: _searchController.text.trim()),
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_clients.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              _searchController.text.trim().isEmpty ? 'Клиентов пока нет' : 'Ничего не найдено',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Добавьте клиента, чтобы быстро подставлять данные в КП',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _addOrEditClient,
              icon: const Icon(Icons.add),
              label: const Text('Добавить клиента'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadClients(query: _searchController.text.trim()),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _clients.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final client = _clients[index];
          final name = (client['name'] ?? '').toString();
          final phone = (client['phone'] ?? '').toString();
          final note = (client['note'] ?? '').toString();

          return ListTile(
            title: Text(name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (phone.isNotEmpty) Text(phone),
                if (note.isNotEmpty) Text(note, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _addOrEditClient(client: client);
                } else if (value == 'delete') {
                  _deleteClient(client);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Редактировать')),
                PopupMenuItem(value: 'delete', child: Text('Удалить')),
              ],
            ),
            onTap: () => _addOrEditClient(client: client),
          );
        },
      ),
    );
  }
}
