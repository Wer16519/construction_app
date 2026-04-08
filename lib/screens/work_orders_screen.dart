import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class WorkOrdersScreen extends StatefulWidget {
  const WorkOrdersScreen({super.key});

  @override
  State<WorkOrdersScreen> createState() => _WorkOrdersScreenState();
}

class _WorkOrdersScreenState extends State<WorkOrdersScreen> {
  List<dynamic> _orders = [];
  List<dynamic> _objects = [];
  List<dynamic> _contractors = [];
  bool _loading = true;
  String? _statusFilter;
  int? _objectFilter;

  final List<String> _statuses = ['', 'draft', 'approved', 'in_progress', 'completed', 'cancelled'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final orders = await api.getWorkOrders(status: _statusFilter, objectId: _objectFilter);
    final objects = await api.getObjects();
    final contractors = await api.getContractors();
    setState(() {
      _orders = orders;
      _objects = objects;
      _contractors = contractors;
      _loading = false;
    });
  }

  String _getStatusColor(String status) {
    switch (status) {
      case 'draft': return '📝';
      case 'approved': return '✅';
      case 'in_progress': return '🔵';
      case 'completed': return '🏁';
      case 'cancelled': return '❌';
      default: return '⚪';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _statusFilter,
                  items: _statuses.map((status) {
                    return DropdownMenuItem(
                      value: status.isEmpty ? null : status,
                      child: Text(status.isEmpty ? 'Все статусы' : status),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _statusFilter = value;
                      _loading = true;
                    });
                    _loadData();
                  },
                  decoration: const InputDecoration(labelText: 'Статус'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<int?>(
                  initialValue: _objectFilter,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Все объекты')),
                    ..._objects.map((obj) {
                      return DropdownMenuItem(
                        value: obj['object_id'],
                        child: Text(obj['name']),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _objectFilter = value;
                      _loading = true;
                    });
                    _loadData();
                  },
                  decoration: const InputDecoration(labelText: 'Объект'),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
                label: const Text('Обновить'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    final object = _objects.firstWhere(
                      (obj) => obj['object_id'] == order['object_id'],
                      orElse: () => {'name': 'Неизвестно'},
                    );
                    final contractor = _contractors.firstWhere(
                      (cont) => cont['contractor_id'] == order['contractor_id'],
                      orElse: () => {'name': 'Неизвестно'},
                    );
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ExpansionTile(
                        leading: Text(
                          _getStatusColor(order['order_status'] ?? ''),
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(
                          order['order_number'] ?? 'Заказ',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${object['name']} | ${contractor['name']}'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoRow('Объект', object['name']),
                                _buildInfoRow('Подрядчик', contractor['name']),
                                _buildInfoRow('Количество', '${order['quantity']}'),
                                _buildInfoRow('Сумма', '${order['total_amount']} ₽'),
                                _buildInfoRow('Дата заказа', order['order_date']),
                                _buildInfoRow('Статус', order['order_status']),
                                const SizedBox(height: 8),
                                if (order['order_status'] != 'completed')
                                  ElevatedButton.icon(
                                    onPressed: () => _completeOrder(order['work_order_id']),
                                    icon: const Icon(Icons.check_circle),
                                    label: const Text('Завершить заказ'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value ?? '-')),
        ],
      ),
    );
  }

  Future<void> _completeOrder(int id) async {
    final api = Provider.of<ApiService>(context, listen: false);
    final notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Завершить заказ'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(labelText: 'Примечания'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              await api.completeWorkOrder(id, notes: notesController.text);
              Navigator.pop(context);
              _loadData();
            },
            child: const Text('Завершить'),
          ),
        ],
      ),
    );
  }
}