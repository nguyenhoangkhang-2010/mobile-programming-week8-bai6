class UserModel {
  int? id;
  String name;
  String email;
  String password;
  String dob;
  String country;
  String imagePath;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.dob,
    required this.country,
    required this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'dob': dob,
      'country': country,
      'imagePath': imagePath,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      dob: map['dob'],
      country: map['country'],
      imagePath: map['imagePath'],
    );
  }
}