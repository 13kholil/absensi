class Employee {
  final int id;
  final String nip;
  final String name;
  final String? email;
  final String? faceHash;
  final String? profilePictureUrl;
  final bool isAdmin;

  Employee({
    required this.id,
    required this.nip,
    required this.name,
    this.email,
    this.faceHash,
    this.profilePictureUrl,
    required this.isAdmin,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      nip: json['nip'],
      name: json['name'],
      email: json['email'],
      faceHash: json['face_hash'],
      profilePictureUrl: json['profile_picture_url'],
      isAdmin: json['is_admin'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nip': nip,
      'name': name,
      'email': email,
      'face_hash': faceHash,
      'profile_picture_url': profilePictureUrl,
      'is_admin': isAdmin,
    };
  }
}