import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/network/result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/attendance_entity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/providers.dart';
import '../../widgets/app_button.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  AttendanceEntity? _todayAttendance;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  Future<void> _loadToday() async {
    final user = ref.read(authNotifierProvider).valueOrNull;
    if (user == null) return;
    final result = await ref
        .read(attendanceRepositoryProvider)
        .getTodayAttendance(user.id);
    result.when(
      success: (a) => setState(() => _todayAttendance = a),
      error: (_) {},
    );
  }

  Future<Map<String, double>?> _getLocation() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final requested = await Geolocator.requestPermission();
      if (requested == LocationPermission.denied) return null;
    }
    final position = await Geolocator.getCurrentPosition();
    return {'lat': position.latitude, 'lng': position.longitude};
  }

  Future<void> _checkIn() async {
    setState(() => _isLoading = true);
    final user = ref.read(authNotifierProvider).valueOrNull;
    if (user == null) return;

    final location = await _getLocation();
    final attendance = AttendanceEntity(
      id: '',
      employeeId: user.id,
      companyId: user.companyId ?? '',
      date: DateTime.now(),
      checkInLocation: location,
    );

    final result = await ref
        .read(attendanceRepositoryProvider)
        .checkIn(attendance);
    setState(() => _isLoading = false);

    result.when(
      success: (a) {
        setState(() => _todayAttendance = a);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Checked in successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      },
      error: (f) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(f.message)));
      },
    );
  }

  Future<void> _checkOut() async {
    if (_todayAttendance == null) return;
    setState(() => _isLoading = true);
    final result = await ref
        .read(attendanceRepositoryProvider)
        .checkOut(_todayAttendance!.id);
    setState(() => _isLoading = false);

    result.when(
      success: (a) {
        setState(() => _todayAttendance = a);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Checked out successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      },
      error: (f) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(f.message)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCheckedIn = _todayAttendance?.status == AttendanceStatus.checkedIn;
    final isCheckedOut =
        _todayAttendance?.status == AttendanceStatus.checkedOut;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('attendance'))),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              AppDateUtils.formatDate(DateTime.now()),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 32),
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCheckedOut
                    ? AppColors.success.withValues(alpha: 0.15)
                    : isCheckedIn
                    ? AppColors.warning.withValues(alpha: 0.15)
                    : AppColors.primary.withValues(alpha: 0.15),
              ),
              child: Icon(
                isCheckedOut
                    ? Icons.check_circle
                    : isCheckedIn
                    ? Icons.access_time
                    : Icons.fingerprint,
                size: 72,
                color: isCheckedOut
                    ? AppColors.success
                    : isCheckedIn
                    ? AppColors.warning
                    : AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isCheckedOut
                  ? 'Checked Out ✓'
                  : isCheckedIn
                  ? 'Checked In - Working'
                  : 'Not Checked In',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (_todayAttendance?.checkInTime != null) ...[
              const SizedBox(height: 8),
              Text(
                'Check In: ${AppDateUtils.formatTime(_todayAttendance!.checkInTime!)}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
            if (_todayAttendance?.checkOutTime != null)
              Text(
                'Check Out: ${AppDateUtils.formatTime(_todayAttendance!.checkOutTime!)}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            const Spacer(),
            if (!isCheckedIn && !isCheckedOut)
              AppButton(
                label: l10n.tr('check_in'),
                icon: Icons.login,
                isLoading: _isLoading,
                onPressed: _checkIn,
              ),
            if (isCheckedIn && !isCheckedOut)
              AppButton(
                label: l10n.tr('check_out'),
                icon: Icons.logout,
                color: AppColors.warning,
                isLoading: _isLoading,
                onPressed: _checkOut,
              ),
          ],
        ),
      ),
    );
  }
}
