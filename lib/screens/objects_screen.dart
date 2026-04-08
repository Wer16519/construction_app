import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class ObjectsScreen extends StatefulWidget {
  const ObjectsScreen({super.key});

  @override
  State<ObjectsScreen> createState() => _ObjectsScreenState();
}

class _ObjectsScreenState extends State<ObjectsScreen> {
  List<dynamic> _objects = [];
  List<dynamic> _sites = [];
  bool _loading = true;
  int? _selectedSiteId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final objects = await api.getObjects(siteId: _selectedSiteId);
    final sites = await api.getSites();
    setState(() {
      _objects = objects;
      _sites = sites;
      _loading = false;
    });
  }

  String _getStatusIcon(String status) {
    switch (status) {
      case 'design': return '📐';
      case 'foundation': return '🏗️';
      case 'framing': return '🏠';
      case 'finishing': return '🎨';
      case 'commissioning': return '✅';
      case 'operational': return '🏢';
      case 'defective': return '⚠️';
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
              const Text('Площадка:'),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<int?>(
                  value: _selectedSiteId,
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Все'),
                    ),
                    ..._sites.map<DropdownMenuItem<int?>>((site) {
                      return DropdownMenuItem<int?>(
                        value: site['site_id'] as int?,
                        child: Text(site['name'] as String),
                      );
                    }).toList(),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedSiteId = value;
                      _loading = true;
                    });
                    _loadData();
                  },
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
                  itemCount: _objects.length,
                  itemBuilder: (context, index) {
                    final obj = _objects[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: Text(
                          _getStatusIcon(obj['object_status'] ?? ''),
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(
                          obj['name'] ?? 'Без названия',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Код: ${obj['object_code'] ?? '-'}'),
                            Text('Тип: ${obj['object_type'] ?? '-'}'),
                            Text('Площадь: ${obj['total_area'] ?? '-'} м²'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showEditDialog(obj),
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddDialog() {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    int? siteId = _selectedSiteId;
    String type = 'residential';
    String status = 'design';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить объект'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int?>(
                value: siteId,
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Выберите площадку*'),
                  ),
                  ..._sites.map<DropdownMenuItem<int?>>((site) {
                    return DropdownMenuItem<int?>(
                      value: site['site_id'] as int?,
                      child: Text(site['name'] as String),
                    );
                  }).toList(),
                ],
                onChanged: (value) {
                  siteId = value;
                },
                decoration: const InputDecoration(labelText: 'Площадка'),
              ),
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: 'Код объекта*'),
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Название*'),
              ),
              DropdownButtonFormField<String>(
                value: type,
                items: const [
                  DropdownMenuItem<String>(
                    value: 'residential',
                    child: Text('Жилой'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'commercial',
                    child: Text('Коммерческий'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'industrial',
                    child: Text('Промышленный'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'infrastructure',
                    child: Text('Инфраструктура'),
                  ),
                ],
                onChanged: (value) {
                  type = value!;
                },
                decoration: const InputDecoration(labelText: 'Тип'),
              ),
              DropdownButtonFormField<String>(
                value: status,
                items: const [
                  DropdownMenuItem<String>(
                    value: 'design',
                    child: Text('Проектирование'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'foundation',
                    child: Text('Фундамент'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'framing',
                    child: Text('Каркас'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'finishing',
                    child: Text('Отделка'),
                  ),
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
              await api.createObject({
                'site_id': siteId,
                'object_code': codeController.text,
                'name': nameController.text,
                'object_type': type,
                'object_status': status,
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

  void _showEditDialog(dynamic obj) {
    final codeController = TextEditingController(text: obj['object_code']);
    final nameController = TextEditingController(text: obj['name']);
    String type = obj['object_type'] ?? 'residential';
    String status = obj['object_status'] ?? 'design';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать объект'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: 'Код объекта'),
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Название'),
              ),
              DropdownButtonFormField<String>(
                value: type,
                items: const [
                  DropdownMenuItem<String>(
                    value: 'residential',
                    child: Text('Жилой'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'commercial',
                    child: Text('Коммерческий'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'industrial',
                    child: Text('Промышленный'),
                  ),
                ],
                onChanged: (value) {
                  type = value!;
                },
                decoration: const InputDecoration(labelText: 'Тип'),
              ),
              DropdownButtonFormField<String>(
                value: status,
                items: const [
                  DropdownMenuItem<String>(
                    value: 'design',
                    child: Text('Проектирование'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'foundation',
                    child: Text('Фундамент'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'framing',
                    child: Text('Каркас'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'finishing',
                    child: Text('Отделка'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'commissioning',
                    child: Text('Пусконаладка'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'operational',
                    child: Text('Эксплуатация'),
                  ),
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
              await api.updateObject(obj['object_id'], {
                'object_code': codeController.text,
                'name': nameController.text,
                'object_type': type,
                'object_status': status,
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