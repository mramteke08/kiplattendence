import 'package:flutter/material.dart';
import 'package:kiplpunch/models/attendance_record.dart';
import 'package:kiplpunch/services/attendance_service.dart';
import 'package:kiplpunch/utils/time_format.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  static const routeName = '/history';

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<AttendanceRecord>> _future;

  @override
  void initState() {
    super.initState();
    _future = AttendanceService().history();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
      body: FutureBuilder<List<AttendanceRecord>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final records = snapshot.data!;
          if (records.isEmpty) return const Center(child: Text('No attendance records yet'));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: records.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final record = records[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.event_available_outlined),
                  title: Text(record.punchInTime == null ? 'No punch in' : formatDateTime12(record.punchInTime)),
                  subtitle: Text('Out: ${record.punchOutTime == null ? '-' : formatDateTime12(record.punchOutTime)} | ${record.status}'),
                  trailing: Text('${record.workingHours.toStringAsFixed(1)}h'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
