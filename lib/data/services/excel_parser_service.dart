import 'dart:io';
import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/logger.dart';
import 'database_service.dart';

enum ExcelImportType { priceList, catalog }

class ExcelImportData {
  final String name;
  final String? category;
  final String unit;
  final double price;
  final String? description;
  final String? image;
  final String? article;

  ExcelImportData({
    required this.name,
    this.category,
    required this.unit,
    required this.price,
    this.description,
    this.image,
    this.article,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category ?? 'Без категории',
      'unit': unit,
      'price': price,
      'description': description,
      'image': image,
      'article': article,
      'created_at': DateTime.now().toIso8601String(),
    };
  }
}

class ExcelParserService {
  static Future<List<ExcelImportData>> parseExcelFile(String filePath) async {
    try {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      final excel = Excel.decodeBytes(bytes);

      final List<ExcelImportData> items = [];

      for (final table in excel.tables.keys) {
        final sheet = excel.tables[table]!;
        AppLogger.info('Processing sheet: $table with ${sheet.maxRows} rows', tag: 'Excel');

        // Пропускаем заголовок (первую строку)
        for (int row = 1; row < sheet.maxRows; row++) {
          try {
            final item = _parseRow(sheet, row);
            if (item != null) {
              items.add(item);
            }
          } catch (e) {
            AppLogger.warning('Failed to parse row $row: $e', tag: 'Excel');
          }
        }
      }

      AppLogger.info('Parsed ${items.length} items from Excel', tag: 'Excel');
      return items;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to parse Excel file', error: e, stackTrace: stackTrace, tag: 'Excel');
      rethrow;
    }
  }

  static ExcelImportData? _parseRow(Sheet sheet, int row) {
    // Получаем значения ячеек
    final name = _getCellValue(sheet, CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row));
    final category = _getCellValue(sheet, CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row));
    final unit = _getCellValue(sheet, CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row));
    final price = _getCellValue(sheet, CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row));
    final description = _getCellValue(sheet, CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row));
    final image = _getCellValue(sheet, CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row));
    final article = _getCellValue(sheet, CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row));

    // Проверяем обязательные поля
    if (name.isEmpty) return null;

    // Парсим цену
    double parsedPrice = 0.0;
    if (price.isNotEmpty) {
      final cleanPrice = price.replaceAll(RegExp(r'[^0-9.,]'), '').replaceAll(',', '.');
      parsedPrice = double.tryParse(cleanPrice) ?? 0.0;
    }

    if (parsedPrice <= 0) return null;

    return ExcelImportData(
      name: name.trim(),
      category: category.trim().isNotEmpty ? category.trim() : null,
      unit: unit.trim().isNotEmpty ? unit.trim() : 'шт.',
      price: parsedPrice,
      description: description.trim().isNotEmpty ? description.trim() : null,
      image: image.trim().isNotEmpty ? image.trim() : null,
      article: article.trim().isNotEmpty ? article.trim() : null,
    );
  }

  static String _getCellValue(Sheet sheet, CellIndex index) {
    final cell = sheet.cell(index);
    final value = cell.value;
    
    if (value == null) return '';
    
    // Обрабатываем разные типы данных
    switch (value.runtimeType) {
      case String:
        return value as String;
      case int:
      case double:
        return value.toString();
      default:
        return value.toString();
    }
  }

  static Future<void> importPriceList(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
        allowMultiple: false,
      );

      if (result == null || result.files.single.path == null) return;

      final filePath = result.files.single.path!;
      AppLogger.info('Selected Excel file: $filePath', tag: 'Excel');

      // Показываем индикатор загрузки
      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Загрузка прайс-листа...'),
            ],
          ),
        ),
      );

      final items = await parseExcelFile(filePath);

      // Закрываем индикатор загрузки
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (items.isEmpty) {
        if (context.mounted) {
          _showErrorDialog(context, 'Файл не содержит данных для импорта');
        }
        return;
      }

      // Показываем предпросмотр
      if (context.mounted) {
        final confirmed = await _showPreviewDialog(context, items);
        if (!confirmed) return;
      }

      // Импортируем данные
      await _importItems(items);

      // Сохраняем путь файла для истории
      await _saveImportHistory(filePath, 'price_list');

      if (context.mounted) {
        _showSuccessDialog(context, items.length);
      }
    } catch (e, stackTrace) {
      AppLogger.error('Excel import failed', error: e, stackTrace: stackTrace, tag: 'Excel');
      
      if (context.mounted) {
        _showErrorDialog(context, 'Ошибка при импорте: $e');
      }
    }
  }

  static Future<void> _importItems(List<ExcelImportData> items) async {
    final db = DatabaseService();
    
    for (final item in items) {
      try {
        await db.insertCatalogItem(item.toMap());
      } catch (e) {
        AppLogger.warning('Failed to import item: ${item.name}', error: e, tag: 'Excel');
      }
    }
  }

  static Future<bool> _showPreviewDialog(BuildContext context, List<ExcelImportData> items) async {
    final previewItems = items.take(10).toList();
    
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Предпросмотр импорта (${items.length} записей)'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: Column(
            children: [
              Text('Первые ${previewItems.length} записей:'),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Наименование')),
                      DataColumn(label: Text('Категория')),
                      DataColumn(label: Text('Ед.')),
                      DataColumn(label: Text('Цена')),
                      DataColumn(label: Text('Артикул')),
                    ],
                    rows: previewItems.map((item) => DataRow(
                      cells: [
                        DataCell(Text(item.name)),
                        DataCell(Text(item.category ?? '-')),
                        DataCell(Text(item.unit)),
                        DataCell(Text('${item.price.toStringAsFixed(2)} ₽')),
                        DataCell(Text(item.article ?? '-')),
                      ],
                    )).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Импортировать'),
          ),
        ],
      ),
    ) ?? false;
  }

  static void _showSuccessDialog(BuildContext context, int itemCount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Импорт завершен'),
        content: Text('Успешно импортировано $itemCount записей'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ошибка'),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static Future<void> _saveImportHistory(String filePath, String type) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = prefs.getStringList('excel_import_history') ?? [];
      
      final entry = jsonEncode({
        'path': filePath,
        'type': type,
        'date': DateTime.now().toIso8601String(),
      });
      
      history.add(entry);
      
      // Сохраняем только последние 10 записей
      if (history.length > 10) {
        history.removeAt(0);
      }
      
      await prefs.setStringList('excel_import_history', history);
    } catch (e) {
      AppLogger.warning('Failed to save import history', error: e, tag: 'Excel');
    }
  }

  static Future<List<Map<String, dynamic>>> getImportHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = prefs.getStringList('excel_import_history') ?? [];
      
      return history.map((entry) {
        final data = jsonDecode(entry) as Map<String, dynamic>;
        return {
          'path': data['path'] as String,
          'type': data['type'] as String,
          'date': DateTime.parse(data['date'] as String),
          'fileName': data['path'].split('/').last,
        };
      }).toList();
    } catch (e) {
      AppLogger.warning('Failed to get import history', error: e, tag: 'Excel');
      return [];
    }
  }

  // Ожидаемая структура Excel файла:
  // Колонка A: Наименование товара (обязательно)
  // Колонка B: Категория (необязательно)
  // Колонка C: Единица измерения (обязательно, по умолчанию "шт.")
  // Колонка D: Цена (обязательно, число)
  // Колонка E: Описание (необязательно)
  // Колонка F: Изображение (необязательно, путь или URL)
  // Колонка G: Артикул (необязательно)
}
