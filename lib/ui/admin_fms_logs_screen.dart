import 'package:flutter/material.dart';

import '../services/api.dart';
import '../services/token_store.dart';
import '../theme/app_theme.dart';
import 'widgets.dart';

class AdminFmsLogsScreen extends StatefulWidget {
  const AdminFmsLogsScreen({super.key});

  @override
  State<AdminFmsLogsScreen> createState() => _AdminFmsLogsScreenState();
}

class _AdminFmsLogsScreenState extends State<AdminFmsLogsScreen> {
  final _store = TokenStore();

  bool _loading = true;
  String? _error;

  int _page = 1;
  int _lastPage = 1;
  List<dynamic> _rows = [];

  @override
  void initState() {
    super.initState();
    _load(page: 1);
  }

  Future<void> _load({required int page}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final token = await _store.getToken();
    if (token == null || token.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Missing access token. Please login again.';
      });
      return;
    }

    try {
      final res = await Api.fetchAdminFmsLogs(
        token: token,
        page: page,
        perPage: 10,
      );
      final status = res['_status'] as int? ?? 0;

      if (status >= 400) {
        setState(() {
          _loading = false;
          _error = res['message']?.toString() ?? 'Request failed ($status)';
        });
        return;
      }

      setState(() {
        _page = (res['current_page'] ?? page) as int;
        _lastPage = (res['last_page'] ?? 1) as int;
        _rows = (res['data'] as List?) ?? [];
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Failed to load logs: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FMS Logs')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          children: [
            const GlassHeader(
              title: 'Fraud Flags',
              subtitle: 'Events produced by the Fraud Management Service',
            ),
            const SizedBox(height: 14),

            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE7EEF6)),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: AppTheme.slate,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else ...[
              Row(
                children: [
                  SoftPill(
                    icon: Icons.policy_rounded,
                    text: 'Total pages: $_lastPage',
                  ),
                  const SizedBox(width: 10),
                  SoftPill(icon: Icons.layers_rounded, text: 'Page: $_page'),
                ],
              ),
              const SizedBox(height: 12),

              ..._rows.map((raw) {
                final r = (raw as Map).cast<String, dynamic>();

                final decision = (r['decision'] ?? '').toString();
                final risk = (r['risk_score'] ?? '').toString();
                final reason = (r['reason_summary'] ?? '').toString();
                final corr = (r['correlation_id'] ?? '').toString();
                final created = (r['created_at'] ?? '').toString();
                final id = (r['id'] ?? '').toString();

                final rules = (r['triggered_rules'] is List)
                    ? (r['triggered_rules'] as List)
                          .map(
                            (x) => (x is Map && x['code'] != null)
                                ? x['code'].toString()
                                : x.toString(),
                          )
                          .toList()
                    : <String>[];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                decision,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Risk: $risk',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '#$id',
                                style: const TextStyle(color: AppTheme.slate),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (reason.isNotEmpty)
                            Text(
                              'Reason: $reason',
                              style: const TextStyle(
                                color: AppTheme.slate,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (rules.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: -6,
                              children: rules
                                  .map((c) => Chip(label: Text(c)))
                                  .toList(),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            'Correlation: $corr',
                            style: const TextStyle(
                              color: AppTheme.slate,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Created: $created',
                            style: const TextStyle(
                              color: AppTheme.slate,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _page > 1
                            ? () => _load(page: _page - 1)
                            : null,
                        child: const Text('Prev'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _page < _lastPage
                            ? () => _load(page: _page + 1)
                            : null,
                        child: const Text('Next'),
                      ),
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
