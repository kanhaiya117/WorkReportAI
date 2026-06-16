import '../../domain/entities/user_entity.dart';
import 'model_parsers.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phone,
    this.companyId,
    this.photoUrl,
    this.createdAt,
    this.isActive = true,
  });

  final String id;
  final String email;
  final String name;
  final String role;
  final String? phone;
  final String? companyId;
  final String? photoUrl;
  final DateTime? createdAt;
  final bool isActive;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? 'employee',
      phone: json['phone'] as String?,
      companyId: json['companyId'] as String?,
      photoUrl: json['photoUrl'] as String?,
      createdAt: parseModelDate(json['createdAt']),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'role': role,
    'phone': phone,
    'companyId': companyId,
    'photoUrl': photoUrl,
    'createdAt': createdAt?.toIso8601String(),
    'isActive': isActive,
  };

  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    name: name,
    role: UserRole.values.firstWhere(
      (r) => r.name == role,
      orElse: () => UserRole.employee,
    ),
    phone: phone,
    companyId: companyId,
    photoUrl: photoUrl,
    createdAt: createdAt,
    isActive: isActive,
  );

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
    id: entity.id,
    email: entity.email,
    name: entity.name,
    role: entity.role.name,
    phone: entity.phone,
    companyId: entity.companyId,
    photoUrl: entity.photoUrl,
    createdAt: entity.createdAt,
    isActive: entity.isActive,
  );
}
