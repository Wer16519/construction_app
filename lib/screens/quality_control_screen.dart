import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class QualityControlScreen extends StatefulWidget {
  const QualityControlScreen({super.key});

  @override
  State<QualityControlScreen> createState() => _QualityControlScreenState();
}

class _QualityControlScreenState extends State<QualityControlScreen> {
  List<dynamic> _qualityControls = [];
  List<dynamic> _objects = [];
  bool _loading = true;
  int? _objectFilter;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final quality = await api.getQualityControls(objectId: _objectFilter);
    final objects = await api.getObjects();
    setState(() {
      _qualityControls = quality;
      _objects = objects;
      _loading = false;
    });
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
                  itemCount: _qualityControls.length,
                  itemBuilder: (context, index) {
                    final qc = _qualityControls[index];
                    final object = _objects.firstWhere(
                      (obj) => obj['object_id'] == qc['object_id'],
                      orElse: () => {'name': 'Неизвестно'},
                    );
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: qc['passed'] == true ? Colors.green : Colors.red,
                          child: Icon(
                            qc['passed'] == true ? Icons.check : Icons.close,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(object['name']),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Дата: ${qc['inspection_date']}'),
                            Text('Инспектор: ${qc['inspector_name'] ?? '-'}'),
                            Text('Соответствие: ${qc['compliance_percentage'] ?? 0}%'),
                            if (qc['defects_found'] != null)
                              Text('Дефекты: ${qc['defects_found']}', style: const TextStyle(color: Colors.red)),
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
}