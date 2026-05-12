import 'dart:convert';

class Intubation {
  final String? id;
  final String patientId;
  final DateTime date;

  // Étape 1: Antécédents médicaux
  final bool intubationDifficileAtcd;
  final bool saos;
  final bool diabete;
  final bool goitre;
  final bool maladieRhumatismale;
  final bool traumatismeCervical;
  final bool brulureCervicoFaciale;
  final String? brulureLocalisation;
  final bool dysmorphieFaciale;
  final String? dysmorphieLocalisation;
  final bool tumeurCervicoFaciale;
  final String? tumeurLocalisation;
  final bool ronflement;
  final bool dysphonie;
  final bool dysphagie;
  final String? acteOperatoire;

  // Étape 2: Évaluation clinique
  final String scoreASA; // I, II, III
  final String mallampati; // I, II, III, IV
  final String distanceThyromentonniere; // <6cm, >6cm
  final String ouvertureBuccale; // <35mm, >35mm
  final String tourDeCou; // <45cm, >45cm
  final String mobiliteCervicale; // Souple, Raide
  final bool macroglossie;
  final int? scoreStopBang;

  // Étape 3: Évaluation du risque
  final String intubationPrevue; // Facile, Difficile

  // Étape 4: Données per-intubation
  final String typeIntubation; // Orale, Nasale
  final int nombreTentatives;
  final bool videoLaryngoscope;
  final bool guideEichmann;
  final String scoreCormack; // I, II, III, IV

  // Étape 5: Difficultés et complications
  final bool intubationDifficileSfar;
  final String? complications;

  // Étape 6: Données complémentaires
  final String? photoFace;
  final String? photoProfil;
  final String? photoBoucheOuverte;
  final String? photoProfilNeutre;
  final String? photoProfilExtension;
  final String? audioA;
  final String? audioKha;
  final String? audioHa;
  final String? audioHaa;
  final String? audioGha;
  final String? audioAa;

  // Metadata
  final DateTime createdAt;
  final DateTime updatedAt;

