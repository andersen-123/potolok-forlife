import 'package:potolok_forlife/data/services/database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HtmlExportService {
  static Future<String> exportProposalToHtml(int proposalId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final companyName = prefs.getString('settings.company.name') ?? '';
      final companyPhone = prefs.getString('settings.company.phone') ?? '';
      final companyAddress = prefs.getString('settings.company.address') ?? '';

      final proposalData = await DatabaseService().getProposal(proposalId);
      final positionsData = await DatabaseService().getPositionsByProposal(proposalId);
      
      if (proposalData == null) {
        throw Exception('Коммерческое предложение не найдено');
      }

      final html = _generateHtml(
        proposalData,
        positionsData,
        companyName: companyName,
        companyPhone: companyPhone,
        companyAddress: companyAddress,
      );
      return html;
    } catch (e) {
      throw Exception('Ошибка при создании HTML: $e');
    }
  }

  static String _generateHtml(
    Map<String, dynamic> proposalData,
    List<Map<String, dynamic>> positionsData, {
    required String companyName,
    required String companyPhone,
    required String companyAddress,
  }) {
    final proposalId = proposalData['id'] ?? '';
    final createdAt = _formatDate(proposalData['created_at']);
    final objectName = proposalData['object_name'] ?? 'Не указан';
    final customerName = proposalData['customer_name'] ?? 'Не указан';
    final customerPhone = proposalData['customer_phone'] ?? 'Не указан';
    final roomsCount = proposalData['rooms_count']?.toString() ?? '1';
    final totalAmount = (proposalData['total_amount'] ?? 0.0).toStringAsFixed(2);

    final companyTitle = companyName.isNotEmpty ? companyName : 'PotolokForLife';

    return '''
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Коммерческое предложение №$proposalId</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            padding: 20px;
            background-color: #f5f5f5;
            color: #333;
        }
        
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            overflow: hidden;
        }
        
        .header {
            background: linear-gradient(135deg, #2196F3, #1976D2);
            color: white;
            padding: 30px;
            text-align: center;
        }
        
        .header h1 {
            margin: 0;
            font-size: 28px;
            font-weight: bold;
        }
        
        .header h2 {
            margin: 10px 0;
            font-size: 20px;
            font-weight: normal;
        }
        
        .header p {
            margin: 5px 0;
            font-size: 16px;
            opacity: 0.9;
        }
        
        .info-section {
            padding: 25px;
            background: #f8f9fa;
            border-left: 4px solid #2196F3;
            margin: 20px;
            border-radius: 5px;
        }
        
        .info-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 8px 0;
            border-bottom: 1px solid #e0e0e0;
        }
        
        .info-row:last-child {
            border-bottom: none;
        }
        
        .info-label {
            font-weight: bold;
            color: #666;
            min-width: 100px;
        }
        
        .info-value {
            color: #333;
            text-align: right;
        }
        
        .total-amount {
            font-size: 24px;
            font-weight: bold;
            color: #2196F3;
        }
        
        .calculation-section {
            padding: 25px;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: bold;
            color: #2196F3;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #2196F3;
        }
        
        .table {
            width: 100%;
            border-collapse: collapse;
            margin: 20px 0;
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        
        .table th {
            background: #2196F3;
            color: white;
            padding: 15px 12px;
            text-align: left;
            font-weight: bold;
            font-size: 14px;
        }
        
        .table td {
            padding: 12px;
            border-bottom: 1px solid #e0e0e0;
            font-size: 14px;
        }
        
        .table tr:last-child td {
            border-bottom: none;
        }
        
        .table tr:nth-child(even) {
            background: #f8f9fa;
        }
        
        .table tr:hover {
            background: #e3f2fd;
        }
        
        .number-cell {
            text-align: center;
            font-weight: bold;
        }
        
        .price-cell, .quantity-cell, .amount-cell {
            text-align: right;
            font-family: 'Courier New', monospace;
        }
        
        .amount-cell {
            font-weight: bold;
            color: #2196F3;
        }
        
        .footer {
            background: #f8f9fa;
            padding: 25px;
            border-top: 2px solid #2196F3;
            margin-top: 30px;
        }
        
        .footer-title {
            font-size: 18px;
            font-weight: bold;
            color: #2196F3;
            margin-bottom: 15px;
        }
        
        .contact-row {
            display: flex;
            align-items: center;
            margin: 8px 0;
        }
        
        .contact-icon {
            width: 20px;
            margin-right: 10px;
            color: #2196F3;
        }
        
        .mobile-optimized {
            display: none;
        }
        
        @media (max-width: 600px) {
            body {
                padding: 10px;
            }
            
            .container {
                border-radius: 5px;
            }
            
            .header {
                padding: 20px;
            }
            
            .header h1 {
                font-size: 22px;
            }
            
            .header h2 {
                font-size: 16px;
            }
            
            .info-section, .calculation-section {
                padding: 15px;
                margin: 10px;
            }
            
            .table {
                font-size: 12px;
            }
            
            .table th, .table td {
                padding: 8px 5px;
            }
            
            .desktop-optimized {
                display: none;
            }
            
            .mobile-optimized {
                display: block;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>КОММЕРЧЕСКОЕ ПРЕДЛОЖЕНИЕ</h1>
            <h2>$companyTitle</h2>
            <p>№ $proposalId от $createdAt</p>
            ${companyPhone.isNotEmpty ? '<p>$companyPhone</p>' : ''}
            ${companyAddress.isNotEmpty ? '<p>$companyAddress</p>' : ''}
        </div>

        <div class="info-section">
            <div class="info-row">
                <div class="info-label">📍 Объект:</div>
                <div class="info-value">$objectName</div>
            </div>
            <div class="info-row">
                <div class="info-label">👤 Клиент:</div>
                <div class="info-value">$customerName</div>
            </div>
            <div class="info-row">
                <div class="info-label">📞 Телефон:</div>
                <div class="info-value">$customerPhone</div>
            </div>
            <div class="info-row">
                <div class="info-label">🏠 Помещений:</div>
                <div class="info-value">$roomsCount</div>
            </div>
            <div class="info-row">
                <div class="info-label">💰 Сумма:</div>
                <div class="info-value total-amount">$totalAmount ₽</div>
            </div>
        </div>

        <div class="calculation-section">
            <div class="section-title">РАСЧЕТ СТОИМОСТИ</div>
            
            <div class="desktop-optimized">
                <table class="table">
                    <thead>
                        <tr>
                            <th>№</th>
                            <th>Наименование</th>
                            <th>Единица</th>
                            <th>Цена, ₽</th>
                            <th>Количество</th>
                            <th>Сумма, ₽</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${_generateTableRows(positionsData)}
                    </tbody>
                </table>
            </div>
            
            <div class="mobile-optimized">
                <table class="table">
                    <thead>
                        <tr>
                            <th>№</th>
                            <th>Наименование</th>
                            <th>Сумма, ₽</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${_generateMobileTableRows(positionsData)}
                    </tbody>
                </table>
            </div>
        </div>

        <div class="footer">
            <div class="footer-title">КОНТАКТЫ</div>
            <div class="contact-row">
                <span class="contact-icon">🏢</span>
                <span>Компания: $companyTitle</span>
            </div>
            ${companyPhone.isNotEmpty ? '<div class="contact-row"><span class="contact-icon">📞</span><span>Телефон: $companyPhone</span></div>' : ''}
            ${companyAddress.isNotEmpty ? '<div class="contact-row"><span class="contact-icon">📍</span><span>Адрес: $companyAddress</span></div>' : ''}
        </div>
    </div>
</body>
</html>
    ''';
  }

  static String _generateTableRows(List<Map<String, dynamic>> positionsData) {
    String rows = '';
    int index = 1;
    
    for (final position in positionsData) {
      final name = position['name'] ?? '';
      final unit = position['unit'] ?? '';
      final price = (position['price'] ?? 0.0).toStringAsFixed(2);
      final quantity = (position['quantity'] ?? 0.0).toStringAsFixed(2);
      final amount = (position['amount'] ?? 0.0).toStringAsFixed(2);
      
      rows += '''
                        <tr>
                            <td class="number-cell">$index</td>
                            <td>$name</td>
                            <td>$unit</td>
                            <td class="price-cell">$price</td>
                            <td class="quantity-cell">$quantity</td>
                            <td class="amount-cell">$amount</td>
                        </tr>
      ''';
      index++;
    }
    
    return rows;
  }

  static String _generateMobileTableRows(List<Map<String, dynamic>> positionsData) {
    String rows = '';
    int index = 1;
    
    for (final position in positionsData) {
      final name = position['name'] ?? '';
      final amount = (position['amount'] ?? 0.0).toStringAsFixed(2);
      
      rows += '''
                        <tr>
                            <td class="number-cell">$index</td>
                            <td>$name</td>
                            <td class="amount-cell">$amount</td>
                        </tr>
      ''';
      index++;
    }
    
    return rows;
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
