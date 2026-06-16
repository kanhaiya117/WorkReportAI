import '../../domain/entities/attendance_entity.dart';
import 'model_parsers.dart';

class AttendanceModel {
  const AttendanceModel({
    required this.id,
    required this.employeeId,
    required this.companyId,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    this.checkInLocation,
    this.checkOutLocation,
    this.status = 'absent',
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
  final String status;
  final String? notes;

  factory AttendanceModel.fromJson(Map<String, dynamic> json) =>
      AttendanceModel(
        id: json['id'] as String,
        employeeId: json['employeeId'] as String,
        companyId: json['companyId'] as String,
        date: parseRequiredModelDate(json['date']),
        checkInTime: parseModelDate(json['checkInTime']),
        checkOutTime: parseModelDate(json['checkOutTime']),
        checkInLocation: json['checkInLocation'] != null
            ? Map<String, double>.from(
                (json['checkInLocation'] as Map).map(
                  (k, v) => MapEntry(k as String, (v as num).toDouble()),
                ),
              )
            : null,
        checkOutLocation: json['checkOutLocation'] != null
            ? Map<String, double>.from(
                (json['checkOutLocation'] as Map).map(
                  (k, v) => MapEntry(k as String, (v as num).toDouble()),
                ),
              )
            : null,
        status: json['status'] as String? ?? 'absent',
        notes: json['notes'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'employeeId': employeeId,
    'companyId': companyId,
    'date': date.toIso8601String(),
    'checkInTime': checkInTime?.toIso8601String(),
    'checkOutTime': checkOutTime?.toIso8601String(),
    'checkInLocation': checkInLocation,
    'checkOutLocation': checkOutLocation,
    'status': status,
    'notes': notes,
  };

  AttendanceEntity toEntity() => AttendanceEntity(
    id: id,
    employeeId: employeeId,
    companyId: companyId,
    date: date,
    checkInTime: checkInTime,
    checkOutTime: checkOutTime,
    checkInLocation: checkInLocation,
    checkOutLocation: checkOutLocation,
    status: AttendanceStatus.values.firstWhere(
      (s) => s.name == status,
      orElse: () => AttendanceStatus.absent,
    ),
    notes: notes,
  );
}
