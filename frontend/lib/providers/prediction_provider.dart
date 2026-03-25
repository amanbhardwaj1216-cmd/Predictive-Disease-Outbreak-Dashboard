import 'package:flutter/material.dart';
import 'package:outbreak_dashboard/services/api_service.dart';
import 'package:outbreak_dashboard/config/api_config.dart';

class PredictionProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _latestPrediction;
  List<Map<String, dynamic>> _predictions = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get latestPrediction => _latestPrediction;
  List<Map<String, dynamic>> get predictions => _predictions;

  Future<void> runPrediction({String? locationName}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final body = <String, dynamic>{};
      if (locationName != null) body['location_name'] = locationName;

      final res = await ApiService.post(ApiConfig.predict, body: body);
      _latestPrediction = res;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPredictions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.getList(ApiConfig.predictions);
      _predictions =
          res.map((e) => Map<String, dynamic>.from(e as Map)).toList();

      if (_predictions.isNotEmpty) {
        _latestPrediction = _predictions.first;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
