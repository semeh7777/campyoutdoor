class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? status;
  final DateTime? joinedDate;
  final int? siteId;
  final int? sortieId;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.status,
    this.joinedDate,
    this.siteId,
    this.sortieId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? json['nom'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'user',
      phone: json['phone'] as String? ?? json['telephone'] as String?,
      status: json['status'] as String?,
      joinedDate: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      siteId: json['site_id'] as int?,
      sortieId: json['sortie_id'] as int?,
    );
  }
}


// class hedhi fiha les models mta3 user, ken 7ab tbadl chi haja mta3 lapp, badlha houni w bech ykoun effect 3la kol les fichiers li yesta3mlouha.