import 'package:equatable/equatable.dart';

enum AttendanceStatus { checkedIn, checkedOut, absent, onLeave }

class AttendanceEntity extends Equatable {
  const AttendanceEntity({
    required this.id,
    required this.employeeId,
    required this.companyId,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    this.checkInLocation,
    this.checkOutLocation,
    this.status = AttendanceStatus.absent,
    this.notes,
  });

  final String id;
  final String employeeId;
  final String companyId;
  final DateTime date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final Map<String, double>? checkInLocation;
  final Map<String, double>? checkOutLocation;
  final AttendanceStatus status;
  final String? notes;

  @override
  List<Object?> get props => [
    id,
    employeeId,
    companyId,
    date,
    checkInTime,
    checkOutTime,
    checkInLocation,
    checkOutLocation,
    status,
    notes,
  ];
}
