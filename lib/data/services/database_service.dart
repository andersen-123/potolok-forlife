import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/utils/logger.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  Database? _database;
  final String _databaseName = 'potolok_forlife.db';
  final int _databaseVersion = 5;

  DatabaseService._internal();
  
  factory DatabaseService() => _instance;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<String> getDatabasePath() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    return join(documentsDirectory.path, _databaseName);
  }

  Future<void> closeDatabase() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
    }
    _database = null;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Создаем таблицы
    await db.execute('''
      CREATE TABLE proposals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        object_name TEXT NOT NULL,
        customer_name TEXT,
        customer_phone TEXT,
        customer_address TEXT,
        rooms_count INTEGER NOT NULL DEFAULT 1,
        area REAL,
        price_per_meter REAL,
        total_amount REAL,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
      
    await db.execute('''
      CREATE TABLE positions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        proposal_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        unit TEXT NOT NULL,
        price REAL NOT NULL,
        quantity REAL NOT NULL DEFAULT 0,
        amount REAL NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE CASCADE
      )
    ''');
      
    await db.execute('''
      CREATE TABLE manual_positions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        proposal_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        quantity REAL NOT NULL DEFAULT 0,
        unit TEXT NOT NULL,
        price_per_unit REAL NOT NULL,
        discount_percent REAL NOT NULL DEFAULT 0,
        note TEXT,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (proposal_id) REFERENCES proposals (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE catalog_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        unit TEXT NOT NULL,
        price REAL NOT NULL,
        category TEXT DEFAULT 'Основные',
        description TEXT,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        note TEXT,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
      
    // Вставляем базовые данные
    await _insertDefaultCatalog(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS clients (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          phone TEXT,
          address TEXT,
          note TEXT,
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
          updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      ''');
    }

    if (oldVersion < 3) {
      // Add missing columns to catalog_items for older databases.
      final columns = await db.rawQuery("PRAGMA table_info(catalog_items)");
      final existing = columns
          .map((row) => (row['name'] ?? '').toString())
          .toSet();

      if (!existing.contains('description')) {
        await db.execute("ALTER TABLE catalog_items ADD COLUMN description TEXT");
      }
      if (!existing.contains('updated_at')) {
        await db.execute(
          "ALTER TABLE catalog_items ADD COLUMN updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP",
        );
      }
    }

    if (oldVersion < 4) {
      // Add customer_address column to proposals table
      final columns = await db.rawQuery("PRAGMA table_info(proposals)");
      final existing = columns
          .map((row) => (row['name'] ?? '').toString())
          .toSet();

      if (!existing.contains('customer_address')) {
        await db.execute("ALTER TABLE proposals ADD COLUMN customer_address TEXT");
      }
    }

    if (oldVersion < 5) {
      // Add rooms_count column to proposals table
      final columns = await db.rawQuery("PRAGMA table_info(proposals)");
      final existing = columns
          .map((row) => (row['name'] ?? '').toString())
          .toSet();

      if (!existing.contains('rooms_count')) {
        await db.execute("ALTER TABLE proposals ADD COLUMN rooms_count INTEGER NOT NULL DEFAULT 1");
      }
    }
  }

  Future<void> _insertDefaultCatalog(Database db) async {
    final catalogItems = [
      {'name': 'Полотно MSD Premium белое матовое с установкой', 'unit': 'м²', 'price': 610.0, 'category': 'Полотна'},
      {'name': 'Профиль стеновой/потолочный гарпунный с установкой', 'unit': 'м.п.', 'price': 310.0, 'category': 'Профили'},
      {'name': 'Вставка по периметру гарпунная', 'unit': 'м.п.', 'price': 220.0, 'category': 'Профили'},
      {'name': 'Монтаж закладных под световое оборудование, установка светильников', 'unit': 'шт.', 'price': 780.0, 'category': 'Монтаж'},
      {'name': 'Монтаж закладных под сдвоенное световое оборудование, установка светильников', 'unit': 'шт.', 'price': 1350.0, 'category': 'Монтаж'},
      {'name': 'Монтаж закладной и установка вентелятора', 'unit': 'шт.', 'price': 1300.0, 'category': 'Монтаж'},
      {'name': 'Монтаж закладных под потолочный карниз', 'unit': 'м.п.', 'price': 650.0, 'category': 'Монтаж'},
      {'name': 'Установка потолочного карниза', 'unit': 'м.п.', 'price': 270.0, 'category': 'Монтаж'},
      {'name': 'Установка разделителей', 'unit': 'м.п.', 'price': 1700.0, 'category': 'Монтаж'},
      {'name': 'Монтаж закладных под встраиваемые шкафы', 'unit': 'м.п.', 'price': 1100.0, 'category': 'Монтаж'},
      {'name': 'Монтаж шторных карнизов (ПК-15) двухрядный', 'unit': 'м.п.', 'price': 4000.0, 'category': 'Карнизы'},
      {'name': 'Монтаж шторных карнизов (ПК-5) трехрядный', 'unit': 'м.п.', 'price': 4500.0, 'category': 'Карнизы'},
      {'name': 'Работы по керамической плитке/керамограниту', 'unit': 'м.п.', 'price': 400.0, 'category': 'Доп. работы'},
      {'name': 'Установка вентиляционной решетки', 'unit': 'шт.', 'price': 600.0, 'category': 'Монтаж'},
      {'name': 'Монтаж "парящего" потолка с установкой светодиодной ленты', 'unit': 'м.п.', 'price': 1600.0, 'category': 'Дизайн'},
      {'name': 'Монтаж потолка системы "EuroKRAAB"', 'unit': 'м.п.', 'price': 1600.0, 'category': 'Дизайн'},
      {'name': 'Монтаж световых линий с установкой светодиодной ленты', 'unit': 'м.п.', 'price': 3400.0, 'category': 'Дизайн'},
      {'name': 'Монтаж открытой ниши с поворотом полотна', 'unit': 'м.п.', 'price': 3000.0, 'category': 'Дизайн'},
      {'name': 'Монтаж перехода уровня', 'unit': 'м.п.', 'price': 3700.0, 'category': 'Дизайн'},
      {'name': 'Монтаж закладных под трековое освещение (встраиваемые)', 'unit': 'м.п.', 'price': 3400.0, 'category': 'Освещение'},
      {'name': 'Монтаж закладных под трековое освещение (накладные)', 'unit': 'м.п.', 'price': 1100.0, 'category': 'Освещение'},
    ];
    
    for (final item in catalogItems) {
      await db.insert(
        'catalog_items',
        {
          ...item,
          'created_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<List<Map<String, dynamic>>> getProposals() async {
    final db = await database;
    final result = await db.query('proposals', orderBy: 'created_at DESC');
    return List<Map<String, dynamic>>.from(result);
  }

  Future<Map<String, dynamic>?> getProposal(int id) async {
    final db = await database;
    final result = await db.query('proposals', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }

  Future<List<Map<String, dynamic>>> getPositions(int proposalId) async {
    final db = await database;
    final result = await db.query(
      'positions',
      where: 'proposal_id = ?',
      whereArgs: [proposalId],
      orderBy: 'created_at DESC',
    );
    return List<Map<String, dynamic>>.from(result);
  }

  Future<List<Map<String, dynamic>>> getManualPositions(int proposalId) async {
    final db = await database;
    final result = await db.query(
      'manual_positions',
      where: 'proposal_id = ?',
      whereArgs: [proposalId],
      orderBy: 'created_at DESC',
    );
    return List<Map<String, dynamic>>.from(result);
  }

  Future<int> insertProposal(Map<String, dynamic> proposal) async {
    try {
      AppLogger.info('Inserting new proposal', tag: 'DatabaseService');
      final db = await database;
      proposal['created_at'] = DateTime.now().toIso8601String();
      proposal['updated_at'] = proposal['created_at'];
      
      final id = await db.insert('proposals', proposal);
      AppLogger.info('Proposal inserted with ID: $id', tag: 'DatabaseService');
      return id;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to insert proposal: $e', 
        tag: 'DatabaseService', error: e, stackTrace: stackTrace);
      throw Exception('Не удалось сохранить коммерческое предложение: ${e.toString()}');
    }
  }

  Future<void> clearAllData() async {
    try {
      AppLogger.info('Clearing all data', tag: 'DatabaseService');
      
      final db = await database;
      
      // Clear tables in correct order to avoid foreign key constraints
      await db.delete('manual_positions');
      await db.delete('positions');
      await db.delete('proposals');
      await db.delete('catalog_items');
      await db.delete('clients');
      
      AppLogger.info('All data cleared successfully', tag: 'DatabaseService');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to clear all data: $e', 
        tag: 'DatabaseService', error: e, stackTrace: stackTrace);
      throw Exception('Ошибка при очистке базы данных: ${e.toString()}');
    }
  }

  Future<int> insertPosition(Map<String, dynamic> position) async {
    final db = await database;
    position['created_at'] = DateTime.now().toIso8601String();
    position['updated_at'] = position['created_at'];
    
    return await db.insert('positions', position);
  }

  Future<void> replacePositionsForProposal(
    int proposalId,
    List<Map<String, dynamic>> positions,
  ) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'positions',
        where: 'proposal_id = ?',
        whereArgs: [proposalId],
      );

      for (final rawPosition in positions) {
        final quantity = (rawPosition['quantity'] ?? 0).toDouble();
        final price = (rawPosition['price'] ?? 0).toDouble();
        final amount = (rawPosition['amount'] ?? (quantity * price)).toDouble();

        final positionToInsert = <String, dynamic>{
          ...rawPosition,
          'id': null,
          'proposal_id': proposalId,
          'quantity': quantity,
          'price': price,
          'amount': amount,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        };
        positionToInsert.removeWhere((key, value) => value == null);

        await txn.insert('positions', positionToInsert);
      }
    });
  }

  Future<int> insertManualPosition(Map<String, dynamic> position) async {
    final db = await database;
    position['created_at'] = DateTime.now().toIso8601String();
    position['updated_at'] = position['created_at'];
    
    return await db.insert('manual_positions', position);
  }

  Future<int> updateProposal(Map<String, dynamic> proposal) async {
    final db = await database;
    proposal['updated_at'] = DateTime.now().toIso8601String();
    
    return await db.update(
      'proposals',
      proposal,
      where: 'id = ?',
      whereArgs: [proposal['id']],
    );
  }

  Future<int> updatePosition(Map<String, dynamic> position) async {
    final db = await database;
    position['updated_at'] = DateTime.now().toIso8601String();
    
    return await db.update(
      'positions',
      position,
      where: 'id = ?',
      whereArgs: [position['id']],
    );
  }

  Future<int> updateManualPosition(Map<String, dynamic> position) async {
    final db = await database;
    position['updated_at'] = DateTime.now().toIso8601String();
    
    return await db.update(
      'manual_positions',
      position,
      where: 'id = ?',
      whereArgs: [position['id']],
    );
  }

  Future<int> deleteProposal(int proposalId) async {
    final db = await database;
    return await db.delete('proposals', where: 'id = ?', whereArgs: [proposalId]);
  }

  Future<int> deletePosition(int positionId) async {
    final db = await database;
    return await db.delete('positions', where: 'id = ?', whereArgs: [positionId]);
  }

  Future<int> deleteManualPosition(int positionId) async {
    final db = await database;
    return await db.delete('manual_positions', where: 'id = ?', whereArgs: [positionId]);
  }

  Future<List<Map<String, dynamic>>> getCatalogItems() async {
    final db = await database;
    final result = await db.query(
      'catalog_items',
      orderBy: 'category, name',
    );
    return List<Map<String, dynamic>>.from(result);
  }

  Future<List<Map<String, dynamic>>> getClients({String? query}) async {
    final db = await database;

    if (query == null || query.trim().isEmpty) {
      final result = await db.query('clients', orderBy: 'name');
      return List<Map<String, dynamic>>.from(result);
    }

    final q = '%${query.trim()}%';
    final result = await db.query(
      'clients',
      where: 'name LIKE ? OR phone LIKE ?',
      whereArgs: [q, q],
      orderBy: 'name',
    );
    return List<Map<String, dynamic>>.from(result);
  }

  Future<int> insertClient(Map<String, dynamic> client) async {
    try {
      AppLogger.info('Inserting new client', tag: 'DatabaseService');
      final db = await database;
      client['created_at'] = DateTime.now().toIso8601String();
      client['updated_at'] = client['created_at'];
      return await db.insert('clients', client);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to insert client: $e',
          tag: 'DatabaseService', error: e, stackTrace: stackTrace);
      throw Exception('Не удалось сохранить клиента: ${e.toString()}');
    }
  }

  Future<int> updateClient(Map<String, dynamic> client) async {
    try {
      final db = await database;
      client['updated_at'] = DateTime.now().toIso8601String();
      return await db.update(
        'clients',
        client,
        where: 'id = ?',
        whereArgs: [client['id']],
      );
    } catch (e, stackTrace) {
      AppLogger.error('Failed to update client: $e',
          tag: 'DatabaseService', error: e, stackTrace: stackTrace);
      throw Exception('Не удалось обновить клиента: ${e.toString()}');
    }
  }

  Future<int> deleteClient(int clientId) async {
    try {
      final db = await database;
      return await db.delete('clients', where: 'id = ?', whereArgs: [clientId]);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete client: $e',
          tag: 'DatabaseService', error: e, stackTrace: stackTrace);
      throw Exception('Не удалось удалить клиента: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getCatalogItemsByCategory(String category) async {
    final db = await database;
    final result = await db.query(
      'catalog_items',
      where: category == 'Все' ? null : 'category = ?',
      whereArgs: category == 'Все' ? null : [category],
      orderBy: 'name',
    );
    return List<Map<String, dynamic>>.from(result);
  }

  Future<List<String>> getCategories() async {
    final db = await database;
    final result = await db.rawQuery('SELECT DISTINCT category FROM catalog_items ORDER BY category');
    return List<String>.from(result.map((row) => row['category'] as String));
  }

  Future<void> insertCatalogItems(List<Map<String, dynamic>> items) async {
    final db = await database;
    final batch = db.batch();
    
    for (final item in items) {
      batch.insert('catalog_items', {
        'name': item['name'],
        'category': item['category'] ?? 'Без категории',
        'price': item['price'],
        'unit': item['unit'] ?? 'шт',
        'description': item['description'],
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
    
    await batch.commit(noResult: true);
  }

  Future<void> insertCatalogItem(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert('catalog_items', {
      'name': item['name'],
      'category': item['category'] ?? 'Без категории',
      'price': item['price'],
      'unit': item['unit'] ?? 'шт',
      'description': item['description'],
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<int> updateCatalogItem(Map<String, dynamic> item) async {
    try {
      final db = await database;
      item['updated_at'] = DateTime.now().toIso8601String();
      return await db.update(
        'catalog_items',
        item,
        where: 'id = ?',
        whereArgs: [item['id']],
      );
    } catch (e, stackTrace) {
      AppLogger.error('Failed to update catalog item: $e',
          tag: 'DatabaseService', error: e, stackTrace: stackTrace);
      throw Exception('Не удалось обновить позицию каталога: ${e.toString()}');
    }
  }

  Future<int> deleteCatalogItem(int itemId) async {
    try {
      final db = await database;
      return await db.delete('catalog_items', where: 'id = ?', whereArgs: [itemId]);
    } catch (e, stackTrace) {
      AppLogger.error('Failed to delete catalog item: $e',
          tag: 'DatabaseService', error: e, stackTrace: stackTrace);
      throw Exception('Не удалось удалить позицию каталога: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getPositionsByProposal(int proposalId) async {
    final db = await database;
    final result = await db.query(
      'positions',
      where: 'proposal_id = ?',
      whereArgs: [proposalId],
      orderBy: 'created_at ASC',
    );
    return List<Map<String, dynamic>>.from(result);
  }
}
