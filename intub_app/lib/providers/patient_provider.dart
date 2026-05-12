import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/patient.dart';
import 'dart:io' show Platform;

class PatientProvider with ChangeNotifier {
  List<Patient> _patients = [];
  bool _isLoading = false;

  String get baseUrl {
    return 'http://192.168.0.228:3000/api';
  }

  List<Patient> get patients => _patients;
  bool get isLoading => _isLoading;
  int get patientCount => _patients.length;

  Future<void> loadPatients() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('$baseUrl/patients'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _patients = data.map((json) => Patient.fromMap(json)).toList();
      }
    } catch (e) {
      print('Erreur: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> searchPatients(String query) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('$baseUrl/patients?search=$query'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _patients = data.map((json) => Patient.fromMap(json)).toList();
      }
    } catch (e) {
      print('Erreur: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<int> addPatient(Patient patient) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/patients'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(patient.toMap()),
      );
      if (response.statusCode == 200) {
        await loadPatients();
        return 1;
      }
    } catch (e) {
      print('Erreur: $e');
    }
    return 0;
  }

  Future<bool> updatePatient(Patient patient) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/patients/${patient.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(patient.toMap()),
      );
      if (response.statusCode == 200) {
        await loadPatients();
        return true;
      }
    } catch (e) {
      print('Erreur: $e');
    }
    return false;
  }

  Future<bool> deletePatient(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/patients/$id'));
      if (response.statusCode == 200) {
        _patients.removeWhere((p) => p.id == id);
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Erreur: $e');
    }
    return false;
  }

  void clearSearch() {
    loadPatients();
  }
}
