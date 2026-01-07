import 'dart:io';

import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/error_handler.dart';
import '../../core/utils/logger.dart';
import 'database_service.dart';

class PdfExportService {
  static Future<pw.MemoryImage?> _loadLogo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final templateLogoPath = prefs.getString('pdf_template.logo_path') ?? '';
      
      // Если есть кастомный логотип, используем его
      if (templateLogoPath.isNotEmpty) {
        final file = File(templateLogoPath);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          return pw.MemoryImage(bytes);
        }
      }
      
      // Иначе используем логотип Flutter из assets
      final ByteData bd = await rootBundle.load('assets/images/flutter_logo.png');
      return pw.MemoryImage(bd.buffer.asUint8List());
    } catch (e, stackTrace) {
      AppLogger.warning(
        'Failed to load logo: $e',
        tag: 'PdfExport',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  static Future<void> exportProposalToPdf(
    int proposalId, {
    bool share = false,
  }) async {
    try {
      AppLogger.info('Starting PDF export for proposal $proposalId', tag: 'PdfExport');

      final prefs = await SharedPreferences.getInstance();
      
      // Загружаем настройки шаблона PDF
      final templateCompanyName = prefs.getString('pdf_template.company_name') ?? 'Натяжные потолки на всю жизнь';
      final templateCompanyPhone = prefs.getString('pdf_template.company_phone') ?? '';
      final templateCompanyEmail = prefs.getString('pdf_template.company_email') ?? 'Potolokforlife@yandex.ru';
      final templateCompanyAddress = prefs.getString('pdf_template.company_address') ?? '';
      final templateFooterText = prefs.getString('pdf_template.footer_text') ?? '''Порядок оплаты:
1. Предоплата 50% не позднее 3-х дней до планируемой даты выполнения монтажа 1-го этапа.
2. Окончательный расчет 50% в день завершения всех работ.
Оплата за материалы из раздела "Оборудование" производиться из расчета 100% до начала выполнения работ.''';
      
      final proposalData = await DatabaseService().getProposal(proposalId);

      final objectName = proposalData?['object_name']?.toString() ?? '';
      final customerName = proposalData?['customer_name']?.toString() ?? '';
      final customerPhone = proposalData?['customer_phone']?.toString() ?? '';
      final customerAddress = proposalData?['customer_address']?.toString() ?? '';
      final roomsCount = proposalData?['rooms_count']?.toString() ?? '1';
      final createdAtRaw = proposalData?['created_at']?.toString();
      final createdAt = DateTime.tryParse(createdAtRaw ?? '') ?? DateTime.now();
      final totalAmount = (proposalData?['total_amount'] ?? 0.0) as num;
      
      final positionsData = await DatabaseService().getPositionsByProposal(proposalId);
      
      // Проверяем размер данных
      if (positionsData.length > 50) {
        AppLogger.warning(
          'Too many items (${positionsData.length}), may cause memory issues',
          tag: 'PdfExport',
        );
      }
      
      final font = await _loadCyrillicFont();
      final logoImage = await _loadLogo();
      final theme = pw.ThemeData.withFont(
        base: font,
        bold: font,
        italic: font,
        boldItalic: font,
      );
      final pdf = pw.Document(theme: theme);

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(32, 32, 32, 32),
          build: (context) {
            String fmtMoney(num value) => value.toStringAsFixed(2);
            String fmtQty(num value) => value.toStringAsFixed(2);
            String fmtDate(DateTime dt) {
              final d = dt.day.toString().padLeft(2, '0');
              final m = dt.month.toString().padLeft(2, '0');
              final y = dt.year.toString();
              return '$d.$m.$y';
            }

            final tableRows = <pw.TableRow>[
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _cell(font, '№', bold: true),
                  _cell(font, 'Наименование', bold: true),
                  _cell(font, 'Ед.', bold: true),
                  _cell(font, 'Кол-во', bold: true, alignRight: true),
                  _cell(font, 'Цена, ₽', bold: true, alignRight: true),
                  _cell(font, 'Сумма, ₽', bold: true, alignRight: true),
                  _cell(font, 'Примечание', bold: true),
                ],
              ),
            ];

            num computedTotal = 0;
            for (var i = 0; i < positionsData.length; i++) {
              final p = positionsData[i];
              final name = (p['name'] ?? '').toString();
              final unit = (p['unit'] ?? 'шт').toString();
              final quantity = (p['quantity'] ?? 0) as num;
              final price = (p['price'] ?? 0) as num;
              final amount = (p['amount'] ?? (quantity * price)) as num;
              computedTotal += amount;

              tableRows.add(
                pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: i.isEven ? PdfColors.white : PdfColors.grey50,
                  ),
                  children: [
                    _cell(font, '${i + 1}'),
                    _cell(font, name),
                    _cell(font, unit),
                    _cell(font, fmtQty(quantity), alignRight: true),
                    _cell(font, fmtMoney(price), alignRight: true),
                    _cell(font, fmtMoney(amount), alignRight: true),
                    _cell(font, ''),
                  ],
                ),
              );
            }

            return [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Логотип и информация о компании слева
                  pw.Expanded(
                    flex: 3,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        // Логотип Flutter
                        if (logoImage != null)
                          pw.Container(
                            width: 60,
                            height: 60,
                            child: pw.Image(logoImage),
                          )
                        else
                          pw.Container(
                            width: 60,
                            height: 60,
                            decoration: pw.BoxDecoration(
                              color: PdfColors.blue100,
                              border: pw.Border.all(color: PdfColors.blue300),
                              borderRadius: pw.BorderRadius.circular(8),
                            ),
                            child: pw.Center(
                              child: pw.Text(
                                'FL',
                                style: pw.TextStyle(
                                  fontSize: 20,
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColors.blue800,
                                ),
                              ),
                            ),
                          ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          templateCompanyName,
                          style: cyrillicTextStyle(font, fontSize: 14, fontWeight: pw.FontWeight.bold),
                        ),
                        pw.SizedBox(height: 4),
                        if (templateCompanyPhone.isNotEmpty)
                          pw.Text(templateCompanyPhone, style: cyrillicTextStyle(font, fontSize: 10)),
                        if (templateCompanyAddress.isNotEmpty)
                          pw.Text(templateCompanyAddress, style: cyrillicTextStyle(font, fontSize: 10)),
                        if (templateCompanyEmail.isNotEmpty)
                          pw.Text(templateCompanyEmail, style: cyrillicTextStyle(font, fontSize: 10)),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 20),
                  // Информация об объекте справа
                  pw.Expanded(
                    flex: 2,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Объект: ${objectName.isNotEmpty ? objectName : 'Квартира'}',
                          style: cyrillicTextStyle(font, fontSize: 10, fontWeight: pw.FontWeight.bold),
                        ),
                        if (customerAddress.isNotEmpty)
                          pw.Text(
                            'Адрес: $customerAddress',
                            style: cyrillicTextStyle(font, fontSize: 10),
                          ),
                        if (customerName.isNotEmpty)
                          pw.Text(
                            'Клиент: $customerName',
                            style: cyrillicTextStyle(font, fontSize: 10),
                          ),
                        if (customerPhone.isNotEmpty)
                          pw.Text(
                            'Тел.: $customerPhone',
                            style: cyrillicTextStyle(font, fontSize: 10),
                          ),
                        pw.Text(
                          'Помещений: $roomsCount',
                          style: cyrillicTextStyle(font, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Center(
                child: pw.Text(
                  'КОММЕРЧЕСКОЕ ПРЕДЛОЖЕНИЕ',
                  style: cyrillicTextStyle(font, fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  '№ $proposalId от ${fmtDate(createdAt)}',
                  style: cyrillicTextStyle(font, fontSize: 11),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Divider(height: 18),
              pw.Text(
                'Расчёт стоимости работ и материалов',
                style: cyrillicTextStyle(font, fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),
              if (positionsData.isEmpty)
                pw.Text('Позиции отсутствуют', style: cyrillicTextStyle(font, fontSize: 11))
              else
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.6),
                  columnWidths: {
                    0: const pw.FixedColumnWidth(22),
                    1: const pw.FlexColumnWidth(4.6),
                    2: const pw.FixedColumnWidth(36),
                    3: const pw.FixedColumnWidth(52),
                    4: const pw.FixedColumnWidth(62),
                    5: const pw.FixedColumnWidth(68),
                    6: const pw.FixedColumnWidth(74),
                  },
                  children: tableRows,
                ),
              pw.SizedBox(height: 14),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey400, width: 0.8),
                      color: PdfColors.grey100,
                    ),
                    child: pw.Row(
                      mainAxisSize: pw.MainAxisSize.min,
                      children: [
                        pw.Text(
                          'ИТОГО: ',
                          style: cyrillicTextStyle(font, fontSize: 12, fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          '${fmtMoney(totalAmount)} ₽',
                          style: cyrillicTextStyle(font, fontSize: 12, fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (computedTotal != totalAmount)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 6),
                  child: pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      'Сумма по позициям: ${fmtMoney(computedTotal)} ₽',
                      style: cyrillicTextStyle(font, fontSize: 9, color: PdfColors.grey700),
                    ),
                  ),
                ),
              pw.SizedBox(height: 20),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400, width: 0.8),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    ...templateFooterText.split('\n').map((line) => pw.Text(
                      line,
                      style: cyrillicTextStyle(font, fontSize: 9),
                    )).toList(),
                  ],
                ),
              ),
            ];
          },
        ),
      );

      final bytes = await pdf.save();
      final fileName = 'commercial_proposal_${DateTime.now().millisecondsSinceEpoch}.pdf';
      AppLogger.info('PDF generated successfully (bytes=${bytes.length}): $fileName', tag: 'PdfExport');

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);

      AppLogger.info(
        'PDF temp file written: path=${file.path}, size=${await file.length()}',
        tag: 'PdfExport',
      );

      bool handled = false;

      OpenResult? openResult;
      try {
        openResult = await OpenFile.open(
          file.path,
          type: 'application/pdf',
        );
        handled = openResult.type == ResultType.done;
      } catch (openError, openStack) {
        AppLogger.warning(
          'OpenFile threw exception: $openError',
          tag: 'PdfExport',
          error: openError,
          stackTrace: openStack,
        );
      }

      if (!handled && Platform.isLinux) {
        try {
          final result = await Process.run(
            'xdg-open',
            [file.path],
            runInShell: true,
          );
          handled = result.exitCode == 0;
          if (!handled) {
            AppLogger.warning(
              'xdg-open failed: exitCode=${result.exitCode}, stdout=${result.stdout}, stderr=${result.stderr}',
              tag: 'PdfExport',
            );
          }
        } catch (e, stackTrace) {
          AppLogger.warning(
            'xdg-open threw exception: $e',
            tag: 'PdfExport',
            error: e,
            stackTrace: stackTrace,
          );
        }
      }

      if (!handled) {
        AppLogger.warning(
          openResult == null
              ? 'OpenFile result is null, falling back to share'
              : 'OpenFile failed (${openResult.type}): ${openResult.message}',
          tag: 'PdfExport',
        );
        try {
          await Share.shareXFiles(
            [XFile(file.path, mimeType: 'application/pdf')],
            text: 'Коммерческое предложение',
          );
          handled = true;
        } catch (shareError, shareStack) {
          AppLogger.warning(
            'shareXFiles(path) failed, trying share from bytes: $shareError',
            tag: 'PdfExport',
            error: shareError,
            stackTrace: shareStack,
          );
          await Share.shareXFiles(
            [
              XFile.fromData(
                bytes,
                mimeType: 'application/pdf',
                name: fileName,
              ),
            ],
            text: 'Коммерческое предложение',
          );
          handled = true;
        }
      }
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to export PDF: $e',
        tag: 'PdfExport',
        error: e,
        stackTrace: stackTrace,
      );
      throw AppError(
        title: 'Экспорт PDF',
        message: 'Не удалось создать или открыть PDF. Попробуйте еще раз.',
        technicalDetails: e.toString(),
        type: ErrorType.general,
      );
    }
  }

  static Future<pw.Font> _loadCyrillicFont() async {
    try {
      final candidates = <String>[
        'assets/fonts/Roboto-Regular.ttf',
        'assets/fonts/Arial.ttf',
        'assets/fonts/FindSansPro.ttf',
        'assets/fonts/DejaVuSans.ttf',
      ];

      for (final path in candidates) {
        try {
          final ByteData bd = await rootBundle.load(path);
          return pw.Font.ttf(bd);
        } catch (_) {
          // continue
        }
      }

      throw Exception('No valid TTF font found in assets/fonts');
    } catch (e, stackTrace) {
      AppLogger.warning(
        'Failed to load DejaVuSans.ttf from assets, falling back to Helvetica: $e',
        tag: 'PdfExport',
        error: e,
        stackTrace: stackTrace,
      );
      return pw.Font.helvetica();
    }
  }

  static pw.TextStyle cyrillicTextStyle(
    pw.Font font, {
    double? fontSize,
    pw.FontWeight? fontWeight,
    PdfColor? color,
  }) {
    return pw.TextStyle(
      font: font,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static pw.Widget _cell(
    pw.Font font,
    String text, {
    bool bold = false,
    bool alignRight = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Align(
        alignment: alignRight ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        child: pw.Text(
          text,
          style: cyrillicTextStyle(
            font,
            fontSize: 10,
            fontWeight: bold ? pw.FontWeight.bold : null,
          ),
        ),
      ),
    );
  }
}
