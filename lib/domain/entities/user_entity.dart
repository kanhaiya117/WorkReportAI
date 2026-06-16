import 'package:equatable/equatable.dart';

enum UserRole { admin, manager, employee }

class UserEntity extends Equatable {
  const UserEntity({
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
  final UserRole role;
  final String? phone;
  final String? companyId;
  final String? photoUrl;
  final DateTime? createdAt;
  final bool isActive;

  bool get isManager => role == UserRole.manager || role == UserRole.admin;
  bool get isEmployee => role == UserRole.employee;

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    role,
    phone,
    companyId,
    photoUrl,
    createdAt,
    isActive,
  ];
}
