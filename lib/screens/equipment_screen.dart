import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class EquipmentScreen extends StatefulWidget {
  const EquipmentScreen({super.key});

  @override
  State<EquipmentScreen> createState() => _EquipmentScreenState();
}

class _EquipmentScreenState extends State<EquipmentScreen> {
  List<dynamic> _equipment = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEquipment();
  }

  Future<void> _loadEquipment() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final equipment = await api.getEquipment();
    setState(() {
      _equipment = equipment;
      _loading = false;
    });
  }

  String _getStatusIcon(String status) {
    switch (status) {
      case 'available': return '✅';
      case 'in_use': return '🔧';
      case 'maintenance': return '🔨';
      default: return '⚪';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: _loadEquipment,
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
                    itemCount: _equipment.length,
                    itemBuilder: (context, index) {
                      final equipment = _equipment[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: Text(
                            _getStatusIcon(equipment['status'] ?? ''),
                            style: const TextStyle(fontSize: 24),
                          ),
                          title: Text(
                            equipment['name'] ?? 'Без названия',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Код: ${equipment['code']}'),
                              Text('Тип: ${equipment['equipment_type'] ?? '-'}'),
                              Text('Статус: ${equipment['status'] ?? '-'}'),
                              Text('Цена: ${equipment['purchase_price'] ?? 0} ₽'),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _showEditDialog(equipment),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _showDeleteDialog(equipment['equipment_id']),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog() {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final typeController = TextEditingController();
    final priceController = TextEditingController();
    String status = 'available';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить оборудование'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: 'Код*'),
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Название*'),
              ),
              TextField(
                controller: typeController,
                decoration: const InputDecoration(labelText: 'Тип'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Цена покупки'),
                keyboardType: TextInputType.number,
              ),
              DropdownButtonFormField<String>(
                initialValue: status,
                items: const [
                  DropdownMenuItem(value: 'available', child: Text('Доступно')),
                  DropdownMenuItem(value: 'in_use', child: Text('В использовании')),
                  DropdownMenuItem(value: 'maintenance', child: Text('На обслуживании')),
                ],
                onChanged: (value) {
                  status = value!;
                },
                decoration: const InputDecoration(labelText: 'Статус'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              final api = Provider.of<ApiService>(context, listen: false);
              await api.createEquipment({
                'code': codeController.text,
                'name': nameController.text,
                'equipment_type': typeController.text,
                'purchase_price': double.tryParse(priceController.text),
                'status': status,
              });
              Navigator.pop(context);
              _loadEquipment();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(dynamic equipment) {
    final nameController = TextEditingController(text: equipment['name']);
    final typeController = TextEditingController(text: equipment['equipment_type'] ?? '');
    final priceController = TextEditingController(text: equipment['purchase_price']?.toString() ?? '');
    String status = equipment['status'] ?? 'available';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать оборудование'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Название'),
              ),
              TextField(
                controller: typeController,
                decoration: const InputDecoration(labelText: 'Тип'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Цена покупки'),
                keyboardType: TextInputType.number,
              ),
              DropdownButtonFormField<String>(
                initialValue: status,
                items: const [
                  DropdownMenuItem(value: 'available', child: Text('Доступно')),
                  DropdownMenuItem(value: 'in_use', child: Text('В использовании')),
                  DropdownMenuItem(value: 'maintenance', child: Text('На обслуживании')),
                ],
                onChanged: (value) {
                  status = value!;
                },
                decoration: const InputDecoration(labelText: 'Статус'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              final api = Provider.of<ApiService>(context, listen: false);
              await api.updateEquipment(equipment['equipment_id'], {
                'name': nameController.text,
                'equipment_type': typeController.text,
                'purchase_price': double.tryParse(priceController.text),
                'status': status,
              });
              Navigator.pop(context);
              _loadEquipment();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить оборудование'),
        content: const Text('Вы уверены, что хотите удалить это оборудование?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              final api = Provider.of<ApiService>(context, listen: false);
              await api.deleteEquipment(id);
              Navigator.pop(context);
              _loadEquipment();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }
}