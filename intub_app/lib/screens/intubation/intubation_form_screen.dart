import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/patient.dart';
import '../../models/intubation.dart';
import '../../providers/intubation_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/gradient_button.dart';

class IntubationFormScreen extends StatefulWidget {
  final Patient patient;
  final Intubation? existingIntubation;
  const IntubationFormScreen({super.key, required this.patient, this.existingIntubation});
  @override
  State<IntubationFormScreen> createState() => _IntubationFormScreenState();
}

class _IntubationFormScreenState extends State<IntubationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _intubDifficileAtcd = false;
  bool _saos = false;
  bool _diabete = false;
  bool _goitre = false;
  bool _maladieRhumatismale = false;
  bool _traumatismeCervical = false;
  bool _brulureCervicoFaciale = false;
  final _brulureLocCtrl = TextEditingController();
  bool _dysmorphieFaciale = false;
  final _dysmorphieLocCtrl = TextEditingController();
  bool _tumeurCervicoFaciale = false;
  final _tumeurLocCtrl = TextEditingController();
  bool _ronflement = false;
  bool _dysphonie = false;
  bool _dysphagie = false;
  final _acteOperatoireCtrl = TextEditingController();
  String _scoreASA = 'I';
  String _mallampati = 'I';
  String _distanceThyro = '>6cm';
  String _ouvertureBuccale = '>35mm';
  String _tourDeCou = '<45cm';
  String _mobiliteCervicale = 'Souple';
  bool _macroglossie = false;
  final _stopBangCtrl = TextEditingController();
  String _intubationPrevue = 'Facile';
  String _typeIntubation = 'Orale';
  int _nombreTentatives = 1;
  bool _videoLaryngoscope = false;
  bool _guideEichmann = false;
  String _scoreCormack = 'I';
  bool _intubDifficileSfar = false;
  final _complicationsCtrl = TextEditingController();
  String? _photoFace;
  String? _photoProfil;
  String? _photoBoucheOuverte;
  String? _photoProfilNeutre;
  String? _photoProfilExtension;
  
  String? _audioA;
  String? _audioKha;
  String? _audioHa;
  String? _audioHaa;
  String? _audioGha;
  String? _audioAa;
  
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    if (widget.existingIntubation != null) {
      final i = widget.existingIntubation!;
      _intubDifficileAtcd = i.intubationDifficileAtcd;
      _saos = i.saos; _diabete = i.diabete; _goitre = i.goitre;
      _maladieRhumatismale = i.maladieRhumatismale;
      _traumatismeCervical = i.traumatismeCervical;
      _brulureCervicoFaciale = i.brulureCervicoFaciale;
      _brulureLocCtrl.text = i.brulureLocalisation ?? '';
      _dysmorphieFaciale = i.dysmorphieFaciale;
      _dysmorphieLocCtrl.text = i.dysmorphieLocalisation ?? '';
      _tumeurCervicoFaciale = i.tumeurCervicoFaciale;
      _tumeurLocCtrl.text = i.tumeurLocalisation ?? '';
      _ronflement = i.ronflement; _dysphonie = i.dysphonie; _dysphagie = i.dysphagie;
      _acteOperatoireCtrl.text = i.acteOperatoire ?? '';
      _scoreASA = i.scoreASA; _mallampati = i.mallampati;
      _distanceThyro = i.distanceThyromentonniere;
      _ouvertureBuccale = i.ouvertureBuccale; _tourDeCou = i.tourDeCou;
      _mobiliteCervicale = i.mobiliteCervicale; _macroglossie = i.macroglossie;
      _stopBangCtrl.text = i.scoreStopBang?.toString() ?? '';
      _intubationPrevue = i.intubationPrevue; _typeIntubation = i.typeIntubation;
      _nombreTentatives = i.nombreTentatives; _videoLaryngoscope = i.videoLaryngoscope;
      _guideEichmann = i.guideEichmann; _scoreCormack = i.scoreCormack;
      _intubDifficileSfar = i.intubationDifficileSfar;
      _complicationsCtrl.text = i.complications ?? '';
      _photoFace = i.photoFace;
      _photoProfil = i.photoProfil;
      _photoBoucheOuverte = i.photoBoucheOuverte;
      _photoProfilNeutre = i.photoProfilNeutre;
      _photoProfilExtension = i.photoProfilExtension;
      _audioA = i.audioA;
      _audioKha = i.audioKha;
      _audioHa = i.audioHa;
      _audioHaa = i.audioHaa;
      _audioGha = i.audioGha;
      _audioAa = i.audioAa;
    }
  }

  Intubation _buildIntubation() => Intubation(
    id: widget.existingIntubation?.id, patientId: widget.patient.id!,
    intubationDifficileAtcd: _intubDifficileAtcd, saos: _saos, diabete: _diabete,
    goitre: _goitre, maladieRhumatismale: _maladieRhumatismale,
    traumatismeCervical: _traumatismeCervical, brulureCervicoFaciale: _brulureCervicoFaciale,
    brulureLocalisation: _brulureLocCtrl.text.isNotEmpty ? _brulureLocCtrl.text : null,
    dysmorphieFaciale: _dysmorphieFaciale,
    dysmorphieLocalisation: _dysmorphieLocCtrl.text.isNotEmpty ? _dysmorphieLocCtrl.text : null,
    tumeurCervicoFaciale: _tumeurCervicoFaciale,
    tumeurLocalisation: _tumeurLocCtrl.text.isNotEmpty ? _tumeurLocCtrl.text : null,
    ronflement: _ronflement, dysphonie: _dysphonie, dysphagie: _dysphagie,
    acteOperatoire: _acteOperatoireCtrl.text.isNotEmpty ? _acteOperatoireCtrl.text : null,
    scoreASA: _scoreASA, mallampati: _mallampati, distanceThyromentonniere: _distanceThyro,
    ouvertureBuccale: _ouvertureBuccale, tourDeCou: _tourDeCou,
    mobiliteCervicale: _mobiliteCervicale, macroglossie: _macroglossie,
    scoreStopBang: int.tryParse(_stopBangCtrl.text), intubationPrevue: _intubationPrevue,
    typeIntubation: _typeIntubation, nombreTentatives: _nombreTentatives,
    videoLaryngoscope: _videoLaryngoscope, guideEichmann: _guideEichmann,
    scoreCormack: _scoreCormack, intubationDifficileSfar: _intubDifficileSfar,
    complications: _complicationsCtrl.text.isNotEmpty ? _complicationsCtrl.text : null,
    photoFace: _photoFace,
    photoProfil: _photoProfil,
    photoBoucheOuverte: _photoBoucheOuverte,
    photoProfilNeutre: _photoProfilNeutre,
    photoProfilExtension: _photoProfilExtension,
    audioA: _audioA,
    audioKha: _audioKha,
    audioHa: _audioHa,
    audioHaa: _audioHaa,
    audioGha: _audioGha,
    audioAa: _audioAa,
  );

  Future<void> _save() async {
    final provider = Provider.of<IntubationProvider>(context, listen: false);
    provider.updateCurrentIntubation(_buildIntubation());
    final result = await provider.saveIntubation();
    if (result > 0 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: const [
          Icon(Icons.check_circle, color: AppColors.success), SizedBox(width: 12),
          Text('Dossier d\'intubation sauvegardé'),
        ]),
        backgroundColor: AppColors.surface,
      ));
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _brulureLocCtrl.dispose(); _dysmorphieLocCtrl.dispose();
    _tumeurLocCtrl.dispose(); _acteOperatoireCtrl.dispose();
    _stopBangCtrl.dispose(); _complicationsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Antécédents', 'Évaluation\nclinique', 'Risque',
      'Per-intubation', 'Complications', 'Compléments'];
    return Scaffold(
      appBar: AppBar(title: Text('Intubation - ${widget.patient.fullName}')),
      body: Column(children: [
        // Step indicator
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: List.generate(6, (i) {
              final active = i == _currentStep;
              final done = i < _currentStep;
              return GestureDetector(
                onTap: () => setState(() => _currentStep = i),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: active ? AppColors.primaryGradient : null,
                    color: done ? AppColors.success.withOpacity(0.14) : active ? null : AppColors.surfaceLight,
                    border: Border.all(color: done ? AppColors.success.withOpacity(0.4) : active ? Colors.transparent : Colors.white.withOpacity(0.06)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    done ? const Icon(Icons.check_circle, color: AppColors.success, size: 16)
                      : Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, color: active ? Colors.white.withOpacity(0.3) : AppColors.surfaceLight),
                        child: Center(child: Text('${i + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: active ? Colors.white : AppColors.textMuted)))),
                    const SizedBox(width: 6),
                    Text(titles[i], style: TextStyle(fontSize: 10, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: active ? Colors.white : done ? AppColors.success : AppColors.textSecondary)),
                  ]),
                ),
              );
            })),
          ),
        ),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Form(key: _formKey, child: _buildStep()))),
        // Nav buttons
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06)))),
          child: Row(children: [
            if (_currentStep > 0) Expanded(child: OutlinedButton.icon(onPressed: () => setState(() => _currentStep--), icon: const Icon(Icons.arrow_back_rounded, size: 18), label: const Text('Précédent'))),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(flex: 2, child: _currentStep < 5
              ? GradientButton(onPressed: () => setState(() => _currentStep++), label: 'Suivant', icon: Icons.arrow_forward_rounded)
              : GradientButton(onPressed: _save, label: 'Enregistrer', icon: Icons.save_rounded, colors: [AppColors.success, const Color(0xFF81C784)])),
          ]),
        ),
      ]),
    );
  }

  Widget _buildStep() {
    switch (_currentStep) {
      case 0: return _step1();
      case 1: return _step2();
      case 2: return _step3();
      case 3: return _step4();
      case 4: return _step5();
      case 5: return _step6();
      default: return const SizedBox();
    }
  }

  Widget _header(String n, String t, String s) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), gradient: AppColors.primaryGradient),
      child: Text(n, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
    const SizedBox(height: 8),
    Text(t, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
    const SizedBox(height: 4),
    Text(s, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
  ]);

  Widget _label(String l) => Padding(padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Text(l, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)));

  Widget _sw(String label, bool val, ValueChanged<bool> fn) => Container(
    margin: const EdgeInsets.symmetric(vertical: 3),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12),
      color: val ? AppColors.primary.withOpacity(0.08) : AppColors.surfaceLight,
      border: Border.all(color: val ? AppColors.primary.withOpacity(0.3) : Colors.white.withOpacity(0.06))),
    child: SwitchListTile(title: Text(label, style: TextStyle(color: val ? AppColors.textPrimary : AppColors.textSecondary, fontWeight: val ? FontWeight.w600 : FontWeight.normal, fontSize: 14)),
      value: val, onChanged: fn, activeColor: AppColors.primary, dense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 12)));

  Widget _seg(List<String> opts, String sel, ValueChanged<String> fn) => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: AppColors.surfaceLight), padding: const EdgeInsets.all(4),
    child: Row(children: opts.map((o) {
      final s = o == sel;
      return Expanded(child: GestureDetector(onTap: () => fn(o),
        child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: s ? AppColors.primaryGradient : null),
          child: Center(child: Text(o, style: TextStyle(color: s ? Colors.white : AppColors.textSecondary, fontWeight: s ? FontWeight.w700 : FontWeight.normal, fontSize: 15))))));
    }).toList()));

  Widget _bin(String l1, String l2, String cur, String v1, String v2, ValueChanged<String> fn) => Row(children: [
    Expanded(child: GestureDetector(onTap: () => fn(v1), child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: cur == v1 ? AppColors.primary.withOpacity(0.15) : AppColors.surfaceLight,
        border: Border.all(color: cur == v1 ? AppColors.primary : Colors.white.withOpacity(0.06), width: cur == v1 ? 1.5 : 1)),
      child: Center(child: Text(l1, style: TextStyle(color: cur == v1 ? AppColors.primary : AppColors.textSecondary, fontWeight: cur == v1 ? FontWeight.w700 : FontWeight.normal, fontSize: 14)))))),
    const SizedBox(width: 12),
    Expanded(child: GestureDetector(onTap: () => fn(v2), child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: cur == v2 ? AppColors.primary.withOpacity(0.15) : AppColors.surfaceLight,
        border: Border.all(color: cur == v2 ? AppColors.primary : Colors.white.withOpacity(0.06), width: cur == v2 ? 1.5 : 1)),
      child: Center(child: Text(l2, style: TextStyle(color: cur == v2 ? AppColors.primary : AppColors.textSecondary, fontWeight: cur == v2 ? FontWeight.w700 : FontWeight.normal, fontSize: 14)))))),
  ]);

  Widget _riskCard(String l, IconData ic, Color c, bool s, VoidCallback fn) => Expanded(child: GestureDetector(onTap: fn,
    child: AnimatedContainer(duration: const Duration(milliseconds: 200), height: 140,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: s ? c.withOpacity(0.15) : AppColors.surfaceLight,
        border: Border.all(color: s ? c : Colors.white.withOpacity(0.06), width: s ? 2 : 1)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(ic, color: c, size: 44), const SizedBox(height: 10),
        Text(l, style: TextStyle(color: s ? c : AppColors.textSecondary, fontWeight: FontWeight.w700, fontSize: 16))]))));

  // STEPS
  Widget _step1() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _header('1/6', 'Antécédents médicaux', 'Renseignez les antécédents du patient'),
    const SizedBox(height: 20),
    TextFormField(controller: _acteOperatoireCtrl, style: const TextStyle(color: AppColors.textPrimary),
      decoration: const InputDecoration(labelText: 'Acte opératoire', prefixIcon: Icon(Icons.local_hospital_outlined))),
    const SizedBox(height: 16), _label('ATCDS'),
    _sw('Intubation difficile', _intubDifficileAtcd, (v) => setState(() => _intubDifficileAtcd = v)),
    _sw('SAOS', _saos, (v) => setState(() => _saos = v)),
    _sw('Diabète', _diabete, (v) => setState(() => _diabete = v)),
    _sw('Goitre', _goitre, (v) => setState(() => _goitre = v)),
    _sw('Maladie rhumatismale', _maladieRhumatismale, (v) => setState(() => _maladieRhumatismale = v)),
    _sw('Traumatisme cervical', _traumatismeCervical, (v) => setState(() => _traumatismeCervical = v)),
    _sw('Brûlure cervico-faciale', _brulureCervicoFaciale, (v) => setState(() => _brulureCervicoFaciale = v)),
    if (_brulureCervicoFaciale) Padding(padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: TextFormField(controller: _brulureLocCtrl, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: const InputDecoration(hintText: 'Localisation...', contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)))),
    _sw('Dysmorphie crâniofaciale', _dysmorphieFaciale, (v) => setState(() => _dysmorphieFaciale = v)),
    if (_dysmorphieFaciale) Padding(padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: TextFormField(controller: _dysmorphieLocCtrl, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: const InputDecoration(hintText: 'Localisation...', contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)))),
    _sw('Tumeur cervicofaciale', _tumeurCervicoFaciale, (v) => setState(() => _tumeurCervicoFaciale = v)),
    if (_tumeurCervicoFaciale) Padding(padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: TextFormField(controller: _tumeurLocCtrl, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: const InputDecoration(hintText: 'Localisation...', contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)))),
    const SizedBox(height: 8), _label('Symptômes'),
    _sw('Ronflement', _ronflement, (v) => setState(() => _ronflement = v)),
    _sw('Dysphonie', _dysphonie, (v) => setState(() => _dysphonie = v)),
    _sw('Dysphagie', _dysphagie, (v) => setState(() => _dysphagie = v)),
  ]);

  Widget _step2() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _header('2/6', 'Évaluation clinique', 'Paramètres d\'évaluation pré-intubation'),
    const SizedBox(height: 20),
    _label('Score ASA'), const SizedBox(height: 8), _seg(['I', 'II', 'III'], _scoreASA, (v) => setState(() => _scoreASA = v)),
    const SizedBox(height: 20), _label('Mallampati'), const SizedBox(height: 8), _seg(['I', 'II', 'III', 'IV'], _mallampati, (v) => setState(() => _mallampati = v)),
    const SizedBox(height: 20), _label('Distance thyromentonnière'), const SizedBox(height: 8), _bin('<6 cm', '>6 cm', _distanceThyro, '<6cm', '>6cm', (v) => setState(() => _distanceThyro = v)),
    const SizedBox(height: 20), _label('Ouverture buccale'), const SizedBox(height: 8), _bin('<35 mm', '>35 mm', _ouvertureBuccale, '<35mm', '>35mm', (v) => setState(() => _ouvertureBuccale = v)),
    const SizedBox(height: 20), _label('Tour de cou'), const SizedBox(height: 8), _bin('<45 cm', '>45 cm', _tourDeCou, '<45cm', '>45cm', (v) => setState(() => _tourDeCou = v)),
    const SizedBox(height: 20), _label('Mobilité cervicale'), const SizedBox(height: 8), _bin('Souple', 'Raide', _mobiliteCervicale, 'Souple', 'Raide', (v) => setState(() => _mobiliteCervicale = v)),
    const SizedBox(height: 16), _sw('Macroglossie', _macroglossie, (v) => setState(() => _macroglossie = v)),
    const SizedBox(height: 16),
    TextFormField(controller: _stopBangCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: AppColors.textPrimary),
      decoration: const InputDecoration(labelText: 'Score STOPBANG', prefixIcon: Icon(Icons.score_outlined), hintText: '0-8')),
  ]);

  Widget _step3() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _header('3/6', 'Évaluation du risque', 'Intubation prévue facile ou difficile'),
    const SizedBox(height: 32),
    Row(children: [
      _riskCard('Facile', Icons.check_circle_rounded, AppColors.success, _intubationPrevue == 'Facile', () => setState(() => _intubationPrevue = 'Facile')),
      const SizedBox(width: 16),
      _riskCard('Difficile', Icons.warning_rounded, AppColors.error, _intubationPrevue == 'Difficile', () => setState(() => _intubationPrevue = 'Difficile')),
    ]),
    const SizedBox(height: 24),
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(14),
      color: (_intubationPrevue == 'Difficile' ? AppColors.error : AppColors.success).withOpacity(0.1)),
      child: Row(children: [
        Icon(Icons.info_outline, color: _intubationPrevue == 'Difficile' ? AppColors.error : AppColors.success),
        const SizedBox(width: 12),
        Expanded(child: Text(_intubationPrevue == 'Difficile' ? 'Préparez le matériel spécifique.' : 'Intubation prévue facile.',
          style: TextStyle(color: _intubationPrevue == 'Difficile' ? AppColors.error : AppColors.success, fontSize: 14))),
      ])),
  ]);

  Widget _step4() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _header('4/6', 'Données per-intubation', 'Déroulement de l\'acte'),
    const SizedBox(height: 20), _label('Type'), const SizedBox(height: 8),
    _bin('Orale', 'Nasale', _typeIntubation, 'Orale', 'Nasale', (v) => setState(() => _typeIntubation = v)),
    const SizedBox(height: 20), _label('Nombre de tentatives'), const SizedBox(height: 8),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      IconButton(onPressed: _nombreTentatives > 1 ? () => setState(() => _nombreTentatives--) : null,
        icon: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surfaceLight), child: const Icon(Icons.remove, color: AppColors.primary))),
      Container(width: 80, padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: AppColors.surfaceLight,
        border: Border.all(color: AppColors.primary.withOpacity(0.3))),
        child: Center(child: Text('$_nombreTentatives', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primary)))),
      IconButton(onPressed: () => setState(() => _nombreTentatives++),
        icon: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surfaceLight), child: const Icon(Icons.add, color: AppColors.primary))),
    ]),
    const SizedBox(height: 20), _label('Matériel'),
    _sw('Vidéolaryngoscope', _videoLaryngoscope, (v) => setState(() => _videoLaryngoscope = v)),
    _sw('Guide Eichmann', _guideEichmann, (v) => setState(() => _guideEichmann = v)),
    const SizedBox(height: 20), _label('Score de Cormack'), const SizedBox(height: 8),
    _seg(['I', 'II', 'III', 'IV'], _scoreCormack, (v) => setState(() => _scoreCormack = v)),
  ]);

  Widget _step5() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _header('5/6', 'Difficultés et complications', 'Documenter les difficultés'),
    const SizedBox(height: 20), _label('Intubation (selon SFAR)'), const SizedBox(height: 8),
    Row(children: [
      _riskCard('Facile', Icons.thumb_up_rounded, AppColors.success, !_intubDifficileSfar, () => setState(() => _intubDifficileSfar = false)),
      const SizedBox(width: 16),
      _riskCard('Difficile', Icons.thumb_down_rounded, AppColors.error, _intubDifficileSfar, () => setState(() => _intubDifficileSfar = true)),
    ]),
    const SizedBox(height: 20), _label('Complications'),  const SizedBox(height: 8),
    TextFormField(controller: _complicationsCtrl, maxLines: 4, style: const TextStyle(color: AppColors.textPrimary),
      decoration: const InputDecoration(hintText: 'Décrivez les complications...', alignLabelWithHint: true)),
  ]);

  Widget _buildPhotoField(String label, String? path, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            if (path != null) {
              onChanged(null);
              return;
            }
            final picker = ImagePicker();
            final img = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024);
            if (img != null) onChanged(img.path);
          },
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.surfaceLight,
              border: Border.all(color: path != null ? AppColors.success.withOpacity(0.5) : AppColors.primary.withOpacity(0.3), width: 1.5),
            ),
            child: path != null
                ? Stack(
                    children: [
                      const Center(child: Icon(Icons.check_circle, color: AppColors.success, size: 40)),
                      Positioned(top: 8, right: 8, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.error), child: const Icon(Icons.close, color: Colors.white, size: 16))),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.add_a_photo_rounded, color: AppColors.primary, size: 28),
                      SizedBox(height: 6),
                      Text('Ajouter', style: TextStyle(color: AppColors.primary, fontSize: 12)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildAudioField(String label, String? path, ValueChanged<String?> onChanged) {
    final isRecorded = path != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isRecorded ? AppColors.success.withOpacity(0.1) : AppColors.surfaceLight,
        border: Border.all(color: isRecorded ? AppColors.success.withOpacity(0.3) : Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(shape: BoxShape.circle, color: isRecorded ? AppColors.success.withOpacity(0.2) : AppColors.primary.withOpacity(0.15)),
            child: Icon(isRecorded ? Icons.check : Icons.mic, color: isRecorded ? AppColors.success : AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text('Enregistrement ($label)', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 14))),
          GestureDetector(
            onTap: () {
              // Simulate recording for TP
              onChanged(isRecorded ? null : 'recorded_path.mp3');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: isRecorded ? AppColors.error.withOpacity(0.1) : AppColors.primary,
              ),
              child: Text(isRecorded ? 'Supprimer' : 'Enregistrer', style: TextStyle(color: isRecorded ? AppColors.error : Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _step6() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _header('6/6', 'Données complémentaires', 'Photos et audio spécifiques'),
    const SizedBox(height: 20), _label('Photos du patient'), const SizedBox(height: 12),
    Row(
      children: [
        Expanded(child: _buildPhotoField('Vue de face', _photoFace, (p) => setState(() => _photoFace = p))),
        const SizedBox(width: 12),
        Expanded(child: _buildPhotoField('Vue de profil', _photoProfil, (p) => setState(() => _photoProfil = p))),
      ],
    ),
    const SizedBox(height: 12),
    Row(
      children: [
        Expanded(child: _buildPhotoField('Bouche ouverte', _photoBoucheOuverte, (p) => setState(() => _photoBoucheOuverte = p))),
        const SizedBox(width: 12),
        Expanded(child: _buildPhotoField('DD profil neutre', _photoProfilNeutre, (p) => setState(() => _photoProfilNeutre = p))),
      ],
    ),
    const SizedBox(height: 12),
    Row(
      children: [
        Expanded(child: _buildPhotoField('DD profil en extension', _photoProfilExtension, (p) => setState(() => _photoProfilExtension = p))),
        const SizedBox(width: 12),
        const Expanded(child: SizedBox()), // Placeholder to keep grid aligned
      ],
    ),
    const SizedBox(height: 24), _label('Enregistrements vocaux (Audio)'), const SizedBox(height: 12),
    _buildAudioField('Lettre أ', _audioA, (p) => setState(() => _audioA = p)),
    _buildAudioField('Lettre خ', _audioKha, (p) => setState(() => _audioKha = p)),
    _buildAudioField('Lettre ه', _audioHa, (p) => setState(() => _audioHa = p)),
    _buildAudioField('Lettre ح', _audioHaa, (p) => setState(() => _audioHaa = p)),
    _buildAudioField('Lettre غ', _audioGha, (p) => setState(() => _audioGha = p)),
    _buildAudioField('Lettre ع', _audioAa, (p) => setState(() => _audioAa = p)),
    const SizedBox(height: 24),

    // Summary
    GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Résumé', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      const SizedBox(height: 12),
      _sumRow('Patient', widget.patient.fullName), _sumRow('ASA', _scoreASA),
      _sumRow('Mallampati', _mallampati), _sumRow('Prévue', _intubationPrevue),
      _sumRow('Type', _typeIntubation), _sumRow('Cormack', _scoreCormack),
      _sumRow('Tentatives', '$_nombreTentatives'),
      _sumRow('Résultat', _intubDifficileSfar ? 'Difficile (SFAR)' : 'Facile'),
    ])),
  ]);

  Widget _sumRow(String l, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      Text(v, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
    ]));
}
