import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../services/geocoding_service.dart';

class ReportLocationDetails extends StatefulWidget {
  const ReportLocationDetails({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  State<ReportLocationDetails> createState() => _ReportLocationDetailsState();
}

class _ReportLocationDetailsState extends State<ReportLocationDetails> {
  static Position? _cachedPosition;
  static DateTime? _positionCachedAt;
  static Future<Position?>? _positionRequest;
  static final Map<String, Future<String?>> _addressCache = {};

  String? _address;
  double? _distanceKm;
  bool _loading = true;

  static Future<Position?> _fetchPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      _cachedPosition = position;
      _positionCachedAt = DateTime.now();
      return position;
    } catch (_) {
      return null;
    }
  }

  static Future<Position?> _getPosition() {
    final cachedAt = _positionCachedAt;
    if (_cachedPosition != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt).inSeconds < 90) {
      return Future.value(_cachedPosition);
    }

    return _positionRequest ??= _fetchPosition().whenComplete(() {
      _positionRequest = null;
    });
  }

  Future<String?> _getAddress() {
    final key =
        '${widget.latitude.toStringAsFixed(4)},${widget.longitude.toStringAsFixed(4)}';

    return _addressCache.putIfAbsent(key, () async {
      try {
        final result = await GeocodingService.reverse(
          latitude: widget.latitude,
          longitude: widget.longitude,
        );
        return result?.address;
      } catch (_) {
        return null;
      }
    });
  }

  Future<void> _loadLocationDetails() async {
    final results = await Future.wait([
      _getAddress(),
      _getPosition(),
    ]);

    if (!mounted) return;

    final address = results[0] as String?;
    final position = results[1] as Position?;

    setState(() {
      _address = address;
      _distanceKm = position == null
          ? null
          : Geolocator.distanceBetween(
                position.latitude,
                position.longitude,
                widget.latitude,
                widget.longitude,
              ) /
              1000;
      _loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadLocationDetails();
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      children: [
        Icon(Icons.location_on_outlined, size: 16, color: muted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            _loading ? 'Resolving address…' : (_address ?? 'Address unavailable'),
            style: TextStyle(color: muted, fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (_distanceKm != null) ...[
          const SizedBox(width: 8),
          Text(
            '${_distanceKm!.toStringAsFixed(1)} km away',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
