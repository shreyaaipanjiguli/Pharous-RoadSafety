import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http_parser/http_parser.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config/api_config.dart';
import '../services/auth_service.dart';
import '../services/geocoding_service.dart';
import '../l10n/generated/app_localizations.dart';
import 'main_navigation.dart';

class ReportHazardScreen extends StatefulWidget {
  const ReportHazardScreen({super.key});

  @override
  State<ReportHazardScreen> createState() => _ReportHazardScreenState();
}

class _ReportHazardScreenState extends State<ReportHazardScreen> {
  List<Map<String, String>> _hazardSuggestions(AppLocalizations l10n) => [
    {'value': 'landslide', 'label': l10n.landslideHazard},
    {'value': 'falling_rock', 'label': l10n.fallingRockHazard},
    {'value': 'blockage', 'label': l10n.roadBlockageHazard},
    {'value': 'flooding', 'label': l10n.floodingHazard},
    {'value': 'fallen_tree', 'label': l10n.fallenTreeHazard},
    {'value': 'road_cracks', 'label': l10n.roadCracksHazard},
    {'value': 'waterlogging', 'label': l10n.waterloggingHazard},
    {'value': 'damaged_road', 'label': l10n.damagedRoadHazard},
    {'value': 'other', 'label': l10n.otherHazard},
  ];

  final _descController = TextEditingController();
  final _addressController = TextEditingController();
  final _hazardTypeController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  XFile? _selectedPhoto;
  Uint8List? _selectedPhotoBytes;
  int? _pendingPhotoReportId;
  Timer? _addressSearchTimer;
  int _addressSearchRequestId = 0;
  List<PlaceSuggestion> _manualSuggestions = [];
  PlaceSuggestion? _manualPlace;
  bool _searchingAddress = false;
  String? _addressSearchError;

  bool _useManualLocation = false;

  int _severity = 2;
  bool _locating = false;
  bool _submitting = false;
  Position? _currentPosition;
  String? _currentAddress;
  bool _resolvingAddress = false;
  String? _locationError;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  @override
  void dispose() {
    _addressSearchTimer?.cancel();
    _descController.dispose();
    _addressController.dispose();
    _hazardTypeController.dispose();
    super.dispose();
  }

  Future<void> _fetchLocation() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _locating = true;
      _locationError = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception(l10n.locationServiceDisabled);
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        throw Exception(l10n.locationPermissionDenied);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;
      setState(() {
        _currentPosition = position;
        _locating = false;
        _resolvingAddress = true;
        _currentAddress = null;
      });

