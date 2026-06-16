import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/report_model.dart';
import '../../models/user_model.dart';

class LocalDataSource {
  LocalDataSource();

  Box<Map>? _userBox;
  Box<Map>? _reportBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _userBox = await Hive.openBox<Map>(AppConstants.hiveUserBox);
    _reportBox = await Hive.openBox<Map>(AppConstants.hiveReportBox);
  }

  Future<void> cacheUser(UserModel user) async {
    await _userBox?.put('current_user', user.toJson());
  }

  UserModel? getCachedUser() {
    final data = _userBox?.get('current_user');
    if (data == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> clearUser() async {
    await _userBox?.delete('current_user');
  }

  Future<void> cacheReport(ReportModel report) async {
    await _reportBox?.put(report.id, report.toJson());
  }

  List<ReportModel> getCachedReports() {
    if (_reportBox == null) return [];
    return _reportBox!.values
        .map((e) => ReportModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> clearAll() async {
    await _userBox?.clear();
    await _reportBox?.clear();
  }
}
