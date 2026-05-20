import 'package:flutter/material.dart';
import 'package:kiplpunch/models/attendance_record.dart';
import 'package:kiplpunch/screens/login_screen.dart';
import 'package:kiplpunch/services/admin_service.dart';
import 'package:kiplpunch/services/auth_service.dart';
import 'package:kiplpunch/utils/time_format.dart';
import 'package:kiplpunch/widgets/stat_card.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  static const routeName = '/admin';

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _service = AdminService();
  final _search = TextEditingController();
  Map<String, dynamic> _summary = {};
  List<AttendanceRecord> _records = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final summary = await _service.dashboard();
      final records = await _service.attendance(search: _search.text.trim());
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _records = records;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _showAddEmployeeDialog() async {
    final formKey = GlobalKey<FormState>();
    final firstName = TextEditingController();
    final lastName = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();
    final department = TextEditingController();
    final designation = TextEditingController();
    var saving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> save() async {
              if (!formKey.currentState!.validate()) return;
              setDialogState(() => saving = true);
              try {
                await _service.addEmployee(
                  firstName: firstName.text.trim(),
                  lastName: lastName.text.trim(),
                  email: email.text.trim(),
                  password: password.text,
                  department: department.text.trim().isEmpty ? null : department.text.trim(),
                  designation: designation.text.trim().isEmpty ? null : designation.text.trim(),
                );
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text('Employee added')),
                );
                await _load();
              } catch (error) {
                setDialogState(() => saving = false);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
                );
              }
            }

            return AlertDialog(
              title: const Text('Add Employee'),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _EmployeeField(controller: firstName, label: 'First name', isRequired: true),
                        const SizedBox(height: 10),
                        _EmployeeField(controller: lastName, label: 'Last name', isRequired: true),
                        const SizedBox(height: 10),
                        _EmployeeField(controller: email, label: 'Email', isRequired: true, keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 10),
                        _EmployeeField(controller: password, label: 'Password', isRequired: true, obscureText: true),
                        const SizedBox(height: 10),
                        _EmployeeField(controller: department, label: 'Department'),
                        const SizedBox(height: 10),
                        _EmployeeField(controller: designation, label: 'Designation'),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: saving ? null : save,
                  icon: saving
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.person_add_alt_1),
                  label: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    firstName.dispose();
    lastName.dispose();
    email.dispose();
    password.dispose();
    department.dispose();
    designation.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Console'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF111827), Color(0xFF155EEF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.admin_panel_settings_outlined, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Admin Dashboard', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white70)),
                            Text('Attendance overview', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _HeaderMetric(label: 'Today', value: '${_summary['today_punches'] ?? 0}'),
                      const SizedBox(width: 10),
                      _HeaderMetric(label: 'Late', value: '${_summary['late_today'] ?? 0}'),
                      const SizedBox(width: 10),
                      _HeaderMetric(label: 'Hours', value: '${_summary['month_hours'] ?? 0}'),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final twoColumns = constraints.maxWidth > 520;
                final width = twoColumns ? (constraints.maxWidth - 10) / 2 : constraints.maxWidth;
                return Wrap(
                  spacing: 10,
                  children: [
                    SizedBox(width: width, child: StatCard(title: 'Employees', value: '${_summary['total_employees'] ?? 0}', icon: Icons.groups_outlined, color: Colors.blue)),
                    SizedBox(width: width, child: StatCard(title: 'Today punches', value: '${_summary['today_punches'] ?? 0}', icon: Icons.fact_check_outlined, color: Colors.green)),
                    SizedBox(width: width, child: StatCard(title: 'Late today', value: '${_summary['late_today'] ?? 0}', icon: Icons.schedule_outlined, color: Colors.orange)),
                    SizedBox(width: width, child: StatCard(title: 'Month hours', value: '${_summary['month_hours'] ?? 0}', icon: Icons.timer_outlined, color: Colors.indigo)),
                  ],
                );
              },
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _search,
              onSubmitted: (_) => _load(),
              decoration: InputDecoration(
                filled: true,
                fillColor: Theme.of(context).cardColor,
                hintText: 'Search employee attendance',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(onPressed: _load, icon: const Icon(Icons.arrow_forward)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text('Recent Attendance', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
                TextButton.icon(onPressed: _showAddEmployeeDialog, icon: const Icon(Icons.person_add_alt_1), label: const Text('Add Employee')),
              ],
            ),
            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
            else if (_records.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Center(child: Text('No attendance found', style: Theme.of(context).textTheme.titleMedium)),
                ),
              )
            else
              ..._records.map((record) => _AttendanceTile(record: record, primary: primary)),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.download_outlined, color: primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Export reports from /api/admin/export/csv or /api/admin/export/pdf with admin token.', style: Theme.of(context).textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderMetric extends StatelessWidget {
  const _HeaderMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

class _EmployeeField extends StatelessWidget {
  const _EmployeeField({
    required this.controller,
    required this.label,
    this.isRequired = false,
    this.obscureText = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final bool isRequired;
  final bool obscureText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (isRequired && text.isEmpty) return '$label is required';
        if (keyboardType == TextInputType.emailAddress && text.isNotEmpty && !text.contains('@')) {
          return 'Enter a valid email';
        }
        if (obscureText && text.length < 6) return 'Password must be at least 6 characters';
        return null;
      },
    );
  }
}

class _AttendanceTile extends StatelessWidget {
  const _AttendanceTile({required this.record, required this.primary});

  final AttendanceRecord record;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (record.status) {
      'late' => Colors.orange,
      'half_day' => Colors.deepOrange,
      'present' => Colors.green,
      _ => primary,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: primary.withOpacity(.12),
              child: Text((record.employeeName ?? 'E').trim().characters.first.toUpperCase(), style: TextStyle(color: primary, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.employeeName ?? 'Employee ${record.employeeId}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(record.email ?? 'No email', overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _MiniChip(icon: Icons.login, label: _timeText(record.punchInTime)),
                      _MiniChip(icon: Icons.timer_outlined, label: '${record.workingHours.toStringAsFixed(1)}h'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(record.status, style: TextStyle(color: statusColor, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  String _timeText(DateTime? value) {
    return formatTime12(value);
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 5),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
