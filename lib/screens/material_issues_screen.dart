import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class MaterialIssuesScreen extends StatefulWidget {
  const MaterialIssuesScreen({super.key});

  @override
  State<MaterialIssuesScreen> createState() => _MaterialIssuesScreenState();
}

class _MaterialIssuesScreenState extends State<MaterialIssuesScreen> {
  List<dynamic> _issues = [];
  List<dynamic> _materials = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final issues = await api.getMaterialIssues();
    final materials = await api.getMaterials();
    setState(() {
      _issues = issues;
      _materials = materials;
      _loading = false;
    });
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
                    itemCount: _issues.length,
                    itemBuilder: (context, index) {
                      final issue = _issues[index];
                      final material = _materials.firstWhere(
                        (m) => m['material_id'] == issue['material_id'],
                        orElse: () => {'name': 'Неизвестно', 'unit_of_measure': ''},
                      );
                      
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: const Icon(Icons.inventory, color: Colors.blue),
                          title: Text(issue['issue_number'] ?? 'Отпуск'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Материал: ${material['name']}'),
                              Text('Количество: ${issue['issued_quantity']} ${material['unit_of_measure']}'),
                              Text('Дата: ${issue['issue_date']}'),
                              Text('Выдал: ${issue['issued_by'] ?? '-'}'),
                              Text('Получил: ${issue['received_by'] ?? '-'}'),
                            ],
                          ),
                          isThreeLine: true,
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
    final quantityController = TextEditingController();
    final issuedByController = TextEditingController();
    final receivedByController = TextEditingController();
    int? materialId;
    int? requisitionId;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Отпуск материалов'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int?>(
                initialValue: materialId,
                items: [
                  const DropdownMenuItem(value: null, child: Text('Выберите материал*')),
                  ..._materials.map((m) {
                    return DropdownMenuItem(
                      value: m['material_id'],
                      child: Text('${m['name']} (${m['stock_quantity']} ${m['unit_of_measure']})'),
                    );
                  }),
                ],
                onChanged: (value) {
                  materialId = value;
                },
                decoration: const InputDecoration(labelText: 'Материал'),
              ),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: 'Количество*'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: issuedByController,
                decoration: const InputDecoration(labelText: 'Кто выдал'),
              ),
              TextField(
                controller: receivedByController,
                decoration: const InputDecoration(labelText: 'Кто получил'),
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
              await api.createMaterialIssue({
                'material_id': materialId,
                'requisition_id': 1, // В реальном приложении нужно выбирать заявку
                'issued_quantity': double.tryParse(quantityController.text),
                'issue_date': DateTime.now().toIso8601String().split('T')[0],
                'issued_by': issuedByController.text,
                'received_by': receivedByController.text,
              });
              Navigator.pop(context);
              _loadData();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}