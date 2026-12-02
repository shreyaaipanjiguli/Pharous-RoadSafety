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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context).rejectReportQuestion),
        content: Text(
          AppLocalizations.of(context).rejectReportConfirmation,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            child: Text(AppLocalizations.of(context).reject),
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
        SnackBar(
            content:
                Text(AppLocalizations.of(context).reportRejectedSuccessfully)),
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
      padding: EdgeInsets.fromLTRB(0, 22, 0, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 23),
          Text(
            value,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _emptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }

  Widget _reportCard(Map<String, dynamic> report) {
    final rawId = report['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId');
    final busy = id != null && _processingReports.contains(id);

    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.report_gmailerrorred,
                color: Colors.orangeAccent,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  report['type']?.toString() ?? 'Unknown report',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                report['severity']?.toString() ?? '',
                style: TextStyle(color: Colors.orangeAccent),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            report['description']?.toString() ?? 'No description',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          SizedBox(height: 8),
          Text(
            'Status: ${report['status'] ?? 'Unknown'}',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
          ),
          Text(
            'Reporter: ${report['author'] ?? report['user_id'] ?? 'Unknown'}',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
          ),
          Text(
            'Reported: ${_dateLabel(report['created_at'])}',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
          ),
          Text(
            'Confirm votes: ${report['confirm_votes'] ?? 0}',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
          ),
          Text(
            'Clear votes: ${report['clear_votes'] ?? 0}',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
          ),
          if (id != null) ...[
            SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: busy ? null : () => _rejectReport(id),
                icon: busy
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.delete_outline),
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
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.orangeAccent,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  hazard['type']?.toString() ?? 'Road hazard',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                hazard['severity']?.toString() ?? '',
                style: TextStyle(color: Colors.orangeAccent),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            hazard['description']?.toString() ?? 'No description',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          SizedBox(height: 6),
          Text(
            'Coordinates: ${hazard['latitude'] ?? '-'}, '
            '${hazard['longitude'] ?? '-'}',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
          ),
          Text(
            'Reported: ${_dateLabel(hazard['created_at'])}',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).adminDashboard),
        actions: [
          IconButton(
            tooltip: l10n.refreshDashboard,
            onPressed: _loading ? null : _loadDashboard,
            icon: Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: l10n.logout,
            onPressed: () async => AuthService.logout(),
            icon: Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.cloud_off_outlined,
                            size: 46, color: colors.error),
                        SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: _loadDashboard,
                          icon: Icon(Icons.refresh),
                          label: Text(AppLocalizations.of(context).retry),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDashboard,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(18, 12, 18, 30),
                    children: [
                      Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [colors.primary, colors.tertiary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.admin_panel_settings_rounded,
                                color: Theme.of(context).colorScheme.onSurface,
                                size: 28),
                            SizedBox(height: 14),
                            Text(
                              AppLocalizations.of(context).platformOverview,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              AppLocalizations.of(context)
                                  .adminMonitorDescription,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.88),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(AppLocalizations.of(context).platformMetrics,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 11,
                        mainAxisSpacing: 11,
                        childAspectRatio: 1.42,
                        children: [
                          _statCard(AppLocalizations.of(context).adminDashTotalUsers, '${_number('total_users')}',
                              Icons.people_outline),
                          _statCard(
                              AppLocalizations.of(context).adminDashBlockedUsers,
                              '${_number('blocked_users')}',
                              Icons.person_off_outlined),
                          _statCard(
                              AppLocalizations.of(context).adminDashTotalReports,
                              '${_number('total_reports')}',
                              Icons.description_outlined),
                          _statCard(
                              AppLocalizations.of(context).adminDashActiveReports,
                              '${_number('active_reports')}',
                              Icons.report_outlined),
                          _statCard(
                              AppLocalizations.of(context).adminDashClearedReports,
                              '${_number('cleared_reports')}',
                              Icons.task_alt_rounded),
                          _statCard(
                              AppLocalizations.of(context).adminDashActiveHazards,
                              '${_number('active_hazards')}',
                              Icons.warning_amber_rounded),
                        ],
                      ),
                      _sectionTitle(AppLocalizations.of(context).adminDashSuspiciousReports, _reports.length),
                      if (_reports.isEmpty)
                        _emptyMessage(AppLocalizations.of(context).adminDashNoSuspiciousReports)
                      else
                        ..._reports.map(_reportCard),
                      _sectionTitle(AppLocalizations.of(context).adminDashActiveHazards, _hazards.length),
                      if (_hazards.isEmpty)
                        _emptyMessage(AppLocalizations.of(context).adminDashNoActiveHazards)
                      else
                        ..._hazards.map(_hazardCard),
                    ],
                  ),
                ),
    );
  }
}
