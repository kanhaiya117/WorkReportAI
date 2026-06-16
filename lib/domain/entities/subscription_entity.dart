import 'package:equatable/equatable.dart';

class SubscriptionEntity extends Equatable {
  const SubscriptionEntity({
    required this.id,
    required this.companyId,
    required this.plan,
    this.startDate,
    this.endDate,
    this.isActive = true,
    this.employeeLimit = 1,
    this.price = 0,
  });

  final String id;
  final String companyId;
  final String plan;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;
  final int employeeLimit;
  final double price;

  bool get isPremium => plan != 'free';

  @override
  List<Object?> get props => [
    id,
    companyId,
    plan,
    startDate,
    endDate,
    isActive,
    employeeLimit,
    price,
  ];
}
