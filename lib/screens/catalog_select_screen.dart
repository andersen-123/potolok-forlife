import 'package:flutter/material.dart';
import '../core/utils/error_handler.dart';
import '../core/utils/logger.dart';
import '../core/widgets/loading_widget.dart';
import '../data/services/database_service.dart';

class CatalogSelectScreen extends StatefulWidget {
  const CatalogSelectScreen({super.key});

  @override
  State<CatalogSelectScreen> createState() => _CatalogSelectScreenState();
}

class _CatalogSelectScreenState extends State<CatalogSelectScreen> {
  List<Map<String, dynamic>> _catalogItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  bool _isLoading = true;
  String? _error;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Все';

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
      AppLogger.info('Loading catalog items for selection', tag: 'CatalogSelect');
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
      final appError = ErrorHandler.handleError(e, null, context: 'CatalogSelect.Load');
      AppLogger.error('Failed to load catalog for selection: ${appError.message}', tag: 'CatalogSelect', error: e);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = appError.message;
      });
    }
  }

  void _filterItems() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _filteredItems = _catalogItems.where((item) {
        final name = (item['name'] ?? '').toString().toLowerCase();
        final matchesSearch = query.isEmpty || name.contains(query);
        final matchesCategory = _selectedCategory == 'Все' || item['category'] == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  List<String> _getCategories() {
    final categories = {'Все'};
    for (final item in _catalogItems) {
      categories.add(item['category']?.toString() ?? 'Без категории');
    }
    return categories.toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Выбор из каталога'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCatalogItems,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Поиск товаров',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _filterItems();
                            },
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 50,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _getCategories().map((category) {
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
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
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
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadCatalogItems,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_filteredItems.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Товары не найдены', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('Попробуйте изменить параметры поиска', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _filteredItems.length,
      itemBuilder: (context, index) {
        final item = _filteredItems[index];
        return _CatalogItemCard(
          item: item,
          onSelect: () {
            Navigator.pop(context, item);
          },
        );
      },
    );
  }
}

class _CatalogItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onSelect;

  const _CatalogItemCard({
    required this.item,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final name = item['name'] ?? 'Без названия';
    final price = (item['price'] ?? 0.0).toDouble();
    final unit = item['unit'] ?? 'шт';
    final category = item['category'] ?? 'Без категории';

    return Card(
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${price.toStringAsFixed(2)} ₽ / $unit',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  Icon(
                    Icons.add_circle,
                    color: Theme.of(context).colorScheme.primary,
                    size: 28,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
