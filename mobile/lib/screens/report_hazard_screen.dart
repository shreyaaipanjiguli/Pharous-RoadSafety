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
        _locationError = e.toString().replaceFirst('Exception: ', l10n.reportSavedSelectPhoto);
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

  String get _normalizedHazardType {
    final entered = _hazardTypeController.text.trim();
    for (final item in _hazardSuggestions(AppLocalizations.of(context))) {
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
          _submitError =
              'Photo is larger than 5 MB after conversion. Choose a smaller image.';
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

    final hazardType = _normalizedHazardType;
    if (hazardType.isEmpty) {
      setState(() => _submitError = l10n.enterHazardType);
      return;
    }
    if (hazardType.length > 50) {
      setState(
          () => _submitError = 'Hazard type must be 50 characters or fewer.');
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
          _submitError = '${l10n.reportSavedSelectPhoto}';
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
              _submitError = '${l10n.reportSavedPhotoFailed} #$reportId $error';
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
        String detail =
            'Failed to submit report (HTTP ${response.statusCode}).';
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
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _severity = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.13) : colors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: selected ? color : colors.outlineVariant,
              width: selected ? 1.7 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: color,
                size: 19,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? color : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String title, String subtitle) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    Widget? prefix,
    Widget? suffix,
    String? counterText,
  }) {
    final colors = Theme.of(context).colorScheme;
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefix,
      suffixIcon: suffix,
      counterText: counterText,
      filled: true,
      fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.45),
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: const PharosAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.primary, colors.tertiary],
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
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    AppLocalizations.of(context).reportHeroTitle,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    AppLocalizations.of(context).reportHeroDescription,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      height: 1.45,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _sectionLabel(
              AppLocalizations.of(context).reportLocationSection,
              AppLocalizations.of(context).reportLocationSectionHint,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: (_currentPosition != null
                              ? Colors.green
                              : Colors.orange)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      _currentPosition != null
                          ? Icons.gps_fixed_rounded
                          : Icons.location_searching_rounded,
                      color: _currentPosition != null
                          ? Colors.green
                          : Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _locating
                              ? AppLocalizations.of(context).reportGettingLocation
                              : _currentPosition != null
                                  ? AppLocalizations.of(context).reportGpsAcquired
                                  : AppLocalizations.of(context).reportGpsUnavailable,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _locating
                              ? AppLocalizations.of(context).reportPleaseWait
                              : _currentAddress ??
                                  (_resolvingAddress
                                      ? AppLocalizations.of(context).reportFindingAddress
                                      : _locationError ??
                                          AppLocalizations.of(context).reportManualLocationHint),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_locating)
                    const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    IconButton(
                      tooltip: AppLocalizations.of(context).refreshLocation,
                      onPressed: _fetchLocation,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _locationModeButton(
                    label: AppLocalizations.of(context).useGps,
                    icon: Icons.my_location_rounded,
                    selected: !_useManualLocation,
                    onPressed: () {
                      setState(() {
                        _useManualLocation = false;
                        _submitError = null;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _locationModeButton(
                    label: AppLocalizations.of(context).searchAddress,
                    icon: Icons.edit_location_alt_rounded,
                    selected: _useManualLocation,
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
                  ),
                ),
              ],
            ),
            if (_useManualLocation) ...[
              const SizedBox(height: 14),
              TextField(
                controller: _addressController,
                onChanged: _searchManualAddress,
                decoration: _fieldDecoration(
                  hint: AppLocalizations.of(context).reportAddressSearchHint,
                  prefix: const Icon(Icons.search_rounded),
                  suffix: _searchingAddress
                      ? const Padding(
                          padding: EdgeInsets.all(13),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          tooltip: AppLocalizations.of(context).clearAddress,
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
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              if (_manualPlace != null)
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.green,
                        size: 17,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        AppLocalizations.of(context).addressSelected,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              if (_addressSearchError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _addressSearchError!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.error,
                    ),
                  ),
                ),
              if (_manualSuggestions.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _manualSuggestions.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: colors.outlineVariant),
                    itemBuilder: (context, index) {
                      final place = _manualSuggestions[index];
                      return ListTile(
                        leading: Icon(
                          Icons.location_on_outlined,
                          color: colors.primary,
                        ),
                        title: Text(
                          place.address,
                          style: theme.textTheme.bodyMedium,
                        ),
                        onTap: () => _selectManualPlace(place),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context).reportAddressSelectionHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 26),
            _sectionLabel(
              AppLocalizations.of(context).reportHazardSection,
              AppLocalizations.of(context).reportHazardSectionHint,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hazardTypeController,
              maxLength: 50,
              textCapitalization: TextCapitalization.sentences,
              decoration: _fieldDecoration(
                hint: AppLocalizations.of(context).reportHazardExampleHint,
              ),
              onChanged: (_) {
                if (_submitError != null) {
                  setState(() => _submitError = null);
                }
              },
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  _hazardSuggestions(AppLocalizations.of(context)).map((item) {
                final selected = _hazardTypeController.text.toLowerCase() ==
                        item['label']!.toLowerCase() ||
                    _hazardTypeController.text.toLowerCase() ==
                        item['value']!.toLowerCase();

                return ChoiceChip(
                  label: Text(item['label']!),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _hazardTypeController.text = item['label']!;
                      _hazardTypeController.selection = TextSelection.collapsed(
                        offset: _hazardTypeController.text.length,
                      );
                      _submitError = null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 26),
            _sectionLabel(
              AppLocalizations.of(context).reportSeveritySection,
              AppLocalizations.of(context).reportSeveritySectionHint,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildSeverityChip(1, AppLocalizations.of(context).lowSeverity, Colors.green),
                const SizedBox(width: 9),
                _buildSeverityChip(2, AppLocalizations.of(context).mediumSeverity, Colors.orange),
                const SizedBox(width: 9),
                _buildSeverityChip(3, AppLocalizations.of(context).highSeverity, Colors.red),
              ],
            ),
            const SizedBox(height: 26),
            _sectionLabel(
              AppLocalizations.of(context).reportDetailsSection,
              AppLocalizations.of(context).reportDetailsSectionHint,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 4,
              maxLength: 500,
              decoration: _fieldDecoration(
                hint: AppLocalizations.of(context).reportDescriptionHint,
              ),
            ),
            const SizedBox(height: 24),
            _sectionLabel(
              AppLocalizations.of(context).reportPhotoSection,
              AppLocalizations.of(context).reportPhotoSectionHint,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed:
                      _submitting ? null : () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: Text(AppLocalizations.of(context).camera),
                ),
                OutlinedButton.icon(
                  onPressed: _submitting
                      ? null
                      : () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(AppLocalizations.of(context).gallery),
                ),
              ],
            ),
            if (_selectedPhoto != null) ...[
              const SizedBox(height: 13),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(
                  File(_selectedPhoto!.path),
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 90,
                    color: colors.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child:
                        Text(AppLocalizations.of(context).couldNotPreviewPhoto),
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
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(AppLocalizations.of(context).removePhoto),
                ),
              ),
            ],
            if (_submitError != null) ...[
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: colors.onErrorContainer),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _submitError!,
                        style: TextStyle(color: colors.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: (_submitting || _locating) ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _submitting ? AppLocalizations.of(context).submitting : AppLocalizations.of(context).submitHazardReport,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            if (!AuthService.isLoggedIn) ...[
              const SizedBox(height: 12),
              Center(
                child: Text(
                  AppLocalizations.of(context).loginToSubmitHazard,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _locationModeButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    final colors = Theme.of(context).colorScheme;
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: selected ? colors.primary : colors.onSurfaceVariant,
        backgroundColor:
            selected ? colors.primary.withValues(alpha: 0.09) : colors.surface,
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