      try {
        final result = await GeocodingService.reverse(
          latitude: position.latitude,
          longitude: position.longitude,
        );

        if (!mounted) return;
        setState(() {
          _currentAddress = result?.address;
          _resolvingAddress = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _currentAddress = null;
          _resolvingAddress = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _locationError = e.toString().replaceFirst('Exception: ', '');
        _locating = false;
      });
    }
  }


  void _searchManualAddress(String query) {
    final l10n = AppLocalizations.of(context);
    _addressSearchTimer?.cancel();
    final requestId = ++_addressSearchRequestId;

    setState(() {
      _manualPlace = null;
      _manualSuggestions = [];
      _addressSearchError = null;
      _searchingAddress = false;
    });

    if (query.trim().length < 3) return;

    _addressSearchTimer = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted || requestId != _addressSearchRequestId) return;
      setState(() => _searchingAddress = true);

      try {
        final results = await GeocodingService.search(
          query,
          nearLatitude: _currentPosition?.latitude,
          nearLongitude: _currentPosition?.longitude,
        );

        if (!mounted || requestId != _addressSearchRequestId) return;
        setState(() {
          _manualSuggestions = results;
          _searchingAddress = false;
          if (results.isEmpty) {
            _addressSearchError = l10n.noMatchingAddresses;
          }
        });
      } catch (_) {
        if (!mounted || requestId != _addressSearchRequestId) return;
        setState(() {
          _searchingAddress = false;
          _addressSearchError = l10n.addressSearchFailed;
        });
      }
    });
  }

  void _selectManualPlace(PlaceSuggestion place) {
    _addressSearchTimer?.cancel();
    _addressSearchRequestId++;
    setState(() {
      _manualPlace = place;
      _addressController.text = place.address;
      _manualSuggestions = [];
      _addressSearchError = null;
      _searchingAddress = false;
      _submitError = null;
    });
    FocusScope.of(context).unfocus();
  }


  String _normalizedHazardType(AppLocalizations l10n) {
    final entered = _hazardTypeController.text.trim();
    for (final item in _hazardSuggestions(l10n)) {
      if (entered.toLowerCase() == item['label']!.toLowerCase() ||
          entered.toLowerCase() == item['value']!.toLowerCase()) {
        return item['value']!;
      }
    }
    return entered;
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final l10n = AppLocalizations.of(context);
    try {
      final photo = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (photo == null) return;

      final jpegBytes = await FlutterImageCompress.compressWithFile(
        photo.path,
        minWidth: 1920,
        minHeight: 1920,
        quality: 80,
        format: CompressFormat.jpeg,
      );

      if (!mounted) return;

      if (jpegBytes == null || jpegBytes.isEmpty) {
        setState(() {
          _submitError = l10n.photoConversionFailed;
        });
        return;
      }

      if (jpegBytes.length > 5 * 1024 * 1024) {
        setState(() {
          _submitError = l10n.photoTooLarge;
        });
        return;
      }

      setState(() {
        _selectedPhoto = photo;
        _selectedPhotoBytes = jpegBytes;
        _submitError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = '${l10n.photoPrepareFailed}: $e';
      });
    }
  }
  Future<String?> _uploadReportPhoto(int reportId) async {
    final l10n = AppLocalizations.of(context);
    final photo = _selectedPhoto;
    if (photo == null) {
      return l10n.choosePhotoRetry;
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/reports/$reportId/photo'),
      );

      final token = AuthService.accessToken;
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      final jpegBytes = _selectedPhotoBytes;
      if (jpegBytes == null || jpegBytes.isEmpty) {
        return l10n.photoConversionMissing;
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'photo',
          jpegBytes,
          filename: 'hazard_report.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final streamed = await request.send().timeout(
        const Duration(seconds: 45),
      );
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) return null;

      if (response.statusCode == 401) {
        await AuthService.handleUnauthorized();
        return l10n.photoSessionExpired;
      }

      String detail = 'HTTP ${response.statusCode}';
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['detail'] is String) {
          detail = body['detail'] as String;
        }
      } catch (_) {}

      return '${l10n.photoUploadFailed}: $detail';
    } catch (e) {
      return '${l10n.photoUploadConnectionFailed} ($e)';
    }
  }

  void _finishSuccessfulSubmission() {
    final l10n = AppLocalizations.of(context);
    _descController.clear();
    _hazardTypeController.clear();

    setState(() {
      _selectedPhoto = null;
      _selectedPhotoBytes = null;
      _pendingPhotoReportId = null;
      _severity = 2;
      _submitting = false;
      _submitError = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.hazardReportedSuccessfully),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!AuthService.isLoggedIn) {
      setState(() => _submitError = l10n.loginToSubmitHazard);
      return;
    }

    if (_submitting) return;

    final hazardType = _normalizedHazardType(l10n);
    if (hazardType.isEmpty) {
      setState(() => _submitError = l10n.enterHazardType);
      return;
    }
    if (hazardType.length > 50) {
      setState(() => _submitError = l10n.hazardTypeTooLong);
      return;
    }

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    // A report may already exist if its previous photo upload failed.
    // Retry only the photo upload; never create a duplicate report.
    if (_pendingPhotoReportId != null) {
      if (_selectedPhoto == null) {
        setState(() {
          _submitError =
              '${l10n.reportSavedSelectPhoto}';
          _submitting = false;
        });
        return;
      }

      final error = await _uploadReportPhoto(_pendingPhotoReportId!);
      if (!mounted) return;

      if (error != null) {
        setState(() {
          _submitError = error;
          _submitting = false;
        });
      } else {
        _finishSuccessfulSubmission();
      }
      return;
    }

    double latitude;
    double longitude;

    if (_useManualLocation) {
      final place = _manualPlace;
      if (place == null) {
        setState(() {
          _submitError = l10n.selectAddressSuggestion;
          _submitting = false;
        });
        return;
      }
      latitude = place.latitude;
      longitude = place.longitude;
    } else {
      final pos = _currentPosition;
      if (pos == null) {
        setState(() {
          _submitError = l10n.gpsUnavailableManual;
          _submitting = false;
        });
        return;
      }
      latitude = pos.latitude;
      longitude = pos.longitude;
    }

    final description = _descController.text.trim();

    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/reports'),
            headers: AuthService.authenticatedHeaders,
            body: jsonEncode({
              'type': hazardType,
              'severity': _severity,
              'description': description.isEmpty ? null : description,
              'latitude': latitude,
              'longitude': longitude,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;

      if (response.statusCode == 201) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final reportId = body['id'] as int;

        if (_selectedPhoto != null) {
          // Save the ID before uploading so retry never creates a duplicate.
          _pendingPhotoReportId = reportId;

          final error = await _uploadReportPhoto(reportId);
          if (!mounted) return;

          if (error != null) {
            setState(() {
              _submitError =
                  '${l10n.reportSavedPhotoFailed} #$reportId $error';
              _submitting = false;
            });
            return;
          }
        }

        _finishSuccessfulSubmission();
      } else if (response.statusCode == 401) {
        await AuthService.handleUnauthorized();
        if (!mounted) return;
        setState(() {
          _submitError = l10n.sessionExpiredLoginAgain;
          _submitting = false;
        });
      } else if (response.statusCode == 429) {
        setState(() {
          _submitError = l10n.reportLimitReached;
          _submitting = false;
        });
      } else {
        String detail = l10n.failedSubmitReport(response.statusCode);
        try {
          final body = jsonDecode(response.body) as Map<String, dynamic>;
          detail = (body['detail'] as String?) ?? detail;
        } catch (_) {}

        setState(() {
          _submitError = detail;
          _submitting = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = '${l10n.networkErrorTryAgain} ($e)';
        _submitting = false;
      });
    }
  }

  Widget _buildSeverityChip(int value, String label, Color color) {
    final selected = _severity == value;
    return GestureDetector(
      onTap: () => setState(() => _severity = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.25) : const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : Colors.white24,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : Colors.white54,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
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
              l10n.reportRoadHazard,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.reportHazardDescription,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 20),

            // GPS status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF162032),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _currentPosition != null
                      ? Colors.green.withOpacity(0.5)
                      : Colors.orange.withOpacity(0.5),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _currentPosition != null
                        ? Icons.location_on
                        : (_locating
                            ? Icons.gps_not_fixed
                            : Icons.location_off),
                    color: _currentPosition != null
                        ? Colors.greenAccent
                        : Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _locating
                        ? Text(
                            l10n.obtainingGpsLocation,
                            style:
                                TextStyle(color: Colors.orange, fontSize: 12),
                          )
                        : _currentPosition != null
                            ? Text(
                                _currentAddress ??
                                    (_resolvingAddress
                                        ? l10n.gpsAcquiredFindingAddress
                                        : l10n.addressUnavailableGpsRetained),
                                style: const TextStyle(
                                    color: Colors.greenAccent, fontSize: 12),
                              )
                            : Text(
                                _locationError ?? l10n.locationUnavailable,
                                style: const TextStyle(
                                    color: Colors.orange, fontSize: 12),
                              ),
                  ),
                  if (!_locating)
                    IconButton(
                      icon: const Icon(Icons.refresh,
                          color: Colors.grey, size: 18),
                      onPressed: _fetchLocation,
                      tooltip: l10n.refreshLocation,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Location selection
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _useManualLocation = false;
                        _submitError = null;
                      });
                    },
                    icon: const Icon(Icons.gps_fixed, size: 18),
                    label: Text(l10n.useGps),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !_useManualLocation
                          ? Colors.teal
                          : const Color(0xFF162032),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _useManualLocation = true;
                        _submitError = null;
                        if (_currentPosition != null &&
                            _currentAddress != null &&
                            _addressController.text.isEmpty) {
                          _addressController.text = _currentAddress!;
                          _manualPlace = PlaceSuggestion(
                            address: _currentAddress!,
                            latitude: _currentPosition!.latitude,
                            longitude: _currentPosition!.longitude,
                          );
                        }
                      });
                    },
                    icon: const Icon(Icons.edit_location_alt, size: 18),
                    label: Text(l10n.searchAddress),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _useManualLocation
                          ? Colors.teal
                          : const Color(0xFF162032),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),


            if (_useManualLocation) ...[
              const SizedBox(height: 14),
              Text(
                l10n.searchHazardAddress,
                style: TextStyle(color: Colors.white70, fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _addressController,
                onChanged: _searchManualAddress,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: l10n.enterRoadAreaLocation,
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.location_on,
                      color: Colors.tealAccent),
                  suffixIcon: _searchingAddress
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(width: 18, height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2)),
                        )
                      : IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _addressSearchTimer?.cancel();
                            _addressSearchRequestId++;
                            _addressController.clear();
                            setState(() {
                              _manualPlace = null;
                              _manualSuggestions = [];
                              _addressSearchError = null;
                              _searchingAddress = false;
                            });
                          },
                        ),
                  filled: true,
                  fillColor: const Color(0xFF162032),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (_manualPlace != null) ...[
                const SizedBox(height: 8),
                Row(children: [
                  Icon(Icons.check_circle, color: Colors.greenAccent, size: 17),
                  SizedBox(width: 6),
                  Text(l10n.addressSelected,
                      style: TextStyle(color: Colors.greenAccent, fontSize: 12)),
                ]),
              ],
              if (_addressSearchError != null) ...[
                const SizedBox(height: 8),
                Text(_addressSearchError!,
                    style: const TextStyle(
                        color: Colors.orangeAccent, fontSize: 12)),
              ],
              if (_manualSuggestions.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF162032),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _manualSuggestions.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: Colors.white12),
                    itemBuilder: (context, index) {
                      final place = _manualSuggestions[index];
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.place_outlined,
                            color: Colors.tealAccent),
                        title: Text(place.address,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 13)),
                        onTap: () => _selectManualPlace(place),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Text(
                l10n.typeAtLeast3Characters,
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],

            const SizedBox(height: 20),

            // Hazard type
            Text(
              l10n.hazardType,
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _hazardTypeController,
              maxLength: 50,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: l10n.enterHazardHint,
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF162032),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                counterStyle: const TextStyle(color: Colors.grey),
              ),
              onChanged: (_) {
                if (_submitError != null) {
                  setState(() => _submitError = null);
                }
              },
            ),
            const SizedBox(height: 6),
            Text(
              l10n.hazardSuggestionsHint,
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _hazardSuggestions(l10n).map((item) {
                return ActionChip(
                  label: Text(item['label']!),
                  backgroundColor: const Color(0xFF162032),
                  labelStyle: const TextStyle(color: Colors.tealAccent),
                  side: const BorderSide(color: Colors.white12),
                  onPressed: () {
                    setState(() {
                      _hazardTypeController.text = item['label']!;
                      _hazardTypeController.selection =
                          TextSelection.collapsed(
                        offset: _hazardTypeController.text.length,
                      );
                      _submitError = null;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Severity
            Text(
              l10n.severity,
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSeverityChip(1, l10n.lowSeverity, Colors.green),
                _buildSeverityChip(2, l10n.mediumSeverity, Colors.orange),
                _buildSeverityChip(3, l10n.highSeverity, Colors.red),
              ],
            ),

            const SizedBox(height: 20),

            // Description
            Text(
              l10n.descriptionOptional,
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              maxLines: 3,
              maxLength: 500,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText:
                    l10n.describeHazardHint,
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF162032),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                counterStyle: const TextStyle(color: Colors.grey),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              l10n.photoOptional,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _submitting
                      ? null
                      : () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: Text(l10n.takePhoto),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.tealAccent,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _submitting
                      ? null
                      : () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: Text(l10n.gallery),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.tealAccent,
                  ),
                ),
              ],
            ),
            if (_selectedPhoto != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(_selectedPhoto!.path),
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => SizedBox(
                    height: 80,
                    child: Center(
                      child: Text(
                        l10n.couldNotPreviewPhoto,
                        style: TextStyle(color: Colors.orangeAccent),
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _submitting
                      ? null
                      : () => setState(() {
                          _selectedPhoto = null;
                          _selectedPhotoBytes = null;
                        }),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.removePhoto),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                  ),
                ),
              ),
            ],

            if (_submitError != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade900.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _submitError!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ),
            ],

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (_submitting || _locating) ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.warning_amber_rounded),
                label: Text(
                    _submitting ? l10n.submitting : l10n.submitHazardReport),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),

            if (!AuthService.isLoggedIn) ...[
              const SizedBox(height: 10),
              Center(
                child: Text(
                  l10n.mustBeLoggedInToSubmit,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
