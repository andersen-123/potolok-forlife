import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:open_file/open_file.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../data/services/database_service.dart';
import '../data/services/pdf_export_service.dart';
import '../data/services/excel_export_service.dart';
import '../data/services/html_export_service.dart';
import '../core/utils/logger.dart';
import '../core/utils/error_handler.dart';
import '../core/providers/app_settings_provider.dart';
import '../core/widgets/loading_widget.dart';
import '../core/widgets/adaptive_sidebar.dart';

class ProposalsListScreen extends ConsumerStatefulWidget {
  const ProposalsListScreen({super.key});

  @override
  ConsumerState<ProposalsListScreen> createState() => _ProposalsListScreenState();
}

class _ProposalsListScreenState extends ConsumerState<ProposalsListScreen> {
  int _currentIndex = 0;
  List<Map<String, dynamic>> _proposals = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProposals();
  }

  Future<void> _loadProposals() async {
    try {
      AppLogger.info('Loading proposals list', tag: 'ProposalsList');
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final proposals = await DatabaseService().getProposals();
      setState(() {
        _proposals = proposals;
        _isLoading = false;
      });
      AppLogger.info('Loaded ${proposals.length} proposals', tag: 'ProposalsList');
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'ProposalsList.LoadProposals');
      AppLogger.error('Failed to load proposals: ${appError.message}', 
        tag: 'ProposalsList', error: e, stackTrace: stackTrace);
      setState(() {
        _error = appError.message;
        _isLoading = false;
      });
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
        context.go('/clients');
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
          title: const Text('Коммерческие предложения'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadProposals,
              tooltip: 'Обновить',
            ),
          ],
        ),
        body: Row(
          children: [
            // Боковая панель для desktop
            AdaptiveSidebar(
              currentRoute: currentRoute,
              itemCount: _proposals.length,
            ),
            // Основной контент
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      );
    } else if (isTablet) {
      // Tablet версия с боковой панелью
      return Scaffold(
        appBar: AppBar(
          title: const Text('Коммерческие предложения'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadProposals,
              tooltip: 'Обновить',
            ),
          ],
        ),
        body: Row(
          children: [
            // Боковая панель для tablet (уже)
            SizedBox(
              width: 200,
              child: AdaptiveSidebar(
                currentRoute: currentRoute,
                itemCount: _proposals.length,
              ),
            ),
            // Основной контент
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      );
    } else {
      // Mobile версия
      return Scaffold(
        appBar: AppBar(
          title: const Text('Коммерческие предложения'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadProposals,
              tooltip: 'Обновить',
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
          itemCount: _proposals.length,
          onMenuTap: () => Scaffold.of(context).openDrawer(),
        ),
        body: _buildBody(),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.go('/proposal-edit'),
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
      return const LoadingWidget(message: 'Загрузка предложений...');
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
              _error!,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadProposals,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_proposals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.description_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'Нет коммерческих предложений',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Создайте первое предложение для начала работы',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go('/proposal-edit'),
              icon: const Icon(Icons.add),
              label: const Text('Создать КП'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProposals,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _proposals.length,
        itemBuilder: (context, index) {
          final proposal = _proposals[index];
          return ProposalCard(
            proposal: proposal,
            onTap: () => context.go('/proposal-edit?id=${proposal['id']}'),
            onDelete: () => _deleteProposal(proposal['id']),
            onExport: () => _exportProposal(proposal['id']),
          );
        },
      ),
    );
  }

  Future<void> _exportProposal(int proposalId) async {
    try {
      AppLogger.info('Starting export for proposal $proposalId', tag: 'ProposalsList');
      
      // Показываем диалог выбора формата экспорта
      final format = await showDialog<String>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Выберите формат экспорта'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('📄 PDF'),
                  subtitle: const Text('Экспорт в PDF формат'),
                  onTap: () => Navigator.of(context).pop('pdf'),
                ),
                ListTile(
                  title: const Text('📊 Excel'),
                  subtitle: const Text('Экспорт в Excel формат'),
                  onTap: () => Navigator.of(context).pop('excel'),
                ),
                ListTile(
                  title: const Text('🌐 Мессенджеры'),
                  subtitle: const Text('Отправить через WhatsApp/Telegram'),
                  onTap: () => Navigator.of(context).pop('html'),
                ),
                ListTile(
                  title: const Text('📝 Отправить текстом'),
                  subtitle: const Text('Отправить КП как текст (Telegram/WhatsApp)'),
                  onTap: () => Navigator.of(context).pop('text'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Отмена'),
              ),
            ],
          );
        },
      );

      if (format == null) return;

      // Выполняем экспорт в выбранном формате
      if (format == 'pdf') {
        AppLogger.info('=== PDF EXPORT STARTED ===', tag: 'PdfExport');
        await PdfExportService.exportProposalToPdf(proposalId);
        AppLogger.info('=== PDF EXPORT COMPLETED ===', tag: 'PdfExport');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PDF успешно создан'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else if (format == 'excel') {
        final filePath = await ExcelExportService.exportProposalToExcel(proposalId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Excel успешно создан'),
              backgroundColor: Colors.green,
            ),
          );
        }
        // Открываем файл
        await OpenFile.open(filePath);
      } else if (format == 'html') {
        AppLogger.info('=== HTML EXPORT STARTED ===', tag: 'HtmlExport');
        try {
          final htmlContent = await HtmlExportService.exportProposalToHtml(proposalId);
          await _sendHtmlEmail(htmlContent, proposalId);
          AppLogger.info('=== HTML EXPORT COMPLETED ===', tag: 'HtmlExport');
        } catch (e, stackTrace) {
          AppLogger.error('HTML export failed', error: e, stackTrace: stackTrace, tag: 'HtmlExport');
          rethrow;
        }
      } else if (format == 'text') {
        AppLogger.info('=== TEXT EXPORT STARTED ===', tag: 'TextExport');
        await _sendProposalAsText(proposalId);
        AppLogger.info('=== TEXT EXPORT COMPLETED ===', tag: 'TextExport');
      }
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'ProposalsList.ExportProposal');
      AppLogger.error('Failed to export proposal: ${appError.message}', 
        tag: 'ProposalsList', error: e, stackTrace: stackTrace);
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    }
  }

  Future<void> _sendProposalAsText(int proposalId) async {
    try {
      final appSettings = ref.read(appSettingsProvider);
      final company = appSettings.companyProfile;

      final proposalData = await DatabaseService().getProposal(proposalId);
      final items = await DatabaseService().getPositionsByProposal(proposalId);
      
      final customerName = proposalData?['customer_name'] ?? 'Клиент';
      final customerPhone = proposalData?['customer_phone'] ?? '';
      final objectName = proposalData?['object_name'] ?? 'Не указан';
      final totalAmount = (proposalData?['total_amount'] ?? 0.0).toStringAsFixed(2);
      
      final buffer = StringBuffer();
      buffer.writeln('🏢 КОММЕРЧЕСКОЕ ПРЕДЛОЖЕНИЕ');
      buffer.writeln('📱 PotolokForLife');
      buffer.writeln('📋 №$proposalId от ${_formatDate(DateTime.now().toString())}');
      buffer.writeln();
      if (company.name.isNotEmpty || company.phone.isNotEmpty || company.address.isNotEmpty) {
        buffer.writeln('🏗️ Исполнитель:');
        if (company.name.isNotEmpty) buffer.writeln('🏢 ${company.name}');
        if (company.phone.isNotEmpty) buffer.writeln('📞 ${company.phone}');
        if (company.address.isNotEmpty) buffer.writeln('📍 ${company.address}');
        buffer.writeln();
      }
      buffer.writeln('👤 Клиент: $customerName');
      buffer.writeln('📍 Объект: $objectName');
      buffer.writeln('📞 Телефон: $customerPhone');
      buffer.writeln();
      buffer.writeln('📦 Работы и материалы:');
      
      for (final item in items) {
        final name = item['name'] ?? 'Не указано';
        final unit = item['unit'] ?? 'шт';
        final quantity = ((item['quantity'] ?? 0) as num).toStringAsFixed(2);
        final price = ((item['price'] ?? 0) as num).toStringAsFixed(2);
        final total = ((item['amount'] ?? 0) as num).toStringAsFixed(2);
        buffer.writeln('  • $name — $quantity $unit × $price ₽ = $total ₽');
      }
      
      buffer.writeln();
      buffer.writeln('💰 Итого: $totalAmount ₽');
      buffer.writeln();
      if (company.name.isNotEmpty || company.phone.isNotEmpty || company.address.isNotEmpty) {
        buffer.writeln('🏢 Контакты исполнителя:');
        if (company.phone.isNotEmpty) buffer.writeln('📞 ${company.phone}');
        if (company.address.isNotEmpty) buffer.writeln('📍 ${company.address}');
        buffer.writeln();
      }
      buffer.writeln('⏰ Готовы обсудить детали в любое время!');
      
      await Share.share(buffer.toString());
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('КП отправлено как текст'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'ProposalsList.SendAsText');
      AppLogger.error('Failed to send proposal as text: ${appError.message}', 
        tag: 'ProposalsList', error: e, stackTrace: stackTrace);
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    }
  }

  Future<void> _sendHtmlEmail(String htmlContent, int proposalId) async {
    try {
      AppLogger.info('Starting HTML email export for proposal $proposalId', tag: 'HtmlExport');
      
      // Получаем данные предложения
      final proposalData = await DatabaseService().getProposal(proposalId);
      if (proposalData == null) {
        throw Exception('Коммерческое предложение не найдено');
      }
      
      final customerName = proposalData['customer_name'] ?? 'Клиент';
      final customerPhone = proposalData['customer_phone'] ?? '';
      final totalAmount = (proposalData['total_amount'] ?? 0.0).toStringAsFixed(2);
      final objectName = proposalData['object_name'] ?? 'Не указан';
      final roomsCount = proposalData['rooms_count']?.toString() ?? '1';
      
      AppLogger.info('Proposal data loaded: customer=$customerName, object=$objectName, rooms=$roomsCount', tag: 'HtmlExport');
      
      // Создаем HTML файл
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'коммерческое_предложение_№$proposalId.html';
      final htmlFile = File('${directory.path}/$fileName');
      
      AppLogger.info('Creating HTML file: ${htmlFile.path}', tag: 'HtmlExport');
      await htmlFile.writeAsString(htmlContent, encoding: utf8);
      
      if (!await htmlFile.exists()) {
        throw Exception('Не удалось создать HTML файл');
      }
      
      AppLogger.info('HTML file created successfully, size: ${await htmlFile.length()} bytes', tag: 'HtmlExport');
      
      // Формируем сообщение для мессенджера
      final message = '''
🏢 *КОММЕРЧЕСКОЕ ПРЕДЛОЖЕНИЕ*
📱 *PotolokForLife*
📋 №$proposalId от ${_formatDate(DateTime.now().toString())}

👤 *Клиент:* $customerName
📍 *Объект:* $objectName
🏠 *Помещений:* $roomsCount
📞 *Телефон:* $customerPhone
💰 *Сумма:* $totalAmount ₽

📄 *HTML файл готов к просмотру*
📂 *Файл:* $fileName

🏢 *Контакты:*
📞 +7 (XXX) XXX-XX-XX
📧 info@potolokforlife.ru
📍 г. Москва, ул. Примерная, д. 123

⏰ *Готовы обсудить детали в любое время!*
      ''';
      
      AppLogger.info('Message formatted, showing messenger dialog', tag: 'HtmlExport');
      
      // Показываем диалог выбора мессенджера
      await _showMessengerDialog(message, customerPhone, htmlFile);
      
      AppLogger.info('HTML email export completed successfully', tag: 'HtmlExport');
    } catch (e, stackTrace) {
      AppLogger.error('Error in HTML email export', error: e, stackTrace: stackTrace, tag: 'HtmlExport');
      throw Exception('Ошибка при отправке HTML: ${e.toString()}');
    }
  }
  
  Future<void> _showMessengerDialog(String message, String customerPhone, File htmlFile) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('📱 Выберите мессенджер'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.message, color: Colors.green),
                title: const Text('WhatsApp'),
                subtitle: Text(customerPhone.isNotEmpty ? customerPhone : 'Номер не указан'),
                onTap: () {
                  Navigator.of(context).pop();
                  _sendToWhatsApp(message, customerPhone);
                },
              ),
              ListTile(
                leading: const Icon(Icons.telegram, color: Colors.blue),
                title: const Text('Telegram'),
                subtitle: Text(customerPhone.isNotEmpty ? customerPhone : 'Номер не указан'),
                onTap: () {
                  Navigator.of(context).pop();
                  _sendToTelegram(message, customerPhone);
                },
              ),
              ListTile(
                leading: const Icon(Icons.sms, color: Colors.orange),
                title: const Text('SMS'),
                subtitle: Text(customerPhone.isNotEmpty ? customerPhone : 'Номер не указан'),
                onTap: () {
                  Navigator.of(context).pop();
                  _sendToSms(message, customerPhone);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share, color: Colors.purple),
                title: const Text('Поделиться файлом'),
                subtitle: const Text('Отправить HTML файл'),
                onTap: () {
                  Navigator.of(context).pop();
                  _shareHtmlFile(htmlFile);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
          ],
        );
      },
    );
  }
  
  Future<void> _sendToWhatsApp(String message, String phone) async {
    try {
      final cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
      final whatsappUrl = 'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}';
      
      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(Uri.parse(whatsappUrl), mode: LaunchMode.externalApplication);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Открыт WhatsApp для отправки')),
          );
        }
      } else {
        await _shareMessage(message);
      }
    } catch (e) {
      await _shareMessage(message);
    }
  }
  
  Future<void> _sendToTelegram(String message, String phone) async {
    try {
      final telegramUrl = 'https://t.me/share/url?url=${Uri.encodeComponent(message)}';
      
      if (await canLaunchUrl(Uri.parse(telegramUrl))) {
        await launchUrl(Uri.parse(telegramUrl), mode: LaunchMode.externalApplication);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Открыт Telegram для отправки')),
          );
        }
      } else {
        await _shareMessage(message);
      }
    } catch (e) {
      await _shareMessage(message);
    }
  }
  
  Future<void> _sendToSms(String message, String phone) async {
    try {
      final cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
      final smsUrl = 'sms:$cleanPhone?body=${Uri.encodeComponent(message)}';
      
      if (await canLaunchUrl(Uri.parse(smsUrl))) {
        await launchUrl(Uri.parse(smsUrl), mode: LaunchMode.externalApplication);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Открыт SMS для отправки')),
          );
        }
      } else {
        await _shareMessage(message);
      }
    } catch (e) {
      await _shareMessage(message);
    }
  }
  
  Future<void> _shareHtmlFile(File htmlFile) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      AppLogger.info('Sharing HTML file: ${htmlFile.path}', tag: 'HtmlExport');
      
      if (!await htmlFile.exists()) {
        throw Exception('HTML файл не найден');
      }
      
      final fileSize = await htmlFile.length();
      AppLogger.info('HTML file size: $fileSize bytes', tag: 'HtmlExport');
      
      // На Linux shareXFiles не поддерживается, используем альтернативу
      if (Platform.isLinux) {
        // Открываем файл в браузере по умолчанию
        final uri = Uri.file(htmlFile.path);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          AppLogger.info('HTML file opened in default browser', tag: 'HtmlExport');
          messenger.showSnackBar(
            const SnackBar(
              content: Text('HTML файл открыт в браузере. Можно сохранить или поделиться из браузера.'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 4),
            ),
          );
        } else {
          throw Exception('Не удалось открыть файл в браузере');
        }
      } else {
        // Для других платформ используем стандартный share
        await Share.shareXFiles([XFile(htmlFile.path)], text: 'Поделиться коммерческим предложением');
        AppLogger.info('HTML file shared successfully', tag: 'HtmlExport');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to share HTML file', error: e, stackTrace: stackTrace, tag: 'HtmlExport');
      messenger.showSnackBar(
        SnackBar(content: Text('Ошибка при отправке файла: $e')),
      );
    }
  }
  
  Future<void> _shareMessage(String message) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Share.share(message);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Ошибка при отправке сообщения: $e')),
      );
    }
  }
  
  Future<void> _deleteProposal(int proposalId) async {
    try {
      AppLogger.info('Deleting proposal $proposalId', tag: 'ProposalsList');
      await DatabaseService().deleteProposal(proposalId);
      _loadProposals();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Коммерческое предложение удалено'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'ProposalsList.DeleteProposal');
      AppLogger.error('Failed to delete proposal: ${appError.message}', 
        tag: 'ProposalsList', error: e, stackTrace: stackTrace);
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    }
  }
  
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}

class ProposalCard extends StatelessWidget {
  final Map<String, dynamic> proposal;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onExport;

  const ProposalCard({
    super.key,
    required this.proposal,
    required this.onTap,
    required this.onDelete,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    final objectName = proposal['object_name'] ?? 'Без названия';
    final customerName = proposal['customer_name'] ?? 'Клиент не указан';
    final totalAmount = proposal['total_amount'] ?? 0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: const Icon(Icons.description, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          objectName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          customerName,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${totalAmount.toStringAsFixed(2)} ₽',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.green,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.share, size: 20),
                        onPressed: onExport,
                        tooltip: 'Экспорт',
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                        onPressed: onDelete,
                        tooltip: 'Удалить',
                      ),
                    ],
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
