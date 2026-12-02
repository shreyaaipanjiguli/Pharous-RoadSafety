import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('kn')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Pharos'**
  String get appName;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select your language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @kannada.
  ///
  /// In en, this message translates to:
  /// **'Kannada'**
  String get kannada;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @liveMap.
  ///
  /// In en, this message translates to:
  /// **'Live Map'**
  String get liveMap;

  /// No description provided for @routePlanner.
  ///
  /// In en, this message translates to:
  /// **'Route Planner'**
  String get routePlanner;

  /// No description provided for @safePlaces.
  ///
  /// In en, this message translates to:
  /// **'Safe Places'**
  String get safePlaces;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get admin;

  /// No description provided for @newToPharosCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Pharos? Create an account'**
  String get newToPharosCreateAccount;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @alreadyRegisteredSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already registered? Sign in'**
  String get alreadyRegisteredSignIn;

  /// No description provided for @preferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Preferred language'**
  String get preferredLanguage;

  /// No description provided for @userLogin.
  ///
  /// In en, this message translates to:
  /// **'User Login'**
  String get userLogin;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @route.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get route;

  /// No description provided for @chooseContinue.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to continue'**
  String get chooseContinue;

  /// No description provided for @userLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'User Login'**
  String get userLoginTitle;

  /// No description provided for @safe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get safe;

  /// No description provided for @administratorLogin.
  ///
  /// In en, this message translates to:
  /// **'Administrator Login'**
  String get administratorLogin;

  /// No description provided for @administratorPortal.
  ///
  /// In en, this message translates to:
  /// **'Administrator Portal'**
  String get administratorPortal;

  /// No description provided for @adminLogin.
  ///
  /// In en, this message translates to:
  /// **'Admin Login'**
  String get adminLogin;

  /// No description provided for @continueAsUser.
  ///
  /// In en, this message translates to:
  /// **'Continue as User'**
  String get continueAsUser;

  /// No description provided for @userPortalDescription.
  ///
  /// In en, this message translates to:
  /// **'Plan routes, report road hazards and receive safety alerts.'**
  String get userPortalDescription;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @adminPortalDescription.
  ///
  /// In en, this message translates to:
  /// **'Access platform monitoring and administrative tools.'**
  String get adminPortalDescription;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Safer journeys. Smarter roads.'**
  String get tagline;

  /// No description provided for @accountCreatedPleaseLogin.
  ///
  /// In en, this message translates to:
  /// **'Account created. Please log in.'**
  String get accountCreatedPleaseLogin;

  /// No description provided for @portalFooter.
  ///
  /// In en, this message translates to:
  /// **'PHAROS  •  ROAD SAFETY PLATFORM'**
  String get portalFooter;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @rejectReport.
  ///
  /// In en, this message translates to:
  /// **'Reject report'**
  String get rejectReport;

  /// No description provided for @rejectReportQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reject report?'**
  String get rejectReportQuestion;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @platformOverview.
  ///
  /// In en, this message translates to:
  /// **'Platform overview'**
  String get platformOverview;

  /// No description provided for @refreshDashboard.
  ///
  /// In en, this message translates to:
  /// **'Refresh dashboard'**
  String get refreshDashboard;

  /// No description provided for @reportRejectedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Report rejected successfully.'**
  String get reportRejectedSuccessfully;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @rejectReportConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This will mark the selected report as rejected. Continue?'**
  String get rejectReportConfirmation;

  /// No description provided for @invalidReportId.
  ///
  /// In en, this message translates to:
  /// **'Invalid report ID.'**
  String get invalidReportId;

  /// No description provided for @reportManagement.
  ///
  /// In en, this message translates to:
  /// **'Report Management'**
  String get reportManagement;

  /// No description provided for @clearReport.
  ///
  /// In en, this message translates to:
  /// **'Clear report'**
  String get clearReport;

  /// No description provided for @clearAuditText.
  ///
  /// In en, this message translates to:
  /// **'This will mark the report as cleared and remove it from active hazards. The report record will be preserved for audit purposes.'**
  String get clearAuditText;

  /// No description provided for @onlyActiveReportsCanBeRejected.
  ///
  /// In en, this message translates to:
  /// **'Only active reports can be rejected.'**
  String get onlyActiveReportsCanBeRejected;

  /// No description provided for @reportRejected.
  ///
  /// In en, this message translates to:
  /// **'Report rejected.'**
  String get reportRejected;

  /// No description provided for @rejectionAuditText.
  ///
  /// In en, this message translates to:
  /// **'This will mark the report as rejected. The report record will be preserved for audit purposes.'**
  String get rejectionAuditText;

  /// No description provided for @rejectThisReport.
  ///
  /// In en, this message translates to:
  /// **'Reject this report?'**
  String get rejectThisReport;

  /// No description provided for @searchReportsHint.
  ///
  /// In en, this message translates to:
  /// **'Search description, type or reporter'**
  String get searchReportsHint;

  /// No description provided for @reportCleared.
  ///
  /// In en, this message translates to:
  /// **'Report cleared.'**
  String get reportCleared;

  /// No description provided for @dateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Date unavailable'**
  String get dateUnavailable;

  /// No description provided for @onlyActiveReportsCanBeCleared.
  ///
  /// In en, this message translates to:
  /// **'Only active reports can be cleared.'**
  String get onlyActiveReportsCanBeCleared;

  /// No description provided for @clearThisReport.
  ///
  /// In en, this message translates to:
  /// **'Clear this report?'**
  String get clearThisReport;

  /// No description provided for @refreshReports.
  ///
  /// In en, this message translates to:
  /// **'Refresh reports'**
  String get refreshReports;

  /// No description provided for @noReportsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No reports match these filters.'**
  String get noReportsMatchFilters;

  /// No description provided for @noDescriptionProvided.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get noDescriptionProvided;

  /// No description provided for @allStatus.
  ///
  /// In en, this message translates to:
  /// **'All status'**
  String get allStatus;

  /// No description provided for @cleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get cleared;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @reportPhotoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Report photo unavailable'**
  String get reportPhotoUnavailable;

  /// No description provided for @blockage.
  ///
  /// In en, this message translates to:
  /// **'Blockage'**
  String get blockage;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @fallingRock.
  ///
  /// In en, this message translates to:
  /// **'Falling rock'**
  String get fallingRock;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @reportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by {author}'**
  String reportedBy(Object author);

  /// No description provided for @landslide.
  ///
  /// In en, this message translates to:
  /// **'Landslide'**
  String get landslide;

  /// No description provided for @unknownReporter.
  ///
  /// In en, this message translates to:
  /// **'Unknown reporter'**
  String get unknownReporter;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @communityReports.
  ///
  /// In en, this message translates to:
  /// **'Community Reports'**
  String get communityReports;

  /// No description provided for @communityReportsDescription.
  ///
  /// In en, this message translates to:
  /// **'Road hazards reported by the Pharos community.'**
  String get communityReportsDescription;

  /// No description provided for @allReports.
  ///
  /// In en, this message translates to:
  /// **'All Reports'**
  String get allReports;

  /// No description provided for @nearby25Km.
  ///
  /// In en, this message translates to:
  /// **'Nearby (within 25 km)'**
  String get nearby25Km;

  /// No description provided for @filterHazardType.
  ///
  /// In en, this message translates to:
  /// **'Filter hazard type'**
  String get filterHazardType;

  /// No description provided for @landslides.
  ///
  /// In en, this message translates to:
  /// **'Landslides'**
  String get landslides;

  /// No description provided for @roadBlockage.
  ///
  /// In en, this message translates to:
  /// **'Road blockage'**
  String get roadBlockage;

  /// No description provided for @roadBlockages.
  ///
  /// In en, this message translates to:
  /// **'Road blockages'**
  String get roadBlockages;

  /// No description provided for @enableLocationServicesNearbyReports.
  ///
  /// In en, this message translates to:
  /// **'Please enable location services for nearby reports.'**
  String get enableLocationServicesNearbyReports;

  /// No description provided for @locationPermissionNearbyReports.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required for nearby reports.'**
  String get locationPermissionNearbyReports;

  /// No description provided for @noActiveReportsWithin25Km.
  ///
  /// In en, this message translates to:
  /// **'No active reports found within 25 km.'**
  String get noActiveReportsWithin25Km;

  /// No description provided for @noActiveCommunityReports.
  ///
  /// In en, this message translates to:
  /// **'No active community reports found.'**
  String get noActiveCommunityReports;

  /// No description provided for @activeReportsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active report(s)'**
  String activeReportsCount(Object count);

  /// No description provided for @pleaseLoginToVote.
  ///
  /// In en, this message translates to:
  /// **'Please log in to vote on reports.'**
  String get pleaseLoginToVote;

  /// No description provided for @hazardConfirmedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Hazard confirmed successfully.'**
  String get hazardConfirmedSuccessfully;

  /// No description provided for @hazardMarkedCleared.
  ///
  /// In en, this message translates to:
  /// **'Hazard marked as cleared.'**
  String get hazardMarkedCleared;

  /// No description provided for @severity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get severity;

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} km away'**
  String kmAway(Object distance);

  /// No description provided for @confirmedVotes.
  ///
  /// In en, this message translates to:
  /// **'{count} confirmed'**
  String confirmedVotes(Object count);

  /// No description provided for @clearedVotes.
  ///
  /// In en, this message translates to:
  /// **'{count} cleared'**
  String clearedVotes(Object count);

  /// No description provided for @confirmHazard.
  ///
  /// In en, this message translates to:
  /// **'Confirm hazard'**
  String get confirmHazard;

  /// No description provided for @markCleared.
  ///
  /// In en, this message translates to:
  /// **'Mark cleared'**
  String get markCleared;

  /// No description provided for @reportedAt.
  ///
  /// In en, this message translates to:
  /// **'Reported {date}'**
  String reportedAt(Object date);

  /// No description provided for @liveRoadRisk.
  ///
  /// In en, this message translates to:
  /// **'LIVE ROAD RISK'**
  String get liveRoadRisk;

  /// No description provided for @refreshAssessment.
  ///
  /// In en, this message translates to:
  /// **'Refresh assessment'**
  String get refreshAssessment;

  /// No description provided for @riskScore.
  ///
  /// In en, this message translates to:
  /// **'Risk score'**
  String get riskScore;

  /// No description provided for @partialRiskScore.
  ///
  /// In en, this message translates to:
  /// **'Partial risk score'**
  String get partialRiskScore;

  /// No description provided for @riskLevelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'RISK LEVEL UNAVAILABLE'**
  String get riskLevelUnavailable;

  /// No description provided for @partialScoreNoRiskLevel.
  ///
  /// In en, this message translates to:
  /// **'PARTIAL SCORE - NO RISK LEVEL'**
  String get partialScoreNoRiskLevel;

  /// No description provided for @riskAssessmentNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Risk assessment not started'**
  String get riskAssessmentNotStarted;

  /// No description provided for @riskScoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Risk score unavailable'**
  String get riskScoreUnavailable;

  /// No description provided for @assessCurrentLocationDescription.
  ///
  /// In en, this message translates to:
  /// **'Assess your current location for live road-risk information.'**
  String get assessCurrentLocationDescription;

  /// No description provided for @insufficientDataForAssessment.
  ///
  /// In en, this message translates to:
  /// **'Available data is not sufficient for a complete assessment.'**
  String get insufficientDataForAssessment;

  /// No description provided for @noAssessmentYet.
  ///
  /// In en, this message translates to:
  /// **'No assessment yet'**
  String get noAssessmentYet;

  /// No description provided for @assessmentComplete.
  ///
  /// In en, this message translates to:
  /// **'Assessment complete'**
  String get assessmentComplete;

  /// No description provided for @assessmentIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Assessment incomplete'**
  String get assessmentIncomplete;

  /// No description provided for @provisionalAssessment.
  ///
  /// In en, this message translates to:
  /// **'PROVISIONAL ASSESSMENT'**
  String get provisionalAssessment;

  /// No description provided for @dataCoverage.
  ///
  /// In en, this message translates to:
  /// **'Data coverage: {coverage} factors'**
  String dataCoverage(Object coverage);

  /// No description provided for @nearestMatchedRoad.
  ///
  /// In en, this message translates to:
  /// **'Nearest matched road: {distance} m away'**
  String nearestMatchedRoad(Object distance);

  /// No description provided for @assessingLocation.
  ///
  /// In en, this message translates to:
  /// **'Assessing location...'**
  String get assessingLocation;

  /// No description provided for @assessCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Assess Current Location'**
  String get assessCurrentLocation;

  /// No description provided for @assessmentReasons.
  ///
  /// In en, this message translates to:
  /// **'Assessment reasons'**
  String get assessmentReasons;

  /// No description provided for @dataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Data unavailable'**
  String get dataUnavailable;

  /// No description provided for @stayUpdatedWithPharos.
  ///
  /// In en, this message translates to:
  /// **'Stay Updated with Pharos'**
  String get stayUpdatedWithPharos;

  /// No description provided for @enableNotificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications to receive safety alerts.'**
  String get enableNotificationsDescription;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications Enabled'**
  String get notificationsEnabled;

  /// No description provided for @enablingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enabling Notifications...'**
  String get enablingNotifications;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @enableDeviceLocationService.
  ///
  /// In en, this message translates to:
  /// **'Please enable your device location service.'**
  String get enableDeviceLocationService;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get locationPermissionDenied;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @selectOriginOrUseGps.
  ///
  /// In en, this message translates to:
  /// **'Select an origin from the address suggestions or use GPS.'**
  String get selectOriginOrUseGps;

  /// No description provided for @selectDestinationFromSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Select a destination from the address suggestions.'**
  String get selectDestinationFromSuggestions;

  /// No description provided for @routeNumber.
  ///
  /// In en, this message translates to:
  /// **'Route {number}'**
  String routeNumber(int number);

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @assessment.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get assessment;

  /// No description provided for @scoreCoverage.
  ///
  /// In en, this message translates to:
  /// **'Score coverage'**
  String get scoreCoverage;

  /// No description provided for @scoredDistance.
  ///
  /// In en, this message translates to:
  /// **'Scored distance'**
  String get scoredDistance;

  /// No description provided for @searchingAddresses.
  ///
  /// In en, this message translates to:
  /// **'Searching addresses...'**
  String get searchingAddresses;

  /// No description provided for @routePlannerDescription.
  ///
  /// In en, this message translates to:
  /// **'Search for an address, street, area or landmark.'**
  String get routePlannerDescription;

  /// No description provided for @origin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get origin;

  /// No description provided for @useGps.
  ///
  /// In en, this message translates to:
  /// **'Use GPS'**
  String get useGps;

  /// No description provided for @searchOriginAddress.
  ///
  /// In en, this message translates to:
  /// **'Search origin address or landmark'**
  String get searchOriginAddress;

  /// No description provided for @destination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get destination;

  /// No description provided for @searchDestinationAddress.
  ///
  /// In en, this message translates to:
  /// **'Search destination address or landmark'**
  String get searchDestinationAddress;

  /// No description provided for @addressSearchAttribution.
  ///
  /// In en, this message translates to:
  /// **'Address search powered by OpenStreetMap contributors.'**
  String get addressSearchAttribution;

  /// No description provided for @calculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating...'**
  String get calculating;

  /// No description provided for @calculateRoute.
  ///
  /// In en, this message translates to:
  /// **'Calculate Route'**
  String get calculateRoute;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @openMapToSeeRoute.
  ///
  /// In en, this message translates to:
  /// **'Open the Map tab to see the route overlay.'**
  String get openMapToSeeRoute;

  /// No description provided for @reportRoadHazard.
  ///
  /// In en, this message translates to:
  /// **'Report Road Hazard'**
  String get reportRoadHazard;

  /// No description provided for @reportHazardDescription.
  ///
  /// In en, this message translates to:
  /// **'Report a hazard using GPS or manually entered coordinates.'**
  String get reportHazardDescription;

  /// No description provided for @obtainingGpsLocation.
  ///
  /// In en, this message translates to:
  /// **'Obtaining GPS location...'**
  String get obtainingGpsLocation;

  /// No description provided for @gpsAcquiredFindingAddress.
  ///
  /// In en, this message translates to:
  /// **'GPS acquired - finding address...'**
  String get gpsAcquiredFindingAddress;

  /// No description provided for @addressUnavailableGpsRetained.
  ///
  /// In en, this message translates to:
  /// **'Address unavailable - GPS coordinates retained'**
  String get addressUnavailableGpsRetained;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable.'**
  String get locationUnavailable;

  /// No description provided for @refreshLocation.
  ///
  /// In en, this message translates to:
  /// **'Refresh location'**
  String get refreshLocation;

  /// No description provided for @enterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get enterManually;

  /// No description provided for @enterHazardCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Enter hazard coordinates'**
  String get enterHazardCoordinates;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @decimalCoordinatesExample.
  ///
  /// In en, this message translates to:
  /// **'Use decimal coordinates. Example: 12.910443, 77.566675'**
  String get decimalCoordinatesExample;

  /// No description provided for @hazardType.
  ///
  /// In en, this message translates to:
  /// **'Hazard Type'**
  String get hazardType;

  /// No description provided for @landslideHazard.
  ///
  /// In en, this message translates to:
  /// **'Landslide'**
  String get landslideHazard;

  /// No description provided for @fallingRockHazard.
  ///
  /// In en, this message translates to:
  /// **'Falling Rock'**
  String get fallingRockHazard;

  /// No description provided for @roadBlockageHazard.
  ///
  /// In en, this message translates to:
  /// **'Road Blockage'**
  String get roadBlockageHazard;

  /// No description provided for @lowSeverity.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get lowSeverity;

  /// No description provided for @mediumSeverity.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get mediumSeverity;

  /// No description provided for @highSeverity.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get highSeverity;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @describeHazardHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the hazard (e.g., fallen tree at km 42)...'**
  String get describeHazardHint;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get submitting;

  /// No description provided for @submitHazardReport.
  ///
  /// In en, this message translates to:
  /// **'Submit Hazard Report'**
  String get submitHazardReport;

  /// No description provided for @mustBeLoggedInToSubmit.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to submit a report.'**
  String get mustBeLoggedInToSubmit;

  /// No description provided for @hazardReportedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Hazard reported successfully.'**
  String get hazardReportedSuccessfully;

  /// No description provided for @loginToSubmitHazard.
  ///
  /// In en, this message translates to:
  /// **'Please log in to submit a hazard report.'**
  String get loginToSubmitHazard;

  /// No description provided for @validCoordinatesError.
  ///
  /// In en, this message translates to:
  /// **'Enter valid coordinates. Latitude: -90 to 90, longitude: -180 to 180.'**
  String get validCoordinatesError;

  /// No description provided for @gpsUnavailableManual.
  ///
  /// In en, this message translates to:
  /// **'GPS location is unavailable. Use manual location instead.'**
  String get gpsUnavailableManual;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location service is disabled.'**
  String get locationServiceDisabled;

  /// No description provided for @sessionExpiredLoginAgain.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get sessionExpiredLoginAgain;

  /// No description provided for @reportLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Report limit reached. Try again later.'**
  String get reportLimitReached;

  /// No description provided for @failedSubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit report (HTTP {statusCode}).'**
  String failedSubmitReport(int statusCode);

  /// No description provided for @networkErrorTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please try again.'**
  String get networkErrorTryAgain;

  /// No description provided for @searchAddress.
  ///
  /// In en, this message translates to:
  /// **'Search address'**
  String get searchAddress;

  /// No description provided for @searchHazardAddress.
  ///
  /// In en, this message translates to:
  /// **'Search hazard address'**
  String get searchHazardAddress;

  /// No description provided for @enterRoadAreaLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter road, area or location...'**
  String get enterRoadAreaLocation;

  /// No description provided for @addressSelected.
  ///
  /// In en, this message translates to:
  /// **'Address selected'**
  String get addressSelected;

  /// No description provided for @noMatchingAddresses.
  ///
  /// In en, this message translates to:
  /// **'No matching addresses found.'**
  String get noMatchingAddresses;

  /// No description provided for @addressSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Address search failed. Please try again.'**
  String get addressSearchFailed;

  /// No description provided for @typeAtLeast3Characters.
  ///
  /// In en, this message translates to:
  /// **'Type at least 3 characters and select a suggested address.'**
  String get typeAtLeast3Characters;

  /// No description provided for @enterHazardHint.
  ///
  /// In en, this message translates to:
  /// **'Enter hazard (e.g. pothole, flooding...)'**
  String get enterHazardHint;

  /// No description provided for @hazardSuggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Suggestions, or enter your own hazard type:'**
  String get hazardSuggestionsHint;

  /// No description provided for @floodingHazard.
  ///
  /// In en, this message translates to:
  /// **'Flooding'**
  String get floodingHazard;

  /// No description provided for @fallenTreeHazard.
  ///
  /// In en, this message translates to:
  /// **'Fallen Tree'**
  String get fallenTreeHazard;

  /// No description provided for @roadCracksHazard.
  ///
  /// In en, this message translates to:
  /// **'Road Cracks'**
  String get roadCracksHazard;

  /// No description provided for @waterloggingHazard.
  ///
  /// In en, this message translates to:
  /// **'Waterlogging'**
  String get waterloggingHazard;

  /// No description provided for @damagedRoadHazard.
  ///
  /// In en, this message translates to:
  /// **'Damaged Road'**
  String get damagedRoadHazard;

  /// No description provided for @otherHazard.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherHazard;

  /// No description provided for @photoOptional.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get photoOptional;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @couldNotPreviewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not preview selected photo.'**
  String get couldNotPreviewPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photoConversionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not convert the selected photo to JPEG.'**
  String get photoConversionFailed;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Photo is larger than 5 MB after conversion. Choose a smaller image.'**
  String get photoTooLarge;

  /// No description provided for @photoPrepareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare photo'**
  String get photoPrepareFailed;

  /// No description provided for @choosePhotoRetry.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo to retry the upload.'**
  String get choosePhotoRetry;

  /// No description provided for @photoConversionMissing.
  ///
  /// In en, this message translates to:
  /// **'Photo conversion is missing. Please select the photo again.'**
  String get photoConversionMissing;

  /// No description provided for @photoSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Log in again, then retry the photo upload.'**
  String get photoSessionExpired;

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Photo upload failed'**
  String get photoUploadFailed;

  /// No description provided for @photoUploadConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Photo upload failed. Check your connection and retry.'**
  String get photoUploadConnectionFailed;

  /// No description provided for @enterHazardType.
  ///
  /// In en, this message translates to:
  /// **'Please enter a hazard type.'**
  String get enterHazardType;

  /// No description provided for @hazardTypeTooLong.
  ///
  /// In en, this message translates to:
  /// **'Hazard type must be 50 characters or fewer.'**
  String get hazardTypeTooLong;

  /// No description provided for @reportSavedSelectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Select a photo to retry its upload.'**
  String get reportSavedSelectPhoto;

  /// No description provided for @selectAddressSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Please search and select an address from the suggestions.'**
  String get selectAddressSuggestion;

  /// No description provided for @reportSavedPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Report photo upload failed. The report is saved; retry the photo upload without creating another report.'**
  String get reportSavedPhotoFailed;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'A Lighthouse for Every Journey.'**
  String get appTagline;

  /// No description provided for @liveMapTripRestored.
  ///
  /// In en, this message translates to:
  /// **'Active trip #{tripId} restored.'**
  String liveMapTripRestored(Object tripId);

  /// No description provided for @liveMapVerifyTripError.
  ///
  /// In en, this message translates to:
  /// **'Could not verify trip status: {error}'**
  String liveMapVerifyTripError(Object error);

  /// No description provided for @liveMapEnableLocation.
  ///
  /// In en, this message translates to:
  /// **'Please enable your device location service.'**
  String get liveMapEnableLocation;

  /// No description provided for @liveMapLocationPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not granted.'**
  String get liveMapLocationPermission;

  /// No description provided for @liveMapLocationUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Location updates failed: {error}'**
  String liveMapLocationUpdateError(Object error);

  /// No description provided for @liveMapAddressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Address unavailable'**
  String get liveMapAddressUnavailable;

  /// No description provided for @liveMapTripStartError.
  ///
  /// In en, this message translates to:
  /// **'Could not start trip: {error}'**
  String liveMapTripStartError(Object error);

  /// No description provided for @liveMapTripStarted.
  ///
  /// In en, this message translates to:
  /// **'Trip #{tripId} started.'**
  String liveMapTripStarted(Object tripId);

  /// No description provided for @liveMapTripEnded.
  ///
  /// In en, this message translates to:
  /// **'Trip ended successfully.'**
  String get liveMapTripEnded;

  /// No description provided for @liveMapTripEndError.
  ///
  /// In en, this message translates to:
  /// **'Could not end trip: {error}'**
  String liveMapTripEndError(Object error);

  /// No description provided for @liveMapRiskLevel.
  ///
  /// In en, this message translates to:
  /// **'Risk level: {value}'**
  String liveMapRiskLevel(Object value);

  /// No description provided for @liveMapRiskUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Risk level: Unavailable (incomplete assessment)'**
  String get liveMapRiskUnavailable;

  /// No description provided for @liveMapAssessmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Assessment: {value}'**
  String liveMapAssessmentStatus(Object value);

  /// No description provided for @liveMapDataGaps.
  ///
  /// In en, this message translates to:
  /// **'Data gaps: {gaps}'**
  String liveMapDataGaps(Object gaps);

  /// No description provided for @liveMapFindingAddress.
  ///
  /// In en, this message translates to:
  /// **'Finding your address...'**
  String get liveMapFindingAddress;

  /// No description provided for @liveMapTrackingActive.
  ///
  /// In en, this message translates to:
  /// **'Live location tracking active'**
  String get liveMapTrackingActive;

  /// No description provided for @liveMapLocationAvailable.
  ///
  /// In en, this message translates to:
  /// **'Location available'**
  String get liveMapLocationAvailable;

  /// No description provided for @liveMapCalculatedRoute.
  ///
  /// In en, this message translates to:
  /// **'CALCULATED ROUTE'**
  String get liveMapCalculatedRoute;

  /// No description provided for @liveMapDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get liveMapDistance;

  /// No description provided for @liveMapRouteRisk.
  ///
  /// In en, this message translates to:
  /// **'Risk'**
  String get liveMapRouteRisk;

  /// No description provided for @liveMapStartTrip.
  ///
  /// In en, this message translates to:
  /// **'START TRIP'**
  String get liveMapStartTrip;

  /// No description provided for @liveMapEndTrip.
  ///
  /// In en, this message translates to:
  /// **'END TRIP'**
  String get liveMapEndTrip;

  /// No description provided for @liveMapPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'PLEASE WAIT...'**
  String get liveMapPleaseWait;

  /// No description provided for @liveMapRefreshHazards.
  ///
  /// In en, this message translates to:
  /// **'Refresh community hazards'**
  String get liveMapRefreshHazards;

  /// No description provided for @liveMapHazardsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Hazards unavailable: {error}'**
  String liveMapHazardsUnavailable(Object error);

  /// No description provided for @liveMapCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get liveMapCoordinates;

  /// No description provided for @notificationLoginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Login to access your notifications.'**
  String get notificationLoginPrompt;

  /// No description provided for @notificationLoginNow.
  ///
  /// In en, this message translates to:
  /// **'Login Now'**
  String get notificationLoginNow;

  /// No description provided for @notificationReopenHint.
  ///
  /// In en, this message translates to:
  /// **'Please reopen notifications.'**
  String get notificationReopenHint;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String notificationUnread(int count);

  /// No description provided for @notificationMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationMarkAllRead;

  /// No description provided for @notificationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get notificationEmpty;

  /// No description provided for @notificationSafetyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Safety alerts will appear here.'**
  String get notificationSafetyAlerts;

  /// No description provided for @notificationMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get notificationMarkRead;

  /// No description provided for @notificationUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Could not update notifications. Please try again.'**
  String get notificationUpdateError;

  /// No description provided for @notificationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications. Please try again.'**
  String get notificationLoadError;

  /// No description provided for @invalidUserId.
  ///
  /// In en, this message translates to:
  /// **'Invalid user ID.'**
  String get invalidUserId;

  /// No description provided for @cannotBlockOwnAdmin.
  ///
  /// In en, this message translates to:
  /// **'You cannot block your own admin account.'**
  String get cannotBlockOwnAdmin;

  /// No description provided for @unblockUserQuestion.
  ///
  /// In en, this message translates to:
  /// **'Unblock this user?'**
  String get unblockUserQuestion;

  /// No description provided for @blockUserQuestion.
  ///
  /// In en, this message translates to:
  /// **'Block this user?'**
  String get blockUserQuestion;

  /// No description provided for @confirmUserBlock.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to {action} {userName}?'**
  String confirmUserBlock(String action, String userName);

  /// No description provided for @userUnblocked.
  ///
  /// In en, this message translates to:
  /// **'User unblocked.'**
  String get userUnblocked;

  /// No description provided for @userBlocked.
  ///
  /// In en, this message translates to:
  /// **'User blocked.'**
  String get userBlocked;

  /// No description provided for @administratorCreated.
  ///
  /// In en, this message translates to:
  /// **'Administrator created successfully.'**
  String get administratorCreated;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// No description provided for @createAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Create administrator'**
  String get createAdministrator;

  /// No description provided for @refreshUsers.
  ///
  /// In en, this message translates to:
  /// **'Refresh users'**
  String get refreshUsers;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @searchNameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Search name or email'**
  String get searchNameOrEmail;

  /// No description provided for @unnamedUser.
  ///
  /// In en, this message translates to:
  /// **'Unnamed user'**
  String get unnamedUser;

  /// No description provided for @noEmail.
  ///
  /// In en, this message translates to:
  /// **'No email'**
  String get noEmail;

  /// No description provided for @languageNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Language n/a'**
  String get languageNotAvailable;

  /// No description provided for @trustScore.
  ///
  /// In en, this message translates to:
  /// **'Trust: {score}'**
  String trustScore(String score);

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @passwordMinimum8.
  ///
  /// In en, this message translates to:
  /// **'Password (minimum 8 characters)'**
  String get passwordMinimum8;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @createAdminButton.
  ///
  /// In en, this message translates to:
  /// **'Create admin'**
  String get createAdminButton;

  /// No description provided for @allRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get allRoles;

  /// No description provided for @drivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get drivers;

  /// No description provided for @admins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get admins;

  /// No description provided for @allAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get allAccounts;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get noUsersFound;

  /// No description provided for @validationAdminFields.
  ///
  /// In en, this message translates to:
  /// **'Enter a name, valid email and password of at least 8 characters.'**
  String get validationAdminFields;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @safeLocationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled. Please enable GPS.'**
  String get safeLocationServicesDisabled;

  /// No description provided for @safeLocationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied. Allow location access to find nearby places.'**
  String get safeLocationPermissionDenied;

  /// No description provided for @safeLocationPermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is permanently denied. Enable it in your phone settings.'**
  String get safeLocationPermissionPermanentlyDenied;

  /// No description provided for @safeYourLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your location is not available.'**
  String get safeYourLocationUnavailable;

  /// No description provided for @safeNoDrivableRoute.
  ///
  /// In en, this message translates to:
  /// **'No drivable route was found for this place.'**
  String get safeNoDrivableRoute;

  /// No description provided for @safeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Help is closer\nthan you think.'**
  String get safeHeroTitle;

  /// No description provided for @safeHeroDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover essential services and safer support points around your journey.'**
  String get safeHeroDescription;

  /// No description provided for @safeEssentialServices.
  ///
  /// In en, this message translates to:
  /// **'ESSENTIAL SERVICES'**
  String get safeEssentialServices;

  /// No description provided for @safeSearchRadius.
  ///
  /// In en, this message translates to:
  /// **'Search radius'**
  String get safeSearchRadius;

  /// No description provided for @safeRadiusDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how far away Pharos should search for essential services.'**
  String get safeRadiusDescription;

  /// No description provided for @safeMapPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Map will appear after locating you.'**
  String get safeMapPlaceholder;

  /// No description provided for @safeFindingRoute.
  ///
  /// In en, this message translates to:
  /// **'Finding route...'**
  String get safeFindingRoute;

  /// No description provided for @safeGetDirections.
  ///
  /// In en, this message translates to:
  /// **'Get Directions'**
  String get safeGetDirections;

  /// No description provided for @safeRouteFound.
  ///
  /// In en, this message translates to:
  /// **'Route found'**
  String get safeRouteFound;

  /// No description provided for @safeNearbyResults.
  ///
  /// In en, this message translates to:
  /// **'NEARBY RESULTS'**
  String get safeNearbyResults;

  /// No description provided for @safeUnableToLoad.
  ///
  /// In en, this message translates to:
  /// **'Unable to load nearby places'**
  String get safeUnableToLoad;

  /// No description provided for @safeNoPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'No places found nearby'**
  String get safeNoPlacesFound;

  /// No description provided for @safeNoPlacesDescription.
  ///
  /// In en, this message translates to:
  /// **'Try increasing the search radius or selecting another service category.'**
  String get safeNoPlacesDescription;

  /// No description provided for @safeSearchAgain.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get safeSearchAgain;

  /// No description provided for @safeSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'Always verify service availability and contact emergency services directly when immediate assistance is required.'**
  String get safeSafetyNote;

  /// No description provided for @safeHospitals.
  ///
  /// In en, this message translates to:
  /// **'Hospitals'**
  String get safeHospitals;

  /// No description provided for @safePolice.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get safePolice;

  /// No description provided for @safeFireStations.
  ///
  /// In en, this message translates to:
  /// **'Fire stations'**
  String get safeFireStations;

  /// No description provided for @safeClinics.
  ///
  /// In en, this message translates to:
  /// **'Clinics'**
  String get safeClinics;

  /// No description provided for @safePharmacies.
  ///
  /// In en, this message translates to:
  /// **'Pharmacies'**
  String get safePharmacies;

  /// No description provided for @safeAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get safeAmbulance;

  /// No description provided for @safeMedicalAssistance.
  ///
  /// In en, this message translates to:
  /// **'Medical assistance'**
  String get safeMedicalAssistance;

  /// No description provided for @safeEmergencySupport.
  ///
  /// In en, this message translates to:
  /// **'Emergency support'**
  String get safeEmergencySupport;

  /// No description provided for @safeFireRescue.
  ///
  /// In en, this message translates to:
  /// **'Fire and rescue'**
  String get safeFireRescue;

  /// No description provided for @safeNearbyHealthcare.
  ///
  /// In en, this message translates to:
  /// **'Nearby healthcare'**
  String get safeNearbyHealthcare;

  /// No description provided for @safeMedicinesNearby.
  ///
  /// In en, this message translates to:
  /// **'Medicines nearby'**
  String get safeMedicinesNearby;

  /// No description provided for @safeEmergencyTransport.
  ///
  /// In en, this message translates to:
  /// **'Emergency transport'**
  String get safeEmergencyTransport;

  /// No description provided for @safeFindAssistance.
  ///
  /// In en, this message translates to:
  /// **'Find assistance around you'**
  String get safeFindAssistance;

  /// No description provided for @safeNearbyAssistance.
  ///
  /// In en, this message translates to:
  /// **'Your nearby assistance'**
  String get safeNearbyAssistance;

  /// No description provided for @safeRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get safeRefresh;

  /// No description provided for @safeEstimatedTravelTime.
  ///
  /// In en, this message translates to:
  /// **'estimated travel time'**
  String get safeEstimatedTravelTime;

  /// No description provided for @safeTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get safeTryAgain;

  /// No description provided for @safePlacesFoundWithin.
  ///
  /// In en, this message translates to:
  /// **'{count} places found within {radius} km'**
  String safePlacesFoundWithin(int count, String radius);

  /// No description provided for @reportPhotoLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Log in to view this report photo.'**
  String get reportPhotoLoginRequired;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Pharos Profile'**
  String get profileTitle;

  /// No description provided for @profileLoggedInMessage.
  ///
  /// In en, this message translates to:
  /// **'You are logged in to your Pharos account.'**
  String get profileLoggedInMessage;

  /// No description provided for @loggedOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You have been logged out.'**
  String get loggedOutMessage;

  /// No description provided for @logoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Logout failed: {error}'**
  String logoutFailed(Object error);

  /// No description provided for @switchToLightMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get switchToLightMode;

  /// No description provided for @switchToDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get switchToDarkMode;

  /// No description provided for @liveMapCalculateRouteFirst.
  ///
  /// In en, this message translates to:
  /// **'Calculate a route before starting a trip.'**
  String get liveMapCalculateRouteFirst;

  /// No description provided for @communityHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Roads are safer\nwhen we share.'**
  String get communityHeroTitle;

  /// No description provided for @communityHeroDescription.
  ///
  /// In en, this message translates to:
  /// **'Community-verified road updates from Pharos users.'**
  String get communityHeroDescription;

  /// No description provided for @communityExploreReports.
  ///
  /// In en, this message translates to:
  /// **'Explore reports'**
  String get communityExploreReports;

  /// No description provided for @communityAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get communityAll;

  /// No description provided for @communityActiveReports.
  ///
  /// In en, this message translates to:
  /// **'Active reports'**
  String get communityActiveReports;

  /// No description provided for @routeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan a safer journey'**
  String get routeHeroTitle;

  /// No description provided for @routeHeroDescription.
  ///
  /// In en, this message translates to:
  /// **'Compare route risk before you hit the road.'**
  String get routeHeroDescription;

  /// No description provided for @routeYourJourney.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get routeYourJourney;

  /// No description provided for @routeStartingPoint.
  ///
  /// In en, this message translates to:
  /// **'STARTING POINT'**
  String get routeStartingPoint;

  /// No description provided for @routeAssessing.
  ///
  /// In en, this message translates to:
  /// **'Assessing your route...'**
  String get routeAssessing;

  /// No description provided for @routeFindSafer.
  ///
  /// In en, this message translates to:
  /// **'Find safer routes'**
  String get routeFindSafer;

  /// No description provided for @routeAssessmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Route assessment'**
  String get routeAssessmentTitle;

  /// No description provided for @routeOptionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} options'**
  String routeOptionsCount(Object count);

  /// No description provided for @homeSafetyOverview.
  ///
  /// In en, this message translates to:
  /// **'Your safety overview'**
  String get homeSafetyOverview;

  /// No description provided for @homeCheckRoadConditions.
  ///
  /// In en, this message translates to:
  /// **'Check current road conditions and safety factors.'**
  String get homeCheckRoadConditions;

  /// No description provided for @homeYourJourney.
  ///
  /// In en, this message translates to:
  /// **'YOUR JOURNEY,'**
  String get homeYourJourney;

  /// No description provided for @homeSaferWithPharos.
  ///
  /// In en, this message translates to:
  /// **'Safer with Pharos.'**
  String get homeSaferWithPharos;

  /// No description provided for @homeRoadDecisions.
  ///
  /// In en, this message translates to:
  /// **'Make every road decision count.'**
  String get homeRoadDecisions;

  /// No description provided for @homeCommandCenter.
  ///
  /// In en, this message translates to:
  /// **'ROAD SAFETY COMMAND CENTER'**
  String get homeCommandCenter;

  /// No description provided for @homeLive.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get homeLive;

  /// No description provided for @homeExplorePharos.
  ///
  /// In en, this message translates to:
  /// **'Explore Pharos'**
  String get homeExplorePharos;

  /// No description provided for @homeExploreDescription.
  ///
  /// In en, this message translates to:
  /// **'Everything you need for a safer journey.'**
  String get homeExploreDescription;

  /// No description provided for @homePlanRoute.
  ///
  /// In en, this message translates to:
  /// **'Plan a route'**
  String get homePlanRoute;

  /// No description provided for @homeFindSaferWay.
  ///
  /// In en, this message translates to:
  /// **'Find a safer way'**
  String get homeFindSaferWay;

  /// No description provided for @homeLiveMap.
  ///
  /// In en, this message translates to:
  /// **'Live map'**
  String get homeLiveMap;

  /// No description provided for @homeExploreRoadConditions.
  ///
  /// In en, this message translates to:
  /// **'Explore road conditions'**
  String get homeExploreRoadConditions;

  /// No description provided for @homeFindNearbyHelp.
  ///
  /// In en, this message translates to:
  /// **'Find nearby help'**
  String get homeFindNearbyHelp;

  /// No description provided for @homeReportHazard.
  ///
  /// In en, this message translates to:
  /// **'Report a hazard'**
  String get homeReportHazard;

  /// No description provided for @homeHelpTravellers.
  ///
  /// In en, this message translates to:
  /// **'Help other travellers'**
  String get homeHelpTravellers;

  /// No description provided for @homeStayInLoop.
  ///
  /// In en, this message translates to:
  /// **'Stay in the loop'**
  String get homeStayInLoop;

  /// No description provided for @homeReceiveAlerts.
  ///
  /// In en, this message translates to:
  /// **'Receive important road safety alerts.'**
  String get homeReceiveAlerts;

  /// No description provided for @homeEnableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get homeEnableNotifications;

  /// No description provided for @possibleScore.
  ///
  /// In en, this message translates to:
  /// **'Possible score: {score} (up to {maximum})'**
  String possibleScore(Object score, Object maximum);

  /// No description provided for @clearAddress.
  ///
  /// In en, this message translates to:
  /// **'Clear address'**
  String get clearAddress;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin dashboard'**
  String get adminDashboard;

  /// No description provided for @adminMonitorDescription.
  ///
  /// In en, this message translates to:
  /// **'Monitor users, reports and active road hazards.'**
  String get adminMonitorDescription;

  /// No description provided for @platformMetrics.
  ///
  /// In en, this message translates to:
  /// **'Platform metrics'**
  String get platformMetrics;

  /// No description provided for @retryVerification.
  ///
  /// In en, this message translates to:
  /// **'Retry verification'**
  String get retryVerification;

  /// No description provided for @rejectReportAuditText.
  ///
  /// In en, this message translates to:
  /// **'This will mark the report as rejected. The report record will be preserved for audit purposes.'**
  String get rejectReportAuditText;

  /// No description provided for @clearReportAuditText.
  ///
  /// In en, this message translates to:
  /// **'This will mark the report as cleared and remove it from active hazards. The report record will be preserved for audit purposes.'**
  String get clearReportAuditText;

  /// No description provided for @riskSimulationTitle.
  ///
  /// In en, this message translates to:
  /// **'Risk Simulation'**
  String get riskSimulationTitle;

  /// No description provided for @riskSimulationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore synthetic road scenarios'**
  String get riskSimulationSubtitle;

  /// No description provided for @simulationOnlyWarning.
  ///
  /// In en, this message translates to:
  /// **'SIMULATION ONLY ? Results use synthetic test data. They are not live road assessments or verified incidents.'**
  String get simulationOnlyWarning;

  /// No description provided for @chooseScenario.
  ///
  /// In en, this message translates to:
  /// **'Choose a scenario'**
  String get chooseScenario;

  /// No description provided for @noSimulationScenarios.
  ///
  /// In en, this message translates to:
  /// **'No simulation scenarios are available.'**
  String get noSimulationScenarios;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @simulationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load simulation data. Check your connection and try again.'**
  String get simulationLoadError;

  /// No description provided for @simulatedAssessment.
  ///
  /// In en, this message translates to:
  /// **'SIMULATED ASSESSMENT'**
  String get simulatedAssessment;

  /// No description provided for @recalculateScenario.
  ///
  /// In en, this message translates to:
  /// **'Recalculate scenario'**
  String get recalculateScenario;

  /// No description provided for @selectedScenario.
  ///
  /// In en, this message translates to:
  /// **'Selected scenario'**
  String get selectedScenario;

  /// No description provided for @incompleteAssessment.
  ///
  /// In en, this message translates to:
  /// **'INCOMPLETE ASSESSMENT'**
  String get incompleteAssessment;

  /// No description provided for @assessmentStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Assessment status'**
  String get assessmentStatusLabel;

  /// No description provided for @statusComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get statusComplete;

  /// No description provided for @statusIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get statusIncomplete;

  /// No description provided for @riskFactorBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Risk factor breakdown'**
  String get riskFactorBreakdown;

  /// No description provided for @missingDataLabel.
  ///
  /// In en, this message translates to:
  /// **'Missing data'**
  String get missingDataLabel;

  /// No description provided for @scenarioLocation.
  ///
  /// In en, this message translates to:
  /// **'Scenario location'**
  String get scenarioLocation;

  /// No description provided for @noCoordinatesProvided.
  ///
  /// In en, this message translates to:
  /// **'No coordinates provided'**
  String get noCoordinatesProvided;

  /// No description provided for @artificialCoordinatesWarning.
  ///
  /// In en, this message translates to:
  /// **'Coordinates are artificial and unverified.'**
  String get artificialCoordinatesWarning;

  /// No description provided for @factorHeavyRain.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain'**
  String get factorHeavyRain;

  /// No description provided for @factorLandslideHistory.
  ///
  /// In en, this message translates to:
  /// **'Historical landslide hazard'**
  String get factorLandslideHistory;

  /// No description provided for @factorSteepSlope.
  ///
  /// In en, this message translates to:
  /// **'Steep slope'**
  String get factorSteepSlope;

  /// No description provided for @factorRecentHazardReport.
  ///
  /// In en, this message translates to:
  /// **'Recent hazard report'**
  String get factorRecentHazardReport;

  /// No description provided for @factorHeavyTraffic.
  ///
  /// In en, this message translates to:
  /// **'Heavy traffic'**
  String get factorHeavyTraffic;

  /// No description provided for @factorLowVisibility.
  ///
  /// In en, this message translates to:
  /// **'Low visibility'**
  String get factorLowVisibility;

  /// No description provided for @factorPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get factorPresent;

  /// No description provided for @factorNotDetected.
  ///
  /// In en, this message translates to:
  /// **'Not detected'**
  String get factorNotDetected;

  /// No description provided for @factorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get factorUnknown;

  /// No description provided for @riskLevelGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get riskLevelGreen;

  /// No description provided for @riskLevelYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get riskLevelYellow;

  /// No description provided for @riskLevelOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get riskLevelOrange;

  /// No description provided for @riskLevelRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get riskLevelRed;

  /// No description provided for @scenarioSafe001.
  ///
  /// In en, this message translates to:
  /// **'All risk factors are known and inactive'**
  String get scenarioSafe001;

  /// No description provided for @scenarioRain001.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain only'**
  String get scenarioRain001;

  /// No description provided for @scenarioLandslide001.
  ///
  /// In en, this message translates to:
  /// **'Historical landslide hazard only'**
  String get scenarioLandslide001;

  /// No description provided for @scenarioSlope001.
  ///
  /// In en, this message translates to:
  /// **'Steep slope only'**
  String get scenarioSlope001;

  /// No description provided for @scenarioReport001.
  ///
  /// In en, this message translates to:
  /// **'Recent hazard report only'**
  String get scenarioReport001;

  /// No description provided for @scenarioTraffic001.
  ///
  /// In en, this message translates to:
  /// **'Heavy traffic only'**
  String get scenarioTraffic001;

  /// No description provided for @scenarioVisibility001.
  ///
  /// In en, this message translates to:
  /// **'Low visibility only'**
  String get scenarioVisibility001;

  /// No description provided for @scenarioCombined001.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain, steep slope, and heavy traffic'**
  String get scenarioCombined001;

  /// No description provided for @scenarioCombined002.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain and recent hazard report'**
  String get scenarioCombined002;

  /// No description provided for @scenarioCombined003.
  ///
  /// In en, this message translates to:
  /// **'All six risk factors active; score is capped'**
  String get scenarioCombined003;

  /// No description provided for @scenarioUnknown001.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain known; traffic observation missing'**
  String get scenarioUnknown001;

  /// No description provided for @scenarioUnknown002.
  ///
  /// In en, this message translates to:
  /// **'All observations missing'**
  String get scenarioUnknown002;

  /// No description provided for @syntheticScenarioNumber.
  ///
  /// In en, this message translates to:
  /// **'Synthetic controlled risk scenario {number}'**
  String syntheticScenarioNumber(String number);

  /// No description provided for @reportHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'See something unsafe?\nReport it.'**
  String get reportHeroTitle;

  /// No description provided for @reportHeroDescription.
  ///
  /// In en, this message translates to:
  /// **'Your report helps other travellers make safer decisions.'**
  String get reportHeroDescription;

  /// No description provided for @reportLocationSection.
  ///
  /// In en, this message translates to:
  /// **'01  Hazard location'**
  String get reportLocationSection;

  /// No description provided for @reportLocationSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose GPS or search for the exact location.'**
  String get reportLocationSectionHint;

  /// No description provided for @reportGettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Getting your location'**
  String get reportGettingLocation;

  /// No description provided for @reportGpsAcquired.
  ///
  /// In en, this message translates to:
  /// **'GPS location acquired'**
  String get reportGpsAcquired;

  /// No description provided for @reportGpsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GPS location unavailable'**
  String get reportGpsUnavailable;

  /// No description provided for @reportPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get reportPleaseWait;

  /// No description provided for @reportFindingAddress.
  ///
  /// In en, this message translates to:
  /// **'Finding readable address...'**
  String get reportFindingAddress;

  /// No description provided for @reportManualLocationHint.
  ///
  /// In en, this message translates to:
  /// **'You can search manually instead.'**
  String get reportManualLocationHint;

  /// No description provided for @reportAddressSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search road, area or landmark...'**
  String get reportAddressSearchHint;

  /// No description provided for @reportAddressSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 3 characters and select a suggested address.'**
  String get reportAddressSelectionHint;

  /// No description provided for @reportHazardSection.
  ///
  /// In en, this message translates to:
  /// **'02  Identify the hazard'**
  String get reportHazardSection;

  /// No description provided for @reportHazardSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a suggested type or enter your own.'**
  String get reportHazardSectionHint;

  /// No description provided for @reportHazardExampleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. pothole, flooding, fallen tree'**
  String get reportHazardExampleHint;

  /// No description provided for @reportSeveritySection.
  ///
  /// In en, this message translates to:
  /// **'03  How serious is it?'**
  String get reportSeveritySection;

  /// No description provided for @reportSeveritySectionHint.
  ///
  /// In en, this message translates to:
  /// **'Select the severity that best describes the situation.'**
  String get reportSeveritySectionHint;

  /// No description provided for @reportDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'04  Add more details'**
  String get reportDetailsSection;

  /// No description provided for @reportDetailsSectionHint.
  ///
  /// In en, this message translates to:
  /// **'A short description can help other road users.'**
  String get reportDetailsSectionHint;

  /// No description provided for @reportDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened and any road impact...'**
  String get reportDescriptionHint;

  /// No description provided for @reportPhotoSection.
  ///
  /// In en, this message translates to:
  /// **'05  Add a photo'**
  String get reportPhotoSection;

  /// No description provided for @reportPhotoSectionHint.
  ///
  /// In en, this message translates to:
  /// **'A photo is optional but can help verify the hazard.'**
  String get reportPhotoSectionHint;

  /// No description provided for @adminDashTotalUsers.
  ///
  /// In en, this message translates to:
  /// **'Total users'**
  String get adminDashTotalUsers;

  /// No description provided for @adminDashBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get adminDashBlockedUsers;

  /// No description provided for @adminDashTotalReports.
  ///
  /// In en, this message translates to:
  /// **'Total reports'**
  String get adminDashTotalReports;

  /// No description provided for @adminDashActiveReports.
  ///
  /// In en, this message translates to:
  /// **'Active reports'**
  String get adminDashActiveReports;

  /// No description provided for @adminDashClearedReports.
  ///
  /// In en, this message translates to:
  /// **'Cleared reports'**
  String get adminDashClearedReports;

  /// No description provided for @adminDashActiveHazards.
  ///
  /// In en, this message translates to:
  /// **'Active hazards'**
  String get adminDashActiveHazards;

  /// No description provided for @adminDashSuspiciousReports.
  ///
  /// In en, this message translates to:
  /// **'Suspicious reports'**
  String get adminDashSuspiciousReports;

  /// No description provided for @adminDashNoSuspiciousReports.
  ///
  /// In en, this message translates to:
  /// **'No suspicious reports to review.'**
  String get adminDashNoSuspiciousReports;

  /// No description provided for @adminDashNoActiveHazards.
  ///
  /// In en, this message translates to:
  /// **'No active hazards found.'**
  String get adminDashNoActiveHazards;

  /// No description provided for @adminDashStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminDashStatusLabel;

  /// No description provided for @adminDashReporterLabel.
  ///
  /// In en, this message translates to:
  /// **'Reporter'**
  String get adminDashReporterLabel;

  /// No description provided for @adminDashConfirmVotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm votes'**
  String get adminDashConfirmVotesLabel;

  /// No description provided for @adminDashClearVotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear votes'**
  String get adminDashClearVotesLabel;

  /// No description provided for @adminDashCoordinatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get adminDashCoordinatesLabel;

  /// No description provided for @adminDashUnknownReport.
  ///
  /// In en, this message translates to:
  /// **'Unknown report'**
  String get adminDashUnknownReport;

  /// No description provided for @adminDashRoadHazard.
  ///
  /// In en, this message translates to:
  /// **'Road hazard'**
  String get adminDashRoadHazard;

  /// No description provided for @adminUserDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get adminUserDriver;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'kn'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
