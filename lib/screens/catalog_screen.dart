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
import 'excel_import_screen.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  int _currentIndex = 1;
  List<Map<String, dynamic>> _catalogItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'Все';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCatalogItems();
    _searchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCatalogItems() async {
    try {
      AppLogger.info('Loading catalog items', tag: 'Catalog');
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final items = await DatabaseService().getCatalogItems();
      if (!mounted) return;
      setState(() {
        _catalogItems = items;
        _filteredItems = items;
        _isLoading = false;
      });
    } catch (e) {
      AppLogger.error('Failed to load catalog items: $e', tag: 'Catalog', error: e);
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _filterItems() {
    final searchQuery = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredItems = _catalogItems.where((item) {
        final matchesSearch = searchQuery.isEmpty || 
            (item['name']?.toString().toLowerCase() ?? '').contains(searchQuery);
        final matchesCategory = _selectedCategory == 'Все' || 
            item['category'] == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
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
        // Уже находимся на экране каталога
        break;
      case 2:
        context.go('/clients');
        break;
      case 3:
        context.go('/settings');
        break;
    }
  }

  Future<void> _addOrEditCatalogItem({Map<String, dynamic>? item}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: item?['name']?.toString() ?? '');
    final categoryController = TextEditingController(text: item?['category']?.toString() ?? '');
    final unitController = TextEditingController(text: item?['unit']?.toString() ?? '');
    final priceController = TextEditingController(text: item?['price']?.toString() ?? '');
    final descriptionController = TextEditingController(text: item?['description']?.toString() ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item == null ? 'Добавить позицию' : 'Редактировать позицию'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Название'),
                    validator: (v) => FormValidator.validateRequired(v, fieldName: 'Название'),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: categoryController,
                    decoration: const InputDecoration(labelText: 'Категория', hintText: 'Например: Потолки'),
                    validator: (v) => FormValidator.validateRequired(v, fieldName: 'Категория'),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: unitController,
                          decoration: const InputDecoration(labelText: 'Ед. изм.', hintText: 'м² / шт / м.п.'),
                          validator: (v) => FormValidator.validateRequired(v, fieldName: 'Единица'),
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: priceController,
                          decoration: const InputDecoration(labelText: 'Цена'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: FormValidator.validatePrice,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Описание (необязательно)'),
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
      categoryController.dispose();
      unitController.dispose();
      priceController.dispose();
      descriptionController.dispose();
      return;
    }

    try {
      final price = double.tryParse(priceController.text.replaceAll(',', '.')) ?? 0;
      final data = <String, dynamic>{
        'name': nameController.text.trim(),
        'category': categoryController.text.trim(),
        'unit': unitController.text.trim(),
        'price': price,
        'description': descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
      };

      if (item == null) {
        await DatabaseService().insertCatalogItem(data);
        AppLogger.info('Catalog item inserted', tag: 'Catalog');
      } else {
        data['id'] = item['id'];
        await DatabaseService().updateCatalogItem(data);
        AppLogger.info('Catalog item updated id=${item['id']}', tag: 'Catalog');
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(item == null ? 'Позиция добавлена' : 'Позиция обновлена'),
          backgroundColor: Colors.green,
        ),
      );
      await _loadCatalogItems();
      _filterItems();
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'Catalog.Save');
      AppLogger.error('Failed to save catalog item: ${appError.message}',
          tag: 'Catalog', error: e, stackTrace: stackTrace);
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    } finally {
      nameController.dispose();
      categoryController.dispose();
      unitController.dispose();
      priceController.dispose();
      descriptionController.dispose();
    }
  }

  Future<void> _deleteCatalogItem(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удаление позиции'),
        content: Text('Удалить "${item['name']}"?'),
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
      await DatabaseService().deleteCatalogItem(item['id'] as int);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Позиция удалена'), backgroundColor: Colors.green),
      );
      await _loadCatalogItems();
      _filterItems();
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'Catalog.Delete');
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    }
  }

  int _getCategoriesCount() {
    final categories = _catalogItems
        .map((item) => item['category'] as String? ?? 'Без категории')
        .toSet();
    return categories.length;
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
          title: const Text('Каталог товаров и услуг'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadCatalogItems,
              tooltip: 'Обновить',
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _addOrEditCatalogItem(),
              tooltip: 'Добавить позицию',
            ),
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ExcelImportScreen(),
                  ),
                );
              },
              tooltip: 'Импорт Excel',
            ),
          ],
        ),
        body: Row(
          children: [
            // Боковая панель для desktop
            AdaptiveSidebar(
              currentRoute: currentRoute,
              itemCount: _catalogItems.length,
              additionalStats: 'Категорий: ${_getCategoriesCount()}',
            ),
            // Основной контент
            Expanded(
              child: Column(
                children: [
                  // Поиск и фильтры
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Поиск
                        TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            labelText: 'Поиск товаров',
                            hintText: 'Введите название товара...',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Фильтр по категориям
                        _buildCategoryFilter(),
                      ],
                    ),
                  ),

                  // Список товаров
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
          title: const Text('Каталог товаров и услуг'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadCatalogItems,
              tooltip: 'Обновить',
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _addOrEditCatalogItem(),
              tooltip: 'Добавить позицию',
            ),
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ExcelImportScreen(),
                  ),
                );
              },
              tooltip: 'Импорт Excel',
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
          itemCount: _catalogItems.length,
          additionalStats: 'Категорий: ${_getCategoriesCount()}',
          onMenuTap: () => Scaffold.of(context).openDrawer(),
        ),
        body: Row(
          children: [
            // Боковая панель для tablet (уже)
            SizedBox(
              width: 200,
              child: AdaptiveSidebar(
                currentRoute: currentRoute,
                itemCount: _catalogItems.length,
                additionalStats: 'Категорий: ${_getCategoriesCount()}',
              ),
            ),
            // Основной контент
            Expanded(
              child: Column(
                children: [
                  // Поиск и фильтры
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Поиск
                        TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            labelText: 'Поиск товаров',
                            hintText: 'Введите название товара...',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Фильтр по категориям
                        _buildCategoryFilter(),
                      ],
                    ),
                  ),

                  // Список товаров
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
          title: const Text('Каталог товаров и услуг'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadCatalogItems,
              tooltip: 'Обновить',
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _addOrEditCatalogItem(),
              tooltip: 'Добавить позицию',
            ),
            IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ExcelImportScreen(),
                  ),
                );
              },
              tooltip: 'Импорт Excel',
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
          itemCount: _catalogItems.length,
          additionalStats: 'Категорий: ${_getCategoriesCount()}',
          onMenuTap: () => Scaffold.of(context).openDrawer(),
        ),
        body: Column(
          children: [
            // Поиск и фильтры
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Поиск
                  TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Поиск товаров',
                      hintText: 'Введите название товара...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Фильтр по категориям
                  _buildCategoryFilter(),
                ],
              ),
            ),

            // Список товаров
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _addOrEditCatalogItem(),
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
              icon: Icon(Icons.inventory),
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

  Widget _buildCategoryFilter() {
    final categories = ['Все', ..._catalogItems
        .map((item) => item['category'] as String? ?? 'Без категории')
        .toSet()
        .toList()..sort()];

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == _selectedCategory;
          
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = category;
                });
                _filterItems();
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Загрузка каталога...');
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Ошибка загрузки каталога',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadCatalogItems,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_filteredItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inventory_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'Товары не найдены',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.trim().isEmpty ? 'Добавьте первую позицию в каталог' : 'Попробуйте изменить параметры поиска или фильтры',
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _addOrEditCatalogItem(),
              icon: const Icon(Icons.add),
              label: const Text('Добавить позицию'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCatalogItems,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _filteredItems.length,
        itemBuilder: (context, index) {
          final item = _filteredItems[index];
          return _CatalogItemCard(
            item: item,
            onEdit: () => _addOrEditCatalogItem(item: item),
            onDelete: () => _deleteCatalogItem(item),
          );
        },
      ),
    );
  }
}

