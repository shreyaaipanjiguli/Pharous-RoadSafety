import 'package:flutter/material.dart';
import '../widgets/report_location_details.dart';

import '../l10n/generated/app_localizations.dart';

import '../services/admin_api_service.dart';
import '../services/auth_service.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _reports = [];
  bool _loading = true;
  String? _error;
  String _statusFilter = 'all';
  String _typeFilter = 'all';

  Color get _background => Theme.of(context).scaffoldBackgroundColor;
  Color get _surface => Theme.of(context).colorScheme.surface;
  Color get _cyan => Theme.of(context).colorScheme.primary;
  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadReports() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final reports = await AdminApiService.getReports(
        search: _searchController.text,
        status: _statusFilter == 'all' ? null : _statusFilter,
        type: _typeFilter == 'all' ? null : _typeFilter,
      );

      if (!mounted) return;
      setState(() {
        _reports = reports;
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

  Future<void> _rejectReport(Map<String, dynamic> report) async {
    final l10n = AppLocalizations.of(context);
    final reportId = int.tryParse('${report['id']}');
    if (reportId == null) {
      _showMessage(l10n.invalidReportId);
      return;
    }

    if (report['status'] != 'active') {
      _showMessage(l10n.onlyActiveReportsCanBeRejected);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: Text(
          l10n.rejectThisReport,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        content: Text(
          l10n.rejectReportAuditText,
          style: TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Color(0xFFE46F78),
            ),
            child: Text(l10n.rejectReport),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await AdminApiService.rejectReport(reportId);
      if (!mounted) return;
      _showMessage(l10n.reportRejected);
      await _loadReports();
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _clearReport(Map<String, dynamic> report) async {
    final l10n = AppLocalizations.of(context);
    final reportId = int.tryParse('${report['id']}');
    if (reportId == null) {
      _showMessage(l10n.invalidReportId);
      return;
    }

    if (report['status'] != 'active') {
      _showMessage(l10n.onlyActiveReportsCanBeCleared);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: Text(
          l10n.clearThisReport,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        content: Text(
          l10n.clearReportAuditText,
          style: TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Color(0xFF63D6A3),
            ),
            child: Text(l10n.clearReport),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await AdminApiService.clearReport(reportId);
      if (!mounted) return;
      _showMessage(l10n.reportCleared);
      await _loadReports();
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'Date unavailable';
    final date = DateTime.tryParse(value.toString())?.toLocal();
    if (date == null) return 'Date unavailable';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Widget _filterChip(
    String label,
    String value,
    String selected,
    ValueChanged<String> onSelected,
  ) {
    final active = selected == value;

    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) {
        onSelected(value);
        _loadReports();
      },
      selectedColor: _cyan.withValues(alpha: 0.2),
      backgroundColor: _surface,
      labelStyle: TextStyle(
        color: active ? _cyan : _muted,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: active ? _cyan : Theme.of(context).colorScheme.outlineVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        title: Text(
          l10n.reportManagement,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: l10n.refreshReports,
            onPressed: _loadReports,
            icon: Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: l10n.logout,
            onPressed: () async => AuthService.logout(),
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: l10n.searchReportsHint,
                hintStyle: TextStyle(color: _muted),
                prefixIcon: Icon(Icons.search, color: _cyan),
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _loadReports();
                  },
                  icon: Icon(Icons.close, color: _muted),
                ),
                filled: true,
                fillColor: _surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _loadReports(),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _filterChip(l10n.allStatus, 'all', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip(l10n.active, 'active', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip(l10n.cleared, 'cleared', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip(l10n.rejected, 'rejected', _statusFilter, (v) {
                  setState(() => _statusFilter = v);
                }),
              ],
            ),
          ),
          SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _filterChip(l10n.allTypes, 'all', _typeFilter, (v) {
                  setState(() => _typeFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip(l10n.landslide, 'landslide', _typeFilter, (v) {
                  setState(() => _typeFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip(l10n.fallingRock, 'falling_rock', _typeFilter, (v) {
                  setState(() => _typeFilter = v);
                }),
                SizedBox(width: 8),
                _filterChip(l10n.blockage, 'blockage', _typeFilter, (v) {
                  setState(() => _typeFilter = v);
                }),
              ],
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(color: _cyan),
                  )
                : _error != null
                    ? _ReportStateMessage(
                        icon: Icons.cloud_off,
                        message: _error!,
                        action: _loadReports,
                      )
                    : _reports.isEmpty
                        ? _ReportStateMessage(
                            icon: Icons.assignment_outlined,
                            message: l10n.noReportsMatchFilters,
                          )
                        : RefreshIndicator(
                            onRefresh: _loadReports,
                            color: _cyan,
                            child: ListView.builder(
                              padding: EdgeInsets.fromLTRB(
                                16,
                                8,
                                16,
                                20,
                              ),
                              itemCount: _reports.length,
                              itemBuilder: (context, index) {
                                final report = _reports[index];
                                return _ReportCard(
                                  report: report,
                                  date: _formatDate(report['created_at']),
                                  onReject: () => _rejectReport(report),
                                  onClear: () => _clearReport(report),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.date,
    required this.onReject,
    required this.onClear,
  });

  final Map<String, dynamic> report;
  final String date;
  final VoidCallback onReject;
  final VoidCallback onClear;

  String _label(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = report['type']?.toString() ?? 'unknown';
    final status = report['status']?.toString() ?? 'unknown';
    final severity = report['severity']?.toString() ?? 'unknown';
    final localizedType = switch (type.toLowerCase()) {
      'landslide' => l10n.landslide,
      'falling_rock' => l10n.fallingRock,
      'blockage' => l10n.blockage,
      _ => _label(type),
    };
    final localizedStatus = switch (status.toLowerCase()) {
      'active' => l10n.active,
      'cleared' => l10n.cleared,
      'rejected' => l10n.rejected,
      _ => _label(status),
    };
    final localizedSeverity = switch (severity.toLowerCase()) {
      'low' => l10n.lowSeverity,
      'medium' => l10n.mediumSeverity,
      'high' || 'critical' => l10n.highSeverity,
      _ => _label(severity),
    };
    final photoUrl = report['photo_url']?.toString();
    final author = report['author']?.toString() ?? l10n.unknownReporter;
    final latitude = double.tryParse(report['latitude']?.toString() ?? '');
    final longitude = double.tryParse(report['longitude']?.toString() ?? '');

    final statusColor = switch (status) {
      'active' => Color(0xFFFFB45E),
      'cleared' => Color(0xFF63D6A3),
      'rejected' => Color(0xFFE46F78),
      _ => Theme.of(context).colorScheme.onSurfaceVariant,
    };

    final severityValue = severity.toLowerCase();
    final severityColor =
        (severityValue == 'high' || severityValue == 'critical')
            ? Color(0xFFE46F78)
            : severityValue == 'medium'
                ? Color(0xFFFFB45E)
                : Color(0xFF63D6A3);

    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ReportTag(
                    text: localizedType,
                    color: Theme.of(context).colorScheme.primary),
                _ReportTag(text: localizedSeverity, color: severityColor),
                _ReportTag(text: localizedStatus, color: statusColor),
              ],
            ),
            SizedBox(height: 12),
            Text(
              report['description']?.toString().trim().isNotEmpty == true
                  ? report['description'].toString()
                  : l10n.noDescriptionProvided,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            if (photoUrl != null && photoUrl.startsWith('http')) ...[
              SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  photoUrl,
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 80,
                      alignment: Alignment.center,
                      color: Theme.of(context).colorScheme.surface,
                      child: Text(
                        l10n.reportPhotoUnavailable,
                        style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    );
                  },
                ),
              ),
            ],
            SizedBox(height: 14),
            _ReportDetail(
              icon: Icons.person_outline,
              text: l10n.reportedBy(author),
            ),
            SizedBox(height: 7),
            _ReportDetail(
              icon: Icons.schedule,
              text: l10n.reportedAt(date),
            ),
            if (latitude != null && longitude != null) ...[
              SizedBox(height: 7),
              ReportLocationDetails(
                latitude: latitude,
                longitude: longitude,
              ),
            ],
            SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.thumb_up_alt_outlined,
                  size: 15,
                  color: Color(0xFF63D6A3),
                ),
                SizedBox(width: 5),
                Text(
                  '${report['confirm_votes'] ?? 0}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                SizedBox(width: 16),
                Icon(
                  Icons.flag_outlined,
                  size: 15,
                  color: Color(0xFFE46F78),
                ),
                SizedBox(width: 5),
                Text(
                  '${report['clear_votes'] ?? 0}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                Spacer(),
                if (status == 'active')
                  OutlinedButton.icon(
                    onPressed: onClear,
                    icon: Icon(Icons.check_circle_outline, size: 15),
                    label: Text(l10n.clear),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Color(0xFF63D6A3),
                      side: BorderSide(color: Color(0xFF63D6A3)),
                    ),
                  ),
                if (status == 'active')
                  OutlinedButton.icon(
                    onPressed: onReject,
                    icon: Icon(Icons.block, size: 15),
                    label: Text(l10n.reject),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Color(0xFFE46F78),
                      side: BorderSide(color: Color(0xFFE46F78)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportTag extends StatelessWidget {
  const _ReportTag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ReportDetail extends StatelessWidget {
  const _ReportDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.primary),
        SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportStateMessage extends StatelessWidget {
  const _ReportStateMessage({
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 42,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            if (action != null) ...[
              SizedBox(height: 12),
              OutlinedButton(
                onPressed: action,
                child: Text(AppLocalizations.of(context).retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
