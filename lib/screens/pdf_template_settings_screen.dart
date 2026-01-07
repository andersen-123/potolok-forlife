import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utils/logger.dart';

class PdfTemplateSettingsScreen extends StatefulWidget {
  const PdfTemplateSettingsScreen({super.key});

  @override
  State<PdfTemplateSettingsScreen> createState() => _PdfTemplateSettingsScreenState();
}

class _PdfTemplateSettingsScreenState extends State<PdfTemplateSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _companyPhoneController = TextEditingController();
  final _companyEmailController = TextEditingController();
  final _companyAddressController = TextEditingController();
  final _footerTextController = TextEditingController();
  
  String _logoPath = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _companyPhoneController.dispose();
    _companyEmailController.dispose();
    _companyAddressController.dispose();
    _footerTextController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _companyNameController.text = prefs.getString('pdf_template.company_name') ?? 'Натяжные потолки на всю жизнь';
        _companyPhoneController.text = prefs.getString('pdf_template.company_phone') ?? '';
        _companyEmailController.text = prefs.getString('pdf_template.company_email') ?? 'Potolokforlife@yandex.ru';
        _companyAddressController.text = prefs.getString('pdf_template.company_address') ?? '';
        _footerTextController.text = prefs.getString('pdf_template.footer_text') ?? '''Порядок оплаты:
1. Предоплата 50% не позднее 3-х дней до планируемой даты выполнения монтажа 1-го этапа.
2. Окончательный расчет 50% в день завершения всех работ.
Оплата за материалы из раздела "Оборудование" производиться из расчета 100% до начала выполнения работ.''';
        _logoPath = prefs.getString('pdf_template.logo_path') ?? '';
      });
    } catch (e) {
      AppLogger.error('Failed to load PDF template settings', error: e, tag: 'PdfTemplate');
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pdf_template.company_name', _companyNameController.text);
      await prefs.setString('pdf_template.company_phone', _companyPhoneController.text);
      await prefs.setString('pdf_template.company_email', _companyEmailController.text);
      await prefs.setString('pdf_template.company_address', _companyAddressController.text);
      await prefs.setString('pdf_template.footer_text', _footerTextController.text);
      await prefs.setString('pdf_template.logo_path', _logoPath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Настройки шаблона PDF сохранены')),
        );
      }
    } catch (e) {
      AppLogger.error('Failed to save PDF template settings', error: e, tag: 'PdfTemplate');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ошибка сохранения настроек')),
        );
      }
    }
  }

  Future<void> _pickLogo() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _logoPath = result.files.single.path!;
        });
      }
    } catch (e) {
      AppLogger.error('Failed to pick logo file', error: e, tag: 'PdfTemplate');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ошибка выбора файла логотипа')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Шаблоны PDF'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Шапка документа',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      
                      // Логотип
                      ListTile(
                        leading: const Icon(Icons.image),
                        title: const Text('Логотип компании'),
                        subtitle: Text(_logoPath.isNotEmpty ? _logoPath.split('/').last : 'Используется логотип Flutter'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_logoPath.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () => setState(() => _logoPath = ''),
                                tooltip: 'Удалить логотип',
                              ),
                            IconButton(
                              icon: const Icon(Icons.folder_open),
                              onPressed: _pickLogo,
                              tooltip: 'Выбрать логотип',
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      
                      TextFormField(
                        controller: _companyNameController,
                        decoration: const InputDecoration(
                          labelText: 'Название компании',
                          hintText: 'Натяжные потолки на всю жизнь',
                          prefixIcon: Icon(Icons.business),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Введите название компании';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _companyPhoneController,
                        decoration: const InputDecoration(
                          labelText: 'Телефон компании',
                          hintText: '+7 (999) 123-45-67',
                          prefixIcon: Icon(Icons.phone),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _companyEmailController,
                        decoration: const InputDecoration(
                          labelText: 'Email компании',
                          hintText: 'company@example.com',
                          prefixIcon: Icon(Icons.email),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _companyAddressController,
                        decoration: const InputDecoration(
                          labelText: 'Адрес компании',
                          hintText: 'г. Москва, ул. Примерная, д. 1',
                          prefixIcon: Icon(Icons.location_on),
                        ),
                        maxLines: 2,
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
                        'Нижний колонтитул',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _footerTextController,
                        decoration: const InputDecoration(
                          labelText: 'Текст нижнего колонтитула',
                          hintText: 'Условия оплаты, примечания и т.д.',
                          prefixIcon: Icon(Icons.text_fields),
                          alignLabelWithHint: true,
                        ),
                        maxLines: 6,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Введите текст нижнего колонтитула';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  child: const Text('Сохранить настройки'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
