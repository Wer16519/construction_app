import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class ContractorsScreen extends StatefulWidget {
  const ContractorsScreen({super.key});

  @override
  State<ContractorsScreen> createState() => _ContractorsScreenState();
}

class _ContractorsScreenState extends State<ContractorsScreen> {
  List<dynamic> _contractors = [];
  bool _loading = true;
  bool _activeOnly = true;
  
  @override
  void initState() {
    super.initState();
    _loadContractors();
  }
  
  Future<void> _loadContractors() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final contractors = await api.getContractors(activeOnly: _activeOnly);
    setState(() {
      _contractors = contractors;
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
              children: [
                const Text('Только активные:'),
                const SizedBox(width: 8),
                Switch(
                  value: _activeOnly,
                  onChanged: (value) {
                    setState(() {
                      _activeOnly = value;
                      _loading = true;
                    });
                    _loadContractors();
                  },
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _loadContractors,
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
                    itemCount: _contractors.length,
                    itemBuilder: (context, index) {
                      final contractor = _contractors[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: contractor['is_active'] == true
                                ? Colors.green
                                : Colors.grey,
                            child: Text(
                              (contractor['name'] as String)[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            contractor['name'] ?? 'Без названия',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ИНН: ${contractor['inn'] ?? '-'}'),
                              Text('Телефон: ${contractor['phone'] ?? '-'}'),
                              Text('Email: ${contractor['email'] ?? '-'}'),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              _showEditDialog(contractor);
                            },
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
    final nameController = TextEditingController();
    final innController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final addressController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить контрагента'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Название*'),
              ),
              TextField(
                controller: innController,
                decoration: const InputDecoration(labelText: 'ИНН*'),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Телефон'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Адрес*'),
                maxLines: 2,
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
              await api.createContractor({
                'name': nameController.text,
                'inn': innController.text,
                'legal_address': addressController.text,
                'phone': phoneController.text,
                'email': emailController.text,
                'is_active': true,
              });
              Navigator.pop(context);
              _loadContractors();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
  
  void _showEditDialog(dynamic contractor) {
    final nameController = TextEditingController(text: contractor['name']);
    final innController = TextEditingController(text: contractor['inn']);
    final phoneController = TextEditingController(text: contractor['phone'] ?? '');
    final emailController = TextEditingController(text: contractor['email'] ?? '');
    final addressController = TextEditingController(text: contractor['legal_address']);
    bool isActive = contractor['is_active'] ?? true;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Редактировать контрагента'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Название*'),
                ),
                TextField(
                  controller: innController,
                  decoration: const InputDecoration(labelText: 'ИНН*'),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Телефон'),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Адрес*'),
                  maxLines: 2,
                ),
                Row(
                  children: [
                    const Text('Активен:'),
                    const SizedBox(width: 8),
                    Switch(
                      value: isActive,
                      onChanged: (value) {
                        setStateDialog(() {
                          isActive = value;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () async {
                final api = Provider.of<ApiService>(context, listen: false);
                await api.deleteContractor(contractor['contractor_id']);
                Navigator.pop(context);
                _loadContractors();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Удалить'),
            ),
            ElevatedButton(
              onPressed: () async {
                final api = Provider.of<ApiService>(context, listen: false);
                await api.updateContractor(contractor['contractor_id'], {
                  'name': nameController.text,
                  'inn': innController.text,
                  'legal_address': addressController.text,
                  'phone': phoneController.text,
                  'email': emailController.text,
                  'is_active': isActive,
                });
                Navigator.pop(context);
                _loadContractors();
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}