import '../../domain/entities/employee_entity.dart';
import 'model_parsers.dart';

class EmployeeModel {
  const EmployeeModel({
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

  factory EmployeeModel.fromJson(Map<String, dynamic> json) => EmployeeModel(
    id: json['id'] as String,
    userId: json['userId'] as String,
    companyId: json['companyId'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
    designation: json['designation'] as String?,
    department: json['department'] as String?,
    isActive: json['isActive'] as bool? ?? true,
    joinedAt: parseModelDate(json['joinedAt']),
    photoUrl: json['photoUrl'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'companyId': companyId,
    'name': name,
    'phone': phone,
    'email': email,
    'designation': designation,
    'department': department,
    'isActive': isActive,
    'joinedAt': joinedAt?.toIso8601String(),
    'photoUrl': photoUrl,
  };

  EmployeeEntity toEntity() => EmployeeEntity(
    id: id,
    userId: userId,
    companyId: companyId,
    name: name,
    phone: phone,
    email: email,
    designation: designation,
    department: department,
    isActive: isActive,
    joinedAt: joinedAt,
    photoUrl: photoUrl,
  );
}
