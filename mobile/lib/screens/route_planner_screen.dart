import 'dart:async';

import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import 'package:geolocator/geolocator.dart';

import '../services/geocoding_service.dart';
import '../services/route_api_service.dart';
import '../models/route_response.dart';
import 'main_navigation.dart';

class RoutePlannerScreen extends StatefulWidget {
  const RoutePlannerScreen({super.key});

  @override
  State<RoutePlannerScreen> createState() => _RoutePlannerScreenState();
}

class _RoutePlannerScreenState extends State<RoutePlannerScreen> {
  final _originController = TextEditingController();
  final _destController = TextEditingController();

  PlaceSuggestion? _originPlace;
  PlaceSuggestion? _destinationPlace;

  List<PlaceSuggestion> _originSuggestions = [];
  List<PlaceSuggestion> _destinationSuggestions = [];

  Timer? _originDebounce;
  Timer? _destinationDebounce;

  Position? _currentPosition;

  bool _searchingOrigin = false;
  bool _searchingDestination = false;
  bool _calculating = false;
  bool _locatingOrigin = false;

  String? _error;
  RouteCollectionResponse? _result;

  @override
  void dispose() {
    _originDebounce?.cancel();
    _destinationDebounce?.cancel();
    _originController.dispose();
    _destController.dispose();
    super.dispose();
  }

  ({double lat, double lon})? _parseCoords(String text) {
    final parts = text.trim().split(',');
    if (parts.length != 2) return null;

    final lat = double.tryParse(parts[0].trim());
    final lon = double.tryParse(parts[1].trim());

    if (lat == null || lon == null) return null;
    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) {
      return null;
    }

