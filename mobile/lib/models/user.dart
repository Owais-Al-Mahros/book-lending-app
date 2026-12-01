import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String name;
  final String phone;
  final String? email;

  const User({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      phone: json['phone'].toString(),
      email: json['email'] as String?,
    );
  }
  Map<String, dynamic> toJSON() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
  };

  @override
  List<Object?> get props => [id, name, phone, email];
}
