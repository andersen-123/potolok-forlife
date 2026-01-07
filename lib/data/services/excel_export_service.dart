import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/services/database_service.dart';
import 'dart:io';

class ExcelExportService {
  static Future<String> exportProposalToExcel(int proposalId) async {
    try {
      // Получаем данные предложения
      final proposalData = await DatabaseService().getProposal(proposalId);
      final positionsData = await DatabaseService().getPositionsByProposal(proposalId);
      
      if (proposalData == null) {
        throw Exception('Коммерческое предложение не найдено');
      }

      // Создаём Excel файл
      final excel = Excel.createExcel();
      
      // Добавляем лист с информацией о предложении
      final sheet = excel['Коммерческое предложение'];
      
      // Заголовок
      sheet.appendRow([
        TextCellValue('КОММЕРЧЕСКОЕ ПРЕДЛОЖЕНИЕ'),
        TextCellValue('PotolokForLife'),
        TextCellValue('№ ${proposalData['id'] ?? ''}'),
        TextCellValue('от ${_formatDate(proposalData['created_at'])}'),
        TextCellValue(''),
      ]);
      
      // Информация о клиенте и объекте
      sheet.appendRow([TextCellValue('')]);
      sheet.appendRow([
        TextCellValue('ИНФОРМАЦИЯ О ПРЕДЛОЖЕНИИ'),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      sheet.appendRow([
        TextCellValue('Объект:'),
        TextCellValue(proposalData['object_name'] ?? 'Не указан'),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      sheet.appendRow([
        TextCellValue('Клиент:'),
        TextCellValue(proposalData['customer_name'] ?? 'Не указан'),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      sheet.appendRow([
        TextCellValue('Телефон:'),
        TextCellValue(proposalData['customer_phone'] ?? 'Не указан'),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      sheet.appendRow([
        TextCellValue('Сумма:'),
        TextCellValue('${(proposalData['total_amount'] ?? 0).toStringAsFixed(2)} ₽'),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      
      // Заголовок позиций
      sheet.appendRow([TextCellValue('')]);
      sheet.appendRow([
        TextCellValue('№'),
        TextCellValue('Наименование'),
        TextCellValue('Единица'),
        TextCellValue('Цена'),
        TextCellValue('Количество'),
        TextCellValue('Сумма'),
      ]);
      
      // Добавляем позиции
      for (int i = 0; i < positionsData.length; i++) {
        final position = positionsData[i];
        final quantity = (position['quantity'] ?? 1.0).toDouble();
        final price = (position['price'] ?? 0.0).toDouble();
        final amount = quantity * price;
        
        sheet.appendRow([
          TextCellValue((i + 1).toString()),
          TextCellValue(position['name'] ?? 'Без названия'),
          TextCellValue(position['unit'] ?? 'шт'),
          TextCellValue(price.toStringAsFixed(2)),
          TextCellValue(quantity.toStringAsFixed(2)),
          TextCellValue(amount.toStringAsFixed(2)),
        ]);
      }
      
      // Итоговая строка
      sheet.appendRow([TextCellValue('')]);
      sheet.appendRow([
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue('ИТОГО:'),
        TextCellValue('${(proposalData['total_amount'] ?? 0).toStringAsFixed(2)} ₽'),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      
      // Дополнительная информация
      sheet.appendRow([TextCellValue('')]);
      sheet.appendRow([
        TextCellValue('Компания:'),
        TextCellValue('PotolokForLife'),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      sheet.appendRow([
        TextCellValue('Телефон:'),
        TextCellValue('+7 (XXX) XXX-XX-XX'),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      sheet.appendRow([
        TextCellValue('Email:'),
        TextCellValue('info@potolokforlife.ru'),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      
      // Сохраняем файл
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'commercial_proposal_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      
      await file.writeAsBytes(excel.save()!);
      
      return filePath;
    } catch (e) {
      throw Exception('Ошибка при экспорте в Excel: $e');
    }
  }
  
  static String _formatDate(String? dateString) {
    if (dateString == null) return '';
    
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
