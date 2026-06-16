import '../../domain/entities/company_entity.dart';
import 'model_parsers.dart';

class CompanyModel {
  const CompanyModel({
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

  factory CompanyModel.fromJson(Map<String, dynamic> json) => CompanyModel(
    id: json['id'] as String,
    name: json['name'] as String,
    code: json['code'] as String,
    ownerId: json['ownerId'] as String,
    address: json['address'] as String?,
    city: json['city'] as String?,
    state: json['state'] as String?,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
    logoUrl: json['logoUrl'] as String?,
    plan: json['plan'] as String? ?? 'free',
    employeeCount: json['employeeCount'] as int? ?? 0,
    createdAt: parseModelDate(json['createdAt']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'code': code,
    'ownerId': ownerId,
    'address': address,
    'city': city,
    'state': state,
    'phone': phone,
    'email': email,
    'logoUrl': logoUrl,
    'plan': plan,
    'employeeCount': employeeCount,
    'createdAt': createdAt?.toIso8601String(),
  };

  CompanyEntity toEntity() => CompanyEntity(
    id: id,
    name: name,
    code: code,
    ownerId: ownerId,
    address: address,
    city: city,
    state: state,
    phone: phone,
    email: email,
    logoUrl: logoUrl,
    plan: plan,
    employeeCount: employeeCount,
    createdAt: createdAt,
  );
}
