class UserModel {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String role;

  const UserModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.role,
  });

  /// Only library owners can use the dashboard.
  bool get isOwner => role == 'owner';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      role: json['role'] as String,
    );
  }
}
