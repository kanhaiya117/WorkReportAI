import 'package:equatable/equatable.dart';

class EmployeeEntity extends Equatable {
  const EmployeeEntity({
    required this.id,
    required this.userId,
    required this.companyId,
    required this.name,
    this.phone,
    this.email,
    this.designation,
    this.department,
    this.isActive = true,
    this.joinedAt,
    this.photoUrl,
  });

  final String id;
  final String userId;
  final String companyId;
  final String name;
  final String? phone;
  final String? email;
  final String? designation;
  final String? department;
  final bool isActive;
  final DateTime? joinedAt;
  final String? photoUrl;

  @override
  List<Object?> get props => [
    id,
    userId,
    companyId,
    name,
    phone,
    email,
    designation,
    department,
    isActive,
    joinedAt,
    photoUrl,
  ];
}
