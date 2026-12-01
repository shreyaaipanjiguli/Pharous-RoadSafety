// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Pharos';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select your language';

  @override
  String get english => 'English';

  @override
  String get kannada => 'Kannada';

  @override
  String get hindi => 'Hindi';

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Retry';

  @override
  String get logout => 'Log out';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get reports => 'Reports';

  @override
  String get community => 'Community';

  @override
  String get liveMap => 'Live Map';

  @override
  String get routePlanner => 'Route Planner';

  @override
  String get safePlaces => 'Safe Places';

  @override
  String get admin => 'Administrator';

  @override
  String get newToPharosCreateAccount => 'New to Pharos? Create an account';

  @override
  String get map => 'Map';

  @override
  String get alreadyRegisteredSignIn => 'Already registered? Sign in';

  @override
  String get preferredLanguage => 'Preferred language';

  @override
  String get userLogin => 'User Login';

  @override
  String get password => 'Password';

  @override
  String get createAccount => 'Create account';

  @override
  String get emailAddress => 'Email address';

  @override
  String get route => 'Route';

  @override
  String get chooseContinue => 'Choose how you want to continue';

  @override
  String get userLoginTitle => 'User Login';

  @override
  String get safe => 'Safe';

  @override
  String get administratorLogin => 'Administrator Login';

  @override
  String get administratorPortal => 'Administrator Portal';

  @override
  String get adminLogin => 'Admin Login';

  @override
  String get continueAsUser => 'Continue as User';

  @override
  String get userPortalDescription =>
      'Plan routes, report road hazards and receive safety alerts.';

  @override
  String get fullName => 'Full name';

  @override
  String get adminPortalDescription =>
      'Access platform monitoring and administrative tools.';

  @override
  String get report => 'Report';

  @override
  String get tagline => 'Safer journeys. Smarter roads.';

  @override
  String get accountCreatedPleaseLogin => 'Account created. Please log in.';

  @override
  String get portalFooter => 'PHAROS  •  ROAD SAFETY PLATFORM';

  @override
  String get signIn => 'Sign in';

  @override
  String get users => 'Users';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get rejectReport => 'Reject report';

  @override
  String get rejectReportQuestion => 'Reject report?';

  @override
  String get reject => 'Reject';

  @override
  String get platformOverview => 'Platform overview';

  @override
  String get refreshDashboard => 'Refresh dashboard';

  @override
  String get reportRejectedSuccessfully => 'Report rejected successfully.';

  @override
  String get processing => 'Processing';

  @override
  String get rejectReportConfirmation =>
      'This will mark the selected report as rejected. Continue?';

  @override
  String get invalidReportId => 'Invalid report ID.';

  @override
  String get reportManagement => 'Report Management';

  @override
  String get clearReport => 'Clear report';

  @override
  String get clearAuditText =>
      'This will mark the report as cleared and remove it from active hazards. The report record will be preserved for audit purposes.';

  @override
  String get onlyActiveReportsCanBeRejected =>
      'Only active reports can be rejected.';

  @override
  String get reportRejected => 'Report rejected.';

  @override
  String get rejectionAuditText =>
      'This will mark the report as rejected. The report record will be preserved for audit purposes.';

  @override
  String get rejectThisReport => 'Reject this report?';

  @override
  String get searchReportsHint => 'Search description, type or reporter';

  @override
  String get reportCleared => 'Report cleared.';

  @override
  String get dateUnavailable => 'Date unavailable';

  @override
  String get onlyActiveReportsCanBeCleared =>
      'Only active reports can be cleared.';

  @override
  String get clearThisReport => 'Clear this report?';

  @override
  String get refreshReports => 'Refresh reports';

  @override
  String get noReportsMatchFilters => 'No reports match these filters.';

  @override
  String get noDescriptionProvided => 'No description provided.';

  @override
  String get allStatus => 'All status';

  @override
  String get cleared => 'Cleared';

  @override
  String get rejected => 'Rejected';

  @override
  String get reportPhotoUnavailable => 'Report photo unavailable';

  @override
  String get blockage => 'Blockage';

  @override
  String get allTypes => 'All types';

  @override
  String get fallingRock => 'Falling rock';

  @override
  String get active => 'Active';

  @override
  String reportedBy(Object author) {
    return 'Reported by $author';
  }

  @override
  String get landslide => 'Landslide';

  @override
  String get unknownReporter => 'Unknown reporter';

  @override
  String get clear => 'Clear';

  @override
  String get communityReports => 'Community Reports';

  @override
  String get communityReportsDescription =>
      'Road hazards reported by the Pharos community.';

  @override
  String get allReports => 'All Reports';

  @override
  String get nearby25Km => 'Nearby (within 25 km)';

  @override
  String get filterHazardType => 'Filter hazard type';

  @override
  String get landslides => 'Landslides';

  @override
  String get roadBlockage => 'Road blockage';

  @override
  String get roadBlockages => 'Road blockages';

  @override
  String get enableLocationServicesNearbyReports =>
      'Please enable location services for nearby reports.';

  @override
  String get locationPermissionNearbyReports =>
      'Location permission is required for nearby reports.';

  @override
  String get noActiveReportsWithin25Km =>
      'No active reports found within 25 km.';

  @override
  String get noActiveCommunityReports => 'No active community reports found.';

  @override
  String activeReportsCount(Object count) {
    return '$count active report(s)';
  }

  @override
  String get pleaseLoginToVote => 'Please log in to vote on reports.';

  @override
  String get hazardConfirmedSuccessfully => 'Hazard confirmed successfully.';

  @override
  String get hazardMarkedCleared => 'Hazard marked as cleared.';

  @override
  String get severity => 'Severity';

  @override
  String kmAway(Object distance) {
    return '$distance km away';
  }

  @override
  String confirmedVotes(Object count) {
    return '$count confirmed';
  }

  @override
  String clearedVotes(Object count) {
    return '$count cleared';
  }

  @override
  String get confirmHazard => 'Confirm hazard';

  @override
  String get markCleared => 'Mark cleared';

  @override
  String reportedAt(Object date) {
    return 'Reported $date';
  }

  @override
  String get liveRoadRisk => 'LIVE ROAD RISK';

  @override
  String get refreshAssessment => 'Refresh assessment';

  @override
  String get riskScore => 'Risk score';

  @override
  String get partialRiskScore => 'Partial risk score';

  @override
  String get riskLevelUnavailable => 'RISK LEVEL UNAVAILABLE';

  @override
  String get partialScoreNoRiskLevel => 'PARTIAL SCORE - NO RISK LEVEL';

  @override
  String get riskAssessmentNotStarted => 'Risk assessment not started';

  @override
  String get riskScoreUnavailable => 'Risk score unavailable';

  @override
  String get assessCurrentLocationDescription =>
      'Assess your current location for live road-risk information.';

  @override
  String get insufficientDataForAssessment =>
      'Available data is not sufficient for a complete assessment.';

  @override
  String get noAssessmentYet => 'No assessment yet';

  @override
  String get assessmentComplete => 'Assessment complete';

  @override
  String get assessmentIncomplete => 'Assessment incomplete';

  @override
  String get provisionalAssessment => 'PROVISIONAL ASSESSMENT';

  @override
  String dataCoverage(Object coverage) {
    return 'Data coverage: $coverage factors';
  }

  @override
  String nearestMatchedRoad(Object distance) {
    return 'Nearest matched road: $distance m away';
  }

  @override
  String get assessingLocation => 'Assessing location...';

  @override
  String get assessCurrentLocation => 'Assess Current Location';

  @override
  String get assessmentReasons => 'Assessment reasons';

  @override
  String get dataUnavailable => 'Data unavailable';

  @override
  String get stayUpdatedWithPharos => 'Stay Updated with Pharos';

  @override
  String get enableNotificationsDescription =>
      'Enable notifications to receive safety alerts.';

  @override
  String get notificationsEnabled => 'Notifications Enabled';

  @override
  String get enablingNotifications => 'Enabling Notifications...';

  @override
  String get enableNotifications => 'Enable Notifications';

  @override
  String get enableDeviceLocationService =>
      'Please enable your device location service.';

  @override
  String get locationPermissionDenied => 'Location permission denied.';

  @override
  String get currentLocation => 'Current location';

  @override
  String get selectOriginOrUseGps =>
      'Select an origin from the address suggestions or use GPS.';

  @override
  String get selectDestinationFromSuggestions =>
      'Select a destination from the address suggestions.';

  @override
  String routeNumber(int number) {
    return 'Route $number';
  }

  @override
  String get distance => 'Distance';

  @override
  String get assessment => 'Assessment';

  @override
  String get scoreCoverage => 'Score coverage';

  @override
  String get scoredDistance => 'Scored distance';

  @override
  String get searchingAddresses => 'Searching addresses...';

  @override
  String get routePlannerDescription =>
      'Search for an address, street, area or landmark.';

  @override
  String get origin => 'Origin';

  @override
  String get useGps => 'Use GPS';

  @override
  String get searchOriginAddress => 'Search origin address or landmark';

  @override
  String get destination => 'Destination';

  @override
  String get searchDestinationAddress =>
      'Search destination address or landmark';

  @override
  String get addressSearchAttribution =>
      'Address search powered by OpenStreetMap contributors.';

  @override
  String get calculating => 'Calculating...';

  @override
  String get calculateRoute => 'Calculate Route';

  @override
  String get results => 'Results';

  @override
  String get openMapToSeeRoute => 'Open the Map tab to see the route overlay.';

  @override
  String get reportRoadHazard => 'Report Road Hazard';

  @override
  String get reportHazardDescription =>
      'Report a hazard using GPS or manually entered coordinates.';

  @override
  String get obtainingGpsLocation => 'Obtaining GPS location...';

  @override
  String get gpsAcquiredFindingAddress => 'GPS acquired - finding address...';

  @override
  String get addressUnavailableGpsRetained =>
      'Address unavailable - GPS coordinates retained';

  @override
  String get locationUnavailable => 'Location unavailable.';

  @override
  String get refreshLocation => 'Refresh location';

  @override
  String get enterManually => 'Enter manually';

  @override
  String get enterHazardCoordinates => 'Enter hazard coordinates';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get decimalCoordinatesExample =>
      'Use decimal coordinates. Example: 12.910443, 77.566675';

  @override
  String get hazardType => 'Hazard Type';

  @override
  String get landslideHazard => 'Landslide';

  @override
  String get fallingRockHazard => 'Falling Rock';

  @override
  String get roadBlockageHazard => 'Road Blockage';

  @override
  String get lowSeverity => 'Low';

  @override
  String get mediumSeverity => 'Medium';

  @override
  String get highSeverity => 'High';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get describeHazardHint =>
      'Describe the hazard (e.g., fallen tree at km 42)...';

  @override
  String get submitting => 'Submitting...';

  @override
  String get submitHazardReport => 'Submit Hazard Report';

  @override
  String get mustBeLoggedInToSubmit =>
      'You must be logged in to submit a report.';

  @override
  String get hazardReportedSuccessfully => 'Hazard reported successfully.';

  @override
  String get loginToSubmitHazard => 'Please log in to submit a hazard report.';

  @override
  String get validCoordinatesError =>
      'Enter valid coordinates. Latitude: -90 to 90, longitude: -180 to 180.';

  @override
  String get gpsUnavailableManual =>
      'GPS location is unavailable. Use manual location instead.';

  @override
  String get locationServiceDisabled => 'Location service is disabled.';

  @override
  String get sessionExpiredLoginAgain =>
      'Session expired. Please log in again.';

  @override
  String get reportLimitReached => 'Report limit reached. Try again later.';

  @override
  String failedSubmitReport(int statusCode) {
    return 'Failed to submit report (HTTP $statusCode).';
  }

  @override
  String get networkErrorTryAgain => 'Network error. Please try again.';

  @override
  String get searchAddress => 'Search address';

  @override
  String get searchHazardAddress => 'Search hazard address';

  @override
  String get enterRoadAreaLocation => 'Enter road, area or location...';

  @override
  String get addressSelected => 'Address selected';

  @override
  String get noMatchingAddresses => 'No matching addresses found.';

  @override
  String get addressSearchFailed => 'Address search failed. Please try again.';

  @override
  String get typeAtLeast3Characters =>
      'Type at least 3 characters and select a suggested address.';

  @override
  String get enterHazardHint => 'Enter hazard (e.g. pothole, flooding...)';

  @override
  String get hazardSuggestionsHint =>
      'Suggestions, or enter your own hazard type:';

  @override
  String get floodingHazard => 'Flooding';

  @override
  String get fallenTreeHazard => 'Fallen Tree';

  @override
  String get roadCracksHazard => 'Road Cracks';

  @override
  String get waterloggingHazard => 'Waterlogging';

  @override
  String get damagedRoadHazard => 'Damaged Road';

  @override
  String get otherHazard => 'Other';

  @override
  String get photoOptional => 'Photo (optional)';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get gallery => 'Gallery';

  @override
  String get couldNotPreviewPhoto => 'Could not preview selected photo.';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoConversionFailed =>
      'Could not convert the selected photo to JPEG.';

  @override
  String get photoTooLarge =>
      'Photo is larger than 5 MB after conversion. Choose a smaller image.';

  @override
  String get photoPrepareFailed => 'Could not prepare photo';

  @override
  String get choosePhotoRetry => 'Choose a photo to retry the upload.';

  @override
  String get photoConversionMissing =>
      'Photo conversion is missing. Please select the photo again.';

  @override
  String get photoSessionExpired =>
      'Session expired. Log in again, then retry the photo upload.';

  @override
  String get photoUploadFailed => 'Photo upload failed';

  @override
  String get photoUploadConnectionFailed =>
      'Photo upload failed. Check your connection and retry.';

  @override
  String get enterHazardType => 'Please enter a hazard type.';

  @override
  String get hazardTypeTooLong => 'Hazard type must be 50 characters or fewer.';

  @override
  String get reportSavedSelectPhoto => 'Select a photo to retry its upload.';

  @override
  String get selectAddressSuggestion =>
      'Please search and select an address from the suggestions.';

  @override
  String get reportSavedPhotoFailed =>
      'Report photo upload failed. The report is saved; retry the photo upload without creating another report.';

  @override
  String get appTagline => 'A Lighthouse for Every Journey.';

  @override
  String liveMapTripRestored(Object tripId) {
    return 'Active trip #$tripId restored.';
  }

  @override
  String liveMapVerifyTripError(Object error) {
    return 'Could not verify trip status: $error';
  }

  @override
  String get liveMapEnableLocation =>
      'Please enable your device location service.';

  @override
  String get liveMapLocationPermission =>
      'Location permission was not granted.';

  @override
  String liveMapLocationUpdateError(Object error) {
    return 'Location updates failed: $error';
  }

  @override
  String get liveMapAddressUnavailable => 'Address unavailable';

  @override
  String liveMapTripStartError(Object error) {
    return 'Could not start trip: $error';
  }

  @override
  String liveMapTripStarted(Object tripId) {
    return 'Trip #$tripId started.';
  }

  @override
  String get liveMapTripEnded => 'Trip ended successfully.';

  @override
  String liveMapTripEndError(Object error) {
    return 'Could not end trip: $error';
  }

  @override
  String liveMapRiskLevel(Object value) {
    return 'Risk level: $value';
  }

  @override
  String get liveMapRiskUnavailable =>
      'Risk level: Unavailable (incomplete assessment)';

  @override
  String liveMapAssessmentStatus(Object value) {
    return 'Assessment: $value';
  }

  @override
  String liveMapDataGaps(Object gaps) {
    return 'Data gaps: $gaps';
  }

  @override
  String get liveMapFindingAddress => 'Finding your address...';

  @override
  String get liveMapTrackingActive => 'Live location tracking active';

  @override
  String get liveMapLocationAvailable => 'Location available';

  @override
  String get liveMapCalculatedRoute => 'CALCULATED ROUTE';

  @override
  String get liveMapDistance => 'Distance';

  @override
  String get liveMapRouteRisk => 'Risk';

  @override
  String get liveMapStartTrip => 'START TRIP';

  @override
  String get liveMapEndTrip => 'END TRIP';

  @override
  String get liveMapPleaseWait => 'PLEASE WAIT...';

  @override
  String get liveMapRefreshHazards => 'Refresh community hazards';

  @override
  String liveMapHazardsUnavailable(Object error) {
    return 'Hazards unavailable: $error';
  }

  @override
  String get liveMapCoordinates => 'Coordinates';

  @override
  String get notificationLoginPrompt => 'Login to access your notifications.';

  @override
  String get notificationLoginNow => 'Login Now';

  @override
  String get notificationReopenHint => 'Please reopen notifications.';

  @override
  String get notifications => 'Notifications';

  @override
  String notificationUnread(int count) {
    return '$count unread';
  }

  @override
  String get notificationMarkAllRead => 'Mark all as read';

  @override
  String get notificationEmpty => 'No notifications yet.';

  @override
  String get notificationSafetyAlerts => 'Safety alerts will appear here.';

  @override
  String get notificationMarkRead => 'Mark as read';

  @override
  String get notificationUpdateError =>
      'Could not update notifications. Please try again.';

  @override
  String get notificationLoadError =>
      'Could not load notifications. Please try again.';
}
