import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/services/database_service.dart';
import '../../data/services/pdf_export_service.dart';
import '../../core/utils/logger.dart';
import '../../core/utils/error_handler.dart';
import '../../core/utils/validators.dart';
import 'catalog_select_screen.dart';

class ProposalEditScreen extends ConsumerStatefulWidget {
  final int? proposalId;

  const ProposalEditScreen({
    super.key,
    this.proposalId,
  });

  @override
  ConsumerState<ProposalEditScreen> createState() => _ProposalEditScreenState();
}

class _ProposalEditScreenState extends ConsumerState<ProposalEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _objectNameController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _customerAddressController = TextEditingController();
  final _roomsCountController = TextEditingController(text: '1');
  
  bool _isLoading = false;
  bool _isSaving = false;
  List<Map<String, dynamic>> _positions = [];

  @override
  void initState() {
    super.initState();
    _loadProposal();
  }

  @override
  void dispose() {
    _objectNameController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _customerAddressController.dispose();
    _roomsCountController.dispose();
    super.dispose();
  }

  Future<void> _loadProposal() async {
    if (widget.proposalId == null) return;

    try {
      setState(() => _isLoading = true);
      AppLogger.info('Loading proposal ${widget.proposalId}', tag: 'ProposalEdit');
      
      final proposalData = await DatabaseService().getProposal(widget.proposalId!);
      final positionsData = await DatabaseService().getPositionsByProposal(widget.proposalId!);
      
      if (proposalData != null) {
        _objectNameController.text = proposalData['object_name'] ?? '';
        _customerNameController.text = proposalData['customer_name'] ?? '';
        _customerPhoneController.text = proposalData['customer_phone'] ?? '';
        _customerAddressController.text = proposalData['customer_address'] ?? '';
        _roomsCountController.text = proposalData['rooms_count']?.toString() ?? '1';
        _positions = positionsData;
        AppLogger.info('Proposal loaded successfully', tag: 'ProposalEdit');
      }
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'ProposalEdit.LoadProposal');
      AppLogger.error('Failed to load proposal: ${appError.message}', 
        tag: 'ProposalEdit', error: e, stackTrace: stackTrace);
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showClientSelectionDialog() async {
    try {
      final clients = await DatabaseService().getClients();
      
      if (!mounted) return;
      
      final selectedClient = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.person),
              const SizedBox(width: 8),
              const Text('Выбор клиента'),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: clients.isEmpty
                ? const Center(child: Text('Клиенты не найдены'))
                : ListView.builder(
                    itemCount: clients.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        // Вариант добавления нового клиента
                        return ListTile(
                          leading: const Icon(Icons.add, color: Colors.green),
                          title: const Text('Добавить нового клиента'),
                          subtitle: const Text('Ввести данные вручную'),
                          onTap: () {
                            Navigator.of(context).pop();
                            _enableClientNameEditing();
                          },
                        );
                      }
                      
                      final client = clients[index - 1];
                      return ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(client['name']?.toString() ?? 'Без имени'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (client['phone']?.toString().isNotEmpty == true)
                              Text('📞 ${client['phone']}'),
                            if (client['address']?.toString().isNotEmpty == true)
                              Text('📍 ${client['address']}'),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).pop(client);
                        },
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
          ],
        ),
      );

      if (selectedClient != null) {
        _customerNameController.text = selectedClient['name']?.toString() ?? '';
        _customerPhoneController.text = selectedClient['phone']?.toString() ?? '';
        _customerAddressController.text = selectedClient['address']?.toString() ?? '';
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to show client selection dialog', error: e, stackTrace: stackTrace, tag: 'ProposalEdit');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки клиентов: $e')),
        );
      }
    }
  }

  void _enableClientNameEditing() {
    // Делаем поле редактируемым для ввода нового клиента
    setState(() {
      // Поле уже readOnly=true, но нужно разрешить редактирование
    });
  }

  Future<void> _saveProposal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      AppLogger.info('Saving proposal...', tag: 'ProposalEdit');
      
      final proposalData = {
        'object_name': _objectNameController.text.trim(),
        'customer_name': _customerNameController.text.trim(),
        'customer_phone': _customerPhoneController.text.trim(),
        'customer_address': _customerAddressController.text.trim(),
        'rooms_count': int.tryParse(_roomsCountController.text) ?? 1,
        'total_amount': _calculateTotal(),
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (widget.proposalId == null) {
        final proposalId = await DatabaseService().insertProposal(proposalData);
        // Сохраняем позиции
        for (final position in _positions) {
          position['proposal_id'] = proposalId;
          await DatabaseService().insertPosition(position);
        }
        
        AppLogger.info('Proposal created successfully with ID: $proposalId', tag: 'ProposalEdit');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Коммерческое предложение создано'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        proposalData['id'] = widget.proposalId!;
        await DatabaseService().updateProposal(proposalData);

        await DatabaseService().replacePositionsForProposal(
          widget.proposalId!,
          _positions,
        );
        
        AppLogger.info('Proposal updated successfully', tag: 'ProposalEdit');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Коммерческое предложение обновлено'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
      
      if (mounted) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          context.go('/proposals');
        }
      }
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'ProposalEdit.SaveProposal');
      AppLogger.error('Failed to save proposal: ${appError.message}', 
        tag: 'ProposalEdit', error: e, stackTrace: stackTrace);
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  double _calculateTotal() {
    double total = 0;
    for (final position in _positions) {
      final quantity = (position['quantity'] ?? 0).toDouble();
      final price = (position['price'] ?? 0).toDouble();
      total += quantity * price;
    }
    return total;
  }

  Future<void> _addPositionFromCatalog() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CatalogSelectScreen(),
      ),
    );
    
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _positions.add({
          'name': result['name'],
          'unit': result['unit'],
          'price': result['price'],
          'quantity': 1.0,
          'amount': result['price'],
        });
      });
    }
  }

  void _updatePosition(int index, Map<String, dynamic> position) {
    setState(() {
      _positions[index] = position;
    });
  }

  void _removePosition(int index) {
    setState(() {
      _positions.removeAt(index);
    });
  }

  Widget _buildPositionsList() {
    if (_positions.isEmpty) {
      return const Center(
        child: Column(
          children: [
            Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('Нет позиций', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 4),
            Text('Добавьте позиции из каталога', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      );
    }

    return Column(
      children: [
        ...List.generate(_positions.length, (index) {
          final position = _positions[index];
          return _PositionCard(
            position: position,
            onUpdate: (updatedPosition) => _updatePosition(index, updatedPosition),
            onDelete: () => _removePosition(index),
          );
        }),
        const SizedBox(height: 16),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ИТОГО:',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_calculateTotal().toStringAsFixed(2)} ₽',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _exportToPdf() async {
    if (widget.proposalId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Сначала сохраните предложение'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    try {
      AppLogger.info('Exporting proposal ${widget.proposalId} to PDF', tag: 'ProposalEdit');
      await PdfExportService.exportProposalToPdf(widget.proposalId!);
      
      // Показываем успешное завершение
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF успешно создан и готов к печати'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stackTrace) {
      final appError = ErrorHandler.handleError(e, stackTrace, context: 'ProposalEdit.ExportPDF');
      AppLogger.error('Failed to export PDF: ${appError.message}', 
        tag: 'ProposalEdit', error: e, stackTrace: stackTrace);
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, appError);
      }
    }
  }

  Future<void> _deleteProposal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удаление предложения'),
        content: const Text(
          'Вы уверены, что хотите удалить это коммерческое предложение? '
          'Это действие нельзя отменить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    
    if (confirmed == true && widget.proposalId != null) {
      try {
        if (!mounted) return;

        final messenger = ScaffoldMessenger.of(context);
        final navigator = Navigator.of(context);
        final router = GoRouter.of(context);
        AppLogger.info('Deleting proposal ${widget.proposalId}', tag: 'ProposalEdit');
        await DatabaseService().deleteProposal(widget.proposalId!);
        if (mounted) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Коммерческое предложение удалено'),
              backgroundColor: Colors.green,
            ),
          );
        }
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          router.go('/proposals');
        }
      } catch (e, stackTrace) {
        final appError = ErrorHandler.handleError(e, stackTrace, context: 'ProposalEdit.DeleteProposal');
        AppLogger.error('Failed to delete proposal: ${appError.message}', 
          tag: 'ProposalEdit', error: e, stackTrace: stackTrace);
        if (mounted) {
          ErrorHandler.showErrorSnackBar(context, appError);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.proposalId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактирование КП' : 'Создание КП'),
        actions: [
          if (isEditing) ...[
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: _exportToPdf,
              tooltip: 'Экспорт PDF',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteProposal,
              tooltip: 'Удалить',
            ),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Информация об объекте',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _objectNameController,
                              decoration: const InputDecoration(
                                labelText: 'Название объекта',
                                hintText: 'Например: Квартира на ул. Ленина',
                                errorStyle: TextStyle(color: Colors.red),
                              ),
                              validator: FormValidator.validateObjectName,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _customerNameController,
                              decoration: const InputDecoration(
                                labelText: 'Имя клиента',
                                hintText: 'Иван Иванов',
                                errorStyle: TextStyle(color: Colors.red),
                                prefixIcon: Icon(Icons.person),
                                suffixIcon: Icon(Icons.arrow_drop_down),
                              ),
                              validator: (value) => FormValidator.validateName(value, fieldName: 'Имя клиента'),
                              textInputAction: TextInputAction.next,
                              onTap: _showClientSelectionDialog,
                              readOnly: true,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _customerPhoneController,
                              decoration: const InputDecoration(
                                labelText: 'Телефон клиента',
                                hintText: '+7 (999) 123-45-67',
                                errorStyle: TextStyle(color: Colors.red),
                                prefixIcon: Icon(Icons.phone),
                              ),
                              keyboardType: TextInputType.phone,
                              maxLines: 1,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9+()\-\s]'),
                                ),
                              ],
                              validator: FormValidator.validatePhone,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _roomsCountController,
                              decoration: const InputDecoration(
                                labelText: 'Количество помещений',
                                hintText: '1',
                                errorStyle: TextStyle(color: Colors.red),
                                prefixIcon: Icon(Icons.meeting_room),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Укажите количество помещений';
                                }
                                final count = int.tryParse(value);
                                if (count == null || count < 1) {
                                  return 'Количество должно быть не меньше 1';
                                }
                                if (count > 20) {
                                  return 'Количество не должно превышать 20';
                                }
                                return null;
                              },
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _saveProposal(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Кнопка добавления позиции
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ElevatedButton.icon(
                        onPressed: _addPositionFromCatalog,
                        icon: const Icon(Icons.add),
                        label: const Text('Добавить позицию'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Позиции в предложении',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 16),
                            _buildPositionsList(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isSaving ? null : () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              } else {
                                context.go('/proposals');
                              }
                            },
                            child: const Text('Отмена'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _saveProposal,
                            child: _isSaving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(isEditing ? 'Сохранить' : 'Создать'),
                          ),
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

class _PositionCard extends StatefulWidget {
  final Map<String, dynamic> position;
  final Function(Map<String, dynamic>) onUpdate;
  final VoidCallback onDelete;

  const _PositionCard({
    required this.position,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<_PositionCard> createState() => _PositionCardState();
}

class _PositionCardState extends State<_PositionCard> {
  late TextEditingController _quantityController;
  late double _amount;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: widget.position['quantity']?.toString() ?? '1.0',
    );
    _amount = (widget.position['quantity'] ?? 1.0) * (widget.position['price'] ?? 0.0);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _updateQuantity() {
    final raw = _quantityController.text.trim();
    final quantity = double.tryParse(raw.replaceAll(',', '.')) ?? 1.0;
    final price = widget.position['price'] ?? 0.0;
    setState(() {
      _amount = quantity * price;
    });
    
    widget.onUpdate({
      ...widget.position,
      'quantity': quantity,
      'amount': _amount,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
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
                    widget.position['name'] ?? 'Без названия',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: widget.onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    controller: _quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Кол-во',
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _updateQuantity(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    '${widget.position['price']?.toStringAsFixed(2) ?? '0.00'} ₽ / ${widget.position['unit'] ?? 'шт'}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    '${_amount.toStringAsFixed(2)} ₽',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
