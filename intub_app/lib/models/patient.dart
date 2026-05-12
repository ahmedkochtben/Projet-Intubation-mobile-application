class Patient {
  final String? id;
  final String nom;
  final String prenom;
  final String telephone;
  final String sexe;
  final DateTime dateNaissance;
  final double bmi;
  final String? userId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Patient({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
    required this.sexe,
    required this.dateNaissance,
    required this.bmi,
    this.userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  int get age {
    final now = DateTime.now();
    int a = now.year - dateNaissance.year;
    if (now.month < dateNaissance.month ||
        (now.month == dateNaissance.month && now.day < dateNaissance.day)) {
      a--;
    }
    return a;
  }

  String get fullName => '$prenom $nom';

  String get initials {
    String i = '';
    if (prenom.isNotEmpty) i += prenom[0].toUpperCase();
    if (nom.isNotEmpty) i += nom[0].toUpperCase();
    return i;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'telephone': telephone,
      'sexe': sexe,
      'dateNaissance': dateNaissance.toIso8601String(),
      'bmi': bmi,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      id: map['id']?.toString(),
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
      telephone: map['telephone'] ?? '',
      sexe: map['sexe'] ?? '',
      dateNaissance: map['dateNaissance'] != null
          ? DateTime.parse(map['dateNaissance'])
          : DateTime.now(),
      bmi: (map['bmi'] as num?)?.toDouble() ?? 0.0,
      userId: map['userId']?.toString(),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  Patient copyWith({
    String? id,
    String? nom,
    String? prenom,
    String? telephone,
    String? sexe,
    DateTime? dateNaissance,
    double? bmi,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Patient(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      telephone: telephone ?? this.telephone,
      sexe: sexe ?? this.sexe,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      bmi: bmi ?? this.bmi,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
