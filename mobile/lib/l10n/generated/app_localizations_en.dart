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

  @override
  String get invalidUserId => 'Invalid user ID.';

  @override
  String get cannotBlockOwnAdmin => 'You cannot block your own admin account.';

  @override
  String get unblockUserQuestion => 'Unblock this user?';

  @override
  String get blockUserQuestion => 'Block this user?';

  @override
  String confirmUserBlock(String action, String userName) {
    return 'Are you sure you want to $action $userName?';
  }

  @override
  String get userUnblocked => 'User unblocked.';

  @override
  String get userBlocked => 'User blocked.';

  @override
  String get administratorCreated => 'Administrator created successfully.';

  @override
  String get userManagement => 'User Management';

  @override
  String get createAdministrator => 'Create administrator';

  @override
  String get refreshUsers => 'Refresh users';

  @override
  String get logOut => 'Log out';

  @override
  String get searchNameOrEmail => 'Search name or email';

  @override
  String get unnamedUser => 'Unnamed user';

  @override
  String get noEmail => 'No email';

  @override
  String get languageNotAvailable => 'Language n/a';

  @override
  String trustScore(String score) {
    return 'Trust: $score';
  }

  @override
  String get blocked => 'Blocked';

  @override
  String get block => 'Block';

  @override
  String get unblock => 'Unblock';

  @override
  String get passwordMinimum8 => 'Password (minimum 8 characters)';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get createAdminButton => 'Create admin';

  @override
  String get allRoles => 'All roles';

  @override
  String get drivers => 'Drivers';

  @override
  String get admins => 'Admins';

  @override
  String get allAccounts => 'All accounts';

  @override
  String get noUsersFound => 'No users found.';

  @override
  String get validationAdminFields =>
      'Enter a name, valid email and password of at least 8 characters.';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get safeLocationServicesDisabled =>
      'Location services are disabled. Please enable GPS.';

  @override
  String get safeLocationPermissionDenied =>
      'Location permission was denied. Allow location access to find nearby places.';

  @override
  String get safeLocationPermissionPermanentlyDenied =>
      'Location permission is permanently denied. Enable it in your phone settings.';

  @override
  String get safeYourLocationUnavailable => 'Your location is not available.';

  @override
  String get safeNoDrivableRoute =>
      'No drivable route was found for this place.';

  @override
  String get safeHeroTitle => 'Help is closer\nthan you think.';

  @override
  String get safeHeroDescription =>
      'Discover essential services and safer support points around your journey.';

  @override
  String get safeEssentialServices => 'ESSENTIAL SERVICES';

  @override
  String get safeSearchRadius => 'Search radius';

  @override
  String get safeRadiusDescription =>
      'Choose how far away Pharos should search for essential services.';

  @override
  String get safeMapPlaceholder => 'Map will appear after locating you.';

  @override
  String get safeFindingRoute => 'Finding route...';

  @override
  String get safeGetDirections => 'Get Directions';

  @override
  String get safeRouteFound => 'Route found';

  @override
  String get safeNearbyResults => 'NEARBY RESULTS';

  @override
  String get safeUnableToLoad => 'Unable to load nearby places';

  @override
  String get safeNoPlacesFound => 'No places found nearby';

  @override
  String get safeNoPlacesDescription =>
      'Try increasing the search radius or selecting another service category.';

  @override
  String get safeSearchAgain => 'Search again';

  @override
  String get safeSafetyNote =>
      'Always verify service availability and contact emergency services directly when immediate assistance is required.';

  @override
  String get safeHospitals => 'Hospitals';

  @override
  String get safePolice => 'Police';

  @override
  String get safeFireStations => 'Fire stations';

  @override
  String get safeClinics => 'Clinics';

  @override
  String get safePharmacies => 'Pharmacies';

  @override
  String get safeAmbulance => 'Ambulance';

  @override
  String get safeMedicalAssistance => 'Medical assistance';

  @override
  String get safeEmergencySupport => 'Emergency support';

  @override
  String get safeFireRescue => 'Fire and rescue';

  @override
  String get safeNearbyHealthcare => 'Nearby healthcare';

  @override
  String get safeMedicinesNearby => 'Medicines nearby';

  @override
  String get safeEmergencyTransport => 'Emergency transport';

  @override
  String get safeFindAssistance => 'Find assistance around you';

  @override
  String get safeNearbyAssistance => 'Your nearby assistance';

  @override
  String get safeRefresh => 'Refresh';

  @override
  String get safeEstimatedTravelTime => 'estimated travel time';

  @override
  String get safeTryAgain => 'Try again';

  @override
  String safePlacesFoundWithin(int count, String radius) {
    return '$count places found within $radius km';
  }

  @override
  String get reportPhotoLoginRequired => 'Log in to view this report photo.';

  @override
  String get profileTitle => 'Pharos Profile';

  @override
  String get profileLoggedInMessage =>
      'You are logged in to your Pharos account.';

  @override
  String get loggedOutMessage => 'You have been logged out.';

  @override
  String logoutFailed(Object error) {
    return 'Logout failed: $error';
  }

  @override
  String get switchToLightMode => 'Switch to light mode';

  @override
  String get switchToDarkMode => 'Switch to dark mode';

  @override
  String get liveMapCalculateRouteFirst =>
      'Calculate a route before starting a trip.';

  @override
  String get communityHeroTitle => 'Roads are safer\nwhen we share.';

  @override
  String get communityHeroDescription =>
      'Community-verified road updates from Pharos users.';

  @override
  String get communityExploreReports => 'Explore reports';

  @override
  String get communityAll => 'All';

  @override
  String get communityActiveReports => 'Active reports';

  @override
  String get routeHeroTitle => 'Plan a safer journey';

  @override
  String get routeHeroDescription =>
      'Compare route risk before you hit the road.';

  @override
  String get routeYourJourney => 'Your journey';

  @override
  String get routeStartingPoint => 'STARTING POINT';

  @override
  String get routeAssessing => 'Assessing your route...';

  @override
  String get routeFindSafer => 'Find safer routes';

  @override
  String get routeAssessmentTitle => 'Route assessment';

  @override
  String routeOptionsCount(Object count) {
    return '$count options';
  }

  @override
  String get homeSafetyOverview => 'Your safety overview';

  @override
  String get homeCheckRoadConditions =>
      'Check current road conditions and safety factors.';

  @override
  String get homeYourJourney => 'YOUR JOURNEY,';

  @override
  String get homeSaferWithPharos => 'Safer with Pharos.';

  @override
  String get homeRoadDecisions => 'Make every road decision count.';

  @override
  String get homeCommandCenter => 'ROAD SAFETY COMMAND CENTER';

  @override
  String get homeLive => 'LIVE';

  @override
  String get homeExplorePharos => 'Explore Pharos';

  @override
  String get homeExploreDescription =>
      'Everything you need for a safer journey.';

  @override
  String get homePlanRoute => 'Plan a route';

  @override
  String get homeFindSaferWay => 'Find a safer way';

  @override
  String get homeLiveMap => 'Live map';

  @override
  String get homeExploreRoadConditions => 'Explore road conditions';

  @override
  String get homeFindNearbyHelp => 'Find nearby help';

  @override
  String get homeReportHazard => 'Report a hazard';

  @override
  String get homeHelpTravellers => 'Help other travellers';

  @override
  String get homeStayInLoop => 'Stay in the loop';

  @override
  String get homeReceiveAlerts => 'Receive important road safety alerts.';

  @override
  String get homeEnableNotifications => 'Enable notifications';

  @override
  String possibleScore(Object score, Object maximum) {
    return 'Possible score: $score (up to $maximum)';
  }

  @override
  String get clearAddress => 'Clear address';

  @override
  String get camera => 'Camera';

  @override
  String get adminDashboard => 'Admin dashboard';

  @override
  String get adminMonitorDescription =>
      'Monitor users, reports and active road hazards.';

  @override
  String get platformMetrics => 'Platform metrics';

  @override
  String get retryVerification => 'Retry verification';

  @override
  String get rejectReportAuditText =>
      'This will mark the report as rejected. The report record will be preserved for audit purposes.';

  @override
  String get clearReportAuditText =>
      'This will mark the report as cleared and remove it from active hazards. The report record will be preserved for audit purposes.';

  @override
  String get riskSimulationTitle => 'Risk Simulation';

  @override
  String get riskSimulationSubtitle => 'Explore synthetic road scenarios';

  @override
  String get simulationOnlyWarning =>
      'SIMULATION ONLY ? Results use synthetic test data. They are not live road assessments or verified incidents.';

  @override
  String get chooseScenario => 'Choose a scenario';

  @override
  String get noSimulationScenarios => 'No simulation scenarios are available.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get simulationLoadError =>
      'Unable to load simulation data. Check your connection and try again.';

  @override
  String get simulatedAssessment => 'SIMULATED ASSESSMENT';

  @override
  String get recalculateScenario => 'Recalculate scenario';

  @override
  String get selectedScenario => 'Selected scenario';

  @override
  String get incompleteAssessment => 'INCOMPLETE ASSESSMENT';

  @override
  String get assessmentStatusLabel => 'Assessment status';

  @override
  String get statusComplete => 'Complete';

  @override
  String get statusIncomplete => 'Incomplete';

  @override
  String get riskFactorBreakdown => 'Risk factor breakdown';

  @override
  String get missingDataLabel => 'Missing data';

  @override
  String get scenarioLocation => 'Scenario location';

  @override
  String get noCoordinatesProvided => 'No coordinates provided';

  @override
  String get artificialCoordinatesWarning =>
      'Coordinates are artificial and unverified.';

  @override
  String get factorHeavyRain => 'Heavy rain';

  @override
  String get factorLandslideHistory => 'Historical landslide hazard';

  @override
  String get factorSteepSlope => 'Steep slope';

  @override
  String get factorRecentHazardReport => 'Recent hazard report';

  @override
  String get factorHeavyTraffic => 'Heavy traffic';

  @override
  String get factorLowVisibility => 'Low visibility';

  @override
  String get factorPresent => 'Present';

  @override
  String get factorNotDetected => 'Not detected';

  @override
  String get factorUnknown => 'Unknown';

  @override
  String get riskLevelGreen => 'Green';

  @override
  String get riskLevelYellow => 'Yellow';

  @override
  String get riskLevelOrange => 'Orange';

  @override
  String get riskLevelRed => 'Red';

  @override
  String get scenarioSafe001 => 'All risk factors are known and inactive';

  @override
  String get scenarioRain001 => 'Heavy rain only';

  @override
  String get scenarioLandslide001 => 'Historical landslide hazard only';

  @override
  String get scenarioSlope001 => 'Steep slope only';

  @override
  String get scenarioReport001 => 'Recent hazard report only';

  @override
  String get scenarioTraffic001 => 'Heavy traffic only';

  @override
  String get scenarioVisibility001 => 'Low visibility only';

  @override
  String get scenarioCombined001 =>
      'Heavy rain, steep slope, and heavy traffic';

  @override
  String get scenarioCombined002 => 'Heavy rain and recent hazard report';

  @override
  String get scenarioCombined003 =>
      'All six risk factors active; score is capped';

  @override
  String get scenarioUnknown001 =>
      'Heavy rain known; traffic observation missing';

  @override
  String get scenarioUnknown002 => 'All observations missing';

  @override
  String syntheticScenarioNumber(String number) {
    return 'Synthetic controlled risk scenario $number';
  }

  @override
  String get reportHeroTitle => 'See something unsafe?\nReport it.';

  @override
  String get reportHeroDescription =>
      'Your report helps other travellers make safer decisions.';

  @override
  String get reportLocationSection => '01  Hazard location';

  @override
  String get reportLocationSectionHint =>
      'Choose GPS or search for the exact location.';

  @override
  String get reportGettingLocation => 'Getting your location';

  @override
  String get reportGpsAcquired => 'GPS location acquired';

  @override
  String get reportGpsUnavailable => 'GPS location unavailable';

  @override
  String get reportPleaseWait => 'Please wait...';

  @override
  String get reportFindingAddress => 'Finding readable address...';

  @override
  String get reportManualLocationHint => 'You can search manually instead.';

  @override
  String get reportAddressSearchHint => 'Search road, area or landmark...';

  @override
  String get reportAddressSelectionHint =>
      'Enter at least 3 characters and select a suggested address.';

  @override
  String get reportHazardSection => '02  Identify the hazard';

  @override
  String get reportHazardSectionHint =>
      'Choose a suggested type or enter your own.';

  @override
  String get reportHazardExampleHint => 'e.g. pothole, flooding, fallen tree';

  @override
  String get reportSeveritySection => '03  How serious is it?';

  @override
  String get reportSeveritySectionHint =>
      'Select the severity that best describes the situation.';

  @override
  String get reportDetailsSection => '04  Add more details';

  @override
  String get reportDetailsSectionHint =>
      'A short description can help other road users.';

  @override
  String get reportDescriptionHint =>
      'Describe what happened and any road impact...';

  @override
  String get reportPhotoSection => '05  Add a photo';

  @override
  String get reportPhotoSectionHint =>
      'A photo is optional but can help verify the hazard.';

  @override
  String get adminDashTotalUsers => 'Total users';

  @override
  String get adminDashBlockedUsers => 'Blocked users';

  @override
  String get adminDashTotalReports => 'Total reports';

  @override
  String get adminDashActiveReports => 'Active reports';

  @override
  String get adminDashClearedReports => 'Cleared reports';

  @override
  String get adminDashActiveHazards => 'Active hazards';

  @override
  String get adminDashSuspiciousReports => 'Suspicious reports';

  @override
  String get adminDashNoSuspiciousReports => 'No suspicious reports to review.';

  @override
  String get adminDashNoActiveHazards => 'No active hazards found.';

  @override
  String get adminDashStatusLabel => 'Status';

  @override
  String get adminDashReporterLabel => 'Reporter';

  @override
  String get adminDashConfirmVotesLabel => 'Confirm votes';

  @override
  String get adminDashClearVotesLabel => 'Clear votes';

  @override
  String get adminDashCoordinatesLabel => 'Coordinates';

  @override
  String get adminDashUnknownReport => 'Unknown report';

  @override
  String get adminDashRoadHazard => 'Road hazard';

  @override
  String get adminUserDriver => 'Driver';
}
