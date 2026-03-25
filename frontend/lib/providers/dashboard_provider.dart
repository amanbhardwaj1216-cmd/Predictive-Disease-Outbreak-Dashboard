import 'package:flutter/material.dart';
import 'package:outbreak_dashboard/services/api_service.dart';
import 'package:outbreak_dashboard/config/api_config.dart';

class DashboardProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;

  int _totalCases = 0;
  double _avgPh = 7.0;
  double _avgTurbidity = 0;
  double _avgBacteria = 0;
  String _waterStatus = 'Good';
  String _riskLevel = 'Low';
  int _recentAlerts = 0;
  int _hotspotCount = 0;
  double _caseGrowthRate = 0;
  double _contaminationIndex = 0;

  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalCases => _totalCases;
  double get avgPh => _avgPh;
  double get avgTurbidity => _avgTurbidity;
  double get avgBacteria => _avgBacteria;
  String get waterStatus => _waterStatus;
  String get riskLevel => _riskLevel;
  int get recentAlerts => _recentAlerts;
  int get hotspotCount => _hotspotCount;
  double get caseGrowthRate => _caseGrowthRate;
  double get contaminationIndex => _contaminationIndex;

  Future<void> fetchDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.get(ApiConfig.dashboard);

      _totalCases = res['total_cases'] ?? 0;
      final wq = res['water_quality'] ?? {};
      _avgPh = (wq['avg_ph'] ?? 7.0).toDouble();
      _avgTurbidity = (wq['avg_turbidity'] ?? 0).toDouble();
      _avgBacteria = (wq['avg_bacteria'] ?? 0).toDouble();
      _waterStatus = wq['status'] ?? 'Good';
      _riskLevel = res['risk_level'] ?? 'Low';
      _recentAlerts = res['recent_alerts'] ?? 0;
      _hotspotCount = res['hotspot_count'] ?? 0;
      _caseGrowthRate = (res['case_growth_rate'] ?? 0).toDouble();
      _contaminationIndex = (res['contamination_index'] ?? 0).toDouble();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
