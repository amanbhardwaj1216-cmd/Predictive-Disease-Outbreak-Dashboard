import 'package:flutter/material.dart';
import 'package:outbreak_dashboard/services/api_service.dart';
import 'package:outbreak_dashboard/config/api_config.dart';

class DataProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  Future<bool> submitHospitalData({
    required int casesCount,
    required String symptoms,
    required double lat,
    required double lng,
    required String locationName,
  }) async {
    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      await ApiService.post(ApiConfig.hospitalData, body: {
        'cases_count': casesCount,
        'symptoms': symptoms,
        'location_lat': lat,
        'location_lng': lng,
        'location_name': locationName,
        'date': DateTime.now().toUtc().toIso8601String(),
      });

      _successMessage = 'Hospital data submitted successfully!';
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> submitWaterData({
    required double ph,
    required double turbidity,
    required double bacteriaLevel,
    required double lat,
    required double lng,
    required String locationName,
  }) async {
    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      await ApiService.post(ApiConfig.waterData, body: {
        'ph': ph,
        'turbidity': turbidity,
        'bacteria_level': bacteriaLevel,
        'location_lat': lat,
        'location_lng': lng,
        'location_name': locationName,
        'date': DateTime.now().toUtc().toIso8601String(),
      });

      _successMessage = 'Water quality data submitted successfully!';
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}
