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
