import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../l10n/generated/app_localizations.dart';

import '../models/community_report.dart';
import '../services/report_api_service.dart';
import '../services/auth_service.dart';
import '../widgets/report_photo.dart';
import 'main_navigation.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  List<CommunityReport> _reports = [];
  bool _loading = true;
  bool _nearbyOnly = false;
  String _filter = 'all';
  String? _error;
  Position? _position;
  final Set<int> _votingReports = {};

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      Position? position;

      if (_nearbyOnly) {
        final enabled = await Geolocator.isLocationServiceEnabled();
        if (!enabled) {
          throw Exception(l10n.enableLocationServicesNearbyReports);
        }

        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          throw Exception(l10n.locationPermissionNearbyReports);
        }

        position = await Geolocator.getCurrentPosition();
      }

      final reports = await ReportApiService.getReports(
        type: _filter,
        minLatitude: position == null ? null : position.latitude - 0.25,
        minLongitude: position == null ? null : position.longitude - 0.25,
        maxLatitude: position == null ? null : position.latitude + 0.25,
        maxLongitude: position == null ? null : position.longitude + 0.25,
      );

      if (!mounted) return;

      setState(() {
        _position = position;
        _reports = reports;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double? _distanceKm(CommunityReport report) {
    if (_position == null) return null;
    return Geolocator.distanceBetween(
          _position!.latitude,
          _position!.longitude,
          report.latitude,
          report.longitude,
        ) /
        1000;
  }

  Color _severityColor(int severity) {
    if (severity == 3) return Colors.redAccent;
    if (severity == 2) return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  String _title(String type, AppLocalizations l10n) {
    switch (type) {
      case 'falling_rock':
        return l10n.fallingRock;
      case 'blockage':
        return l10n.roadBlockage;
      case 'landslide':
        return l10n.landslide;
      default:
        return type.replaceAll('_', ' ');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final visibleReports = _nearbyOnly && _position != null
        ? _reports.where((r) => (_distanceKm(r) ?? 999) <= 25).toList()
        : _reports;

    return Scaffold(
      appBar: const PharosAppBar(),
      body: RefreshIndicator(
        onRefresh: _loadReports,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
          children: [
            Container(
              padding: const EdgeInsets.all(21),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.primary, colors.tertiary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(23),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.groups_rounded,
                      color: Colors.white, size: 30),
                  const SizedBox(height: 15),
                  const Text(
                    'Roads are safer\nwhen we share.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Community-verified road updates from Pharos users.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Explore reports',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                    value: false, icon: Icon(Icons.public), label: Text('All')),
                ButtonSegment(
                    value: true,
                    icon: Icon(Icons.near_me),
                    label: Text('Nearby 25 km')),
              ],
              selected: {_nearbyOnly},
              onSelectionChanged: (selection) {
                setState(() => _nearbyOnly = selection.first);
                _loadReports();
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _filter,
              decoration: const InputDecoration(
                labelText: 'Filter by hazard',
                prefixIcon: Icon(Icons.filter_list_rounded),
              ),
              items: [
                DropdownMenuItem(value: 'all', child: Text(l10n.allTypes)),
                DropdownMenuItem(
                    value: 'landslide', child: Text(l10n.landslides)),
                DropdownMenuItem(
                    value: 'falling_rock', child: Text(l10n.fallingRock)),
                DropdownMenuItem(
                    value: 'blockage', child: Text(l10n.roadBlockages)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _filter = value);
                _loadReports();
              },
            ),
            const SizedBox(height: 18),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _message(Icons.cloud_off_outlined, _error!,
                  action: FilledButton.icon(
                    onPressed: _loadReports,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ))
            else if (visibleReports.isEmpty)
              _message(
                Icons.verified_user_outlined,
                _nearbyOnly
                    ? l10n.noActiveReportsWithin25Km
                    : l10n.noActiveCommunityReports,
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Active reports',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Chip(
                    avatar:
                        Icon(Icons.sensors, size: 16, color: colors.primary),
                    label: Text('${visibleReports.length}'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...visibleReports.map(_reportCard),
            ],
          ],
        ),
      ),
    );
  }

  Widget _message(IconData icon, String message, {Widget? action}) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon,
              size: 42, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (action != null) action,
        ],
      ),
    );
  }

  Future<void> _castVote(CommunityReport report, String vote) async {
    final l10n = AppLocalizations.of(context);
    if (!AuthService.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseLoginToVote)),
      );
      return;
    }

    setState(() => _votingReports.add(report.id));

    try {
      await ReportApiService.vote(reportId: report.id, vote: vote);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            vote == 'confirm'
                ? l10n.hazardConfirmedSuccessfully
                : l10n.hazardMarkedCleared,
          ),
        ),
      );

      await _loadReports();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _votingReports.remove(report.id));
      }
    }
  }

  Widget _reportCard(CommunityReport report) {
    final l10n = AppLocalizations.of(context);
    final color = _severityColor(report.severity);
    final distance = _distanceKm(report);

    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _title(report.type, l10n),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${l10n.severity.toUpperCase()} ${report.severity}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              report.description?.isNotEmpty == true
                  ? report.description!
                  : 'No additional description provided.',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            ReportPhoto(reportId: report.id, photoUrl: report.photoUrl),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 16, color: Colors.cyanAccent),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${report.latitude.toStringAsFixed(4)}, '
                    '${report.longitude.toStringAsFixed(4)}',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12),
                  ),
                ),
                if (distance != null)
                  Text(
                    l10n.kmAway(distance.toStringAsFixed(1)),
                    style: const TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                const Icon(Icons.thumb_up_alt_outlined,
                    size: 16, color: Colors.greenAccent),
                const SizedBox(width: 5),
                Text(l10n.confirmedVotes(report.confirmVotes)),
                const SizedBox(width: 16),
                const Icon(Icons.check_circle_outline,
                    size: 16, color: Colors.orangeAccent),
                const SizedBox(width: 5),
                Text(l10n.clearedVotes(report.clearVotes)),
              ],
            ),
            const SizedBox(height: 8),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _votingReports.contains(report.id)
                        ? null
                        : () => _castVote(report, 'confirm'),
                    icon: const Icon(Icons.thumb_up_alt_outlined),
                    label: Text(l10n.confirmHazard),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _votingReports.contains(report.id)
                        ? null
                        : () => _castVote(report, 'clear'),
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(l10n.markCleared),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Reported ${report.createdAt.toLocal()}',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
