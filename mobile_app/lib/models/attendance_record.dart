class AttendanceRecord {
  AttendanceRecord({
    required this.id,
    required this.employeeId,
    this.employeeName,
    this.email,
    this.punchInTime,
    this.punchOutTime,
    required this.workingHours,
    this.location,
    required this.status,
  });

  final int id;
  final int employeeId;
  final String? employeeName;
  final String? email;
  final DateTime? punchInTime;
  final DateTime? punchOutTime;
  final double workingHours;
  final String? location;
  final String status;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as int,
      employeeId: json['employee_id'] as int,
      employeeName: json['first_name'] == null ? null : '${json['first_name']} ${json['last_name']}',
      email: json['email'] as String?,
      punchInTime: json['punch_in_time'] == null ? null : DateTime.parse(json['punch_in_time'].toString()),
      punchOutTime: json['punch_out_time'] == null ? null : DateTime.parse(json['punch_out_time'].toString()),
      workingHours: double.tryParse('${json['working_hours'] ?? 0}') ?? 0,
      location: json['location'] as String?,
      status: json['status'] as String? ?? 'present',
    );
  }
}
