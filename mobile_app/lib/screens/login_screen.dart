import 'package:flutter/material.dart';
import 'package:kiplpunch/screens/admin_dashboard_screen.dart';
import 'package:kiplpunch/screens/home_screen.dart';
import 'package:kiplpunch/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identity = TextEditingController(text: 'aarav@company.com');
  final _password = TextEditingController(text: 'employee123');
  final _auth = AuthService();
  bool _admin = false;
  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      final session = _admin
          ? await _auth.loginAdmin(_identity.text.trim(), _password.text)
          : await _auth.loginEmployee(_identity.text.trim(), _password.text);
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        session.user.role == 'admin' ? AdminDashboardScreen.routeName : HomeScreen.routeName,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.verified_user_outlined, size: 64, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 18),
                  Text('KIPLPunch', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Secure attendance for modern teams', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 28),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Employee'), icon: Icon(Icons.badge_outlined)),
                      ButtonSegment(value: true, label: Text('Admin'), icon: Icon(Icons.admin_panel_settings_outlined)),
                    ],
                    selected: {_admin},
                    onSelectionChanged: (value) {
                      setState(() {
                        _admin = value.first;
                        _identity.text = _admin ? 'admin' : 'aarav@company.com';
                        _password.text = _admin ? 'admin123' : 'employee123';
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _identity,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: _admin ? 'Username or email' : 'Email', prefixIcon: const Icon(Icons.mail_outline), border: const OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _loading ? null : _login,
                    icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.login),
                    label: const Text('Sign in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
