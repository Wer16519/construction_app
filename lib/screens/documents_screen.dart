import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  List<dynamic> _documents = [];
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
    final docs = await api.getDocuments(objectId: _objectFilter);
    final objects = await api.getObjects();
    setState(() {
      _documents = docs;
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
                  itemCount: _documents.length,
                  itemBuilder: (context, index) {
                    final doc = _documents[index];
                    final object = _objects.firstWhere(
                      (obj) => obj['object_id'] == doc['object_id'],
                      orElse: () => {'name': 'Неизвестно'},
                    );
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: Icon(
                          doc['approved'] == true ? Icons.check_circle : Icons.pending,
                          color: doc['approved'] == true ? Colors.green : Colors.orange,
                        ),
                        title: Text(doc['title'] ?? 'Документ'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${object['name']} | ${doc['document_type']}'),
                            Text('Номер: ${doc['document_number']}'),
                            Text('Версия: ${doc['version']}'),
                          ],
                        ),
                        trailing: doc['approved'] != true
                            ? ElevatedButton(
                                onPressed: () => _approveDocument(doc['document_id']),
                                child: const Text('Утвердить'),
                              )
                            : null,
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _approveDocument(int id) async {
    final api = Provider.of<ApiService>(context, listen: false);
    await api.approveDocument(id, 'Менеджер');
    _loadData();
  }
}