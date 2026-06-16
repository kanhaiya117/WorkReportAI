/// Firestore collection and field name constants.
class FirestoreConstants {
  FirestoreConstants._();

  // Collections
  static const String users = 'users';
  static const String companies = 'companies';
  static const String employees = 'employees';
  static const String reports = 'reports';
  static const String attendance = 'attendance';
  static const String visits = 'visits';
  static const String expenses = 'expenses';
  static const String clients = 'clients';
  static const String subscriptions = 'subscriptions';
  static const String notifications = 'notifications';
  static const String settings = 'settings';

  // Common fields
  static const String id = 'id';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
  static const String companyId = 'companyId';
  static const String userId = 'userId';
  static const String employeeId = 'employeeId';
  static const String role = 'role';
  static const String status = 'status';
}