    return (lat: lat, lon: lon);
  }

  void _searchOrigin(String query) {
    _originPlace = null;
    _originDebounce?.cancel();

    if (query.trim().length < 3) {
      setState(() {
        _originSuggestions = [];
        _searchingOrigin = false;
      });
      return;
    }

    setState(() {
      _searchingOrigin = true;
      _originSuggestions = [];
    });

    _originDebounce = Timer(const Duration(milliseconds: 600), () async {
      try {
        final results = await GeocodingService.search(
          query,
          nearLatitude: _currentPosition?.latitude,
          nearLongitude: _currentPosition?.longitude,
        );

        if (!mounted || _originController.text.trim() != query.trim()) {
          return;
        }

        setState(() {
          _originSuggestions = results;
          _searchingOrigin = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _originSuggestions = [];
          _searchingOrigin = false;
        });
      }
    });
  }

  void _searchDestination(String query) {
    _destinationPlace = null;
    _destinationDebounce?.cancel();

    if (query.trim().length < 3) {
      setState(() {
        _destinationSuggestions = [];
        _searchingDestination = false;
      });
      return;
    }

    setState(() {
      _searchingDestination = true;
      _destinationSuggestions = [];
    });

    _destinationDebounce = Timer(const Duration(milliseconds: 600), () async {
      try {
        final results = await GeocodingService.search(
          query,
          nearLatitude: _originPlace?.latitude ?? _currentPosition?.latitude,
          nearLongitude: _originPlace?.longitude ?? _currentPosition?.longitude,
        );

        if (!mounted || _destController.text.trim() != query.trim()) {
          return;
        }

        setState(() {
          _destinationSuggestions = results;
          _searchingDestination = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _destinationSuggestions = [];
          _searchingDestination = false;
        });
      }
    });
  }

  void _selectOrigin(PlaceSuggestion place) {
    _originDebounce?.cancel();
    setState(() {
      _originPlace = place;
      _originController.text = place.address;
      _originSuggestions = [];
      _searchingOrigin = false;
      _error = null;
    });
  }

  void _selectDestination(PlaceSuggestion place) {
    _destinationDebounce?.cancel();
    setState(() {
      _destinationPlace = place;
      _destController.text = place.address;
      _destinationSuggestions = [];
      _searchingDestination = false;
      _error = null;
    });
  }

  Future<void> _useCurrentLocation() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _locatingOrigin = true;
      _error = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception(l10n.enableDeviceLocationService);
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception(l10n.locationPermissionDenied);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );

      if (!mounted) return;

      _currentPosition = position;

      PlaceSuggestion? address;

      try {
        address = await GeocodingService.reverse(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } catch (_) {
        // GPS coordinates remain available if reverse geocoding fails.
      }

      if (!mounted) return;

      final selectedPlace = PlaceSuggestion(
        address: address?.address ?? l10n.currentLocation,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      setState(() {
        _originPlace = selectedPlace;
        _originController.text = selectedPlace.address;
        _originSuggestions = [];
        _searchingOrigin = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _locatingOrigin = false);
      }
    }
  }

  Future<void> _calculate() async {
    final l10n = AppLocalizations.of(context);
    _originDebounce?.cancel();
    _destinationDebounce?.cancel();

    setState(() {
      _error = null;
      _result = null;
      _originSuggestions = [];
      _destinationSuggestions = [];
    });

    final originCoords = _parseCoords(_originController.text);
    final destinationCoords = _parseCoords(_destController.text);

    final originLatitude = _originPlace?.latitude ?? originCoords?.lat;
    final originLongitude = _originPlace?.longitude ?? originCoords?.lon;

    final destinationLatitude =
        _destinationPlace?.latitude ?? destinationCoords?.lat;
    final destinationLongitude =
        _destinationPlace?.longitude ?? destinationCoords?.lon;

    if (originLatitude == null || originLongitude == null) {
      setState(() {
        _error = l10n.selectOriginOrUseGps;
      });
      return;
    }

    if (destinationLatitude == null || destinationLongitude == null) {
      setState(() {
        _error = l10n.selectDestinationFromSuggestions;
      });
      return;
    }

    setState(() => _calculating = true);

    try {
      final result = await RouteApiService.calculateRoute(
        originLatitude: originLatitude,
        originLongitude: originLongitude,
        destinationLatitude: destinationLatitude,
        destinationLongitude: destinationLongitude,
      );

      if (!mounted) return;

      
      final recommendedIndex = result.recommendedRouteIndex;
      final initialIndex = recommendedIndex != null &&
              recommendedIndex >= 0 &&
              recommendedIndex < result.routes.length
          ? recommendedIndex
          : (result.routes.isNotEmpty ? 0 : null);

      RouteApiService.selectedRouteIndex.value = initialIndex;

      setState(() {
        _result = result;
        _calculating = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _calculating = false;
      });
    }
  }

  Color _riskColor(String? level) {
    switch (level?.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildRouteCard(AppLocalizations l10n, RouteOption route, int index) {
    final riskLevel = route.overallRiskLevel;
    final riskColor = _riskColor(riskLevel);
    final durationMinutes = (route.durationS / 60).round();
    final eta = durationMinutes >= 60
        ? '${durationMinutes ~/ 60} hr ${durationMinutes % 60} min'
        : '$durationMinutes min';

    return ValueListenableBuilder<int?>(
      valueListenable: RouteApiService.selectedRouteIndex,
      builder: (context, selectedIndex, child) {
        final isSelected = selectedIndex == index;
        final colors = Theme.of(context).colorScheme;
        final cardColor = isSelected ? colors.primary : riskColor;

        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            RouteApiService.selectedRouteIndex.value = index;
            RouteApiService.requestedTabIndex.value = 2;
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.primary.withValues(alpha: 0.10)
                  : colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? colors.primary
                    : riskColor.withValues(alpha: 0.5),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.alt_route, color: cardColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      l10n.routeNumber(index + 1),
                      style: TextStyle(
                        color: cardColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'SELECTED',
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      )
                    else if (riskLevel != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: riskColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: riskColor.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          riskLevel.toUpperCase(),
                          style: TextStyle(
                            color: riskColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _infoRow(
                  Icons.straighten,
                  l10n.distance,
                  '${(route.distanceM / 1000).toStringAsFixed(2)} km',
                ),
                const SizedBox(height: 4),
                _infoRow(Icons.schedule, 'Estimated time', eta),
                const SizedBox(height: 4),
                _infoRow(
                  Icons.assessment,
                  l10n.assessment,
                  route.riskAssessment,
                ),
                if (route.overallRiskScore != null) ...[
                  const SizedBox(height: 4),
                  _infoRow(
                    Icons.speed,
                    route.riskAssessment == 'complete'
                        ? l10n.riskScore
                        : l10n.partialRiskScore,
                    route.overallRiskScore!.toStringAsFixed(2),
                  ),
                ],
                if (route.overallRiskCoveragePercent != null) ...[
                  const SizedBox(height: 4),
                  _infoRow(
                    Icons.data_usage,
                    l10n.scoreCoverage,
                    '${route.overallRiskCoveragePercent!.toStringAsFixed(1)}%',
                  ),
                ],
                if (route.overallRiskCoveredDistanceM != null) ...[
                  const SizedBox(height: 4),
                  _infoRow(
                    Icons.straighten,
                    l10n.scoredDistance,
                    '${(route.overallRiskCoveredDistanceM! / 1000).toStringAsFixed(2)} km',
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      isSelected ? 'Viewing on map' : 'Tap to view this route',
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.arrow_forward,
                      size: 14,
                      color: colors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon,
            color: Theme.of(context).colorScheme.onSurfaceVariant, size: 15),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(
    String hint, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildSuggestions(
    List<PlaceSuggestion> suggestions,
    bool searching,
    ValueChanged<PlaceSuggestion> onSelected,
    String searchingLabel,
  ) {
    if (searching) {
      return Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text(
              searchingLabel,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 5),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(10),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: suggestions.map((place) {
            return InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onSelected(place),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: Theme.of(context).colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        place.address,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: const PharosAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.primary,
                    colors.primary.withValues(alpha: 0.78),
                    colors.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.route_rounded,
                        color: Colors.white, size: 25),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Plan a safer journey',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Compare route risk before you hit the road.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Your journey',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton.icon(
                  onPressed: _locatingOrigin ? null : _useCurrentLocation,
                  icon: _locatingOrigin
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, size: 17),
                  label: const Text('Use GPS'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(Icons.trip_origin,
                              color: Colors.green, size: 19),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('STARTING POINT',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _originController,
                      style: TextStyle(color: colors.onSurface, fontSize: 14),
                      keyboardType: TextInputType.streetAddress,
                      onChanged: _searchOrigin,
                      decoration: _inputDecoration(
                        'Search area, street or landmark',
                        suffixIcon: _searchingOrigin
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 17,
                                  height: 17,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : const Icon(Icons.search_rounded),
                      ),
                    ),
                    _buildSuggestions(
                      _originSuggestions,
                      _searchingOrigin,
                      _selectOrigin,
                      'Searching addresses...',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          Expanded(
                            child: Divider(
                              color: colors.outlineVariant,
                              height: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Icon(Icons.more_vert,
                                color: colors.onSurfaceVariant, size: 18),
                          ),
                          Expanded(
                            child: Divider(
                              color: colors.outlineVariant,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: colors.error.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(Icons.location_on_rounded,
                              color: colors.error, size: 19),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('DESTINATION',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _destController,
                      style: TextStyle(color: colors.onSurface, fontSize: 14),
                      keyboardType: TextInputType.streetAddress,
                      onChanged: _searchDestination,
                      decoration: _inputDecoration(
                        'Where do you want to go?',
                        suffixIcon: _searchingDestination
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 17,
                                  height: 17,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : const Icon(Icons.search_rounded),
                      ),
                    ),
                    _buildSuggestions(
                      _destinationSuggestions,
                      _searchingDestination,
                      _selectDestination,
                      'Searching addresses...',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.info_outline,
                    size: 15, color: colors.onSurfaceVariant),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Address search powered by OpenStreetMap contributors.',
                    style:
                        TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: colors.onErrorContainer),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(color: colors.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _calculating ? null : _calculate,
                icon: _calculating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.shield_outlined),
                label: Text(
                  _calculating
                      ? 'Assessing your route...'
                      : 'Find safer routes',
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  textStyle: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 28),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Route assessment',
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_result!.routes.length} options',
                      style: TextStyle(
                        color: colors.onSecondaryContainer,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ..._result!.routes
                  .asMap()
                  .entries
                  .map((e) => _buildRouteCard(l10n, e.value, e.key)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.map_outlined, color: colors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Open the Live Map tab to view your route overlay.',
                        style: TextStyle(
                            color: colors.onSurfaceVariant, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}