class _CatalogItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CatalogItemCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final name = item['name'] ?? 'Без названия';
    final category = item['category'] ?? 'Без категории';
    final unit = item['unit'] ?? 'шт.';
    final price = double.tryParse(item['price']?.toString() ?? '') ?? 0.0;
    final description = item['description'] ?? '';

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getCategoryColor(category),
          child: Icon(
            _getCategoryIcon(category),
            color: Colors.white,
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${price.toStringAsFixed(2)} ₽',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            Text(
              '/ $unit',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        onTap: onEdit,
        onLongPress: () async {
          final action = await showMenu<String>(
            context: context,
            position: const RelativeRect.fromLTRB(200, 200, 0, 0),
            items: const [
              PopupMenuItem(value: 'edit', child: Text('Редактировать')),
              PopupMenuItem(value: 'delete', child: Text('Удалить')),
            ],
          );
          if (action == 'edit') {
            onEdit();
          } else if (action == 'delete') {
            onDelete();
          }
        },
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'потолки':
        return Colors.blue;
      case 'услуги':
        return Colors.green;
      case 'комплектующие':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'потолки':
        return Icons.roofing;
      case 'услуги':
        return Icons.build;
      case 'комплектующие':
        return Icons.hardware;
      default:
        return Icons.category;
    }
  }
}
