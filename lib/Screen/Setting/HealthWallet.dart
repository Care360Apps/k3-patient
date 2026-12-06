import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../api/apis.dart';
import '../../api/retrofit_Api.dart';
import '../../const/prefConstatnt.dart';
import '../../const/preference.dart';

enum HealthWalletAvailability {
  available,
  unavailable,
  signInNeeded,
  retry,
}

bool _hasPatientSession() =>
    SharedPreferenceHelper.getBoolean(Preferences.is_logged_in) == true;

Future<HealthWalletAvailability> readHealthWalletAvailability() async {
  if (!_hasPatientSession()) return HealthWalletAvailability.signInNeeded;
  try {
    final token = (await SharedPreferenceHelper.getSecureString(
      Preferences.auth_token,
    ))?.trim();
    if (!_hasPatientSession() ||
        token == null ||
        token.isEmpty ||
        token == 'N_A' ||
        token == 'null') {
      return HealthWalletAvailability.signInNeeded;
    }
    // Use the normal patient bearer interceptor on the configured API only.
    // The existing backend gate remains authoritative; never display balance
    // data, cache the response or call a funding/checkout endpoint here.
    final response = await RetroApi().dioData().get<dynamic>(
      Uri.parse(Apis.baseUrl).resolve('wallet/v1/balance').toString(),
    );
    if (!_hasPatientSession()) return HealthWalletAvailability.signInNeeded;
    final body = response.data;
    if (body is Map &&
        body['success'] == true &&
        body['data'] is Map &&
        body['data']['currency'] is String &&
        body['data']['balance_minor'] is String) {
      return HealthWalletAvailability.available;
    }
  } on DioException catch (error) {
    if (!_hasPatientSession()) return HealthWalletAvailability.signInNeeded;
    final status = error.response?.statusCode;
    if (status == 401 || status == 403) {
      return HealthWalletAvailability.signInNeeded;
    }
    if (status == 503) return HealthWalletAvailability.unavailable;
  } catch (_) {
    // Never disclose a gateway error or account metadata in the interface.
  }
  return HealthWalletAvailability.retry;
}

class HealthWalletScreen extends StatefulWidget {
  const HealthWalletScreen({
    super.key,
    this.loadAvailability = readHealthWalletAvailability,
    this.hasPatientSession = _hasPatientSession,
  });

  final Future<HealthWalletAvailability> Function() loadAvailability;
  final bool Function() hasPatientSession;

  @override
  State<HealthWalletScreen> createState() => _HealthWalletScreenState();
}

class _HealthWalletScreenState extends State<HealthWalletScreen> {
  HealthWalletAvailability? _availability;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _availability = null;
    });
    var availability = HealthWalletAvailability.retry;
    try {
      availability = widget.hasPatientSession()
          ? await widget.loadAvailability()
          : HealthWalletAvailability.signInNeeded;
    } catch (_) {
      // Keep records reachable if a payment check is temporarily unavailable.
    }
    if (!mounted) return;
    setState(() {
      _availability = availability;
      _checking = false;
    });
  }

  void _open(String route) {
    if (!widget.hasPatientSession() ||
        _availability == HealthWalletAvailability.signInNeeded) {
      setState(() => _availability = HealthWalletAvailability.signInNeeded);
      return;
    }
    Navigator.of(context).pushNamed(route);
  }

  String get _paymentStatus => switch (_availability) {
        HealthWalletAvailability.available =>
          'Wallet access is available. You cannot add funds or pay from this screen.',
        HealthWalletAvailability.unavailable =>
          'Wallet payments are currently unavailable. Your care records are still available.',
        HealthWalletAvailability.signInNeeded =>
          'Sign in again to access your Health Wallet.',
        HealthWalletAvailability.retry =>
          'Could not check wallet availability. Please try again.',
        null => 'Checking wallet availability…',
      };

  @override
  Widget build(BuildContext context) {
    final canOpenRecords = widget.hasPatientSession() &&
        _availability != HealthWalletAvailability.signInNeeded;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Health Wallet')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Care records', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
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
            const SizedBox(height: 24),
            Text('Payments', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(liveRegion: true, child: Text(_paymentStatus)),
                    if (_checking) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                    if (!_checking &&
                        canOpenRecords &&
                        _availability != HealthWalletAvailability.available)
                      TextButton(
                        onPressed: _check,
                        child: const Text('Check again'),
                      ),
                  ],
                ),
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
          ],
        ),
      ),
    );
  }
}
