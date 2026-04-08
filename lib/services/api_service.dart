import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService extends ChangeNotifier {
  static const String baseUrl = 'http://localhost:8000';
  
  bool _isLoading = false;
  String _errorMessage = '';
  
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  
  setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }
  
  clearError() {
    _errorMessage = '';
    notifyListeners();
  }
  
  // Вспомогательная функция для безопасного преобразования в число
  double _parseToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
  
  int _parseToInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
  
  // Generic request method
  Future<dynamic> _request(String method, String endpoint, {dynamic data}) async {
    try {
      setLoading(true);
      clearError();
      
      final url = Uri.parse('$baseUrl$endpoint');
      late http.Response response;
      
      switch (method) {
        case 'GET':
          response = await http.get(url);
          break;
        case 'POST':
          response = await http.post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(data),
          );
          break;
        case 'PUT':
          response = await http.put(
            url,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(data),
          );
          break;
        case 'DELETE':
          response = await http.delete(url);
          break;
        default:
          throw Exception('Unknown method');
      }
      
      setLoading(false);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        setError('Ошибка: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      setLoading(false);
      setError(e.toString());
      return null;
    }
  }
  
  // Dashboard
  Future<Map<String, dynamic>?> getDashboardStats() async {
    final result = await _request('GET', '/dashboard/stats');
    if (result != null && result is Map<String, dynamic>) {
      // Преобразуем строки в числа
      return {
        'total_contractors': _parseToInt(result['total_contractors']),
        'total_sites': _parseToInt(result['total_sites']),
        'total_objects': _parseToInt(result['total_objects']),
        'active_work_orders': _parseToInt(result['active_work_orders']),
        'completed_work_orders': _parseToInt(result['completed_work_orders']),
        'total_materials_value': _parseToDouble(result['total_materials_value']),
        'pending_payments': _parseToDouble(result['pending_payments']),
        'total_paid': _parseToDouble(result['total_paid']),
      };
    }
    return result;
  }
  
  // Contractors
  Future<List<dynamic>> getContractors({bool activeOnly = false}) async {
    final result = await _request('GET', '/contractors?active_only=$activeOnly');
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'contractor_id': _parseToInt(item['contractor_id']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createContractor(Map<String, dynamic> data) async {
    return await _request('POST', '/contractors', data: data);
  }
  
  Future<dynamic> updateContractor(int id, Map<String, dynamic> data) async {
    return await _request('PUT', '/contractors/$id', data: data);
  }
  
  Future<bool> deleteContractor(int id) async {
    final result = await _request('DELETE', '/contractors/$id');
    return result != null;
  }
  
  // Sites
  Future<List<dynamic>> getSites({String? status}) async {
    String url = '/sites';
    if (status != null && status.isNotEmpty) {
      url += '?status=$status';
    }
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'site_id': _parseToInt(item['site_id']),
            'area': _parseToDouble(item['area']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createSite(Map<String, dynamic> data) async {
    return await _request('POST', '/sites', data: data);
  }
  
  Future<dynamic> updateSite(int id, Map<String, dynamic> data) async {
    return await _request('PUT', '/sites/$id', data: data);
  }
  
  Future<bool> deleteSite(int id) async {
    final result = await _request('DELETE', '/sites/$id');
    return result != null;
  }
  
  // Building Objects
  Future<List<dynamic>> getObjects({int? siteId}) async {
    String url = '/objects';
    if (siteId != null) {
      url += '?site_id=$siteId';
    }
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'object_id': _parseToInt(item['object_id']),
            'site_id': _parseToInt(item['site_id']),
            'floors': _parseToInt(item['floors']),
            'total_area': _parseToDouble(item['total_area']),
            'construction_volume': _parseToDouble(item['construction_volume']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createObject(Map<String, dynamic> data) async {
    return await _request('POST', '/objects', data: data);
  }
  
  Future<dynamic> updateObject(int id, Map<String, dynamic> data) async {
    return await _request('PUT', '/objects/$id', data: data);
  }
  
  Future<bool> deleteObject(int id) async {
    final result = await _request('DELETE', '/objects/$id');
    return result != null;
  }
  
  // Work Orders
  Future<List<dynamic>> getWorkOrders({String? status, int? objectId}) async {
    List<String> params = [];
    if (status != null && status.isNotEmpty) params.add('status=$status');
    if (objectId != null) params.add('object_id=$objectId');
    
    String url = '/work-orders';
    if (params.isNotEmpty) url += '?${params.join('&')}';
    
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'work_order_id': _parseToInt(item['work_order_id']),
            'object_id': _parseToInt(item['object_id']),
            'contractor_id': _parseToInt(item['contractor_id']),
            'work_type_id': _parseToInt(item['work_type_id']),
            'quantity': _parseToDouble(item['quantity']),
            'unit_price': _parseToDouble(item['unit_price']),
            'total_amount': _parseToDouble(item['total_amount']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createWorkOrder(Map<String, dynamic> data) async {
    return await _request('POST', '/work-orders', data: data);
  }
  
  Future<dynamic> updateWorkOrder(int id, Map<String, dynamic> data) async {
    return await _request('PUT', '/work-orders/$id', data: data);
  }
  
  Future<bool> completeWorkOrder(int id, {String? notes}) async {
    String url = '/work-orders/$id/complete';
    if (notes != null && notes.isNotEmpty) url += '?notes=$notes';
    final result = await _request('POST', url);
    return result != null;
  }
  
  // Materials
  Future<List<dynamic>> getMaterials({bool lowStock = false}) async {
    final result = await _request('GET', '/materials?low_stock=$lowStock');
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'material_id': _parseToInt(item['material_id']),
            'current_price': _parseToDouble(item['current_price']),
            'stock_quantity': _parseToDouble(item['stock_quantity']),
            'minimum_stock': _parseToDouble(item['minimum_stock']),
            'supplier_id': _parseToInt(item['supplier_id']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createMaterial(Map<String, dynamic> data) async {
    return await _request('POST', '/materials', data: data);
  }
  
  Future<dynamic> updateMaterial(int id, Map<String, dynamic> data) async {
    return await _request('PUT', '/materials/$id', data: data);
  }
  
  // Equipment
  Future<List<dynamic>> getEquipment({String? status}) async {
    String url = '/equipment';
    if (status != null && status.isNotEmpty) url += '?status=$status';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'equipment_id': _parseToInt(item['equipment_id']),
            'purchase_price': _parseToDouble(item['purchase_price']),
            'current_value': _parseToDouble(item['current_value']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createEquipment(Map<String, dynamic> data) async {
    return await _request('POST', '/equipment', data: data);
  }
  
  Future<dynamic> updateEquipment(int id, Map<String, dynamic> data) async {
    return await _request('PUT', '/equipment/$id', data: data);
  }
  
  Future<bool> deleteEquipment(int id) async {
    final result = await _request('DELETE', '/equipment/$id');
    return result != null;
  }
  
  // Quality Control
  Future<List<dynamic>> getQualityControls({int? objectId}) async {
    String url = '/quality-control';
    if (objectId != null) url += '?object_id=$objectId';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'qc_id': _parseToInt(item['qc_id']),
            'object_id': _parseToInt(item['object_id']),
            'work_type_id': _parseToInt(item['work_type_id']),
            'compliance_percentage': _parseToDouble(item['compliance_percentage']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createQualityControl(Map<String, dynamic> data) async {
    return await _request('POST', '/quality-control', data: data);
  }
  
  // Safety Reports
  Future<List<dynamic>> getSafetyReports({int? siteId}) async {
    String url = '/safety-reports';
    if (siteId != null) url += '?site_id=$siteId';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'report_id': _parseToInt(item['report_id']),
            'site_id': _parseToInt(item['site_id']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createSafetyReport(Map<String, dynamic> data) async {
    return await _request('POST', '/safety-reports', data: data);
  }
  
  // Project Documents
  Future<List<dynamic>> getDocuments({int? objectId}) async {
    String url = '/documents';
    if (objectId != null) url += '?object_id=$objectId';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'document_id': _parseToInt(item['document_id']),
            'object_id': _parseToInt(item['object_id']),
            'version': _parseToInt(item['version']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createDocument(Map<String, dynamic> data) async {
    return await _request('POST', '/documents', data: data);
  }
  
  Future<bool> approveDocument(int id, String approvedBy) async {
    final result = await _request('POST', '/documents/$id/approve?approved_by=$approvedBy');
    return result != null;
  }
  
  // Budget
  Future<List<dynamic>> getBudget({int? objectId}) async {
    String url = '/budget';
    if (objectId != null) url += '?object_id=$objectId';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'budget_id': _parseToInt(item['budget_id']),
            'object_id': _parseToInt(item['object_id']),
            'budget_year': _parseToInt(item['budget_year']),
            'planned_amount': _parseToDouble(item['planned_amount']),
            'actual_amount': _parseToDouble(item['actual_amount']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createBudget(Map<String, dynamic> data) async {
    return await _request('POST', '/budget', data: data);
  }
  
  // Construction Stages
  Future<List<dynamic>> getConstructionStages({int? objectId}) async {
    String url = '/construction-stages';
    if (objectId != null) url += '?object_id=$objectId';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'stage_id': _parseToInt(item['stage_id']),
            'object_id': _parseToInt(item['object_id']),
            'stage_order': _parseToInt(item['stage_order']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createConstructionStage(Map<String, dynamic> data) async {
    return await _request('POST', '/construction-stages', data: data);
  }
  
  Future<bool> startStage(int id) async {
    final result = await _request('POST', '/construction-stages/$id/start');
    return result != null;
  }
  
  Future<bool> completeStage(int id) async {
    final result = await _request('POST', '/construction-stages/$id/complete');
    return result != null;
  }
  
  // Material Issues
  Future<List<dynamic>> getMaterialIssues({int? requisitionId}) async {
    String url = '/material-issues';
    if (requisitionId != null) url += '?requisition_id=$requisitionId';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'issue_id': _parseToInt(item['issue_id']),
            'requisition_id': _parseToInt(item['requisition_id']),
            'material_id': _parseToInt(item['material_id']),
            'issued_quantity': _parseToDouble(item['issued_quantity']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createMaterialIssue(Map<String, dynamic> data) async {
    return await _request('POST', '/material-issues', data: data);
  }
  
  // Work Categories
  Future<List<dynamic>> getWorkCategories({int? parentId}) async {
    String url = '/work-categories';
    if (parentId != null) url += '?parent_id=$parentId';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'category_id': _parseToInt(item['category_id']),
            'parent_category_id': _parseToInt(item['parent_category_id']),
            'standard_hours_per_unit': _parseToDouble(item['standard_hours_per_unit']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  // Work Types
  Future<List<dynamic>> getWorkTypes({int? categoryId}) async {
    String url = '/work-types';
    if (categoryId != null) url += '?category_id=$categoryId';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'work_type_id': _parseToInt(item['work_type_id']),
            'category_id': _parseToInt(item['category_id']),
            'standard_price': _parseToDouble(item['standard_price']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> createWorkType(Map<String, dynamic> data) async {
    return await _request('POST', '/work-types', data: data);
  }
  
  // Reports
  Future<List<dynamic>> getDailyReports({int? objectId}) async {
    String url = '/reports/daily';
    if (objectId != null) url += '?object_id=$objectId';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'daily_report_id': _parseToInt(item['daily_report_id']),
            'object_id': _parseToInt(item['object_id']),
            'workers_count': _parseToInt(item['workers_count']),
            'equipment_count': _parseToInt(item['equipment_count']),
            'temperature': _parseToDouble(item['temperature']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<List<dynamic>> getPaymentRequests({String? status}) async {
    String url = '/reports/payments';
    if (status != null && status.isNotEmpty) url += '?status=$status';
    final result = await _request('GET', url);
    if (result != null && result is List) {
      return result.map((item) {
        if (item is Map<String, dynamic>) {
          return {
            ...item,
            'payment_request_id': _parseToInt(item['payment_request_id']),
            'work_order_id': _parseToInt(item['work_order_id']),
            'contractor_id': _parseToInt(item['contractor_id']),
            'amount': _parseToDouble(item['amount']),
            'paid_amount': _parseToDouble(item['paid_amount']),
          };
        }
        return item;
      }).toList();
    }
    return [];
  }
  
  Future<dynamic> getProjectProgress(int objectId) async {
    final result = await _request('GET', '/reports/project-progress/$objectId');
    if (result != null && result is Map<String, dynamic>) {
      return {
        ...result,
        'total_planned_quantity': _parseToDouble(result['total_planned_quantity']),
        'total_completed_quantity': _parseToDouble(result['total_completed_quantity']),
        'completion_percentage': _parseToDouble(result['completion_percentage']),
        'total_budget': _parseToDouble(result['total_budget']),
        'actual_cost': _parseToDouble(result['actual_cost']),
        'budget_variance': _parseToDouble(result['budget_variance']),
      };
    }
    return result;
  }
}