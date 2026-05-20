import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kiplpunch/screens/history_screen.dart';
import 'package:kiplpunch/screens/login_screen.dart';
import 'package:kiplpunch/services/attendance_service.dart';
import 'package:kiplpunch/services/auth_service.dart';
import 'package:kiplpunch/utils/time_format.dart';
import 'package:kiplpunch/widgets/slide_punch_control.dart';
import 'package:kiplpunch/widgets/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = AttendanceService();
  bool _loading = true;
  bool _punchedIn = false;
  bool _punchedOut = false;
  double _totalHours = 0;
  DateTime? _punchInTime;
  DateTime? _punchOutTime;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;
  String _status = 'Not marked';
  String? _selfieUrl;
  bool _capturingSelfie = false;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
    _load();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final status = await _service.status();
      final hours = await _service.totalHours();
      final attendance = status['attendance'] as Map<String, dynamic>?;
      if (!mounted) return;
      setState(() {
        _punchedIn = status['punchedIn'] == true;
        _punchedOut = status['punchedOut'] == true;
        _totalHours = hours;
        _status = attendance?['status']?.toString() ?? (_punchedOut ? 'Completed' : _punchedIn ? 'Working' : 'Not marked');
        _punchInTime = _parseDate(attendance?['punch_in_time']);
        _punchOutTime = _parseDate(attendance?['punch_out_time']);
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _loading = false);
        _showError(error);
      }
    }
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  Future<void> _punch(bool punchIn) async {
    setState(() => _loading = true);
    try {
      final selfieUrl = _selfieUrl ?? await _captureSelfie(showSuccess: false);
      if (punchIn) {
        await _service.punchIn(selfieUrl: selfieUrl);
      } else {
        await _service.punchOut(selfieUrl: selfieUrl);
      }
      _selfieUrl = null;
      await _load();
    } catch (error) {
      if (mounted) {
        setState(() => _loading = false);
        _showError(error);
      }
    }
  }

  Future<String> _captureSelfie({bool showSuccess = true}) async {
    setState(() => _capturingSelfie = true);
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 55,
        maxWidth: 900,
      );
      if (image == null) {
        throw Exception('Selfie is required for punch');
      }
      final selfieUrl = await _service.uploadSelfie(image);
      if (!mounted) return selfieUrl;
      setState(() => _selfieUrl = selfieUrl);
      if (showSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selfie captured')),
        );
      }
      return selfieUrl;
    } finally {
      if (mounted) setState(() => _capturingSelfie = false);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
    );
  }

  String _timeText(DateTime? value) {
    return formatTime12(value);
  }

  String _dateTimeText(DateTime? value) {
    return formatDateTime12(value);
  }

  Duration get _workingDuration {
    if (_punchInTime == null) return Duration.zero;
    final end = _punchedIn ? _now : (_punchOutTime ?? _punchInTime!);
    final duration = end.difference(_punchInTime!);
    return duration.isNegative ? Duration.zero : duration;
  }

  String _durationText(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final statusColor = _punchedIn ? Colors.green : _punchedOut ? Colors.indigo : Colors.orange;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KIPLPunch'),
        actions: [
          IconButton(
            tooltip: 'History',
            onPressed: () => Navigator.pushNamed(context, HistoryScreen.routeName),
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
            icon: const Icon(Icons.logout),
          ),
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
                gradient: LinearGradient(
                  colors: [primary, const Color(0xFF0F766E)],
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
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.badge_outlined, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Employee Dashboard', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white70)),
                            const SizedBox(height: 2),
                            Text(_durationText(_workingDuration), style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _punchedIn ? 'Working timer is running' : _punchedOut ? 'Today shift completed' : 'Slide to start your shift',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_punchedIn ? Icons.circle : Icons.circle_outlined, color: Colors.white, size: 14),
                        const SizedBox(width: 8),
                        Text(_status.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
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
                    SizedBox(width: width, child: StatCard(title: 'Punch in', value: _timeText(_punchInTime), icon: Icons.login, color: Colors.green)),
                    SizedBox(width: width, child: StatCard(title: 'Punch out', value: _timeText(_punchOutTime), icon: Icons.logout, color: Colors.deepOrange)),
                    SizedBox(width: width, child: StatCard(title: 'Today working', value: _durationText(_workingDuration), icon: Icons.timer_outlined, color: Colors.indigo)),
                    SizedBox(width: width, child: StatCard(title: 'Month total', value: '${_totalHours.toStringAsFixed(1)} hrs', icon: Icons.calendar_month_outlined, color: Colors.blue)),
                    SizedBox(width: width, child: StatCard(title: 'Status', value: _punchedIn ? 'Working now' : _punchedOut ? 'Day closed' : 'Ready', icon: Icons.verified_outlined, color: statusColor)),
                  ],
                );
              },
            ),
            const SizedBox(height: 6),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.touch_app_outlined, color: primary),
                        const SizedBox(width: 10),
                        Text('Attendance Action', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Now: ${_dateTimeText(_now)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Live working time', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(_durationText(_workingDuration), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                          const SizedBox(height: 8),
                          Text('Punch In: ${_dateTimeText(_punchInTime)}', style: Theme.of(context).textTheme.bodySmall),
                          Text('Punch Out: ${_dateTimeText(_punchOutTime)}', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SlidePunchControl(
                      label: _punchedIn ? 'Slide to punch out' : 'Slide to punch in',
                      icon: _punchedIn ? Icons.logout : Icons.login,
                      color: _punchedIn ? Colors.deepOrange : Colors.green,
                      enabled: _punchedIn || (!_punchedOut && !_punchedIn),
                      loading: _loading,
                      onSubmit: () => _punch(!_punchedIn),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _FeaturePill(icon: Icons.location_on_outlined, label: 'GPS ready'),
                        const SizedBox(width: 8),
                        _FeaturePill(
                          icon: _selfieUrl == null ? Icons.camera_alt_outlined : Icons.check_circle_outline,
                          label: _capturingSelfie ? 'Capturing...' : _selfieUrl == null ? 'Capture selfie' : 'Selfie ready',
                          onTap: _capturingSelfie || _loading ? null : () => _captureSelfie(),
                        ),
                      ],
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

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16),
              const SizedBox(width: 6),
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelMedium)),
            ],
          ),
        ),
      ),
    );
  }
}
