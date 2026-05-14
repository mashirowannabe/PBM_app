class UserModel {
  final int id;
  final String name;
  final String username;
  final String role;
  final String className;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.role,
    required this.className,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      role: json['role']?['name'] ?? '',
      className: json['class']?['name'] ?? '',
    );
  }
}