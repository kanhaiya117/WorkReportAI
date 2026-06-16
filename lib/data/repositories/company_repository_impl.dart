import '../../core/constants/app_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/result.dart';
import '../../domain/entities/company_entity.dart';
import '../../domain/entities/employee_entity.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/remote/firebase_datasource.dart';
import '../models/company_model.dart';
import '../models/employee_model.dart';

class CompanyRepositoryImpl implements CompanyRepository {
  CompanyRepositoryImpl(this._remote, this._authRemote);

  final FirebaseCompanyDataSource _remote;
  final FirebaseAuthDataSource _authRemote;

  @override
  Future<Result<CompanyEntity>> createCompany(CompanyEntity company) async {
    try {
      final model = CompanyModel(
        id: '',
        name: company.name,
        code: company.code,
        ownerId: company.ownerId,
        address: company.address,
        city: company.city,
        state: company.state,
        phone: company.phone,
        email: company.email,
        plan: company.plan,
      );
      final created = await _remote.createCompany(model);
      await _authRemote.updateUserCompany(company.ownerId, created.id);
      return Success(created.toEntity());
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<CompanyEntity>> getCompany(String companyId) async {
    try {
      final company = await _remote.getCompany(companyId);
      return Success(company.toEntity());
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<CompanyEntity>> getCompanyByCode(String code) async {
    try {
      final company = await _remote.getCompanyByCode(code);
      return Success(company.toEntity());
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<void>> updateCompany(CompanyEntity company) async {
    try {
      await _remote.updateCompany(
        CompanyModel(
          id: company.id,
          name: company.name,
          code: company.code,
          ownerId: company.ownerId,
          address: company.address,
          city: company.city,
          state: company.state,
          phone: company.phone,
          email: company.email,
          plan: company.plan,
          employeeCount: company.employeeCount,
        ),
      );
      return const Success(null);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<EmployeeEntity>>> getEmployees(String companyId) async {
    try {
      final employees = await _remote.getEmployees(companyId);
      return Success(employees.map((e) => e.toEntity()).toList());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<EmployeeEntity>> addEmployee(EmployeeEntity employee) async {
    try {
      final model = EmployeeModel(
        id: '',
        userId: employee.userId,
        companyId: employee.companyId,
        name: employee.name,
        phone: employee.phone,
        email: employee.email,
        designation: employee.designation,
        department: employee.department,
      );
      final created = await _remote.addEmployee(model);
      return Success(created.toEntity());
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> joinCompany(String userId, String companyCode) async {
    try {
      final company = await _remote.getCompanyByCode(companyCode);
      final limit = AppConstants.planEmployeeLimits[company.plan] ?? 1;
      if (limit != -1 && company.employeeCount >= limit) {
        return const Error(
          SubscriptionFailure('Employee limit reached for this plan'),
        );
      }
      await _authRemote.updateUserCompany(userId, company.id);
      final user = await _authRemote.getCurrentUser();
      await _remote.addEmployee(
        EmployeeModel(
          id: '',
          userId: userId,
          companyId: company.id,
          name: user?.name ?? 'Employee',
          email: user?.email,
          phone: user?.phone,
        ),
      );
      return const Success(null);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}
