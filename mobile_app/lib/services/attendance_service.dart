import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kiplpunch/models/attendance_record.dart';
import 'package:kiplpunch/services/api_client.dart';

class AttendanceService {
  final ApiClient _client = ApiClient();

  Future<Map<String, dynamic>> status() async => await _client.get('/attendance/status');

  Future<double> totalHours() async {
    final data = await _client.get('/attendance/total-hours');
    return double.tryParse('${data['total_hours']}') ?? 0;
  }

  Future<void> punchIn({bool captureLocation = true, String? selfieUrl}) async {
    await _client.post('/attendance/punch-in', {
      'location': captureLocation ? await _locationText() : null,
      'selfie_url': selfieUrl,
    });
  }

  Future<void> punchOut({bool captureLocation = true, String? selfieUrl}) async {
    await _client.post('/attendance/punch-out', {
      'location': captureLocation ? await _locationText() : null,
      'selfie_url': selfieUrl,
    });
  }

  Future<String> uploadSelfie(XFile image) async {
    final bytes = await image.readAsBytes();
    final extension = image.name.split('.').last.toLowerCase();
    final data = await _client.post('/attendance/selfie', {
      'image_base64': base64Encode(bytes),
      'extension': extension,
    });
    return data['selfie_url'].toString();
  }

  Future<List<AttendanceRecord>> history() async {
    final data = await _client.get('/attendance/history');
    return (data['attendance'] as List).map((item) => AttendanceRecord.fromJson(item)).toList();
  }

  Future<String?> _locationText() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return null;
    }
    final position = await Geolocator.getCurrentPosition();
    return '${position.latitude},${position.longitude}';
  }
}
