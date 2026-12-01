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
    final color = _riskColor(riskLevel);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF162032),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.alt_route, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                l10n.routeNumber(index + 1),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              if (riskLevel != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.5)),
                  ),
                  child: Text(
                    riskLevel.toUpperCase(),
                    style: TextStyle(
                      color: color,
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
          _infoRow(Icons.assessment, l10n.assessment, route.riskAssessment),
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
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 15),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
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
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 12),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFF162032),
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
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 5),
      child: Material(
        color: const Color(0xFF162032),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.white12),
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
                    const Icon(
                      Icons.location_on_outlined,
                      color: Colors.cyanAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        place.address,
                        style: const TextStyle(
                          color: Colors.white,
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
    return Scaffold(
      appBar: const PharosAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.routePlanner,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.routePlannerDescription,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 20),

            // Origin
            Row(
              children: [
                const Icon(Icons.trip_origin, color: Colors.green, size: 18),
                const SizedBox(width: 8),
                Text(
                  l10n.origin,
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _locatingOrigin ? null : _useCurrentLocation,
                  icon: _locatingOrigin
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location, size: 14),
                  label:
                      Text(l10n.useGps, style: const TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.cyanAccent,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _originController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              keyboardType: TextInputType.streetAddress,
              onChanged: _searchOrigin,
              decoration: _inputDecoration(
                l10n.searchOriginAddress,
                suffixIcon: _searchingOrigin
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : const Icon(Icons.search, color: Colors.white54),
              ),
            ),
            _buildSuggestions(
              _originSuggestions,
              _searchingOrigin,
              _selectOrigin,
              l10n.searchingAddresses,
            ),

            const SizedBox(height: 14),

            // Destination
            Row(
              children: [
                const Icon(Icons.location_on,
                    color: Colors.redAccent, size: 18),
                const SizedBox(width: 8),
                Text(
                  l10n.destination,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _destController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              keyboardType: TextInputType.streetAddress,
              onChanged: _searchDestination,
              decoration: _inputDecoration(
                l10n.searchDestinationAddress,
                suffixIcon: _searchingDestination
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : const Icon(Icons.search, color: Colors.white54),
              ),
            ),
            _buildSuggestions(
              _destinationSuggestions,
              _searchingDestination,
              _selectDestination,
              l10n.searchingAddresses,
            ),

            const SizedBox(height: 8),
            Text(
              l10n.addressSearchAttribution,
              style: TextStyle(color: Colors.grey, fontSize: 10),
            ),

            const SizedBox(height: 20),

            if (_error != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade900.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _calculating ? null : _calculate,
                icon: _calculating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.directions),
                label: Text(
                  _calculating ? l10n.calculating : l10n.calculateRoute,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0055FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),

            if (_result != null) ...[
              const SizedBox(height: 24),
              Text(
                l10n.results,
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              ..._result!.routes
                  .asMap()
                  .entries
                  .map((e) => _buildRouteCard(l10n, e.value, e.key)),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  l10n.openMapToSeeRoute,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
