import 'package:flutter/material.dart';

import 'services/token_store.dart';
import 'theme/app_theme.dart';
import 'ui/dashboard_screen.dart';
import 'ui/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BankingAuthApp());
}

class BankingAuthApp extends StatelessWidget {
  const BankingAuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Banking',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const BootRouter(),
    );
  }
}

class BootRouter extends StatefulWidget {
  const BootRouter({super.key});

  @override
  State<BootRouter> createState() => _BootRouterState();
}

class _BootRouterState extends State<BootRouter> {
  final _store = TokenStore();
  bool _loading = true;
  bool _authed = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final token = await _store.getToken();
    setState(() {
      _authed = token != null && token.isNotEmpty;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _authed ? const DashboardScreen() : const LoginScreen();
  }
}
