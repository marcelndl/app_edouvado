

enum UserRole {
  client,
  ouvrier,
  patron,
  admin,
}

class UserModel {
  final String uid;
  final String email;
  final String nom;
  final String prenom;
  final UserRole role;
  final List<String>? competences;
  final String? localisation;
  final bool? statutCompte;

  String get displayName => '$prenom $nom';

  UserModel({
    required this.uid,
    required this.email,
    required this.nom,
    required this.prenom,
    required this.role,
    this.competences,
    this.localisation,
    this.statutCompte,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      uid: documentId,
      email: data['email'] ?? '',
      nom: data['nom'] ?? '',
      prenom: data['prenom'] ?? '',
      role: UserRole.values.firstWhere((e) => e.toString() == 'UserRole.${data['typeUtilisateur']}', orElse: () => UserRole.client),
      competences: data['competences'] != null ? List<String>.from(data['competences']) : null,
      localisation: data['localisation'],
      statutCompte: data['statutCompte'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'nom': nom,
      'prenom': prenom,
      'typeUtilisateur': role.toString().split('.').last,
      'competences': competences,
      'localisation': localisation,
      'statutCompte': statutCompte,
    };
  }
}