import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/contractors_screen.dart';
import 'screens/sites_screen.dart';
import 'screens/objects_screen.dart';
import 'screens/work_orders_screen.dart';
import 'screens/materials_screen.dart';
import 'screens/equipment_screen.dart';
import 'screens/quality_control_screen.dart';
import 'screens/safety_reports_screen.dart';
import 'screens/documents_screen.dart';
import 'screens/budget_screen.dart';
import 'screens/stages_screen.dart';
import 'screens/material_issues_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const ConstructionApp());
}

class ConstructionApp extends StatelessWidget {
  const ConstructionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApiService()),
      ],
      child: MaterialApp(
        title: 'Строительный учёт',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const MainNavigationScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  
  final List<Widget> _screens = [
    const DashboardScreen(),
    const ContractorsScreen(),
    const SitesScreen(),
    const ObjectsScreen(),
    const WorkOrdersScreen(),
    const MaterialsScreen(),
    const EquipmentScreen(),
    const QualityControlScreen(),
    const SafetyReportsScreen(),
    const DocumentsScreen(),
    const BudgetScreen(),
    const StagesScreen(),
    const MaterialIssuesScreen(),
  ];
  
  final List<String> _titles = [
    'Дашборд',
    'Контрагенты',
    'Площадки',
    'Объекты',
    'Заказы',
    'Материалы',
    'Оборудование',
    'Контроль качества',
    'Безопасность',
    'Документы',
    'Бюджет',
    'Этапы',
    'Отпуск материалов',
  ];
  
  final List<IconData> _icons = [
    Icons.dashboard,
    Icons.business,
    Icons.location_city,
    Icons.apartment,
    Icons.assignment,
    Icons.inventory,
    Icons.build,
    Icons.star,
    Icons.security,
    Icons.description,
    Icons.attach_money,
    Icons.timeline,
    Icons.inventory_2,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {});
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: List.generate(
          _titles.length,
          (index) => NavigationDestination(
            icon: Icon(_icons[index]),
            label: _titles[index],
          ),
        ),
      ),
    );
  }
}