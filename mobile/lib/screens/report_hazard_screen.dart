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
import 'main_navigation.dart';

class ReportHazardScreen extends StatefulWidget {
  const ReportHazardScreen({super.key});

  @override
  State<ReportHazardScreen> createState() => _ReportHazardScreenState();
}

class _ReportHazardScreenState extends State<ReportHazardScreen> {
  static const List<Map<String, String>> _hazardSuggestions = [
    {'value': 'landslide', 'label': 'Landslide'},
    {'value': 'falling_rock', 'label': 'Falling Rock'},
    {'value': 'blockage', 'label': 'Road Blockage'},
    {'value': 'flooding', 'label': 'Flooding'},
    {'value': 'fallen_tree', 'label': 'Fallen Tree'},
    {'value': 'road_cracks', 'label': 'Road Cracks'},
    {'value': 'waterlogging', 'label': 'Waterlogging'},
    {'value': 'damaged_road', 'label': 'Damaged Road'},
    {'value': 'other', 'label': 'Other'},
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
    setState(() {
      _locating = true;
      _locationError = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location service is disabled.');
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        throw Exception('Location permission denied.');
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
            _addressSearchError = 'No matching addresses found.';
          }
        });
      } catch (_) {
        if (!mounted || requestId != _addressSearchRequestId) return;
        setState(() {
          _searchingAddress = false;
          _addressSearchError = 'Address search failed. Please try again.';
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


  String get _normalizedHazardType {
    final entered = _hazardTypeController.text.trim();
    for (final item in _hazardSuggestions) {
      if (entered.toLowerCase() == item['label']!.toLowerCase() ||
          entered.toLowerCase() == item['value']!.toLowerCase()) {
        return item['value']!;
      }
    }
    return entered;
  }

  Future<void> _pickPhoto(ImageSource source) async {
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
          _submitError = 'Could not convert the selected photo to JPEG.';
        });
        return;
      }

      if (jpegBytes.length > 5 * 1024 * 1024) {
        setState(() {
          _submitError = 'Photo is larger than 5 MB after conversion. Choose a smaller image.';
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
        _submitError = 'Could not prepare photo: $e';
      });
    }
  }
  Future<String?> _uploadReportPhoto(int reportId) async {
    final photo = _selectedPhoto;
    if (photo == null) {
      return 'Choose a photo to retry the upload.';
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
        return 'Photo conversion is missing. Please select the photo again.';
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
        return 'Session expired. Log in again, then retry the photo upload.';
      }

      String detail = 'HTTP ${response.statusCode}';
      try {
        final body = jsonDecode(response.body);
        if (body is Map && body['detail'] is String) {
          detail = body['detail'] as String;
        }
      } catch (_) {}

      return 'Photo upload failed: $detail';
    } catch (e) {
      return 'Photo upload failed. Check your connection and retry. ($e)';
    }
  }

  void _finishSuccessfulSubmission() {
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
      const SnackBar(
        content: Text('Hazard report submitted successfully.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _submit() async {
    if (!AuthService.isLoggedIn) {
      setState(() => _submitError = 'Please log in to submit a hazard report.');
      return;
    }

    if (_submitting) return;

    final hazardType = _normalizedHazardType;
    if (hazardType.isEmpty) {
      setState(() => _submitError = 'Please enter a hazard type.');
      return;
    }
    if (hazardType.length > 50) {
      setState(() => _submitError = 'Hazard type must be 50 characters or fewer.');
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
              'The report is already saved. Select a photo to retry its upload.';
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
          _submitError =
              'Please search and select an address from the suggestions.';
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
          _submitError =
              'GPS location is unavailable. Use manual location instead.';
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
                  'Report #$reportId was saved, but its photo was not uploaded. '
                  '$error Tap Submit to retry without creating another report.';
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
          _submitError = 'Session expired. Please log in again.';
          _submitting = false;
        });
      } else if (response.statusCode == 429) {
        setState(() {
          _submitError = 'Report limit reached. Try again later.';
          _submitting = false;
        });
      } else {
        String detail = 'Failed to submit report (HTTP ${response.statusCode}).';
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
        _submitError = e.toString().replaceFirst('Exception: ', '');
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
    return Scaffold(
      appBar: const PharosAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Report Road Hazard',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Report a hazard using GPS or manually entered coordinates.',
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
                        ? const Text(
                            'Obtaining GPS location...',
                            style:
                                TextStyle(color: Colors.orange, fontSize: 12),
                          )
                        : _currentPosition != null
                            ? Text(
                                _currentAddress ??
                                    (_resolvingAddress
                                        ? 'GPS acquired - finding address...'
                                        : 'Address unavailable - GPS coordinates retained'),
                                style: const TextStyle(
                                    color: Colors.greenAccent, fontSize: 12),
                              )
                            : Text(
                                _locationError ?? 'Location unavailable.',
                                style: const TextStyle(
                                    color: Colors.orange, fontSize: 12),
                              ),
                  ),
                  if (!_locating)
                    IconButton(
                      icon: const Icon(Icons.refresh,
                          color: Colors.grey, size: 18),
                      onPressed: _fetchLocation,
                      tooltip: 'Refresh location',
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
                    label: const Text('Use GPS'),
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
                    label: const Text('Search address'),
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
              const Text(
                'Search hazard address',
                style: TextStyle(color: Colors.white70, fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _addressController,
                onChanged: _searchManualAddress,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Enter road, area or location...',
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
                const Row(children: [
                  Icon(Icons.check_circle, color: Colors.greenAccent, size: 17),
                  SizedBox(width: 6),
                  Text('Address selected',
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
              const Text(
                'Type at least 3 characters and select a suggested address.',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],

            const SizedBox(height: 20),

            // Hazard type
            const Text(
              'Hazard Type',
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
                hintText: 'Enter hazard (e.g. pothole, flooding...)',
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
            const Text(
              'Suggestions ? or enter your own hazard type:',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _hazardSuggestions.map((item) {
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
            const Text(
              'Severity',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSeverityChip(1, 'Low', Colors.green),
                _buildSeverityChip(2, 'Medium', Colors.orange),
                _buildSeverityChip(3, 'High', Colors.red),
              ],
            ),

            const SizedBox(height: 20),

            // Description
            const Text(
              'Description (optional)',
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
                    'Describe the hazard (e.g., fallen tree at km 42)...',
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

            const Text(
              'Photo (optional)',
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
                  label: const Text('Take Photo'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.tealAccent,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _submitting
                      ? null
                      : () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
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
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 80,
                    child: Center(
                      child: Text(
                        'Could not preview selected photo.',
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
                  label: const Text('Remove photo'),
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
                    _submitting ? 'Submitting...' : 'Submit Hazard Report'),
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
              const Center(
                child: Text(
                  'You must be logged in to submit a report.',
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
