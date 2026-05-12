import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/patient.dart';
import '../../models/intubation.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/gradient_button.dart';
import '../../services/pdf_service.dart';
import 'intubation_form_screen.dart';
import '../../providers/intubation_provider.dart';

class IntubationDetailScreen extends StatelessWidget {
  final Intubation intubation;
  final Patient patient;

  const IntubationDetailScreen({
    super.key,
    required this.intubation,
    required this.patient,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail Intubation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => IntubationFormScreen(
                    patient: patient,
                    existingIntubation: intubation,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded, color: AppColors.error),
            onPressed: () => _confirmDelete(context),
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Génération du PDF en cours...')),
              );
              await PdfService.generateAndSharePdf(intubation, patient);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Patient info quick summary
            GlassCard(
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.primaryGradient,
                    ),
                    child: Center(
                      child: Text(
                        patient.initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient.fullName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Intubation le ${DateFormat('dd/MM/yyyy HH:mm').format(intubation.date)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Result block
            _buildResultCard(),
            const SizedBox(height: 24),

            // Details blocks
            _buildSection(
              'Antécédents & Symptômes',
              Icons.history_rounded,
              [
                if (intubation.intubationDifficileAtcd) 'Intubation difficile (ATCD)',
                if (intubation.saos) 'SAOS',
                if (intubation.diabete) 'Diabète',
                if (intubation.goitre) 'Goitre',
                if (intubation.maladieRhumatismale) 'Maladie rhumatismale',
                if (intubation.traumatismeCervical) 'Traumatisme cervical',
                if (intubation.brulureCervicoFaciale)
                  'Brûlure: ${intubation.brulureLocalisation ?? ''}',
                if (intubation.dysmorphieFaciale)
                  'Dysmorphie: ${intubation.dysmorphieLocalisation ?? ''}',
                if (intubation.tumeurCervicoFaciale)
                  'Tumeur: ${intubation.tumeurLocalisation ?? ''}',
                if (intubation.ronflement) 'Ronflement',
                if (intubation.dysphonie) 'Dysphonie',
                if (intubation.dysphagie) 'Dysphagie',
                if (intubation.acteOperatoire != null)
                  'Acte: ${intubation.acteOperatoire}',
              ],
            ),
            const SizedBox(height: 16),

            _buildSection(
              'Évaluation Clinique',
              Icons.medical_services_rounded,
              [
                'Score ASA: ${intubation.scoreASA}',
                'Mallampati: Grade ${intubation.mallampati}',
                'Distance thyromentonnière: ${intubation.distanceThyromentonniere}',
                'Ouverture buccale: ${intubation.ouvertureBuccale}',
                'Tour de cou: ${intubation.tourDeCou}',
                'Mobilité cervicale: ${intubation.mobiliteCervicale}',
                if (intubation.macroglossie) 'Macroglossie résent',
                if (intubation.scoreStopBang != null)
                  'Score STOPBANG: ${intubation.scoreStopBang}',
              ],
            ),
            const SizedBox(height: 16),

            _buildSection(
              'Déroulement',
              Icons.linear_scale_rounded,
              [
                'Type: ${intubation.typeIntubation}',
                'Intubation prévue: ${intubation.intubationPrevue}',
                'Score de Cormack: Grade ${intubation.scoreCormack}',
                'Nombre de tentatives: ${intubation.nombreTentatives}',
                if (intubation.videoLaryngoscope) 'Vidéolaryngoscope utilisé',
                if (intubation.guideEichmann) 'Guide d\'Eichmann utilisé',
              ],
            ),
            const SizedBox(height: 16),

            if (intubation.complications != null &&
                intubation.complications!.isNotEmpty)
              _buildSection(
                'Complications',
                Icons.warning_rounded,
                [intubation.complications!],
                isError: true,
              ),

            const SizedBox(height: 16),

            _buildSection(
              'Photos & Enregistrements',
              Icons.perm_media_rounded,
              [
                if (intubation.photoFace != null) 'Photo: Vue de face',
                if (intubation.photoProfil != null) 'Photo: Vue de profil',
                if (intubation.photoBoucheOuverte != null) 'Photo: Bouche ouverte',
                if (intubation.photoProfilNeutre != null) 'Photo: DD profil neutre',
                if (intubation.photoProfilExtension != null) 'Photo: DD profil en extension',
                if (intubation.audioA != null) 'Audio: Lettre أ',
                if (intubation.audioKha != null) 'Audio: Lettre خ',
                if (intubation.audioHa != null) 'Audio: Lettre ه',
                if (intubation.audioHaa != null) 'Audio: Lettre ح',
                if (intubation.audioGha != null) 'Audio: Lettre غ',
                if (intubation.audioAa != null) 'Audio: Lettre ع',
              ],
            ),

            const SizedBox(height: 32),
            GradientButton(
              onPressed: () => PdfService.generateAndSharePdf(intubation, patient),
              label: 'Générer le rapport PDF',
              icon: Icons.picture_as_pdf_rounded,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final isdifficile = intubation.intubationDifficileSfar;
    final color = isdifficile ? AppColors.error : AppColors.success;
    final icon = isdifficile ? Icons.warning_rounded : Icons.check_circle_rounded;
    final label = isdifficile ? 'Intubation Difficile' : 'Intubation Facile';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.2),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Résultat selon les critères SFAR',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<String> items,
      {bool isError = false}) {
    if (items.isEmpty) return const SizedBox();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon,
                  color: isError ? AppColors.error : AppColors.primary,
                  size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isError ? AppColors.error : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6, right: 8),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            isError ? AppColors.error : AppColors.textSecondary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Supprimer ce dossier', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce dossier d\'intubation ? Cette action est irréversible.', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (intubation.id != null) {
                final success = await Provider.of<IntubationProvider>(context, listen: false)
                    .deleteIntubation(intubation.id!, patient.id!);
                if (success && context.mounted) {
                  Navigator.pop(context); // Go back to list
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Dossier supprimé')),
                  );
                }
              }
            },
            child: const Text('Supprimer', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