  Intubation({
    this.id,
    required this.patientId,
    DateTime? date,
    // Étape 1
    this.intubationDifficileAtcd = false,
    this.saos = false,
    this.diabete = false,
    this.goitre = false,
    this.maladieRhumatismale = false,
    this.traumatismeCervical = false,
    this.brulureCervicoFaciale = false,
    this.brulureLocalisation,
    this.dysmorphieFaciale = false,
    this.dysmorphieLocalisation,
    this.tumeurCervicoFaciale = false,
    this.tumeurLocalisation,
    this.ronflement = false,
    this.dysphonie = false,
    this.dysphagie = false,
    this.acteOperatoire,
    // Étape 2
    this.scoreASA = 'I',
    this.mallampati = 'I',
    this.distanceThyromentonniere = '>6cm',
    this.ouvertureBuccale = '>35mm',
    this.tourDeCou = '<45cm',
    this.mobiliteCervicale = 'Souple',
    this.macroglossie = false,
    this.scoreStopBang,
    // Étape 3
    this.intubationPrevue = 'Facile',
    // Étape 4
    this.typeIntubation = 'Orale',
    this.nombreTentatives = 1,
    this.videoLaryngoscope = false,
    this.guideEichmann = false,
    this.scoreCormack = 'I',
    // Étape 5
    this.intubationDifficileSfar = false,
    this.complications,
    // Étape 6
    this.photoFace,
    this.photoProfil,
    this.photoBoucheOuverte,
    this.photoProfilNeutre,
    this.photoProfilExtension,
    this.audioA,
    this.audioKha,
    this.audioHa,
    this.audioHaa,
    this.audioGha,
    this.audioAa,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : date = date ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'date': date.toIso8601String(),
      // Étape 1
      'intubationDifficileAtcd': intubationDifficileAtcd ? 1 : 0,
      'saos': saos ? 1 : 0,
      'diabete': diabete ? 1 : 0,
      'goitre': goitre ? 1 : 0,
      'maladieRhumatismale': maladieRhumatismale ? 1 : 0,
      'traumatismeCervical': traumatismeCervical ? 1 : 0,
      'brulureCervicoFaciale': brulureCervicoFaciale ? 1 : 0,
      'brulureLocalisation': brulureLocalisation,
      'dysmorphieFaciale': dysmorphieFaciale ? 1 : 0,
      'dysmorphieLocalisation': dysmorphieLocalisation,
      'tumeurCervicoFaciale': tumeurCervicoFaciale ? 1 : 0,
      'tumeurLocalisation': tumeurLocalisation,
      'ronflement': ronflement ? 1 : 0,
      'dysphonie': dysphonie ? 1 : 0,
      'dysphagie': dysphagie ? 1 : 0,
      'acteOperatoire': acteOperatoire,
      // Étape 2
      'scoreASA': scoreASA,
      'mallampati': mallampati,
      'distanceThyromentonniere': distanceThyromentonniere,
      'ouvertureBuccale': ouvertureBuccale,
      'tourDeCou': tourDeCou,
      'mobiliteCervicale': mobiliteCervicale,
      'macroglossie': macroglossie ? 1 : 0,
      'scoreStopBang': scoreStopBang,
      // Étape 3
      'intubationPrevue': intubationPrevue,
      // Étape 4
      'typeIntubation': typeIntubation,
      'nombreTentatives': nombreTentatives,
      'videoLaryngoscope': videoLaryngoscope ? 1 : 0,
      'guideEichmann': guideEichmann ? 1 : 0,
      'scoreCormack': scoreCormack,
      // Étape 5
      'intubationDifficileSfar': intubationDifficileSfar ? 1 : 0,
      'complications': complications,
      // Étape 6
      'photoFace': photoFace,
      'photoProfil': photoProfil,
      'photoBoucheOuverte': photoBoucheOuverte,
      'photoProfilNeutre': photoProfilNeutre,
      'photoProfilExtension': photoProfilExtension,
      'audioA': audioA,
      'audioKha': audioKha,
      'audioHa': audioHa,
      'audioHaa': audioHaa,
      'audioGha': audioGha,
      'audioAa': audioAa,
      // Metadata
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Intubation.fromMap(Map<String, dynamic> map) {
    // Remove generic photos logic

    return Intubation(
      id: map['id']?.toString(),
      patientId: map['patientId'].toString(),
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      // Étape 1
      intubationDifficileAtcd: map['intubationDifficileAtcd'] == 1,
      saos: map['saos'] == 1,
      diabete: map['diabete'] == 1,
      goitre: map['goitre'] == 1,
      maladieRhumatismale: map['maladieRhumatismale'] == 1,
      traumatismeCervical: map['traumatismeCervical'] == 1,
      brulureCervicoFaciale: map['brulureCervicoFaciale'] == 1,
      brulureLocalisation: map['brulureLocalisation'],
      dysmorphieFaciale: map['dysmorphieFaciale'] == 1,
      dysmorphieLocalisation: map['dysmorphieLocalisation'],
      tumeurCervicoFaciale: map['tumeurCervicoFaciale'] == 1,
      tumeurLocalisation: map['tumeurLocalisation'],
      ronflement: map['ronflement'] == 1,
      dysphonie: map['dysphonie'] == 1,
      dysphagie: map['dysphagie'] == 1,
      acteOperatoire: map['acteOperatoire'],
      // Étape 2
      scoreASA: map['scoreASA'] ?? 'I',
      mallampati: map['mallampati'] ?? 'I',
      distanceThyromentonniere: map['distanceThyromentonniere'] ?? '>6cm',
      ouvertureBuccale: map['ouvertureBuccale'] ?? '>35mm',
      tourDeCou: map['tourDeCou'] ?? '<45cm',
      mobiliteCervicale: map['mobiliteCervicale'] ?? 'Souple',
      macroglossie: map['macroglossie'] == 1,
      scoreStopBang: map['scoreStopBang'] as int?,
      // Étape 3
      intubationPrevue: map['intubationPrevue'] ?? 'Facile',
      // Étape 4
      typeIntubation: map['typeIntubation'] ?? 'Orale',
      nombreTentatives: map['nombreTentatives'] as int? ?? 1,
      videoLaryngoscope: map['videoLaryngoscope'] == 1,
      guideEichmann: map['guideEichmann'] == 1,
      scoreCormack: map['scoreCormack'] ?? 'I',
      // Étape 5
      intubationDifficileSfar: map['intubationDifficileSfar'] == 1,
      complications: map['complications'],
      // Étape 6
      photoFace: map['photoFace'],
      photoProfil: map['photoProfil'],
      photoBoucheOuverte: map['photoBoucheOuverte'],
      photoProfilNeutre: map['photoProfilNeutre'],
      photoProfilExtension: map['photoProfilExtension'],
      audioA: map['audioA'],
      audioKha: map['audioKha'],
      audioHa: map['audioHa'],
      audioHaa: map['audioHaa'],
      audioGha: map['audioGha'],
      audioAa: map['audioAa'],
      // Metadata
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  Intubation copyWith({
    String? id,
    String? patientId,
    DateTime? date,
    bool? intubationDifficileAtcd,
    bool? saos,
    bool? diabete,
    bool? goitre,
    bool? maladieRhumatismale,
    bool? traumatismeCervical,
    bool? brulureCervicoFaciale,
    String? brulureLocalisation,
    bool? dysmorphieFaciale,
    String? dysmorphieLocalisation,
    bool? tumeurCervicoFaciale,
    String? tumeurLocalisation,
    bool? ronflement,
    bool? dysphonie,
    bool? dysphagie,
    String? acteOperatoire,
    String? scoreASA,
    String? mallampati,
    String? distanceThyromentonniere,
    String? ouvertureBuccale,
    String? tourDeCou,
    String? mobiliteCervicale,
    bool? macroglossie,
    int? scoreStopBang,
    String? intubationPrevue,
    String? typeIntubation,
    int? nombreTentatives,
    bool? videoLaryngoscope,
    bool? guideEichmann,
    String? scoreCormack,
    bool? intubationDifficileSfar,
    String? complications,
    String? photoFace,
    String? photoProfil,
    String? photoBoucheOuverte,
    String? photoProfilNeutre,
    String? photoProfilExtension,
    String? audioA,
    String? audioKha,
    String? audioHa,
    String? audioHaa,
    String? audioGha,
    String? audioAa,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Intubation(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      date: date ?? this.date,
      intubationDifficileAtcd: intubationDifficileAtcd ?? this.intubationDifficileAtcd,
      saos: saos ?? this.saos,
      diabete: diabete ?? this.diabete,
      goitre: goitre ?? this.goitre,
      maladieRhumatismale: maladieRhumatismale ?? this.maladieRhumatismale,
      traumatismeCervical: traumatismeCervical ?? this.traumatismeCervical,
      brulureCervicoFaciale: brulureCervicoFaciale ?? this.brulureCervicoFaciale,
      brulureLocalisation: brulureLocalisation ?? this.brulureLocalisation,
      dysmorphieFaciale: dysmorphieFaciale ?? this.dysmorphieFaciale,
      dysmorphieLocalisation: dysmorphieLocalisation ?? this.dysmorphieLocalisation,
      tumeurCervicoFaciale: tumeurCervicoFaciale ?? this.tumeurCervicoFaciale,
      tumeurLocalisation: tumeurLocalisation ?? this.tumeurLocalisation,
      ronflement: ronflement ?? this.ronflement,
      dysphonie: dysphonie ?? this.dysphonie,
      dysphagie: dysphagie ?? this.dysphagie,
      acteOperatoire: acteOperatoire ?? this.acteOperatoire,
      scoreASA: scoreASA ?? this.scoreASA,
      mallampati: mallampati ?? this.mallampati,
      distanceThyromentonniere: distanceThyromentonniere ?? this.distanceThyromentonniere,
      ouvertureBuccale: ouvertureBuccale ?? this.ouvertureBuccale,
      tourDeCou: tourDeCou ?? this.tourDeCou,
      mobiliteCervicale: mobiliteCervicale ?? this.mobiliteCervicale,
      macroglossie: macroglossie ?? this.macroglossie,
      scoreStopBang: scoreStopBang ?? this.scoreStopBang,
      intubationPrevue: intubationPrevue ?? this.intubationPrevue,
      typeIntubation: typeIntubation ?? this.typeIntubation,
      nombreTentatives: nombreTentatives ?? this.nombreTentatives,
      videoLaryngoscope: videoLaryngoscope ?? this.videoLaryngoscope,
      guideEichmann: guideEichmann ?? this.guideEichmann,
      scoreCormack: scoreCormack ?? this.scoreCormack,
      intubationDifficileSfar: intubationDifficileSfar ?? this.intubationDifficileSfar,
      complications: complications ?? this.complications,
      photoFace: photoFace ?? this.photoFace,
      photoProfil: photoProfil ?? this.photoProfil,
      photoBoucheOuverte: photoBoucheOuverte ?? this.photoBoucheOuverte,
      photoProfilNeutre: photoProfilNeutre ?? this.photoProfilNeutre,
      photoProfilExtension: photoProfilExtension ?? this.photoProfilExtension,
      audioA: audioA ?? this.audioA,
      audioKha: audioKha ?? this.audioKha,
      audioHa: audioHa ?? this.audioHa,
      audioHaa: audioHaa ?? this.audioHaa,
      audioGha: audioGha ?? this.audioGha,
      audioAa: audioAa ?? this.audioAa,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
