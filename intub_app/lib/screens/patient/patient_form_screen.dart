import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/patient.dart';
import '../../providers/patient_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/gradient_button.dart';

class PatientFormScreen extends StatefulWidget {
  final Patient? patient;

  const PatientFormScreen({super.key, this.patient});

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _bmiController = TextEditingController();
  String _sexe = 'Masculin';
  DateTime _dateNaissance = DateTime(1990, 1, 1);
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.patient != null) {
      _isEditing = true;
      _nomController.text = widget.patient!.nom;
      _prenomController.text = widget.patient!.prenom;
      _telephoneController.text = widget.patient!.telephone;
      _bmiController.text = widget.patient!.bmi.toString();
      _sexe = widget.patient!.sexe;
      _dateNaissance = widget.patient!.dateNaissance;
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _telephoneController.dispose();
    _bmiController.dispose();
    super.dispose();
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateNaissance,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dateNaissance = picked;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final patient = Patient(
      id: widget.patient?.id,
      nom: _nomController.text.trim(),
      prenom: _prenomController.text.trim(),
      telephone: _telephoneController.text.trim(),
      sexe: _sexe,
      dateNaissance: _dateNaissance,
      bmi: double.tryParse(_bmiController.text.trim()) ?? 0.0,
    );

    final provider = Provider.of<PatientProvider>(context, listen: false);
    bool success;

    if (_isEditing) {
      success = await provider.updatePatient(patient);
    } else {
      final id = await provider.addPatient(patient);
      success = id > 0;
    }

    if (success && mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success),
              const SizedBox(width: 12),
              Text(_isEditing
                  ? 'Patient modifié avec succès'
                  : 'Patient ajouté avec succès'),
            ],
          ),
          backgroundColor: AppColors.surface,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier Patient' : 'Nouveau Patient'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Patient icon
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Section title
              _buildSectionTitle('Informations Patient'),
              const SizedBox(height: 16),
              // Nom
              TextFormField(
                controller: _nomController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Nom *',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Le nom est requis' : null,
              ),
              const SizedBox(height: 16),
              // Prénom
              TextFormField(
                controller: _prenomController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Prénom *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Le prénom est requis' : null,
              ),
              const SizedBox(height: 16),
              // Téléphone
              TextFormField(
                controller: _telephoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 16),
              // Sexe
              _buildSectionTitle('Sexe'),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildSexOption('Masculin', Icons.male_rounded),
                  const SizedBox(width: 12),
                  _buildSexOption('Féminin', Icons.female_rounded),
                ],
              ),
              const SizedBox(height: 20),
              // Date de naissance
              _buildSectionTitle('Date de naissance'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.08),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: AppColors.textSecondary, size: 22),
                      const SizedBox(width: 16),
                      Text(
                        DateFormat('dd/MM/yyyy').format(_dateNaissance),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_calculateAge(_dateNaissance)} ans',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // BMI
              TextFormField(
                controller: _bmiController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'BMI (kg/m²)',
                  prefixIcon: const Icon(Icons.monitor_weight_outlined),
                  suffixText: 'kg/m²',
                  helperText: _bmiController.text.isNotEmpty
                      ? _getBmiCategory(
                          double.tryParse(_bmiController.text) ?? 0)
                      : null,
                  helperStyle: TextStyle(
                    color: _getBmiColor(
                        double.tryParse(_bmiController.text) ?? 0),
                  ),
                ),
                onChanged: (v) => setState(() {}),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Le BMI est requis';
                  if (double.tryParse(v) == null) return 'Valeur invalide';
                  return null;
                },
              ),
              const SizedBox(height: 36),
              // Save button
              GradientButton(
                onPressed: _save,
                label: _isEditing ? 'Mettre à jour' : 'Enregistrer',
                icon: Icons.save_rounded,
              ),
              const SizedBox(height: 12),
              // Cancel
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSexOption(String value, IconData icon) {
    final isSelected = _sexe == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _sexe = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: isSelected
                ? AppColors.primary.withOpacity(0.15)
                : AppColors.surfaceLight,
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : Colors.white.withOpacity(0.08),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textMuted,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                value,
                style: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getBmiCategory(double bmi) {
    if (bmi < 18.5) return 'Insuffisance pondérale';
    if (bmi < 25) return 'Poids normal';
    if (bmi < 30) return 'Surpoids';
    if (bmi < 35) return 'Obésité modérée';
    return 'Obésité sévère';
  }

  Color _getBmiColor(double bmi) {
    if (bmi < 18.5) return AppColors.info;
    if (bmi < 25) return AppColors.success;
    if (bmi < 30) return AppColors.warning;
    return AppColors.error;
  }
}
