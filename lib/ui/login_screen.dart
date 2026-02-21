import 'package:banking_client_flutter/ui/block_dialog.dart';
import 'package:banking_client_flutter/ui/map_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../services/api.dart';
import '../services/token_store.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'mfa_screen.dart';
import 'widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: 'test@example.com');
  final _pass = TextEditingController(text: 'password');
  final _device = TextEditingController(text: 'demo-device-1');

  bool _loading = false;
  bool _obscurePassword = true;

  bool _useLocation = false;
  double? _lat;
  double? _lon;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _device.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    setState(() => _loading = true);
    try {
      final res = await Api.login(
        email: _email.text.trim(),
        password: _pass.text,
        deviceId: _device.text.trim().isEmpty
            ? 'demo-device-1'
            : _device.text.trim(),
        lat: (_useLocation && _lat != null) ? _lat : null,
        lon: (_useLocation && _lon != null) ? _lon : null,
      );

      final status = res['_status'] as int? ?? 0;

      final decision = (res['decision'] ?? '').toString().toUpperCase();

      if (status == 403 && decision == 'BLOCK') {
        final message =
            res['message']?.toString() ?? 'Login blocked by risk policy';
        final correlationId = res['correlation_id']?.toString() ?? '-';
        final expiresIn = (res['expires_in'] is num)
            ? (res['expires_in'] as num).toDouble()
            : null;

        await showLoginBlockedDialog(
          context,
          message: message,
          correlationId: correlationId,
          expiresInSeconds: expiresIn,
        );
        return;
      }
      if (status >= 400) {
        showSnack(context, res['message']?.toString() ?? 'Login failed');
        return;
      }

      final mfaRequired = res['mfa_required'] == true;
      if (mfaRequired) {
        final challengeId = res['challenge_id']?.toString();
        final expiresIn = (res['expires_in'] is int)
            ? res['expires_in'] as int
            : 300;

        if (challengeId == null || challengeId.isEmpty) {
          showSnack(context, 'MFA required but no challenge_id returned.');
          return;
        }

        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => MfaScreen(
              email: _email.text.trim(),
              challengeId: challengeId,
              expiresInSeconds: expiresIn,
            ),
          ),
        );
        return;
      }

      // ALLOW flow expects access_token
      final token = res['access_token']?.toString();
      if (token == null || token.isEmpty) {
        showSnack(context, 'No access_token returned.');
        return;
      }

      await TokenStore().saveToken(token);

      final email = _email.text.trim();
      await TokenStore().saveEmail(email);

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } catch (e) {
      showSnack(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _locationLabel() {
    if (!_useLocation) return 'Location: Off';
    if (_lat == null || _lon == null) return 'Location: On (not set)';
    return 'Location set to: ${_lat!.toStringAsFixed(5)}, ${_lon!.toStringAsFixed(5)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          children: [
            const GlassHeader(
              title: 'Secure Banking',
              subtitle: 'Login protected by fraud rules + MFA',
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [
                    AppTheme.navy.withOpacity(0.95),
                    AppTheme.ink.withOpacity(0.95),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: const [
                  Icon(Icons.lock_rounded, color: AppTheme.mint),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pass,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _device,
              decoration: const InputDecoration(
                labelText: 'Device ID (for new-device step-up demo)',
              ),
            ),

            // const SizedBox(height: 16),
            //
            // Row(
            //   children: const [
            //     SoftPill(icon: Icons.speed_rounded, text: 'Rate limited'),
            //     SizedBox(width: 10),
            //     SoftPill(icon: Icons.receipt_long_rounded, text: 'Audit logs'),
            //   ],
            // ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Use location (optional)',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(_locationLabel()),
                    value: _useLocation,
                    onChanged: (v) {
                      setState(() {
                        _useLocation = v;
                        if (!v) {
                          _lat = null;
                          _lon = null;
                        }
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: !_useLocation
                    ? null
                    : () async {
                        // Manila as a nice default demo start point
                        const initial = LatLng(14.5995, 120.9842);

                        final picked = await Navigator.of(context).push<LatLng>(
                          MaterialPageRoute(
                            builder: (_) => MapPickerScreen(
                              initial: initial,
                              preselected: (_lat != null && _lon != null)
                                  ? LatLng(_lat!, _lon!)
                                  : null,
                            ),
                          ),
                        );

                        if (picked != null) {
                          setState(() {
                            _lat = picked.latitude;
                            _lon = picked.longitude;
                          });
                        }
                      },
                icon: const Icon(Icons.map_rounded),
                label: Text(
                  _useLocation
                      ? 'Pick location on map'
                      : 'Enable location to pick',
                ),
              ),
            ),

            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: PrimaryButton(
                text: 'Login',
                loading: _loading,
                onPressed: _doLogin,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Tip: Use different device_id values to trigger STEP_UP (new device).',
              style: TextStyle(
                color: AppTheme.slate,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
