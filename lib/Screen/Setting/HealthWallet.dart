import 'package:flutter/material.dart';

import '../../const/prefConstatnt.dart';
import '../../const/preference.dart';

Future<bool> hasHealthWalletPatientSession() async {
  if (SharedPreferenceHelper.getBoolean(Preferences.is_logged_in) != true) {
    return false;
  }
  try {
    final token = (await SharedPreferenceHelper.getSecureString(
      Preferences.auth_token,
    ))?.trim();
    return SharedPreferenceHelper.getBoolean(Preferences.is_logged_in) == true &&
        token != null &&
        token.isNotEmpty &&
        token != 'N_A' &&
        token != 'null';
  } catch (_) {
    return false;
  }
}

class HealthWalletScreen extends StatefulWidget {
  const HealthWalletScreen({
    super.key,
    this.checkPatientSession = hasHealthWalletPatientSession,
  });

  final Future<bool> Function() checkPatientSession;

  @override
  State<HealthWalletScreen> createState() => _HealthWalletScreenState();
}

class _HealthWalletScreenState extends State<HealthWalletScreen> {
  bool? _hasSession;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _refreshSession();
  }

  Future<bool> _checkSession() async {
    try {
      return await widget.checkPatientSession();
    } catch (_) {
      return false;
    }
  }

  Future<void> _refreshSession() async {
    final hasSession = await _checkSession();
    if (!mounted) return;
    setState(() => _hasSession = hasSession);
  }

  Future<void> _open(String route) async {
    if (_opening || _hasSession != true) return;
    setState(() => _opening = true);
    final hasSession = await _checkSession();
    if (!mounted) return;
    if (!hasSession) {
      setState(() {
        _hasSession = false;
        _opening = false;
      });
      return;
    }
    try {
      await Navigator.of(context).pushNamed(route);
    } finally {
      if (mounted) {
        setState(() => _opening = false);
        await _refreshSession();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canOpenRecords = _hasSession == true && !_opening;
    return Scaffold(
      appBar: AppBar(title: const Text('Health Wallet')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Care records', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (_hasSession == null) const LinearProgressIndicator(),
            if (_hasSession == false)
              const Text('Sign in again to access your Health Wallet.'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.folder_open_outlined),
                title: const Text('Consultations, prescriptions and reports'),
                subtitle: const Text(
                  'Open an appointment to view records when available.',
                ),
                trailing: const Icon(Icons.chevron_right),
                enabled: canOpenRecords,
                onTap: canOpenRecords ? () => _open('Appointment') : null,
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Medicine orders'),
                subtitle: const Text('Review your existing orders.'),
                trailing: const Icon(Icons.chevron_right),
                enabled: canOpenRecords,
                onTap: canOpenRecords ? () => _open('MedicineOrder') : null,
              ),
            ),
            const Text('Wallet funding and payments are not available here.'),
          ],
        ),
      ),
    );
  }
}
