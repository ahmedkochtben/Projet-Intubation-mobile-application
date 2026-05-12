import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/intubation.dart';
import 'dart:io' show Platform;

class IntubationProvider with ChangeNotifier {
  List<Intubation> _intubations = [];
  bool _isLoading = false;
  Map<String, dynamic> _stats = {};
  
  Intubation? _currentIntubation;

  String get baseUrl {
    return 'http://192.168.0.228:3000/api';
  }

  List<Intubation> get intubations => _intubations;
  bool get isLoading => _isLoading;
  Map<String, dynamic> get stats => _stats;
  Intubation? get currentIntubation => _currentIntubation;

  Future<void> loadIntubations(String patientId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('$baseUrl/intubations/patient/$patientId'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _intubations = data.map((json) => Intubation.fromMap(json)).toList();
      }
    } catch (e) {
      print('Ereur: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> getStatistics() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/intubations/stats'));
      if (response.statusCode == 200) {
        _stats = json.decode(response.body);
        notifyListeners();
        return _stats;
      }
    } catch (e) {
      print('Ereur: $e');
    }
    return {'totalPatients': 0, 'totalIntubations': 0, 'difficileCount': 0};
  }

  void initNewIntubation(String patientId) {
    _currentIntubation = Intubation(patientId: patientId);
    notifyListeners();
  }

  void updateCurrentIntubation(Intubation updated) {
    _currentIntubation = updated;
    notifyListeners();
  }

  Future<int> saveIntubation() async {
    if (_currentIntubation == null) return 0;
    
    try {
      final isUpdate = _currentIntubation!.id != null;
      final uri = isUpdate 
          ? Uri.parse('$baseUrl/intubations/${_currentIntubation!.id}')
          : Uri.parse('$baseUrl/intubations');
          
      final response = isUpdate
          ? await http.put(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: json.encode(_currentIntubation!.toMap()..remove('id')),
            )
          : await http.post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: json.encode(_currentIntubation!.toMap()),
            );

      if (response.statusCode == 200) {
        await loadIntubations(_currentIntubation!.patientId);
        _currentIntubation = null;
        return 1;
      }
    } catch (e) {
      print('Ereur: $e');
    }
    return 0;
  }

  Future<bool> deleteIntubation(String intubationId, String patientId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/intubations/$intubationId'));
      if (response.statusCode == 200) {
        await loadIntubations(patientId);
        return true;
      }
    } catch (e) {
      print('Ereur: $e');
    }
    return false;
  }
}
