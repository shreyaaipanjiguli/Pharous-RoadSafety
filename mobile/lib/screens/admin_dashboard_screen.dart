import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

import '../services/admin_api_service.dart';
import '../services/auth_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _hazards = [];
  final Set<int> _processingReports = {};

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        AdminApiService.getStats(),
        AdminApiService.getSuspiciousReports(),
        AdminApiService.getActiveHazards(),
      ]);

      if (!mounted) return;

      setState(() {
        _stats = results[0] as Map<String, dynamic>;
        _reports = results[1] as List<Map<String, dynamic>>;
        _hazards = results[2] as List<Map<String, dynamic>>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  int _number(String key) {
    final value = _stats[key];
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _dateLabel(dynamic value) {
    if (value == null) return 'Unknown date';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}';
  }

  Future<void> _rejectReport(int id) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.rejectReportQuestion),
        content: Text(l10n.rejectReportConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            child: Text(l10n.reject),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _processingReports.add(id));

    try {
      await AdminApiService.rejectReport(id);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reportRejectedSuccessfully)),
      );

      await _loadDashboard();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _processingReports.remove(id));
      }
    }
  }

  Widget _sectionTitle(String title, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 22, 0, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: Colors.cyanAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: const TextStyle(color: Colors.cyanAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: Colors.cyanAccent, size: 23),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _emptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white54),
      ),
    );
  }

  Widget _reportCard(Map<String, dynamic> report) {
    final rawId = report['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId');
    final busy = id != null && _processingReports.contains(id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.report_gmailerrorred,
                color: Colors.orangeAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  report['type']?.toString() ?? 'Unknown report',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                report['severity']?.toString() ?? '',
                style: const TextStyle(color: Colors.orangeAccent),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            report['description']?.toString() ?? 'No description',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            'Status: ${report['status'] ?? 'Unknown'}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Text(
            'Reporter: ${report['author'] ?? report['user_id'] ?? 'Unknown'}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Text(
            'Reported: ${_dateLabel(report['created_at'])}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Text(
            'Confirm votes: ${report['confirm_votes'] ?? 0}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Text(
            'Clear votes: ${report['clear_votes'] ?? 0}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          if (id != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: busy ? null : () => _rejectReport(id),
                icon: busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_outline),
                label: Text(busy
                    ? AppLocalizations.of(context).processing
                    : AppLocalizations.of(context).rejectReport),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _hazardCard(Map<String, dynamic> hazard) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.orangeAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hazard['type']?.toString() ?? 'Road hazard',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                hazard['severity']?.toString() ?? '',
                style: const TextStyle(color: Colors.orangeAccent),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hazard['description']?.toString() ?? 'No description',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            'Coordinates: ${hazard['latitude'] ?? '-'}, '
            '${hazard['longitude'] ?? '-'}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Text(
            'Reported: ${_dateLabel(hazard['created_at'])}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0F172A),
        actions: [
          IconButton(
            tooltip: l10n.refreshDashboard,
            onPressed: _loading ? null : _loadDashboard,
            icon: const Icon(Icons.refresh, color: Colors.cyanAccent),
          ),
          IconButton(
            tooltip: l10n.logout,
            onPressed: () async => AuthService.logout(),
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.cyanAccent),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          color: Colors.orangeAccent,
                          size: 44,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _loadDashboard,
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDashboard,
                  color: Colors.cyanAccent,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: [
                      Text(
                        l10n.platformOverview,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.35,
                        children: [
                          _statCard(
                            'Total users',
                            '${_number('total_users')}',
                            Icons.people_outline,
                          ),
                          _statCard(
                            'Blocked users',
                            '${_number('blocked_users')}',
                            Icons.person_off_outlined,
                          ),
                          _statCard(
                            'Total reports',
                            '${_number('total_reports')}',
                            Icons.description_outlined,
                          ),
                          _statCard(
                            'Active reports',
                            '${_number('active_reports')}',
                            Icons.report_outlined,
                          ),
                          _statCard(
                            'Cleared reports',
                            '${_number('cleared_reports')}',
                            Icons.check_circle_outline,
                          ),
                          _statCard(
                            'Active hazards',
                            '${_number('active_hazards')}',
                            Icons.warning_amber_outlined,
                          ),
                        ],
                      ),
                      _sectionTitle('Suspicious reports', _reports.length),
                      if (_reports.isEmpty)
                        _emptyMessage('No suspicious reports to review.')
                      else
                        ..._reports.map(_reportCard),
                      _sectionTitle('Active hazards', _hazards.length),
                      if (_hazards.isEmpty)
                        _emptyMessage('No active hazards found.')
                      else
                        ..._hazards.map(_hazardCard),
                    ],
                  ),
                ),
    );
  }
}
