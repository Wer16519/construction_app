import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class StagesScreen extends StatefulWidget {
  const StagesScreen({super.key});

  @override
  State<StagesScreen> createState() => _StagesScreenState();
}

class _StagesScreenState extends State<StagesScreen> {
  List<dynamic> _stages = [];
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
    final stages = await api.getConstructionStages(objectId: _objectFilter);
    final objects = await api.getObjects();
    setState(() {
      _stages = stages;
      _objects = objects;
      _loading = false;
    });
  }

  String _getStatusIcon(String status) {
    switch (status) {
      case 'planned': return '📅';
      case 'in_progress': return '🔵';
      case 'completed': return '✅';
      case 'delayed': return '⚠️';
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
                  itemCount: _stages.length,
                  itemBuilder: (context, index) {
                    final stage = _stages[index];
                    final object = _objects.firstWhere(
                      (obj) => obj['object_id'] == stage['object_id'],
                      orElse: () => {'name': 'Неизвестно'},
                    );
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ExpansionTile(
                        leading: Text(
                          _getStatusIcon(stage['stage_status'] ?? ''),
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(stage['stage_name'] ?? 'Этап'),
                        subtitle: Text('${object['name']} | ${stage['stage_code']}'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoRow('Порядок', stage['stage_order'].toString()),
                                _buildInfoRow('План. начало', stage['planned_start_date']),
                                _buildInfoRow('План. окончание', stage['planned_end_date']),
                                _buildInfoRow('Факт. начало', stage['actual_start_date']),
                                _buildInfoRow('Факт. окончание', stage['actual_end_date']),
                                _buildInfoRow('Статус', stage['stage_status']),
                                const SizedBox(height: 8),
                                if (stage['stage_status'] == 'planned')
                                  ElevatedButton.icon(
                                    onPressed: () => _startStage(stage['stage_id']),
                                    icon: const Icon(Icons.play_arrow),
                                    label: const Text('Начать этап'),
                                  ),
                                if (stage['stage_status'] == 'in_progress')
                                  ElevatedButton.icon(
                                    onPressed: () => _completeStage(stage['stage_id']),
                                    icon: const Icon(Icons.check),
                                    label: const Text('Завершить этап'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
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

  Future<void> _startStage(int id) async {
    final api = Provider.of<ApiService>(context, listen: false);
    await api.startStage(id);
    _loadData();
  }

  Future<void> _completeStage(int id) async {
    final api = Provider.of<ApiService>(context, listen: false);
    await api.completeStage(id);
    _loadData();
  }
}