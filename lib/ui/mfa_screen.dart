import 'dart:async';

import 'package:flutter/material.dart';

import '../services/api.dart';
import '../services/token_store.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'widgets.dart';

class MfaScreen extends StatefulWidget {
  final String email;
  final String challengeId;
  final int expiresInSeconds;

  const MfaScreen({
    super.key,
    required this.email,
    required this.challengeId,
    required this.expiresInSeconds,
  });

  @override
  State<MfaScreen> createState() => _MfaScreenState();
}

class _MfaScreenState extends State<MfaScreen> {
  final _otp = TextEditingController();

  Timer? _timer;
  late int _remaining;
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.expiresInSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining <= 1) {
        _timer?.cancel();
        setState(() => _remaining = 0);
      } else {
        setState(() => _remaining -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  String _mmss(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  Future<void> _verify() async {
    if (_remaining == 0) {
      showSnack(
        context,
        'OTP expired. Please login again to get a new challenge.',
      );
      return;
    }
    final otp = _otp.text.trim();
    if (otp.length < 6) {
      showSnack(context, 'Enter the 6-digit OTP.');
      return;
    }

    setState(() => _verifying = true);
    try {
      final res = await Api.verifyMfa(
        challengeId: widget.challengeId,
        otp: otp,
      );

      final status = res['_status'] as int? ?? 0;
      if (status >= 400) {
        showSnack(
          context,
          res['message']?.toString() ?? 'OTP verification failed',
        );
        return;
      }

      final token = res['access_token']?.toString();
      if (token == null || token.isEmpty) {
        showSnack(context, 'No access_token returned after MFA.');
        return;
      }

      await TokenStore().saveToken(token);
      await TokenStore().saveEmail(widget.email);

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } catch (e) {
      showSnack(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final expired = _remaining == 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Multi-Factor Authentication')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          children: [
            const GlassHeader(
              title: 'Verify your login',
              subtitle: 'Enter the one-time passcode sent to your mailbox',
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [
                    AppTheme.ink.withOpacity(0.98),
                    AppTheme.navy.withOpacity(0.98),
                  ],
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    expired ? Icons.timer_off_rounded : Icons.timer_rounded,
                    color: expired ? Colors.orangeAccent : AppTheme.mint,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      expired
                          ? 'OTP expired. Please login again.'
                          : 'OTP expires in ${_mmss(_remaining)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Text(
              'Account: ${widget.email}',
              style: const TextStyle(
                color: AppTheme.slate,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),

            TextField(
              controller: _otp,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'OTP Code',
                hintText: '6 digits',
              ),
            ),

            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: PrimaryButton(
                text: 'Verify OTP',
                loading: _verifying,
                onPressed: expired ? null : _verify,
              ),
            ),

            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE7EEF6)),
              ),
              child: const Text(
                'Demo note: Use MailHog (http://localhost:8025) to grab the OTP.\n'
                'Resend is intentionally omitted to keep scope tight.',
                style: TextStyle(
                  color: AppTheme.slate,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
