import 'package:flutter/material.dart';
import '../data/services/excel_parser_service.dart';

class ExcelImportScreen extends StatefulWidget {
  const ExcelImportScreen({super.key});

  @override
  State<ExcelImportScreen> createState() => _ExcelImportScreenState();
}

class _ExcelImportScreenState extends State<ExcelImportScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Импорт Excel'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Импорт прайс-листа',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Загрузите товары из Excel файла (.xlsx, .xls) в каталог.\n\n'
                      'Ожидаемая структура файла:\n'
                      '• Колонка A: Наименование товара (обязательно)\n'
                      '• Колонка B: Категория (необязательно)\n'
                      '• Колонка C: Единица измерения (обязательно)\n'
                      '• Колонка D: Цена (обязательно)\n'
                      '• Колонка E: Описание (необязательно)\n'
                      '• Колонка F: Изображение (необязательно)\n'
                      '• Колонка G: Артикул (необязательно)',
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => ExcelParserService.importPriceList(context),
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Выбрать Excel файл'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Инструкция',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Подготовьте Excel файл с товарами\n'
                      '2. Нажмите "Выбрать Excel файл"\n'
                      '3. Проверьте предпросмотр данных\n'
                      '4. Подтвердите импорт\n\n'
                      'Все существующие товары с таким же названием будут обновлены.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
