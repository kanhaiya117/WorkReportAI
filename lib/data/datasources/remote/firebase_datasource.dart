import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/attendance_model.dart';
import '../../models/company_model.dart';
import '../../models/employee_model.dart';
import '../../models/report_model.dart';
import '../../models/user_model.dart';

class FirebaseAuthDataSource {
  FirebaseAuthDataSource({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentFirebaseUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _getUserDoc(credential.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Login failed');
    }
  }

  Future<UserModel> signUpWithEmail(
    String email,
    String password,
    String name,
    String role,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = UserModel(
        id: credential.user!.uid,
        email: email,
        name: name,
        role: role,
        createdAt: DateTime.now(),
      );
      await _firestore
          .collection(FirestoreConstants.users)
          .doc(user.id)
          .set(user.toJson());
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Sign up failed');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<UserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _getUserDoc(user.uid);
  }

  Future<UserModel> _getUserDoc(String uid) async {
    final doc = await _firestore
        .collection(FirestoreConstants.users)
        .doc(uid)
        .get();
    if (!doc.exists) throw const AuthException('User profile not found');
    return UserModel.fromJson({...doc.data()!, 'id': doc.id});
  }

  Future<void> updateUserCompany(String userId, String companyId) async {
    await _firestore.collection(FirestoreConstants.users).doc(userId).update({
      'companyId': companyId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<UserModel> updateCurrentUserRole(String role) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('User not signed in');
    await _firestore.collection(FirestoreConstants.users).doc(user.uid).update({
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return _getUserDoc(user.uid);
  }
}

class FirebaseCompanyDataSource {
  FirebaseCompanyDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<CompanyModel> createCompany(CompanyModel company) async {
    final docRef = _firestore.collection(FirestoreConstants.companies).doc();
    final data = {
      ...company.toJson(),
      'id': docRef.id,
      'createdAt': FieldValue.serverTimestamp(),
    };
    await docRef.set(data);
    return CompanyModel.fromJson({...data, 'id': docRef.id});
  }

  Future<CompanyModel> getCompany(String companyId) async {
    final doc = await _firestore
        .collection(FirestoreConstants.companies)
        .doc(companyId)
        .get();
    if (!doc.exists) throw const ServerException('Company not found');
    return CompanyModel.fromJson({...doc.data()!, 'id': doc.id});
  }

  Future<CompanyModel> getCompanyByCode(String code) async {
    final snapshot = await _firestore
        .collection(FirestoreConstants.companies)
        .where('code', isEqualTo: code.toUpperCase())
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) {
      throw const ServerException('Invalid company code');
    }
    final doc = snapshot.docs.first;
    return CompanyModel.fromJson({...doc.data(), 'id': doc.id});
  }

  Future<void> updateCompany(CompanyModel company) async {
    await _firestore
        .collection(FirestoreConstants.companies)
        .doc(company.id)
        .update({
          ...company.toJson(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  Future<List<EmployeeModel>> getEmployees(String companyId) async {
    final snapshot = await _firestore
        .collection(FirestoreConstants.employees)
        .where('companyId', isEqualTo: companyId)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs
        .map((d) => EmployeeModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<EmployeeModel> addEmployee(EmployeeModel employee) async {
    final docRef = _firestore.collection(FirestoreConstants.employees).doc();
    final data = {
      ...employee.toJson(),
      'id': docRef.id,
      'joinedAt': FieldValue.serverTimestamp(),
    };
    await docRef.set(data);
    await _firestore
        .collection(FirestoreConstants.companies)
        .doc(employee.companyId)
        .update({'employeeCount': FieldValue.increment(1)});
    return EmployeeModel.fromJson({...data, 'id': docRef.id});
  }
}

class FirebaseReportDataSource {
  FirebaseReportDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<ReportModel> createReport(ReportModel report) async {
    final docRef = _firestore.collection(FirestoreConstants.reports).doc();
    final data = {
      ...report.toJson(),
      'id': docRef.id,
      'createdAt': FieldValue.serverTimestamp(),
    };
    await docRef.set(data);
    return ReportModel.fromJson({...data, 'id': docRef.id});
  }

  Future<ReportModel> updateReport(ReportModel report) async {
    await _firestore
        .collection(FirestoreConstants.reports)
        .doc(report.id)
        .update({
          ...report.toJson(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
    return report;
  }

  Future<List<ReportModel>> getEmployeeReports(
    String employeeId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    Query query = _firestore
        .collection(FirestoreConstants.reports)
        .where('employeeId', isEqualTo: employeeId)
        .orderBy('date', descending: true);

    if (startDate != null) {
      query = query.where(
        'date',
        isGreaterThanOrEqualTo: startDate.toIso8601String(),
      );
    }
    final snapshot = await query.get();
    return snapshot.docs
        .map(
          (d) => ReportModel.fromJson({
            ...d.data() as Map<String, dynamic>,
            'id': d.id,
          }),
        )
        .toList();
  }

  Future<List<ReportModel>> getCompanyReports(
    String companyId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    Query query = _firestore
        .collection(FirestoreConstants.reports)
        .where('companyId', isEqualTo: companyId)
        .orderBy('date', descending: true);

    final snapshot = await query.limit(100).get();
    return snapshot.docs
        .map(
          (d) => ReportModel.fromJson({
            ...d.data() as Map<String, dynamic>,
            'id': d.id,
          }),
        )
        .toList();
  }

  Future<ReportModel?> getTodayReport(String employeeId) async {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final snapshot = await _firestore
        .collection(FirestoreConstants.reports)
        .where('employeeId', isEqualTo: employeeId)
        .where('date', isGreaterThanOrEqualTo: start.toIso8601String())
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return ReportModel.fromJson({...doc.data(), 'id': doc.id});
  }
}

class FirebaseAttendanceDataSource {
  FirebaseAttendanceDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<AttendanceModel> saveAttendance(AttendanceModel attendance) async {
    final docRef = attendance.id.isEmpty
        ? _firestore.collection(FirestoreConstants.attendance).doc()
        : _firestore
              .collection(FirestoreConstants.attendance)
              .doc(attendance.id);
    final data = {...attendance.toJson(), 'id': docRef.id};
    await docRef.set(data, SetOptions(merge: true));
    return AttendanceModel.fromJson({...data, 'id': docRef.id});
  }

  Future<AttendanceModel?> getTodayAttendance(String employeeId) async {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final snapshot = await _firestore
        .collection(FirestoreConstants.attendance)
        .where('employeeId', isEqualTo: employeeId)
        .where('date', isGreaterThanOrEqualTo: start.toIso8601String())
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return AttendanceModel.fromJson({...doc.data(), 'id': doc.id});
  }
}
