import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';

import '../models/safe_place.dart';
import '../services/route_api_service.dart';
import '../models/directions_response.dart';
import '../services/safe_places_api_service.dart';
import 'main_navigation.dart';

class SafePlacesScreen extends StatefulWidget {
  const SafePlacesScreen({super.key});

  @override
  State<SafePlacesScreen> createState() => _SafePlacesScreenState();
}

class _SafePlacesScreenState extends State<SafePlacesScreen> {
  Position? _position;
  List<SafePlace> _places = [];
  bool _loading = false;
  String? _error;
  String? _selectedCategory;
  double _radiusM = 5000;
  SafePlace? _selectedPlace;
  DirectionsRouteOption? _selectedRoute;
  bool _routing = false;

  static const _categories = <_CategoryOption>[
    _CategoryOption(
      key: 'hospital',
      title: 'Hospitals',
      subtitle: 'Medical assistance',
      icon: Icons.local_hospital_rounded,
      color: Color(0xFFE46F78),
    ),
    _CategoryOption(
      key: 'police',
      title: 'Police',
      subtitle: 'Emergency support',
      icon: Icons.local_police_rounded,
      color: Color(0xFF5488E8),
    ),
    _CategoryOption(
      key: 'fire_station',
      title: 'Fire stations',
      subtitle: 'Fire and rescue',
      icon: Icons.fire_truck_rounded,
      color: Color(0xFFE69A48),
    ),
    _CategoryOption(
      key: 'clinic',
      title: 'Clinics',
      subtitle: 'Nearby healthcare',
      icon: Icons.medical_services_rounded,
      color: Color(0xFF20A98D),
    ),
    _CategoryOption(
      key: 'pharmacy',
      title: 'Pharmacies',
      subtitle: 'Medicines nearby',
      icon: Icons.local_pharmacy_rounded,
      color: Color(0xFF9873C8),
    ),
    _CategoryOption(
      key: 'ambulance',
      title: 'Ambulance',
      subtitle: 'Emergency transport',
      icon: Icons.emergency_rounded,
      color: Color(0xFFD66B45),
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadNearbyPlaces();
    });
  }

  Future<void> _loadNearbyPlaces({bool refreshLocation = true}) async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (refreshLocation || _position == null) {
        final serviceEnabled = await Geolocator.isLocationServiceEnabled();

        if (!serviceEnabled) {
          throw Exception(
            'Location services are disabled. Please enable GPS.',
          );
        }

        var permission = await Geolocator.checkPermission();

        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.denied) {
          throw Exception(
            'Location permission was denied. Allow location access to find nearby places.',
          );
        }

        if (permission == LocationPermission.deniedForever) {
          throw Exception(
            'Location permission is permanently denied. Enable it in your phone settings.',
          );
        }

        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          ),
        );

        if (!mounted) return;
        _position = position;
      }

      final position = _position!;

      final places = await SafePlacesApiService.getNearbyPlaces(
        latitude: position.latitude,
        longitude: position.longitude,
        radiusM: _radiusM.round(),
        categories: _selectedCategory == null ? null : [_selectedCategory!],
      );

      if (!mounted) return;

      setState(() {
        _places = places;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _selectCategory(String? category) {
    setState(() {
      _selectedPlace = null;
      _selectedRoute = null;
      _selectedCategory = _selectedCategory == category ? null : category;
    });

    if (_position != null) {
      _loadNearbyPlaces(refreshLocation: false);
    } else {
      _loadNearbyPlaces();
    }
  }

  Future<void> _getDirections() async {
    final destination = _selectedPlace;
    final origin = _position;

    if (destination == null || origin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your location is not available.')),
      );
      return;
    }

    setState(() {
      _routing = true;
      _selectedRoute = null;
    });

    try {
      final result = await RouteApiService.calculateDirections(
        originLatitude: origin.latitude,
        originLongitude: origin.longitude,
        destinationLatitude: destination.latitude,
        destinationLongitude: destination.longitude,
      );

      if (!mounted) return;

      if (result.routes.isEmpty) {
        throw Exception('No drivable route was found for this place.');
      }

      setState(() {
        _selectedRoute = result.routes.first;
        _routing = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _routing = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  void _selectPlace(SafePlace place) {
    setState(() {
      _selectedPlace = place;
      _selectedRoute = null;
    });
  }

  void _changeRadius(double value) {
    setState(() => _radiusM = value);
  }

  void _applyRadius() {
    if (_position != null) {
      _loadNearbyPlaces(refreshLocation: false);
    }
  }

  IconData _iconForCategory(String category) {
    return _categories
        .firstWhere(
          (item) => item.key == category,
          orElse: () => _categories.first,
        )
        .icon;
  }

  Color _colorForCategory(String category) {
    return _categories
        .firstWhere(
          (item) => item.key == category,
          orElse: () => _categories.first,
        )
        .color;
  }

  String _labelForCategory(String category) {
    return _categories
        .firstWhere(
          (item) => item.key == category,
          orElse: () => _categories.first,
        )
        .title;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: const PharosAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, colors.tertiary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Help is closer\nthan you think.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Discover essential services and safer support points around your journey.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(
                      Icons.location_searching_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _position == null
                          ? 'Find assistance around you'
                          : 'Your nearby assistance',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'ESSENTIAL SERVICES',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 13),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.65,
            children: [
              for (final category in _categories)
                _ServiceTile(
                  icon: category.icon,
                  title: category.title,
                  subtitle: category.subtitle,
                  color: category.color,
                  selected: _selectedCategory == category.key,
                  onTap: () => _selectCategory(category.key),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.fromLTRB(17, 15, 17, 12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Search radius',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${(_radiusM / 1000).toStringAsFixed(0)} km',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _radiusM,
                  min: 1000,
                  max: 20000,
                  divisions: 19,
                  label: '${(_radiusM / 1000).round()} km',
                  onChanged: _changeRadius,
                  onChangeEnd: (_) => _applyRadius(),
                ),
                Text(
                  'Choose how far away Pharos should search for essential services.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // SAFE PLACES MAP
          Container(
            height: 320,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: _position == null
                ? Center(
                    child: Text(
                      'Map will appear after locating you.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(
                        _position!.latitude,
                        _position!.longitude,
                      ),
                      initialZoom: 14,
                      minZoom: 3,
                      maxZoom: 19,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.road_safe',
                      ),
                      if (_selectedRoute != null &&
                          _selectedRoute!.geometry.coordinates.length >= 2)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: _selectedRoute!.geometry.coordinates
                                  .where((point) => point.length >= 2)
                                  .map((point) => LatLng(point[1], point[0]))
                                  .toList(),
                              strokeWidth: 5,
                              color: Colors.cyanAccent,
                            ),
                          ],
                        ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(
                              _position!.latitude,
                              _position!.longitude,
                            ),
                            width: 45,
                            height: 45,
                            child: const Icon(
                              Icons.my_location_rounded,
                              color: Colors.blue,
                              size: 35,
                            ),
                          ),
                          ..._places.map(
                            (place) => Marker(
                              point: LatLng(
                                place.latitude,
                                place.longitude,
                              ),
                              width: 48,
                              height: 52,
                              alignment: Alignment.bottomCenter,
                              child: GestureDetector(
                                onTap: () => _selectPlace(place),
                                child: Icon(
                                  _iconForCategory(place.category),
                                  color: _colorForCategory(place.category),
                                  size: 39,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      RichAttributionWidget(
                        attributions: [
                          TextSourceAttribution(
                            '? OpenStreetMap contributors',
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          if (_selectedPlace != null)
            Card(
              elevation: 0,
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colors.outlineVariant),
              ),
              child: ListTile(
                leading: Icon(
                  _iconForCategory(_selectedPlace!.category),
                  color: _colorForCategory(_selectedPlace!.category),
                ),
                title: Text(
                  _selectedPlace!.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${_labelForCategory(_selectedPlace!.category)} ? '
                  '${_selectedPlace!.formattedDistance}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    setState(() => _selectedPlace = null);
                  },
                ),
              ),
            ),
          if (_selectedPlace != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _routing ? null : _getDirections,
                icon: _routing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.directions_rounded),
                label: Text(
                  _routing ? 'Finding route...' : 'Get Directions',
                ),
              ),
            ),
            if (_selectedRoute != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.route_rounded),
                  title: const Text('Route found'),
                  subtitle: Text(
                    '${(_selectedRoute!.distanceM / 1000).toStringAsFixed(1)} km'
                    '  ?  ${(_selectedRoute!.durationS / 60).round()} min'
                    ' estimated travel time',
                  ),
                ),
              ),
          ],
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NEARBY RESULTS',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              TextButton.icon(
                onPressed: _loading ? null : () => _loadNearbyPlaces(),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Refresh'),
              ),
            ],
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 35),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            _StatusCard(
              icon: Icons.location_off_rounded,
              title: 'Unable to load nearby places',
              message: _error!,
              actionLabel: 'Try again',
              onAction: () => _loadNearbyPlaces(),
            )
          else if (_places.isEmpty)
            _StatusCard(
              icon: Icons.travel_explore_rounded,
              title: 'No places found nearby',
              message:
                  'Try increasing the search radius or selecting another service category.',
              actionLabel: 'Search again',
              onAction: () => _loadNearbyPlaces(),
            )
          else ...[
            Text(
              '${_places.length} places found within ${(_radiusM / 1000).toStringAsFixed(0)} km',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            for (final place in _places)
              Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 7,
                  ),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _colorForCategory(place.category)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      _iconForCategory(place.category),
                      color: _colorForCategory(place.category),
                    ),
                  ),
                  title: Text(
                    place.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_labelForCategory(place.category)),
                        if (place.address != null && place.address!.isNotEmpty)
                          Text(
                            place.address!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        const SizedBox(height: 4),
                        Text(
                          place.formattedDistance,
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  isThreeLine: true,
                ),
              ),
          ],
          const SizedBox(height: 14),
          Text(
            'Always verify service availability and contact emergency services directly when immediate assistance is required.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryOption {
  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _CategoryOption({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? colors.primary.withValues(alpha: 0.10)
                : colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: colors.primary),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
