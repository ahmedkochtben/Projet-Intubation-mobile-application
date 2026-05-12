import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/patient.dart';
import '../models/intubation.dart';

class PdfService {
  static Future<void> generateAndSharePdf(Intubation intubation, Patient patient) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            _buildHeader(),
            pw.SizedBox(height: 20),
            _buildPatientInfo(patient),
            pw.SizedBox(height: 20),
            _buildIntubationContext(intubation),
            pw.SizedBox(height: 20),
            _buildClinicalEvaluation(intubation),
            pw.SizedBox(height: 20),
            _buildProcedure(intubation),
            if (intubation.complications != null && intubation.complications!.isNotEmpty) ...[
              pw.SizedBox(height: 20),
              _buildComplications(intubation),
            ],
            pw.SizedBox(height: 40),
            _buildFooter(),
          ];
        },
      ),
    );

    // Save and Share
    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/rapport_intubation_${patient.nom}_${DateFormat('yyyyMMdd').format(intubation.date)}.pdf');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Rapport d\'intubation pour ${patient.fullName}',
    );
  }

  static pw.Widget _buildHeader() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'IntubApp',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue800,
              ),
            ),
            pw.Text(
              'Anesthésie-Réanimation',
              style: pw.TextStyle(
                fontSize: 14,
                color: PdfColors.grey700,
              ),
            ),
          ],
        ),
        pw.Divider(color: PdfColors.blueGrey800),
        pw.SizedBox(height: 10),
        pw.Center(
          child: pw.Text(
            'RAPPORT D\'INTUBATION TRACHÉALE',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildPatientInfo(Patient patient) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        color: PdfColors.grey100,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('INFORMATIONS PATIENT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
          pw.Divider(color: PdfColors.grey400),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Nom complet: ${patient.fullName}'),
                  pw.Text('Sexe: ${patient.sexe}'),
                  pw.Text('Age: ${patient.age} ans'),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Né(e) le: ${DateFormat('dd/MM/yyyy').format(patient.dateNaissance)}'),
                  pw.Text('BMI: ${patient.bmi.toStringAsFixed(1)} kg/m²'),
                  pw.Text('Téléphone: ${patient.telephone}'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildIntubationContext(Intubation intubation) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('CONTEXTE & ANTÉCÉDENTS', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
        pw.SizedBox(height: 8),
        pw.Text('Date de l\'acte: ${DateFormat('dd/MM/yyyy à HH:mm').format(intubation.date)}'),
        if (intubation.acteOperatoire != null) pw.Text('Acte opératoire: ${intubation.acteOperatoire}'),
        pw.SizedBox(height: 8),
        _boolRow('Intubation difficile (ATCD)', intubation.intubationDifficileAtcd),
        _boolRow('SAOS', intubation.saos),
        _boolRow('Diabète', intubation.diabete),
        _boolRow('Symptômes (Ronflement/Dysphonie/Dysphagie)', intubation.ronflement || intubation.dysphonie || intubation.dysphagie),
      ],
    );
  }

  static pw.Widget _buildClinicalEvaluation(Intubation intubation) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('ÉVALUATION CLINIQUE', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
        pw.SizedBox(height: 8),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Score ASA: ${intubation.scoreASA}'),
                  pw.Text('Mallampati: Grade ${intubation.mallampati}'),
                  pw.Text('Ouverture buccale: ${intubation.ouvertureBuccale}'),
                  if (intubation.scoreStopBang != null)
                    pw.Text('Score STOPBANG: ${intubation.scoreStopBang}'),
                ],
              ),
            ),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('DTM: ${intubation.distanceThyromentonniere}'),
                  pw.Text('Tour de cou: ${intubation.tourDeCou}'),
                  pw.Text('Mobilité cervicale: ${intubation.mobiliteCervicale}'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildProcedure(Intubation intubation) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: intubation.intubationDifficileSfar ? PdfColors.red400 : PdfColors.green400),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        color: intubation.intubationDifficileSfar ? PdfColors.red50 : PdfColors.green50,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('DÉROULEMENT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: intubation.intubationDifficileSfar ? PdfColors.red800 : PdfColors.green800)),
          pw.Divider(color: intubation.intubationDifficileSfar ? PdfColors.red100 : PdfColors.green100),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Type: Intubation ${intubation.typeIntubation}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('Tentatives: ${intubation.nombreTentatives}'),
                  pw.Text('Cormack: Grade ${intubation.scoreCormack}'),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Résultat SFAR: ${intubation.intubationDifficileSfar ? "DIFFICILE" : "FACILE"}', 
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: intubation.intubationDifficileSfar ? PdfColors.red800 : PdfColors.green800)),
                  if (intubation.videoLaryngoscope) pw.Text('• Vidéolaryngoscope utilisé'),
                  if (intubation.guideEichmann) pw.Text('• Guide Eichmann utilisé'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildComplications(Intubation intubation) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('COMPLICATIONS', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: PdfColors.red900)),
        pw.SizedBox(height: 8),
        pw.Text(intubation.complications!),
      ],
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(color: PdfColors.grey400),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Généré par IntubApp le ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
            pw.Text('Signature du Médecin', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _boolRow(String label, bool value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.Container(
            width: 10,
            height: 10,
            decoration: pw.BoxDecoration(
              shape: pw.BoxShape.circle,
              color: value ? PdfColors.blueGrey800 : PdfColors.grey300,
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Text(label, style: pw.TextStyle(color: value ? PdfColors.black : PdfColors.grey600)),
        ],
      ),
    );
  }
}
