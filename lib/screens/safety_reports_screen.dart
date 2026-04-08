import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class SafetyReportsScreen extends StatefulWidget {
  const SafetyReportsScreen({super.key});

  @override
  State<SafetyReportsScreen> createState() => _SafetyReportsScreenState();
}

class _SafetyReportsScreenState extends State<SafetyReportsScreen> {
  List<dynamic> _reports = [];
  List<dynamic> _sites = [];
  bool _loading = true;
  int? _siteFilter;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final reports = await api.getSafetyReports(siteId: _siteFilter);
    final sites = await api.getSites();
    setState(() {
      _reports = reports;
      _sites = sites;
      _loading = false;
    });
  }

  String _getSeverityIcon(String severity) {
    switch (severity) {
      case 'Низкая': return '🟢';
      case 'Средняя': return '🟡';
      case 'Высокая': return '🔴';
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
                  initialValue: _siteFilter,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Все площадки')),
                    ..._sites.map((site) {
                      return DropdownMenuItem(
                        value: site['site_id'],
                        child: Text(site['name']),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _siteFilter = value;
                      _loading = true;
                    });
                    _loadData();
                  },
                  decoration: const InputDecoration(labelText: 'Площадка'),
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
                  itemCount: _reports.length,
                  itemBuilder: (context, index) {
                    final report = _reports[index];
                    final site = _sites.firstWhere(
                      (s) => s['site_id'] == report['site_id'],
                      orElse: () => {'name': 'Неизвестно'},
                    );
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ExpansionTile(
                        leading: Text(
                          _getSeverityIcon(report['severity'] ?? ''),
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(report['report_type'] ?? 'Отчёт'),
                        subtitle: Text('${site['name']} | ${report['report_date']}'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoRow('Описание', report['incident_description']),
                                _buildInfoRow('Меры', report['corrective_measures']),
                                _buildInfoRow('Кто сообщил', report['reported_by']),
                                _buildInfoRow('Дата закрытия', report['closed_date']),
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
}