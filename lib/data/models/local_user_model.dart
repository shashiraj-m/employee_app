class LocalUserModel {
  final int id;
  final String name;
  final String email;
  final String photo;

  LocalUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.photo,
  });

  factory LocalUserModel.fromFirebase(dynamic user) {
    return LocalUserModel(
      id: user.uid.hashCode,
      name: user.displayName ?? '',
      email: user.email ?? '',
      photo: user.photoURL ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'email': email, 'photo': photo};
  }

  factory LocalUserModel.fromMap(Map<String, dynamic> map) {
    return LocalUserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      photo: map['photo'],
    );
  }
}
