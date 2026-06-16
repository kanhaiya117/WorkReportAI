import '../../core/errors/failures.dart';
import '../../core/network/result.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/remote/firebase_datasource.dart';
import '../models/attendance_model.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl(this._remote);

  final FirebaseAttendanceDataSource _remote;

  @override
  Future<Result<AttendanceEntity>> checkIn(AttendanceEntity attendance) async {
    try {
      final model = AttendanceModel(
        id: attendance.id,
        employeeId: attendance.employeeId,
        companyId: attendance.companyId,
        date: AppDateUtils.startOfDay(attendance.date),
        checkInTime: DateTime.now(),
        checkInLocation: attendance.checkInLocation,
        status: 'checkedIn',
      );
      final saved = await _remote.saveAttendance(model);
      return Success(saved.toEntity());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<AttendanceEntity>> checkOut(String attendanceId) async {
    try {
      final existing = await _remote.getTodayAttendance('');
      if (existing == null) {
        return const Error(ServerFailure('No check-in found'));
      }
      final model = AttendanceModel(
        id: attendanceId.isNotEmpty ? attendanceId : existing.id,
        employeeId: existing.employeeId,
        companyId: existing.companyId,
        date: existing.date,
        checkInTime: existing.checkInTime,
        checkOutTime: DateTime.now(),
        checkInLocation: existing.checkInLocation,
        status: 'checkedOut',
      );
      final saved = await _remote.saveAttendance(model);
      return Success(saved.toEntity());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<AttendanceEntity?>> getTodayAttendance(
    String employeeId,
  ) async {
    try {
      final attendance = await _remote.getTodayAttendance(employeeId);
      return Success(attendance?.toEntity());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<AttendanceEntity>>> getAttendanceHistory(
    String employeeId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return const Success([]);
  }
}
