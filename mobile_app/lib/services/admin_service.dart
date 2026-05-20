import 'package:kiplpunch/models/attendance_record.dart';
import 'package:kiplpunch/services/api_client.dart';

class AdminService {
  final ApiClient _client = ApiClient();

  Future<Map<String, dynamic>> dashboard() async {
    final data = await _client.get('/admin/dashboard');
    return Map<String, dynamic>.from(data['summary']);
  }

  Future<List<AttendanceRecord>> attendance({String search = ''}) async {
    final query = search.isEmpty ? '' : '?search=$search';
    final data = await _client.get('/admin/attendance$query');
    return (data['attendance'] as List).map((item) => AttendanceRecord.fromJson(item)).toList();
  }

  Future<void> addEmployee({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? department,
    String? designation,
  }) async {
    await _client.post('/admin/employees', {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'password': password,
      'department': department,
      'designation': designation,
      'role': 'employee',
    });
  }

  Future<Map<String, dynamic>> monthlyReport({required int month, required int year}) async {
    return await _client.get('/admin/report/monthly?month=$month&year=$year');
  }
}
