import 'package:flutter/material.dart';

import '../services/api.dart';
import '../services/token_store.dart';
import '../theme/app_theme.dart';
import 'widgets.dart';

class AdminUserDevicesScreen extends StatefulWidget {
  const AdminUserDevicesScreen({super.key});

  @override
  State<AdminUserDevicesScreen> createState() => _AdminUserDevicesScreenState();
}

class _AdminUserDevicesScreenState extends State<AdminUserDevicesScreen> {
  final _store = TokenStore();

  bool _loading = true;
  String? _error;

  int _page = 1;
  int _lastPage = 1;
  List<dynamic> _rows = [];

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
      final res = await Api.fetchAdminUserDevices(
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
        _error = 'Failed to load devices: $e';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _load(page: 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Devices')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          children: [
            const GlassHeader(
              title: 'User Devices',
              subtitle: 'Known devices tracked by the FMS',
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
                    icon: Icons.devices_rounded,
                    text: 'Total pages: $_lastPage',
                  ),
                  const SizedBox(width: 10),
                  SoftPill(icon: Icons.layers_rounded, text: 'Page: $_page'),
                ],
              ),
              const SizedBox(height: 12),

              ..._rows.map((raw) {
                final r = (raw as Map).cast<String, dynamic>();

                final id = (r['id'] ?? '').toString();
                final userId = (r['user_id'] ?? '').toString();
                final deviceId = (r['device_id'] ?? '').toString();
                final firstSeen = (r['first_seen_at'] ?? '').toString();
                final lastSeen = (r['last_seen_at'] ?? '').toString();
                final lastIp = (r['last_ip'] ?? '').toString();
                final uaHash = (r['last_user_agent_hash'] ?? '').toString();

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
                              const Icon(
                                Icons.phone_iphone_rounded,
                                color: AppTheme.navy,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  deviceId,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                '#$id',
                                style: const TextStyle(color: AppTheme.slate),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'User ID: $userId',
                            style: const TextStyle(
                              color: AppTheme.slate,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'First seen: $firstSeen',
                            style: const TextStyle(
                              color: AppTheme.slate,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Last seen:  $lastSeen',
                            style: const TextStyle(
                              color: AppTheme.slate,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (lastIp.isNotEmpty)
                            Text(
                              'Last IP: $lastIp',
                              style: const TextStyle(
                                color: AppTheme.slate,
                                fontSize: 12,
                              ),
                            ),
                          if (uaHash.isNotEmpty)
                            Text(
                              'UA hash: ${uaHash.length > 18 ? uaHash.substring(0, 18) + "…" : uaHash}',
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
