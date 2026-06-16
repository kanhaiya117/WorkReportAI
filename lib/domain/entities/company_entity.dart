import 'package:equatable/equatable.dart';

class CompanyEntity extends Equatable {
  const CompanyEntity({
    required this.id,
    required this.name,
    required this.code,
    required this.ownerId,
    this.address,
    this.city,
    this.state,
    this.phone,
    this.email,
    this.logoUrl,
    this.plan = 'free',
    this.employeeCount = 0,
    this.createdAt,
  });

  final String id;
  final String name;
  final String code;
  final String ownerId;
  final String? address;
  final String? city;
  final String? state;
  final String? phone;
  final String? email;
  final String? logoUrl;
  final String plan;
  final int employeeCount;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    name,
    code,
    ownerId,
    address,
    city,
    state,
    phone,
    email,
    logoUrl,
    plan,
    employeeCount,
    createdAt,
  ];
}
