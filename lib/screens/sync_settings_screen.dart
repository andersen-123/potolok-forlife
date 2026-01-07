import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;

import '../core/utils/logger.dart';
import '../data/services/database_service.dart';

class SyncSettingsScreen extends StatefulWidget {
  const SyncSettingsScreen({super.key});

  @override
  State<SyncSettingsScreen> createState() => _SyncSettingsScreenState();
}

class _SyncSettingsScreenState extends State<SyncSettingsScreen> {
  bool _isExporting = false;
  bool _isImporting = false;
  String _lastSyncPath = '';
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _loadLastSyncPath();
  }

  Future<void> _loadLastSyncPath() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _lastSyncPath = prefs.getString('sync.last_path') ?? '';
      });
    } catch (e) {
      AppLogger.error('Failed to load last sync path', error: e, tag: 'Sync');
    }
  }

  Future<void> _saveLastSyncPath(String path) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sync.last_path', path);
      setState(() {
        _lastSyncPath = path;
      });
    } catch (e) {
      AppLogger.error('Failed to save last sync path', error: e, tag: 'Sync');
    }
  }

  Future<void> _exportData() async {
    if (_isExporting) return;

    try {
      setState(() {
        _isExporting = true;
        _statusMessage = 'Выбор папки для экспорта...';
      });

      final String? selectedDirectory = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Выберите папку для экспорта данных',
        initialDirectory: _lastSyncPath.isNotEmpty ? _lastSyncPath : null,
      );

      if (selectedDirectory == null) {
        setState(() {
          _isExporting = false;
          _statusMessage = '';
        });
        return;
      }

      await _saveLastSyncPath(selectedDirectory);

      setState(() {
        _statusMessage = 'Сбор данных...';
      });

      final db = DatabaseService();
      final exportData = {
        'version': '1.0',
        'exported_at': DateTime.now().toIso8601String(),
        'proposals': await db.getProposals(),
        'clients': await db.getClients(),
        'catalog_items': await db.getCatalogItems(),
      };

      setState(() {
        _statusMessage = 'Сохранение файла...';
      });

      final fileName = 'potolok_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final filePath = path.join(selectedDirectory, fileName);
      final file = File(filePath);
      
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(exportData),
        encoding: utf8,
      );

      setState(() {
        _isExporting = false;
        _statusMessage = 'Данные успешно экспортированы: $fileName';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Экспорт завершен: $fileName'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Export failed', error: e, stackTrace: stackTrace, tag: 'Sync');
      
      setState(() {
        _isExporting = false;
        _statusMessage = 'Ошибка экспорта: $e';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка экспорта: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _importData() async {
    if (_isImporting) return;

    try {
      setState(() {
        _isImporting = true;
        _statusMessage = 'Выбор файла для импорта...';
      });

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        initialDirectory: _lastSyncPath.isNotEmpty ? _lastSyncPath : null,
      );

      if (result == null || result.files.single.path == null) {
        setState(() {
          _isImporting = false;
          _statusMessage = '';
        });
        return;
      }

      final file = File(result.files.single.path!);
      await _saveLastSyncPath(path.dirname(file.path));

      setState(() {
        _statusMessage = 'Чтение файла...';
      });

      final content = await file.readAsString(encoding: utf8);
      final importData = jsonDecode(content) as Map<String, dynamic>;

      setState(() {
        _statusMessage = 'Проверка формата...';
      });

      if (!_validateImportData(importData)) {
        throw Exception('Некорректный формат файла импорта');
      }

      final confirmed = await _showImportConfirmDialog(importData);
      if (!confirmed) {
        setState(() {
          _isImporting = false;
          _statusMessage = '';
        });
        return;
      }

      setState(() {
        _statusMessage = 'Импорт данных...';
      });

      await _performImport(importData);

      setState(() {
        _isImporting = false;
        _statusMessage = 'Импорт успешно завершен';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Импорт завершен успешно'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error('Import failed', error: e, stackTrace: stackTrace, tag: 'Sync');
      
      setState(() {
        _isImporting = false;
        _statusMessage = 'Ошибка импорта: $e';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка импорта: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  bool _validateImportData(Map<String, dynamic> data) {
    return data.containsKey('version') &&
           data.containsKey('proposals') &&
           data.containsKey('clients') &&
           data.containsKey('catalog_items');
  }

  Future<bool> _showImportConfirmDialog(Map<String, dynamic> importData) async {
    final proposals = importData['proposals'] as List? ?? [];
    final clients = importData['clients'] as List? ?? [];
    final catalogItems = importData['catalog_items'] as List? ?? [];

    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Подтверждение импорта'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Будет импортировано:'),
            const SizedBox(height: 8),
            Text('• Коммерческих предложений: ${proposals.length}'),
            Text('• Клиентов: ${clients.length}'),
            Text('• Товаров каталога: ${catalogItems.length}'),
            const SizedBox(height: 16),
            const Text(
              'Внимание! Существующие данные могут быть заменены.',
              style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
            ),
          ],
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

  Future<void> _performImport(Map<String, dynamic> importData) async {
    final db = DatabaseService();

    final proposals = importData['proposals'] as List? ?? [];
    final clients = importData['clients'] as List? ?? [];
    final catalogItems = importData['catalog_items'] as List? ?? [];

    for (final client in clients.cast<Map<String, dynamic>>()) {
      try {
        await db.insertClient(client);
      } catch (e) {
        AppLogger.warning('Failed to import client: $e', tag: 'Sync');
      }
    }

    for (final item in catalogItems.cast<Map<String, dynamic>>()) {
      try {
        await db.insertCatalogItem(item);
      } catch (e) {
        AppLogger.warning('Failed to import catalog item: $e', tag: 'Sync');
      }
    }

    for (final proposal in proposals.cast<Map<String, dynamic>>()) {
      try {
        final positions = proposal['positions'] as List? ?? [];
        final proposalData = Map<String, dynamic>.from(proposal);
        proposalData.remove('positions');
        
        final proposalId = await db.insertProposal(proposalData);
        
        for (final position in positions.cast<Map<String, dynamic>>()) {
          final positionData = Map<String, dynamic>.from(position);
          positionData['proposal_id'] = proposalId;
          await db.insertPosition(positionData);
        }
      } catch (e) {
        AppLogger.warning('Failed to import proposal: $e', tag: 'Sync');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Синхронизация данных'),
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
                      'Резервное копирование',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Экспортируйте все данные (КП, клиенты, каталог) в JSON файл для резервного копирования или переноса на другое устройство.',
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isExporting ? null : _exportData,
                        icon: _isExporting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.upload_file),
                        label: Text(_isExporting ? 'Экспорт...' : 'Экспортировать данные'),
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
                      'Восстановление данных',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Импортируйте данные из ранее созданного резервного файла. Существующие данные могут быть заменены.',
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isImporting ? null : _importData,
                        icon: _isImporting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.download),
                        label: Text(_isImporting ? 'Импорт...' : 'Импортировать данные'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_lastSyncPath.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(Icons.folder_open),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Последняя папка: $_lastSyncPath',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (_statusMessage.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                color: _statusMessage.contains('Ошибка') ? Colors.red.shade50 : Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        _statusMessage.contains('Ошибка') ? Icons.error : Icons.info,
                        color: _statusMessage.contains('Ошибка') ? Colors.red : Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusMessage,
                          style: TextStyle(
                            color: _statusMessage.contains('Ошибка') ? Colors.red : Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
