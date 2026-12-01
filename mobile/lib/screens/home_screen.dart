import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import 'dart:math' as math;

import '../services/notification_service.dart';
import '../services/risk_api_service.dart';
import 'main_navigation.dart';

import 'route_planner_screen.dart';
import 'live_map_screen.dart';
import 'safe_places_screen.dart';
import 'report_hazard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = false;
  String? _error;
  bool _notificationsEnabled = false;
  bool _enablingNotifications = false;

  Future<void> _refreshRisk() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await RiskApiService.getCurrentLocationRisk();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _enableNotifications() async {
    if (_enablingNotifications || _notificationsEnabled) return;

    setState(() {
      _enablingNotifications = true;
    });

    try {
      final message = await NotificationService.enableNotifications();

      if (!mounted) return;

      setState(() {
        _notificationsEnabled = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _enablingNotifications = false;
        });
      }
    }
  }

  Color _riskColor(String? level) {
    switch (level?.toLowerCase()) {
      case 'low':
      case 'green':
        return Colors.greenAccent;
      case 'moderate':
      case 'yellow':
        return Colors.yellowAccent;
      case 'high':
      case 'orange':
        return Colors.orangeAccent;
      case 'severe':
      case 'critical':
      case 'red':
        return Colors.redAccent;
      default:
        return Colors.cyanAccent;
    }
  }

  List<String> _strings(dynamic value) =>
      value is List ? value.whereType<String>().toList() : [];

  Widget _items(String title, List<String> values) {
    if (values.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                )),
            const SizedBox(height: 6),
            ...values.map((value) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text('• $value',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12)),
                )),
          ],
        ),
      ),
    );
  }

  Widget _riskPanel(Map<String, dynamic>? risk) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final complete = risk?['risk_assessment'] == 'complete';
    final rawScore = risk?['risk_score'];
    final score = rawScore is num ? rawScore.toInt() : null;
    final level =
        complete && risk != null ? risk['risk_level']?.toString() : null;
    final color = _riskColor(level);
    final gaps = _strings(risk?['risk_data_gaps']);
    final reasons = _strings(risk?['reasons']);
    final distance = risk?['road_match_distance_m'];
    final rawFlags = risk?['risk_flags'];
    final flags = rawFlags is Map ? rawFlags : const <String, dynamic>{};

    const weights = <String, int>{
      'heavy_rain': 30,
      'landslide_history': 25,
      'steep_slope': 20,
      'recent_hazard_report': 40,
      'heavy_traffic': 25,
      'low_visibility': 15,
    };
    final known = weights.keys.where((key) => flags[key] != null).length;
    final unknownWeight = weights.entries
        .where((entry) => flags[entry.key] == null)
        .fold<int>(0, (sum, entry) => sum + entry.value);
    final possibleMax = score != null && flags.isNotEmpty
        ? (score + unknownWeight).clamp(0, 100)
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.surfaceContainerHighest, colors.surface],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.secondary.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.shield_rounded, color: colors.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.liveRoadRisk,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        )),
                    const SizedBox(height: 3),
                    Text('Your current safety overview',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        )),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Refresh assessment',
                onPressed: _loading ? null : _refreshRisk,
                icon: _loading
                    ? const SizedBox(
                        height: 19,
                        width: 19,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (score != null) ...[
            Center(
              child: SizedBox(
                height: 132,
                width: 220,
                child: CustomPaint(
                  painter: GaugePainter(
                    score: score.clamp(0, 100),
                    trackColor: colors.outlineVariant,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        complete ? l10n.riskScore : l10n.partialRiskScore,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$score',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: (complete ? color : Colors.orange)
                      .withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  complete
                      ? (level == null
                          ? l10n.riskLevelUnavailable
                          : '${level.toUpperCase()} RISK')
                      : l10n.partialScoreNoRiskLevel,
                  style: TextStyle(
                    color: complete ? color : Colors.orange,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ] else ...[
            Center(
              child: Column(
                children: [
                  Icon(Icons.health_and_safety_rounded,
                      size: 48, color: colors.secondary),
                  const SizedBox(height: 12),
                  Text(
                    risk == null
                        ? l10n.riskAssessmentNotStarted
                        : l10n.riskScoreUnavailable,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    risk == null
                        ? 'Check current road conditions and safety factors.'
                        : 'Available information is not sufficient for a score.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                complete ? Icons.verified_rounded : Icons.info_outline_rounded,
                size: 17,
                color: complete ? Colors.green : Colors.orange,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  risk == null
                      ? l10n.noAssessmentYet
                      : complete
                          ? l10n.assessmentComplete
                          : l10n.assessmentIncomplete,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (!complete && flags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PROVISIONAL ASSESSMENT',
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      )),
                  if (possibleMax != null)
                    Text('Possible score: $score?$possibleMax',
                        style: theme.textTheme.bodyMedium),
                  Text('Data coverage: $known/6 factors',
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
          if (distance is num) ...[
            const SizedBox(height: 10),
            Text('Nearest matched road: ${distance.toStringAsFixed(1)} m away',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                )),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: colors.error, fontSize: 12)),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _loading ? null : _refreshRisk,
              icon: const Icon(Icons.my_location_rounded),
              label: Text(
                  _loading ? 'Assessing location...' : 'Assess My Location'),
            ),
          ),
          _items(l10n.assessmentReasons, reasons),
          _items(l10n.dataUnavailable, gaps),
        ],
      ),
    );
  }

  Widget _quickAction(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color tint,
    required Widget destination,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => destination),
        ),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border:
                Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: tint, size: 23),
              ),
              const SizedBox(height: 13),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      )),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: const PharosAppBar(),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _refreshRisk,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 18, 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR JOURNEY,',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Safer with Pharos.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Make every road decision count.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shield_rounded,
                                    color: Colors.white, size: 15),
                                SizedBox(width: 7),
                                Text(
                                  'ROAD SAFETY COMMAND CENTER',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.travel_explore_rounded,
                      color: Colors.white,
                      size: 66,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 23),
              Row(
                children: [
                  Expanded(
                    child: Text('Your safety overview',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        )),
                  ),
                  Text('LIVE',
                      style: TextStyle(
                        color: colors.secondary,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        letterSpacing: 1,
                      )),
                  const SizedBox(width: 5),
                  Icon(Icons.circle, size: 8, color: colors.secondary),
                ],
              ),
              const SizedBox(height: 13),
              ValueListenableBuilder<Map<String, dynamic>?>(
                valueListenable: RiskApiService.latestRisk,
                builder: (context, risk, child) => _riskPanel(risk),
              ),
              const SizedBox(height: 25),
              Text('Explore Pharos',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  )),
              const SizedBox(height: 5),
              Text('Everything you need for a safer journey.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  )),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 11,
                crossAxisSpacing: 11,
                childAspectRatio: 1.35,
                children: [
                  _quickAction(
                    context,
                    icon: Icons.alt_route_rounded,
                    title: 'Plan a route',
                    subtitle: 'Find a safer way',
                    tint: const Color(0xFF4D7CFE),
                    destination: const RoutePlannerScreen(),
                  ),
                  _quickAction(
                    context,
                    icon: Icons.map_rounded,
                    title: 'Live map',
                    subtitle: 'Explore road conditions',
                    tint: const Color(0xFF0D9B8A),
                    destination: const LiveMapScreen(),
                  ),
                  _quickAction(
                    context,
                    icon: Icons.local_hospital_rounded,
                    title: 'Safe places',
                    subtitle: 'Find nearby help',
                    tint: const Color(0xFF16A36A),
                    destination: const SafePlacesScreen(),
                  ),
                  _quickAction(
                    context,
                    icon: Icons.campaign_rounded,
                    title: 'Report a hazard',
                    subtitle: 'Help other travellers',
                    tint: const Color(0xFFE58A28),
                    destination: const ReportHazardScreen(),
                  ),
                ],
              ),
              const SizedBox(height: 23),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.65),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.secondary.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(Icons.notifications_active_rounded,
                          color: colors.secondary, size: 25),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Stay in the loop',
                              style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(
                            'Receive important road safety alerts.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_notificationsEnabled)
                      Icon(Icons.check_circle_rounded, color: colors.secondary)
                    else
                      IconButton.filledTonal(
                        tooltip: 'Enable notifications',
                        onPressed: _enablingNotifications
                            ? null
                            : _enableNotifications,
                        icon: _enablingNotifications
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.notifications_active_rounded),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'PHAROS  ?  SAFER ROADS, BRIGHTER TOMORROWS',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    letterSpacing: 0.7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GaugePainter extends CustomPainter {
  final int score;
  final Color trackColor;

  GaugePainter({required this.score, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final arc = Paint()
      ..shader = const SweepGradient(
        colors: [Colors.green, Colors.yellow, Colors.orange, Colors.red],
        stops: [0.0, 0.35, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - 10;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(rect, math.pi, math.pi, false, background);
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * (score.clamp(0, 100) / 100),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant GaugePainter oldDelegate) =>
      oldDelegate.score != score;
}
