import 'package:flutter/material.dart';
import 'package:outbreak_dashboard/services/api_service.dart';
import 'package:outbreak_dashboard/config/api_config.dart';

class AlertProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  List<Map<String, dynamic>> _alerts = [];
  int _unreadCount = 0;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Map<String, dynamic>> get alerts => _alerts;
  int get unreadCount => _unreadCount;

  Future<void> fetchAlerts({bool unreadOnly = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final path = unreadOnly
          ? '${ApiConfig.alerts}?unread_only=true'
          : ApiConfig.alerts;
      final res = await ApiService.getList(path);
      _alerts = res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      _unreadCount = _alerts.where((a) => a['is_read'] == false).length;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String alertId) async {
    try {
      await ApiService.patch('${ApiConfig.alerts}/$alertId/read');
      final idx = _alerts.indexWhere((a) => a['id'] == alertId);
      if (idx != -1) {
        _alerts[idx]['is_read'] = true;
        _unreadCount = _alerts.where((a) => a['is_read'] == false).length;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    try {
      await ApiService.patch('${ApiConfig.alerts}/read-all');
      for (var a in _alerts) {
        a['is_read'] = true;
      }
      _unreadCount = 0;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
