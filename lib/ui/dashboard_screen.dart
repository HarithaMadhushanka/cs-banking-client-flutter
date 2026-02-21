import 'package:banking_client_flutter/ui/admin_fms_logs_screen.dart';
import 'package:banking_client_flutter/ui/admin_user_devices_screen.dart';
import 'package:banking_client_flutter/utils/formatters.dart';
import 'package:flutter/material.dart';

import '../services/api.dart';
import '../services/token_store.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _store = TokenStore();
  bool _loading = true;
  String _userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final email = await _store.getEmail();
    setState(() {
      _userEmail = email ?? 'unknown@bank.local';
      _loading = false;
    });
  }

  Future<void> _logout() async {
    final token = await _store.getToken();
    if (token == null || token.isEmpty) {
      await _store.clear();
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }

    try {
      await Api.logout(token: token);
    } catch (_) {
      // even if logout call fails, clear locally for safety
    } finally {
      await _store.clear();
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _userEmail.toLowerCase() == 'admin@example.com';

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Hardcoded demo data
    const totalBalance = 128450.75;
    const checking = 53420.20;
    const savings = 75030.55;

    final recent = [
      ('Card Payment', 'Merchant: MetroMart', -1250.00),
      ('Transfer In', 'From: Payroll', 65000.00),
      ('Bank Transfer', 'To: Savings', -15000.00),
      ('ATM Withdrawal', 'BGC ATM', -3000.00),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Welcome back,',
                    style: TextStyle(
                      color: AppTheme.slate,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
                if (!isAdmin) ...[
                  SoftPill(
                    icon: Icons.verified_user_rounded,
                    text: 'MFA Verified',
                  ),
                ],
              ],
            ),
            Text(
              _userEmail,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),

            if (!isAdmin) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Total balance card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.navy.withOpacity(0.98),
                          AppTheme.ink.withOpacity(0.98),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Balance',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'LKR ${formatAmount(totalBalance)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: const [
                            SoftPill(
                              icon: Icons.shield_rounded,
                              text: 'Opaque tokens',
                            ),
                            SizedBox(width: 10),
                            SoftPill(
                              icon: Icons.receipt_long_rounded,
                              text: 'Audited',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Accounts
                  const Text(
                    'Accounts',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _AccountCard(
                          title: 'Checking',
                          amount: checking,
                          icon: Icons.credit_card_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AccountCard(
                          title: 'Savings',
                          amount: savings,
                          icon: Icons.savings_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Recent Activity
                  const Text(
                    'Recent Activity',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  ...recent.map((t) {
                    final title = t.$1;
                    final subtitle = t.$2;
                    final amount = t.$3;
                    final positive = amount >= 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: const Color(0xFFF0F5FB),
                            ),
                            child: Icon(
                              positive
                                  ? Icons.arrow_downward_rounded
                                  : Icons.arrow_upward_rounded,
                              color: positive
                                  ? AppTheme.mint
                                  : Colors.orangeAccent,
                            ),
                          ),
                          title: Text(
                            title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            subtitle,
                            style: const TextStyle(
                              color: AppTheme.slate,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                          trailing: Text(
                            '${positive ? '+' : '-'} LKR ${formatAmount(amount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: positive ? AppTheme.mint : AppTheme.navy,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 10),

                  // Logout big button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Logout'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 18),

                  Card(
                    child: ListTile(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: const Color(0xFFF0F5FB),
                        ),
                        child: const Icon(
                          Icons.security_rounded,
                          color: AppTheme.navy,
                        ),
                      ),
                      title: const Text(
                        'View FMS Logs',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Fraud decisions + triggered rules',
                        style: TextStyle(
                          color: AppTheme.slate,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AdminFmsLogsScreen(),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  Card(
                    child: ListTile(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: const Color(0xFFF0F5FB),
                        ),
                        child: const Icon(
                          Icons.devices_rounded,
                          color: AppTheme.navy,
                        ),
                      ),
                      title: const Text(
                        'View User Devices',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Known device history per user',
                        style: TextStyle(
                          color: AppTheme.slate,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AdminUserDevicesScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;

  const _AccountCard({
    required this.title,
    required this.amount,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: const Color(0xFFF0F5FB),
                  ),
                  child: Icon(icon, color: AppTheme.navy),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'LKR ${formatAmount(amount)}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            const SizedBox(height: 3),
            const Text(
              'Available',
              style: TextStyle(
                color: AppTheme.slate,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
