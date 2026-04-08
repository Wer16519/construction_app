import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class SitesScreen extends StatefulWidget {
  const SitesScreen({super.key});

  @override
  State<SitesScreen> createState() => _SitesScreenState();
}

class _SitesScreenState extends State<SitesScreen> {
  List<dynamic> _sites = [];
  bool _loading = true;
  String? _statusFilter;

  final List<String> _statuses = ['', 'planning', 'in_progress', 'paused', 'completed', 'cancelled'];

  @override
  void initState() {
    super.initState();
    _loadSites();
  }

  Future<void> _loadSites() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final sites = await api.getSites(status: _statusFilter);
    setState(() {
      _sites = sites;
      _loading = false;
    });
  }

  String _getStatusColor(String status) {
    switch (status) {
      case 'planning': return '🟡';
      case 'in_progress': return '🔵';
      case 'completed': return '✅';
      case 'paused': return '⏸️';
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
              const Text('Статус:'),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _statusFilter,
                  items: _statuses.map((status) {
                    return DropdownMenuItem(
                      value: status.isEmpty ? null : status,
                      child: Text(status.isEmpty ? 'Все' : status),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _statusFilter = value;
                      _loading = true;
                    });
                    _loadSites();
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _loadSites,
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
                  itemCount: _sites.length,
                  itemBuilder: (context, index) {
                    final site = _sites[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Text(
                            _getStatusColor(site['site_status'] ?? ''),
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                        title: Text(
                          site['name'] ?? 'Без названия',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(site['address'] ?? 'Адрес не указан'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoRow('Кадастровый номер', site['cadastral_number']),
                                _buildInfoRow('Площадь', site['area'] != null ? '${site['area']} м²' : '-'),
                                _buildInfoRow('Дата начала', site['start_date'] ?? '-'),
                                _buildInfoRow('План. окончание', site['planned_end_date'] ?? '-'),
                                _buildInfoRow('Статус', site['site_status'] ?? '-'),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () => _showEditDialog(site),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _showDeleteDialog(site['site_id']),
                                    ),
                                  ],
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
            width: 120,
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

  void _showAddDialog() {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final cadastralController = TextEditingController();
    final areaController = TextEditingController();
    String status = 'planning';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить площадку'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Название*'),
              ),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Адрес*'),
                maxLines: 2,
              ),
              TextField(
                controller: cadastralController,
                decoration: const InputDecoration(labelText: 'Кадастровый номер'),
              ),
              TextField(
                controller: areaController,
                decoration: const InputDecoration(labelText: 'Площадь (м²)'),
                keyboardType: TextInputType.number,
              ),
              DropdownButtonFormField<String>(
                initialValue: status,
                items: const [
                  DropdownMenuItem(value: 'planning', child: Text('Планирование')),
                  DropdownMenuItem(value: 'in_progress', child: Text('В работе')),
                  DropdownMenuItem(value: 'completed', child: Text('Завершено')),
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
              await api.createSite({
                'name': nameController.text,
                'address': addressController.text,
                'cadastral_number': cadastralController.text,
                'area': double.tryParse(areaController.text),
                'site_status': status,
                'start_date': DateTime.now().toIso8601String().split('T')[0],
              });
              Navigator.pop(context);
              _loadSites();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(dynamic site) {
    final nameController = TextEditingController(text: site['name']);
    final addressController = TextEditingController(text: site['address']);
    final cadastralController = TextEditingController(text: site['cadastral_number'] ?? '');
    final areaController = TextEditingController(text: site['area']?.toString() ?? '');
    String status = site['site_status'] ?? 'planning';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать площадку'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Название*'),
              ),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'Адрес*'),
                maxLines: 2,
              ),
              TextField(
                controller: cadastralController,
                decoration: const InputDecoration(labelText: 'Кадастровый номер'),
              ),
              TextField(
                controller: areaController,
                decoration: const InputDecoration(labelText: 'Площадь (м²)'),
                keyboardType: TextInputType.number,
              ),
              DropdownButtonFormField<String>(
                initialValue: status,
                items: const [
                  DropdownMenuItem(value: 'planning', child: Text('Планирование')),
                  DropdownMenuItem(value: 'in_progress', child: Text('В работе')),
                  DropdownMenuItem(value: 'completed', child: Text('Завершено')),
                  DropdownMenuItem(value: 'paused', child: Text('Приостановлено')),
                  DropdownMenuItem(value: 'cancelled', child: Text('Отменено')),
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
              await api.updateSite(site['site_id'], {
                'name': nameController.text,
                'address': addressController.text,
                'cadastral_number': cadastralController.text,
                'area': double.tryParse(areaController.text),
                'site_status': status,
              });
              Navigator.pop(context);
              _loadSites();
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
        title: const Text('Удалить площадку'),
        content: const Text('Вы уверены, что хотите удалить эту площадку?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () async {
              final api = Provider.of<ApiService>(context, listen: false);
              await api.deleteSite(id);
              Navigator.pop(context);
              _loadSites();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }
}