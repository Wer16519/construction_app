import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class MaterialsScreen extends StatefulWidget {
  const MaterialsScreen({super.key});

  @override
  State<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends State<MaterialsScreen> {
  List<dynamic> _materials = [];
  bool _loading = true;
  bool _lowStockOnly = false;

  @override
  void initState() {
    super.initState();
    _loadMaterials();
  }

  Future<void> _loadMaterials() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final materials = await api.getMaterials(lowStock: _lowStockOnly);
    setState(() {
      _materials = materials;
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
              const Text('Только низкий запас:'),
              const SizedBox(width: 8),
              Switch(
                value: _lowStockOnly,
                onChanged: (value) {
                  setState(() {
                    _lowStockOnly = value;
                    _loading = true;
                  });
                  _loadMaterials();
                },
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _loadMaterials,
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
                  itemCount: _materials.length,
                  itemBuilder: (context, index) {
                    final material = _materials[index];
                    
                    // Безопасное получение чисел
                    final stock = (material['stock_quantity'] is num) 
                        ? (material['stock_quantity'] as num).toDouble() 
                        : 0.0;
                    final minStock = (material['minimum_stock'] is num) 
                        ? (material['minimum_stock'] as num).toDouble() 
                        : 0.0;
                    final price = (material['current_price'] is num) 
                        ? (material['current_price'] as num).toDouble() 
                        : 0.0;
                    final isLowStock = stock < minStock;
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isLowStock ? Colors.red : Colors.green,
                          child: Text(
                            material['code']?.substring(0, 2).toUpperCase() ?? 'M',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          material['name'] ?? 'Без названия',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Код: ${material['code'] ?? '-'}'),
                            Text('Ед.изм: ${material['unit_of_measure'] ?? '-'}'),
                            Text('Цена: ${price.toStringAsFixed(2)} ₽'),
                            Text(
                              'Остаток: ${stock.toStringAsFixed(2)} ${material['unit_of_measure'] ?? ''}',
                              style: TextStyle(
                                color: isLowStock ? Colors.red : Colors.black,
                                fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showEditDialog(material),
                        ),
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
    final unitController = TextEditingController();
    final priceController = TextEditingController();
    final stockController = TextEditingController();
    final minStockController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить материал'),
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
                controller: unitController,
                decoration: const InputDecoration(labelText: 'Единица измерения'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Цена'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: stockController,
                decoration: const InputDecoration(labelText: 'Остаток'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: minStockController,
                decoration: const InputDecoration(labelText: 'Минимальный запас'),
                keyboardType: TextInputType.number,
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
              await api.createMaterial({
                'code': codeController.text,
                'name': nameController.text,
                'unit_of_measure': unitController.text,
                'current_price': double.tryParse(priceController.text) ?? 0,
                'stock_quantity': double.tryParse(stockController.text) ?? 0,
                'minimum_stock': double.tryParse(minStockController.text) ?? 0,
              });
              Navigator.pop(context);
              _loadMaterials();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(dynamic material) {
    final nameController = TextEditingController(text: material['name']);
    final priceController = TextEditingController(text: material['current_price']?.toString() ?? '');
    final stockController = TextEditingController(text: material['stock_quantity']?.toString() ?? '');
    final minStockController = TextEditingController(text: material['minimum_stock']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать материал'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Название'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Цена'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: stockController,
                decoration: const InputDecoration(labelText: 'Остаток'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: minStockController,
                decoration: const InputDecoration(labelText: 'Минимальный запас'),
                keyboardType: TextInputType.number,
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
              await api.updateMaterial(material['material_id'], {
                'name': nameController.text,
                'current_price': double.tryParse(priceController.text) ?? 0,
                'stock_quantity': double.tryParse(stockController.text) ?? 0,
                'minimum_stock': double.tryParse(minStockController.text) ?? 0,
              });
              Navigator.pop(context);
              _loadMaterials();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}