import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/patient.dart';
import '../../models/intubation.dart';
import '../../providers/patient_provider.dart';
import '../../providers/intubation_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/gradient_button.dart';
import '../../services/pdf_service.dart';
import '../intubation/intubation_form_screen.dart';
import '../intubation/intubation_detail_screen.dart';
import 'patient_form_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  final Patient patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  late Patient _patient;

  @override
  void initState() {
    super.initState();
    _patient = widget.patient;
    _loadIntubations();
  }

  void _loadIntubations() {
    Provider.of<IntubationProvider>(context, listen: false)
        .loadIntubations(_patient.id!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dossier Patient'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PatientFormScreen(patient: _patient),
                ),
              );
              if (result == true) {
                // Reload patient data
                setState(() {});
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: _deletePatient,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Patient info header
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              child: GlassCard(
                child: Column(
                  children: [
                    // Avatar
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.primaryGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _patient.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _patient.fullName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Info chips
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildInfoChip(Icons.cake_rounded,
                            '${_patient.age} ans', AppColors.primary),
                        _buildInfoChip(
                            _patient.sexe == 'Masculin'
                                ? Icons.male_rounded
                                : Icons.female_rounded,
                            _patient.sexe,
                            AppColors.accent),
                        _buildInfoChip(Icons.monitor_weight_rounded,
                            'BMI: ${_patient.bmi.toStringAsFixed(1)}',
                            AppColors.warning),
                        _buildInfoChip(Icons.phone_rounded,
                            _patient.telephone, AppColors.success),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Né(e) le ${DateFormat('dd/MM/yyyy').format(_patient.dateNaissance)}',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Action buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GradientButton(
                      onPressed: () async {
                        final intubProvider =
                            Provider.of<IntubationProvider>(context, listen: false);
                        intubProvider.initNewIntubation(_patient.id!);
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                IntubationFormScreen(patient: _patient),
                          ),
                        );
                        if (result == true) _loadIntubations();
                      },
                      label: 'Nouvelle Intubation',
                      icon: Icons.add_circle_outline,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Intubation history
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: const [
                  Text(
                    'Historique des intubations',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Intubation list
            Consumer<IntubationProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (provider.intubations.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.medical_information_outlined,
                            size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          'Aucune intubation enregistrée',
                          style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 15),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: provider.intubations.length,
                  itemBuilder: (context, index) {
                    final intub = provider.intubations[index];
                    return _buildIntubationCard(intub);
                  },
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntubationCard(Intubation intub) {
    final isdifficile = intub.intubationDifficileSfar;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => IntubationDetailScreen(
                intubation: intub,
                patient: _patient,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: AppColors.surface,
            border: Border.all(
              color: isdifficile
                  ? AppColors.error.withOpacity(0.3)
                  : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Row(
            children: [
              // Date icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: (isdifficile ? AppColors.error : AppColors.success)
                      .withOpacity(0.12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('dd').format(intub.date),
                      style: TextStyle(
                        color: isdifficile ? AppColors.error : AppColors.success,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      DateFormat('MMM').format(intub.date),
                      style: TextStyle(
                        color: isdifficile ? AppColors.error : AppColors.success,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Intubation ${intub.typeIntubation}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildMiniBadge(
                            'Cormack ${intub.scoreCormack}',
                            AppColors.primary),
                        const SizedBox(width: 6),
                        _buildMiniBadge(
                            '${intub.nombreTentatives} tent.',
                            AppColors.warning),
                        const SizedBox(width: 6),
                        if (isdifficile)
                          _buildMiniBadge('Difficile', AppColors.error),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: color.withOpacity(0.12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _deletePatient() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer le dossier de ${_patient.fullName} ?\n'
            'Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await Provider.of<PatientProvider>(context, listen: false)
                  .deletePatient(_patient.id!);
              if (mounted) {
                Navigator.pop(ctx);
                Navigator.pop(context, true);
              }
            },
            child: const Text('Supprimer',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
