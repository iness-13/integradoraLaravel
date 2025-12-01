class UserModel {
  int? id;
  String name;
  String email;
  String rol; // debe coincidir con Laravel
  String? password;
  String? token; // opcional

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.rol,
    this.password,
    this.token,
  });

  // 🔹 JSON → Modelo
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      rol: json['rol'] ?? json['role'] ?? 'alumno',
      password: json['password'], // normalmente no viene del backend
      token: json['token'],
    );
  }

  // 🔹 Modelo → JSON
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      if (password != null) 'password': password,
      'rol': rol,
      if (token != null) 'token': token,
    };
  }
}
