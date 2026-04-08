import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  List<dynamic> _budget = [];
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
    final budget = await api.getBudget(objectId: _objectFilter);
    final objects = await api.getObjects();
    setState(() {
      _budget = budget;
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
                  value: _objectFilter,
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Все объекты'),
                    ),
                    ..._objects.map<DropdownMenuItem<int?>>((obj) {
                      return DropdownMenuItem<int?>(
                        value: obj['object_id'] as int?,
                        child: Text(obj['name'] as String),
                      );
                    }).toList(),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _objectFilter = value;
                      _loading = true;
                    });
                    _loadData();
                  },
                  decoration: const InputDecoration(
                    labelText: 'Объект',
                    border: OutlineInputBorder(),
                  ),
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
              : _budget.isEmpty
                  ? const Center(
                      child: Text('Нет данных о бюджете'),
                    )
                  : ListView.builder(
                      itemCount: _budget.length,
                      itemBuilder: (context, index) {
                        final budgetItem = _budget[index];
                        final object = _objects.firstWhere(
                          (obj) => obj['object_id'] == budgetItem['object_id'],
                          orElse: () => {'name': 'Неизвестно'},
                        );

                        // Безопасное получение чисел
                        final planned = (budgetItem['planned_amount'] is num)
                            ? (budgetItem['planned_amount'] as num).toDouble()
                            : 0.0;
                        final actual = (budgetItem['actual_amount'] is num)
                            ? (budgetItem['actual_amount'] as num).toDouble()
                            : 0.0;
                        final variance = planned - actual;

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        object['name'] ?? 'Неизвестно',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: variance >= 0
                                            ? Colors.green.shade100
                                            : Colors.red.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${variance >= 0 ? '✓' : '⚠'} ${variance.abs().toStringAsFixed(0)} ₽',
                                        style: TextStyle(
                                          color: variance >= 0
                                              ? Colors.green.shade800
                                              : Colors.red.shade800,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Год: ${budgetItem['budget_year'] ?? '-'}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            'Категория: ${budgetItem['budget_category'] ?? '-'}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'План: ${planned.toStringAsFixed(2)} ₽',
                                          style: const TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          'Факт: ${actual.toStringAsFixed(2)} ₽',
                                          style: const TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                LinearProgressIndicator(
                                  value: planned > 0
                                      ? (actual / planned).clamp(0.0, 1.0)
                                      : 0.0,
                                  backgroundColor: Colors.grey.shade300,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    actual > planned
                                        ? Colors.red
                                        : actual / planned > 0.9
                                            ? Colors.orange
                                            : Colors.green,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Выполнено: ${planned > 0 ? ((actual / planned) * 100).toStringAsFixed(1) : 0}%',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
        // Кнопка добавления бюджета
        FloatingActionButton(
          onPressed: _showAddBudgetDialog,
          child: const Icon(Icons.add),
        ),
      ],
    );
  }

  void _showAddBudgetDialog() {
    int? selectedObjectId;
    int budgetYear = DateTime.now().year;
    String category = 'materials';
    double plannedAmount = 0.0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить бюджет'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int?>(
                value: selectedObjectId,
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Выберите объект*'),
                  ),
                  ..._objects.map<DropdownMenuItem<int?>>((obj) {
                    return DropdownMenuItem<int?>(
                      value: obj['object_id'] as int?,
                      child: Text(obj['name'] as String),
                    );
                  }).toList(),
                ],
                onChanged: (value) {
                  selectedObjectId = value;
                },
                decoration: const InputDecoration(
                  labelText: 'Объект',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: budgetYear,
                items: List.generate(
                  5,
                  (index) => DateTime.now().year - 2 + index,
                ).map<DropdownMenuItem<int>>((year) {
                  return DropdownMenuItem<int>(
                    value: year,
                    child: Text(year.toString()),
                  );
                }).toList(),
                onChanged: (value) {
                  budgetYear = value!;
                },
                decoration: const InputDecoration(
                  labelText: 'Год',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: category,
                items: const [
                  DropdownMenuItem<String>(
                    value: 'materials',
                    child: Text('Материалы'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'labor',
                    child: Text('Работа'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'equipment',
                    child: Text('Оборудование'),
                  ),
                  DropdownMenuItem<String>(
                    value: 'other',
                    child: Text('Прочее'),
                  ),
                ],
                onChanged: (value) {
                  category = value!;
                },
                decoration: const InputDecoration(
                  labelText: 'Категория',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: plannedAmount.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Плановая сумма (₽)',
                ),
                onChanged: (value) {
                  plannedAmount = double.tryParse(value) ?? 0.0;
                },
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
              if (selectedObjectId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Выберите объект'),
                  ),
                );
                return;
              }

              final api = Provider.of<ApiService>(context, listen: false);
              await api.createBudget({
                'object_id': selectedObjectId,
                'budget_year': budgetYear,
                'budget_category': category,
                'planned_amount': plannedAmount,
                'actual_amount': 0.0,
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