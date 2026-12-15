///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsEnUs extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEnUs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.enUs,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en-US>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEnUs _root = this; // ignore: unused_field

	@override 
	TranslationsEnUs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEnUs(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$newFeatures$en_US newFeatures = _Translations$newFeatures$en_US._(_root);
	@override late final _Translations$whatsNew$en_US whatsNew = _Translations$whatsNew$en_US._(_root);
	@override late final _Translations$campusMap$en_US campusMap = _Translations$campusMap$en_US._(_root);
	@override late final _Translations$preferences$en_US preferences = _Translations$preferences$en_US._(_root);
	@override late final _Translations$general$en_US general = _Translations$general$en_US._(_root);
	@override late final _Translations$errors$en_US errors = _Translations$errors$en_US._(_root);
	@override late final _Translations$intro$en_US intro = _Translations$intro$en_US._(_root);
	@override late final _Translations$login$en_US login = _Translations$login$en_US._(_root);
	@override late final _Translations$nav$en_US nav = _Translations$nav$en_US._(_root);
	@override late final _Translations$portal$en_US portal = _Translations$portal$en_US._(_root);
	@override late final _Translations$home$en_US home = _Translations$home$en_US._(_root);
	@override late final _Translations$studentUnion$en_US studentUnion = _Translations$studentUnion$en_US._(_root);
	@override late final _Translations$score$en_US score = _Translations$score$en_US._(_root);
	@override late final _Translations$calendar$en_US calendar = _Translations$calendar$en_US._(_root);
	@override late final _Translations$courseTable$en_US courseTable = _Translations$courseTable$en_US._(_root);
	@override late final _Translations$courseDetail$en_US courseDetail = _Translations$courseDetail$en_US._(_root);
	@override late final _Translations$iSchoolPlus$en_US iSchoolPlus = _Translations$iSchoolPlus$en_US._(_root);
	@override late final _Translations$profile$en_US profile = _Translations$profile$en_US._(_root);
	@override late final _Translations$scanner$en_US scanner = _Translations$scanner$en_US._(_root);
	@override late final _Translations$ntutWifi$en_US ntutWifi = _Translations$ntutWifi$en_US._(_root);
	@override late final _Translations$kioskLogin$en_US kioskLogin = _Translations$kioskLogin$en_US._(_root);
	@override late final _Translations$enrollmentStatus$en_US enrollmentStatus = _Translations$enrollmentStatus$en_US._(_root);
	@override late final _Translations$about$en_US about = _Translations$about$en_US._(_root);
	@override late final _Translations$forceUpdate$en_US forceUpdate = _Translations$forceUpdate$en_US._(_root);
	@override late final _Translations$regedit$en_US regedit = _Translations$regedit$en_US._(_root);
	@override late final _Translations$changePassword$en_US changePassword = _Translations$changePassword$en_US._(_root);
}

// Path: newFeatures
class _Translations$newFeatures$en_US extends Translations$newFeatures$zh_TW {
	_Translations$newFeatures$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$newFeatures$campusWifi$en_US campusWifi = _Translations$newFeatures$campusWifi$en_US._(_root);
	@override late final _Translations$newFeatures$androidWidget$en_US androidWidget = _Translations$newFeatures$androidWidget$en_US._(_root);
	@override late final _Translations$newFeatures$campusMap$en_US campusMap = _Translations$newFeatures$campusMap$en_US._(_root);
	@override late final _Translations$newFeatures$materialDownload$en_US materialDownload = _Translations$newFeatures$materialDownload$en_US._(_root);
	@override late final _Translations$newFeatures$ntutSu$en_US ntutSu = _Translations$newFeatures$ntutSu$en_US._(_root);
}

// Path: whatsNew
class _Translations$whatsNew$en_US extends Translations$whatsNew$zh_TW {
	_Translations$whatsNew$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'What\'s New';
	@override String get announcement => 'TAT has new features';
	@override String get view => 'View';
	@override String get gotIt => 'Got it';
	@override late final _Translations$whatsNew$viewOnGitHub$en_US viewOnGitHub = _Translations$whatsNew$viewOnGitHub$en_US._(_root);
}

// Path: campusMap
class _Translations$campusMap$en_US extends Translations$campusMap$zh_TW {
	_Translations$campusMap$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Campus Map';
	@override String get selectBuilding => 'Select a building';
	@override String get search => 'Search';
	@override String get searchHint => 'Building, room name or number';
	@override String searchResults({required Object count}) => 'Found ${count} locations';
	@override String get searchSuggestions => 'Suggested locations';
	@override String searchBuilding({required Object code}) => 'Building · ${code}';
	@override String get noResults => 'No matching locations. Try another name or number.';
	@override String get searchFailed => 'Search failed. Check your connection and try again.';
	@override String get locationUnavailable => 'This location has no available map data.';
	@override String get loadFailed => 'Map data could not be loaded. Check your connection and try again.';
	@override String get refresh => 'Refresh map data';
	@override String get resetOrientation => 'Reset map orientation';
	@override String get shareSpace => 'Share map space';
	@override String get roomDetails => 'Space details';
	@override String get copyId => 'Copy ID';
	@override String get copyDetails => 'Copy details';
	@override String get copyDart => 'Copy Dart';
	@override String get close => 'Close';
	@override late final _Translations$campusMap$facility$en_US facility = _Translations$campusMap$facility$en_US._(_root);
	@override Map<String, String> get campusNames => {
		'1': 'West Campus',
		'2': 'East Campus',
		'3': 'South Campus',
		'4': 'Linsen North Road Campus',
		'5': 'Jianguo Brewery Campus',
	};
	@override Map<String, String> get buildingNames => {
		'A1T': '1st Academic',
		'A2T': '2nd Academic',
		'A3T': '3rd Academic',
		'A4T': '4th Academic',
		'A5T': '5th Academic/Biotech & Alumnus Associaltion',
		'A6T': '6th Academic',
		'AC': 'Yi-Da Corridor',
		'AD': 'Administration Building',
		'AM': 'Pioneer International R&D',
		'B1D': 'Student Dormitory 1',
		'B2D': 'Student Dormitory 2',
		'BA': 'Measuring Vat Room',
		'BB': 'Green Building',
		'BC': 'Red Building',
		'BD': 'Air Compressor Room',
		'BE': 'Water Pump Room',
		'BF': 'Beer Storage Room',
		'BG': 'Refrigeration and Power Distribution Room',
		'BH': 'Brewing Building',
		'BI': 'Water Treatment Room',
		'BJ': 'Guardhouse',
		'BK': 'Boiler Room',
		'BL': 'Mashing Building',
		'BM': 'Power Distribution Room',
		'BN': 'New Fermentation and Storage Building',
		'BO': 'Reception Room',
		'BP': 'Boiler Room II',
		'BQ': 'Refrigeration Room',
		'BR': 'Boiler Room I',
		'BS': 'Beer Storage Building',
		'BT': 'Outdoor Fermentation Tanks',
		'BU': 'Pump Room',
		'CB': 'Integrated Technology Complex',
		'CE': 'Civil Engineering',
		'CH': 'Chemistry Building',
		'CK': 'Student Activity Center',
		'CM': 'Chemical Engineering',
		'DB': 'Design Building',
		'EL': 'Everlight Building',
		'GB': 'General Studies',
		'GH': 'Guanghua Building',
		'GR': 'Ecology Cabin',
		'HR': 'Hong-Yue Technology Research',
		'LB': 'Library',
		'LY': 'Lung-Yu Technology',
		'ME': 'Molecular Science and Engineering',
		'MR': 'Materials and Mineral Resources Engineering',
		'RB': 'Red House',
		'SE': 'Zhongxiao East Road Guardhouse',
		'SS': 'Xinsheng South Road Guardhouse',
		'SY': 'Sun Yat-Sen Memorial Hall',
	};
}

// Path: preferences
class _Translations$preferences$en_US extends Translations$preferences$zh_TW {
	_Translations$preferences$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$preferences$startWithCourseTable$en_US startWithCourseTable = _Translations$preferences$startWithCourseTable$en_US._(_root);
	@override String get darkMode => 'Dark Mode';
	@override late final _Translations$preferences$themeMode$en_US themeMode = _Translations$preferences$themeMode$en_US._(_root);
	@override late final _Translations$preferences$language$en_US language = _Translations$preferences$language$en_US._(_root);
	@override String get managed => 'This setting is managed by the system and cannot be changed right now.';
	@override String get loadFailed => 'Unable to load preferences';
	@override String get saveFailed => 'Unable to save preferences. Please try again later.';
}

// Path: general
class _Translations$general$en_US extends Translations$general$zh_TW {
	_Translations$general$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get appTitle => 'Project Tattoo';
	@override String get notImplemented => 'Not implemented';
	@override String get dataDisclaimer => 'For reference only';
	@override String get student => 'Student';
	@override String get unknown => 'Unknown';
	@override String get notLoggedIn => 'Not logged in';
	@override String get copy => 'Copy Object';
	@override String get copied => 'Copied';
	@override String get copiedToClipboard => 'Copied to clipboard';
	@override String get copyToClipboardFailed => 'Failed to copy to clipboard';
	@override String get back => 'Back';
	@override String get ok => 'OK';
	@override String get cancel => 'Cancel';
	@override String get retry => 'Retry';
}

// Path: errors
class _Translations$errors$en_US extends Translations$errors$zh_TW {
	_Translations$errors$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get occurred => 'An error occurred';
	@override String get unexpected => 'An unexpected error occurred';
	@override String get networkError => 'Network error occurred';
	@override String get flutterError => 'A Flutter error occurred';
	@override String get asyncError => 'An async error occurred';
	@override String get sessionExpired => 'Session expired. Please sign in again.';
	@override String get credentialsInvalid => 'Credentials are no longer valid. Please sign in again.';
	@override String get connectionFailed => 'Cannot connect to the server. Please check your network connection.';
}

// Path: intro
class _Translations$intro$en_US extends Translations$intro$zh_TW {
	_Translations$intro$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$intro$features$en_US features = _Translations$intro$features$en_US._(_root);
	@override String get developedBy => 'Developed by NTUT NPC Club\nAll information is for reference only. Please refer to the official university system.';
	@override String get kContinue => 'Continue';
}

// Path: login
class _Translations$login$en_US extends Translations$login$zh_TW {
	_Translations$login$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get welcomeLine1 => 'Welcome to';
	@override String get welcomeLine2 => 'Campus Life';
	@override TextSpan instruction({required InlineSpanBuilder portalLink}) => TextSpan(children: [
		const TextSpan(text: 'Sign in with your '),
		portalLink('NTUT Portal'),
		const TextSpan(text: ' account credentials.'),
	]);
	@override String get studentId => 'Student ID';
	@override String get password => 'Password';
	@override String get loginButton => 'Sign In';
	@override TextSpan privacyNotice({required InlineSpanBuilder privacyPolicy}) => TextSpan(children: [
		const TextSpan(text: 'Your credentials are stored securely on your device\nBy signing in, you agree to our '),
		privacyPolicy('Privacy Policy'),
		const TextSpan(text: '.'),
	]);
	@override late final _Translations$login$errors$en_US errors = _Translations$login$errors$en_US._(_root);
}

// Path: nav
class _Translations$nav$en_US extends Translations$nav$zh_TW {
	_Translations$nav$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get home => 'Home';
	@override String get courseTable => 'Courses';
	@override String get scores => 'Scores';
	@override String get portal => 'Portals';
	@override String get calendar => 'Calendar';
	@override String get profile => 'Me';
	@override String get vote => 'Vote Login';
}

// Path: portal
class _Translations$portal$en_US extends Translations$portal$zh_TW {
	_Translations$portal$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get sourceNotice => 'This feature is still under development and may change significantly.';
	@override String get openPortal => 'Open Campus Portal';
	@override String get empty => 'No information systems are currently available.';
	@override String get favorites => 'My Favorites';
	@override String get addFavorite => 'Add to favorites';
	@override String get removeFavorite => 'Remove from favorites';
}

// Path: home
class _Translations$home$en_US extends Translations$home$zh_TW {
	_Translations$home$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get courseScheduleLoadFailed => 'Failed to load course schedule';
	@override String get coursesEnded => 'Today\'s classes are over';
	@override String get noCoursesToday => 'No classes today';
	@override String get previousDay => 'View previous class day';
	@override String get today => 'Today';
	@override String get tomorrow => 'Tomorrow';
	@override String get yesterday => 'Yesterday';
	@override String weekday({required Object day}) => '${day}';
	@override late final _Translations$home$courseStatus$en_US courseStatus = _Translations$home$courseStatus$en_US._(_root);
	@override String get campusWifi => 'Connect to Campus Wi-Fi';
	@override late final _Translations$home$about$en_US about = _Translations$home$about$en_US._(_root);
}

// Path: studentUnion
class _Translations$studentUnion$en_US extends Translations$studentUnion$zh_TW {
	_Translations$studentUnion$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Student Union';
	@override String get description => 'Student rights and campus resources';
	@override String get campusAffairsFeedback => 'Campus Affairs Feedback Form';
	@override String get studentRightsCaseTracker => 'Student Rights Case Tracker';
	@override String get studentCouncilMeetingDocuments => 'Student Council Meeting Documents';
	@override String get upcomingSchoolPolicies => 'Upcoming School Policies';
}

// Path: score
class _Translations$score$en_US extends Translations$score$zh_TW {
	_Translations$score$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get loadFailed => 'Failed to load scores';
	@override String get refreshFailed => 'Failed to refresh scores';
	@override String get noRecords => 'No score records found';
	@override String get noScoresThisSemester => 'No scores for this semester';
	@override String courseNumber({required Object number, required Object code}) => 'No: ${number}  Code: ${code}';
	@override String get none => 'N/A';
	@override late final _Translations$score$summary$en_US summary = _Translations$score$summary$en_US._(_root);
	@override late final _Translations$score$ranking$en_US ranking = _Translations$score$ranking$en_US._(_root);
	@override late final _Translations$score$status$en_US status = _Translations$score$status$en_US._(_root);
}

// Path: calendar
class _Translations$calendar$en_US extends Translations$calendar$zh_TW {
	_Translations$calendar$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get today => 'Today';
}

// Path: courseTable
class _Translations$courseTable$en_US extends Translations$courseTable$zh_TW {
	_Translations$courseTable$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get notFound => 'Course table not found';
	@override String get unscheduled => 'Unscheduled Courses';
	@override late final _Translations$courseTable$detail$en_US detail = _Translations$courseTable$detail$en_US._(_root);
	@override late final _Translations$courseTable$summary$en_US summary = _Translations$courseTable$summary$en_US._(_root);
	@override late final _Translations$courseTable$actions$en_US actions = _Translations$courseTable$actions$en_US._(_root);
	@override Map<String, String> get dayOfWeek => {
		'sunday': 'Sun',
		'monday': 'Mon',
		'tuesday': 'Tue',
		'wednesday': 'Wed',
		'thursday': 'Thu',
		'friday': 'Fri',
		'saturday': 'Sat',
	};
	@override Map<String, String> get dayOfWeekLong => {
		'sunday': 'Sunday',
		'monday': 'Monday',
		'tuesday': 'Tuesday',
		'wednesday': 'Wednesday',
		'thursday': 'Thursday',
		'friday': 'Friday',
		'saturday': 'Saturday',
	};
}

// Path: courseDetail
class _Translations$courseDetail$en_US extends Translations$courseDetail$zh_TW {
	_Translations$courseDetail$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$courseDetail$infoCard$en_US infoCard = _Translations$courseDetail$infoCard$en_US._(_root);
}

// Path: iSchoolPlus
class _Translations$iSchoolPlus$en_US extends Translations$iSchoolPlus$zh_TW {
	_Translations$iSchoolPlus$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$iSchoolPlus$network$en_US network = _Translations$iSchoolPlus$network$en_US._(_root);
}

// Path: profile
class _Translations$profile$en_US extends Translations$profile$zh_TW {
	_Translations$profile$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get dataDisclaimer => 'Reference only. Not official.';
	@override late final _Translations$profile$passwordExpiry$en_US passwordExpiry = _Translations$profile$passwordExpiry$en_US._(_root);
	@override late final _Translations$profile$sections$en_US sections = _Translations$profile$sections$en_US._(_root);
	@override late final _Translations$profile$options$en_US options = _Translations$profile$options$en_US._(_root);
	@override String get logoutFailed => 'Failed to sign out. Please try again.';
	@override late final _Translations$profile$avatar$en_US avatar = _Translations$profile$avatar$en_US._(_root);
	@override late final _Translations$profile$dangerZone$en_US dangerZone = _Translations$profile$dangerZone$en_US._(_root);
}

// Path: scanner
class _Translations$scanner$en_US extends Translations$scanner$zh_TW {
	_Translations$scanner$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'QR Code Login';
	@override String get scanInstruction => 'Place the QR code in the box';
	@override String get loginIStudy => 'Login to iSchool Plus';
	@override String get success => 'Login successful';
	@override String get failed => 'Login failed';
	@override String get processing => 'Processing…';
	@override String get loggingIn => 'Logging in…';
	@override String get permissionDenied => 'Camera permission required to scan QR codes';
	@override String get permissionDeniedDescription => 'Please enable camera access in your device settings and try again.';
	@override String get cameraError => 'Unable to start the camera. Please check your hardware or try again later.';
	@override Map<String, String> get errors => {
		'201': 'Mobile login required',
		'202': 'Error occurred. Please go to "Home" and click "Outside school login"',
		'203': 'You are already logged in',
		'204': 'The QR code session has ended. Please refresh the page.',
		'205': 'Already logged in. Log out from the portal first to switch users.',
		'206': 'The QR code has expired. Please refresh the page on your computer.',
		'unknown': 'Login failed. Please check the QR code or refresh the page.',
	};
	@override String get howTo => 'Open i.ntut.club on your computer and select QR code login';
	@override late final _Translations$scanner$guide$en_US guide = _Translations$scanner$guide$en_US._(_root);
	@override String get invalidUrl => 'Invalid URL';
}

// Path: ntutWifi
class _Translations$ntutWifi$en_US extends Translations$ntutWifi$zh_TW {
	_Translations$ntutWifi$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get manualOnlyPermission => 'NTUT-802.1X can currently only be set up manually.';
	@override String get compatAvailablePermission => 'Wi-Fi can be set up using compatibility mode. Allow TAT to control Wi-Fi to use network suggestions.';
	@override String get compatSavedPermission => 'Wi-Fi was last set up using compatibility mode. Allow TAT to control Wi-Fi to use network suggestions.';
	@override String get manualUpdateRequired => 'TAT cannot update your Wi-Fi configuration. Update it manually in system Wi-Fi settings.';
	@override String get accountLockoutWarning => 'After changing your portal password, promptly update the Wi-Fi password on all your devices to avoid locking your account.';
	@override String get openPermissionSettingsFailed => 'Unable to open permission settings';
	@override String get permissionRequired => 'Allow TAT to control Wi-Fi for automatic setup, or follow the manual guide below.';
	@override String get connectTitle => 'Connect to campus WiFi';
	@override String get description => 'Follow the manual connection guide below, or use the button at the bottom to set up NTUT-802.1X automatically.';
	@override String get addConfiguration => 'Enable auto-join';
	@override String get removeConfiguration => 'Remove auto-join configuration';
	@override late final _Translations$ntutWifi$autoSetup$en_US autoSetup = _Translations$ntutWifi$autoSetup$en_US._(_root);
	@override late final _Translations$ntutWifi$setupFeedback$en_US setupFeedback = _Translations$ntutWifi$setupFeedback$en_US._(_root);
	@override late final _Translations$ntutWifi$manualGuide$en_US manualGuide = _Translations$ntutWifi$manualGuide$en_US._(_root);
	@override String get title => 'NTUT-802.1X';
	@override String get entryDescription => 'Automatically add NTUT-802.1X with your saved portal credentials';
	@override String get intro => 'Add NTUT-802.1X with your saved portal credentials.';
	@override String get accountHint => 'Use your student or staff ID directly. Do not append @ntut.edu.tw.';
	@override String androidVersion({required Object sdkInt}) => 'Android API ${sdkInt}';
	@override String get unsupportedPlatform => 'This device only supports manual setup. Follow the guide below to connect to campus Wi-Fi.';
	@override String get notLoggedIn => 'Sign in to use your portal credentials.';
	@override String get credentialsMissing => 'Sign in again to save your portal password.';
	@override String get olderAndroidWarning => 'Field names may differ on Android 10 and 11.';
	@override String get copyFailed => 'Copy failed';
	@override String get openSettingsFailed => 'Unable to open Wi-Fi settings';
	@override String get openPanelFailed => 'Unable to open the Wi-Fi quick panel';
	@override String get systemCertificatesHint => 'Uses system certificates, domain ntut.edu.tw, and PEAP/GTC.';
	@override String get automaticProvisionUnavailable => 'Use the manual settings below.';
	@override String get compatModeSavedHint => 'Wi-Fi was last set up using compatibility mode.';
	@override String get compatUpdateRequired => 'Your portal credentials changed. Set up Wi-Fi again to update them.';
	@override String get suggestionFallbackRequired => 'Automatic setup did not finish. Try again or follow the manual guide below.';
	@override String get legacyManualOnly => 'This Android version only supports manual setup. Follow the guide below to connect to campus Wi-Fi.';
	@override late final _Translations$ntutWifi$removal$en_US removal = _Translations$ntutWifi$removal$en_US._(_root);
	@override late final _Translations$ntutWifi$ios$en_US ios = _Translations$ntutWifi$ios$en_US._(_root);
	@override late final _Translations$ntutWifi$sections$en_US sections = _Translations$ntutWifi$sections$en_US._(_root);
	@override late final _Translations$ntutWifi$actions$en_US actions = _Translations$ntutWifi$actions$en_US._(_root);
	@override late final _Translations$ntutWifi$fields$en_US fields = _Translations$ntutWifi$fields$en_US._(_root);
	@override late final _Translations$ntutWifi$fieldValues$en_US fieldValues = _Translations$ntutWifi$fieldValues$en_US._(_root);
	@override late final _Translations$ntutWifi$fallbackSteps$en_US fallbackSteps = _Translations$ntutWifi$fallbackSteps$en_US._(_root);
	@override late final _Translations$ntutWifi$provisioning$en_US provisioning = _Translations$ntutWifi$provisioning$en_US._(_root);
	@override late final _Translations$ntutWifi$compatPrompt$en_US compatPrompt = _Translations$ntutWifi$compatPrompt$en_US._(_root);
}

// Path: kioskLogin
class _Translations$kioskLogin$en_US extends Translations$kioskLogin$zh_TW {
	_Translations$kioskLogin$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get qrCode => 'login QR code';
	@override String get refresh => 'Regenerate';
	@override String get notice => 'Use the iPad at the voting venue to scan this QR code.\nTo protect your privacy, do not share this QR code with anyone.';
	@override String get loadFailed => 'Unable to generate the login code. Please try again later.';
	@override String get invalidSsoUrl => 'The login URL is invalid. Unable to generate the login code.';
}

// Path: enrollmentStatus
class _Translations$enrollmentStatus$en_US extends Translations$enrollmentStatus$zh_TW {
	_Translations$enrollmentStatus$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get learning => 'Enrolled';
	@override String get leaveOfAbsence => 'Leave of Absence';
	@override String get droppedOut => 'Dropped Out';
	@override String get graduated => 'Graduated';
}

// Path: about
class _Translations$about$en_US extends Translations$about$zh_TW {
	_Translations$about$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get description => 'Project Tattoo (TAT) is an unofficial campus life assistant for National Taipei University of Technology (NTUT). Our goal is to provide a better student experience through a modern and user-friendly interface.';
	@override String get developers => 'Developers';
	@override String get helpTranslate => 'Help us translate TAT!';
	@override String get viewSource => 'View source code and contributions';
	@override String get relatedLinks => 'Related Links';
	@override String get privacyPolicy => 'Privacy Policy';
	@override String get privacyPolicyUrl => 'https://github.com/NTUT-NPC/tattoo/blob/main/PRIVACY.md';
	@override String get viewPrivacyPolicy => 'View our privacy policy';
	@override String get openSourceLicenses => 'Open Source Licenses';
	@override String get viewOpenSourceLicenses => 'TAT\'s implementation is made possible by the open source community';
	@override String get copyright => '© 2025 NTUT Programming Club\nLicensed under the GNU GPL v3.0';
}

// Path: forceUpdate
class _Translations$forceUpdate$en_US extends Translations$forceUpdate$zh_TW {
	_Translations$forceUpdate$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Update Available';
	@override String get message => 'Please update to the latest version to continue using TAT.';
	@override String requiredVersion({required Object version}) => 'Version ${version}';
	@override String get updateButton => 'Update Now';
	@override String get later => 'Later';
	@override String get view => 'View';
	@override String get isForced => 'This update is required.';
}

// Path: regedit
class _Translations$regedit$en_US extends Translations$regedit$zh_TW {
	_Translations$regedit$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Registry Editor';
	@override String get fetch => 'Fetch from remote';
	@override String get noRegistry => 'No Registry Keys';
	@override String get refreshed => 'Registry refreshed';
	@override String get reset => 'Reset to default';
	@override late final _Translations$regedit$status$en_US status = _Translations$regedit$status$en_US._(_root);
	@override String get invalidInput => 'Invalid input';
}

// Path: changePassword
class _Translations$changePassword$en_US extends Translations$changePassword$zh_TW {
	_Translations$changePassword$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Change Password';
	@override String get expiredNotice => 'Your password has expired. Please change it now.';
	@override String get currentPassword => 'Current Password';
	@override String get newPassword => 'New Password';
	@override String get confirmPassword => 'Confirm New Password';
	@override String get submit => 'Change Password';
	@override String get success => 'Password changed successfully';
	@override String get signInWithNewPassword => 'Password changed. Sign in with your new password.';
	@override String get passwordRequirement => 'Passwords must be 8 to 14 characters and include uppercase and lowercase letters, a number, and a symbol. They must not contain your account ID or match any of your previous three passwords.';
	@override String get afterChangeNotice => 'After changing your password, promptly sign in again on your other devices and update saved passwords in Wi-Fi, email clients, and other apps. Repeated automatic retries may lock your account.';
	@override late final _Translations$changePassword$errors$en_US errors = _Translations$changePassword$errors$en_US._(_root);
}

// Path: newFeatures.campusWifi
class _Translations$newFeatures$campusWifi$en_US extends Translations$newFeatures$campusWifi$zh_TW {
	_Translations$newFeatures$campusWifi$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Auto-connect to campus Wi-Fi';
	@override String get iosDescription => 'Automatically join the NTUT-802.1X campus Wi-Fi with your portal account, no manual setup needed.';
	@override String get androidDescription => 'Fixed issues connecting to the NTUT-802.1X campus Wi-Fi, so you can now connect reliably.';
}

// Path: newFeatures.androidWidget
class _Translations$newFeatures$androidWidget$en_US extends Translations$newFeatures$androidWidget$zh_TW {
	_Translations$newFeatures$androidWidget$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Home screen widget';
	@override String get description => 'Add your latest timetable to your home screen for easy access anytime.';
}

// Path: newFeatures.campusMap
class _Translations$newFeatures$campusMap$en_US extends Translations$newFeatures$campusMap$zh_TW {
	_Translations$newFeatures$campusMap$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Campus map';
	@override String get description => 'View campus buildings and floor plans, and search for classrooms or teachers by name.';
}

// Path: newFeatures.materialDownload
class _Translations$newFeatures$materialDownload$en_US extends Translations$newFeatures$materialDownload$zh_TW {
	_Translations$newFeatures$materialDownload$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Course material downloads';
	@override String get description => 'Browse and download iSchool course materials from the course details.';
}

// Path: newFeatures.ntutSu
class _Translations$newFeatures$ntutSu$en_US extends Translations$newFeatures$ntutSu$zh_TW {
	_Translations$newFeatures$ntutSu$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Student Union';
	@override String get description => 'Find links to student rights resources and get help from the Student Union with everyday campus issues.';
}

// Path: whatsNew.viewOnGitHub
class _Translations$whatsNew$viewOnGitHub$en_US extends Translations$whatsNew$viewOnGitHub$zh_TW {
	_Translations$whatsNew$viewOnGitHub$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'View more on GitHub';
	@override String get description => 'Have a GitHub account? Give us a star to speed up development.';
}

// Path: campusMap.facility
class _Translations$campusMap$facility$en_US extends Translations$campusMap$facility$zh_TW {
	_Translations$campusMap$facility$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get periodProducts => 'Period products';
	@override TextSpan periodProductsNotice({required InlineSpanBuilder announcement}) => TextSpan(children: [
		const TextSpan(text: 'A range of period products is available to anyone who needs them urgently during their period or does not have any on hand. No name registration is required. Please refer to the '),
		announcement('NTUT official announcement'),
		const TextSpan(text: '.'),
	]);
	@override String get aed => 'AED';
	@override TextSpan aedNotice({required InlineSpanBuilder announcement}) => TextSpan(children: [
		const TextSpan(text: 'Keep doing chest compressions and ask someone to call 119. Follow the AED instructions and remember “Open, Apply, Plug in, Shock.” Make sure no one is touching the person during a shock. Resume compressions immediately after and continue until help arrives. Locations are subject to the '),
		announcement('NTUT official announcement'),
		const TextSpan(text: '.'),
	]);
	@override String aedPinGroup({required Object building, required Object count}) => '${building} · ${count} AEDs';
	@override String get floorOnly => 'Map shows the floor only';
	@override String get buildingOnly => 'Map shows the building only';
	@override String pinGroup({required Object building, required Object count}) => '${building} · ${count} pickup points';
}

// Path: preferences.startWithCourseTable
class _Translations$preferences$startWithCourseTable$en_US extends Translations$preferences$startWithCourseTable$zh_TW {
	_Translations$preferences$startWithCourseTable$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Start with Course Table';
}

// Path: preferences.themeMode
class _Translations$preferences$themeMode$en_US extends Translations$preferences$themeMode$zh_TW {
	_Translations$preferences$themeMode$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get system => 'Default';
	@override String get light => 'Light';
	@override String get dark => 'Dark';
}

// Path: preferences.language
class _Translations$preferences$language$en_US extends Translations$preferences$language$zh_TW {
	_Translations$preferences$language$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Language';
	@override String get followSystem => 'Default';
	@override String get traditionalChinese => 'Traditional Chinese(繁體中文)';
	@override String get english => 'English';
	@override String get iosGuideTitle => 'Change the language in iOS Settings';
	@override String get iosGuideDescription => 'iOS manages each app\'s language in Settings. Use the button below to open TAT\'s settings, then tap Language under Preferred Language and choose the language you want. If the Preferred Language section isn\'t shown, first add another preferred language in General > Language & Region, then return to TAT\'s settings.\n';
	@override String get openSettings => 'Open System Settings';
	@override String get changeFailed => 'Unable to change the language. Please try again later.';
	@override String get openFailed => 'Unable to open system language settings. Please try again later.';
}

// Path: intro.features
class _Translations$intro$features$en_US extends Translations$intro$features$zh_TW {
	_Translations$intro$features$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$intro$features$courseTable$en_US courseTable = _Translations$intro$features$courseTable$en_US._(_root);
	@override late final _Translations$intro$features$scores$en_US scores = _Translations$intro$features$scores$en_US._(_root);
	@override late final _Translations$intro$features$campusLife$en_US campusLife = _Translations$intro$features$campusLife$en_US._(_root);
}

// Path: login.errors
class _Translations$login$errors$en_US extends Translations$login$errors$zh_TW {
	_Translations$login$errors$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get emptyFields => 'Please enter your student ID and password';
	@override String get useStudentId => 'Please use your student ID to sign in, not an email address';
	@override String get loginFailed => 'Login failed. Please verify your credentials.';
	@override String get wrongCredentials => 'Incorrect student ID or password.';
	@override String get accountLocked => 'Account locked due to too many failed attempts. Please try again later.';
	@override String get mobileVerificationRequired => 'Mobile phone verification is required. Please complete it on the NTUT portal.';
}

// Path: home.courseStatus
class _Translations$home$courseStatus$en_US extends Translations$home$courseStatus$zh_TW {
	_Translations$home$courseStatus$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get ongoing => 'Ongoing';
	@override String get imminent => 'Starting soon';
	@override String get next => 'Next course';
}

// Path: home.about
class _Translations$home$about$en_US extends Translations$home$about$zh_TW {
	_Translations$home$about$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'About TAT';
	@override String get description => 'Learn about Project Tattoo and support its development team';
}

// Path: score.summary
class _Translations$score$summary$en_US extends Translations$score$summary$zh_TW {
	_Translations$score$summary$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get cumulativeGpa => 'Cumulative GPA';
	@override String get conduct => 'Conduct';
	@override String get semesterAverage => 'Semester Avg';
	@override String get creditsPassed => 'Credits Passed';
	@override String get totalCredits => 'Total Credits';
}

// Path: score.ranking
class _Translations$score$ranking$en_US extends Translations$score$ranking$zh_TW {
	_Translations$score$ranking$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Rankings';
	@override late final _Translations$score$ranking$type$en_US type = _Translations$score$ranking$type$en_US._(_root);
	@override String get semester => 'Semester';
	@override String get cumulative => 'Cumulative';
	@override String rankAndTotal({required Object rank, required Object total, required Object percentage}) => '${rank} / ${total} (${percentage}%)';
	@override String get empty => 'No rankings yet';
}

// Path: score.status
class _Translations$score$status$en_US extends Translations$score$status$zh_TW {
	_Translations$score$status$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get notEntered => 'Not entered';
	@override String get withdraw => 'Withdrawn';
	@override String get undelivered => 'Not submitted';
	@override String get pass => 'Pass';
	@override String get fail => 'Fail';
	@override String get creditTransfer => 'Credit transfer';
}

// Path: courseTable.detail
class _Translations$courseTable$detail$en_US extends Translations$courseTable$detail$zh_TW {
	_Translations$courseTable$detail$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$courseTable$detail$tabs$en_US tabs = _Translations$courseTable$detail$tabs$en_US._(_root);
	@override late final _Translations$courseTable$detail$roster$en_US roster = _Translations$courseTable$detail$roster$en_US._(_root);
	@override late final _Translations$courseTable$detail$materials$en_US materials = _Translations$courseTable$detail$materials$en_US._(_root);
}

// Path: courseTable.summary
class _Translations$courseTable$summary$en_US extends Translations$courseTable$summary$zh_TW {
	_Translations$courseTable$summary$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String credits({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} credit',
		other: '${count} credits',
	);
	@override String hours({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} hour',
		other: '${count} hours',
	);
}

// Path: courseTable.actions
class _Translations$courseTable$actions$en_US extends Translations$courseTable$actions$zh_TW {
	_Translations$courseTable$actions$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get showMoreOptions => 'Show more options';
	@override String get displayOptions => 'Display options';
	@override String get showWeeklyView => 'Switch to weekly view';
	@override String get showGridView => 'Switch to grid view';
}

// Path: courseDetail.infoCard
class _Translations$courseDetail$infoCard$en_US extends Translations$courseDetail$infoCard$zh_TW {
	_Translations$courseDetail$infoCard$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get teacher => 'Instructor';
	@override String get classes => 'Classes';
	@override String get period => 'Class Time';
	@override String get credits => 'Credits';
	@override String get hours => 'Hours';
	@override String get phase => 'Phase';
	@override String get type => 'Type';
	@override String get typeDescription => '○ Department Required\n△ University Required\n☆ General Elective\n● Department Required (Major)\n▲ University Required (Major)\n★ Major Elective';
	@override String get classroom => 'Classroom';
	@override String get findClassroomComingSoon => 'Classroom search is coming soon.';
	@override String get findClassroomOnMap => 'Find classroom on map';
}

// Path: iSchoolPlus.network
class _Translations$iSchoolPlus$network$en_US extends Translations$iSchoolPlus$network$zh_TW {
	_Translations$iSchoolPlus$network$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get loadingNetworkHint => 'I-School Plus requires the NTUT network.';
	@override String get title => 'Unable to connect to I-School Plus';
	@override String get description => 'I-School Plus is restricted by NTUT security policy. Connect through campus Wi-Fi or VPN, then try this feature again.';
	@override String get stillTrying => 'The connection attempt is still running. Retry will be available when it finishes.';
	@override String get learnMore => 'Learn More';
	@override String get openGuide => 'View VPN Instructions';
	@override String get openGuideFailed => 'Unable to open the VPN instructions. Please try again later.';
}

// Path: profile.passwordExpiry
class _Translations$profile$passwordExpiry$en_US extends Translations$profile$passwordExpiry$zh_TW {
	_Translations$profile$passwordExpiry$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get expired => 'Your password has expired. Please change it as soon as possible.';
	@override String warning({required num days}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(days,
		one: 'Password expires in 1 day',
		other: 'Password expires in ${days} days',
	);
	@override String get action => 'Change';
}

// Path: profile.sections
class _Translations$profile$sections$en_US extends Translations$profile$sections$zh_TW {
	_Translations$profile$sections$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get accountSettings => 'Account Settings';
	@override String get appSettings => 'App Settings';
	@override String get dangerZone => 'Danger Zone';
}

// Path: profile.options
class _Translations$profile$options$en_US extends Translations$profile$options$zh_TW {
	_Translations$profile$options$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get ntutWifi => 'Connect to NTUT-802.1X';
	@override String get changePassword => 'Change Password';
	@override String get changeAvatar => 'Change Avatar';
	@override String get supportUs => 'Support Us';
	@override String get about => 'About TAT';
	@override String get npcClub => 'NTUT Programming Club';
	@override String get preferences => 'Preferences';
	@override String get logout => 'Sign Out';
}

// Path: profile.avatar
class _Translations$profile$avatar$en_US extends Translations$profile$avatar$zh_TW {
	_Translations$profile$avatar$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get uploading => 'Updating avatar…';
	@override String get uploadSuccess => 'Avatar updated';
	@override String get tooLarge => 'Image exceeds the 20 MB size limit';
	@override String get invalidFormat => 'Unrecognized image format';
	@override String get uploadFailed => 'Failed to change avatar. Please try again later.';
}

// Path: profile.dangerZone
class _Translations$profile$dangerZone$en_US extends Translations$profile$dangerZone$zh_TW {
	_Translations$profile$dangerZone$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get nonFlutterCrash => 'Non-Flutter Framework Crash';
	@override String get nonFlutterCrashException => 'Simulation of asynchronous error';
	@override String get closedTitle => 'Bar is currently closed';
	@override String get closedMessage => 'The bar is closed today, come back another time to explore!';
	@override String get kickedMessage => 'You were kicked out by the staff. Better head home and rest!';
	@override String get fireMessage => 'Bar is on fire';
	@override String get barOpen => 'The bar is now open';
	@override String get barClosed => 'The bar has closed down';
	@override String goAction({required Object action}) => 'Go to the bar and ${action}';
	@override List<String> get actions => [
		'order 0 beers',
		'order 999999999 beers',
		'order 1 lizard',
		'order -1 beer',
		'order 1 asdfghjkl',
		'order 1 bowl of fried rice',
		'get kicked out by the staff',
	];
	@override String get clearCache => 'Clear Cache';
	@override String get clearCookies => 'Clear Cookies';
	@override String get clearPreferences => 'Clear Preferences';
	@override String get clearCredentials => 'Clear Credentials';
	@override String get clearUserData => 'Clear User Data';
	@override String cleared({required Object item}) => '${item} cleared';
	@override String clearFailed({required Object item}) => 'Failed to clear ${item}';
	@override late final _Translations$profile$dangerZone$items$en_US items = _Translations$profile$dangerZone$items$en_US._(_root);
}

// Path: scanner.guide
class _Translations$scanner$guide$en_US extends Translations$scanner$guide$zh_TW {
	_Translations$scanner$guide$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'How to login?';
	@override String get step1 => '1. Go to the following URL on your computer:';
	@override String get url => 'https://i.ntut.club';
	@override String get step2 => '2. Click "Outside school login" in the navigation bar';
	@override String get step3 => '3. Click "Scan QR code"';
	@override String get button => 'Got it';
}

// Path: ntutWifi.autoSetup
class _Translations$ntutWifi$autoSetup$en_US extends Translations$ntutWifi$autoSetup$zh_TW {
	_Translations$ntutWifi$autoSetup$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Automatic connection setup';
	@override String get automaticUpdateTitle => 'Update your Wi-Fi password automatically';
	@override String get automaticUpdateDescription => 'After setting up Wi-Fi with TAT, sign in to TAT again when your campus portal password changes to update your Wi-Fi configuration automatically.';
	@override String get confirmUpdateTitle => 'Update your Wi-Fi password';
	@override String get confirmUpdateDescription => 'After setting up Wi-Fi with TAT, sign in to TAT again when your campus portal password changes and follow the prompt to update your Wi-Fi configuration.';
	@override String get avoidAutoJoinTitle => 'Avoid unexpected connections';
	@override String get avoidAutoJoinDescription => 'To prevent your device from joining campus Wi-Fi automatically, turn off auto-join in system Wi-Fi settings and connect manually when needed.';
	@override String get iosSettingsHint => 'Go to Settings → Wi-Fi.';
}

// Path: ntutWifi.setupFeedback
class _Translations$ntutWifi$setupFeedback$en_US extends Translations$ntutWifi$setupFeedback$zh_TW {
	_Translations$ntutWifi$setupFeedback$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get approvalRejectedRetry => 'Wi-Fi control permission was denied. Try again or set up Wi-Fi manually.';
	@override String get approvalRejectedManual => 'Wi-Fi control permission was denied. Follow the manual guide.';
	@override String get failedRetry => 'Setup failed. Try again or set up Wi-Fi manually.';
	@override String get cancelled => 'Setup cancelled.';
	@override String get compatSuccess => 'Wi-Fi configuration saved. Check the connection in system settings.';
	@override String get compatAlreadyExists => 'This network already exists. Check the saved credentials in Wi-Fi settings.';
}

// Path: ntutWifi.manualGuide
class _Translations$ntutWifi$manualGuide$en_US extends Translations$ntutWifi$manualGuide$zh_TW {
	_Translations$ntutWifi$manualGuide$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Manual connection guide';
	@override String get selectNetwork => '1. Select the network';
	@override String get openAndroid => 'Open Wi-Fi settings and select NTUT-802.1X.';
	@override String get openIos => 'Go to Settings → Wi-Fi and select NTUT-802.1X.';
	@override String get enterAccount => '2. Enter your portal credentials';
	@override String get connect => '3. Confirm and connect';
	@override String get configureAndroid => 'Choose PEAP, GTC and system certificates. Set the domain to ntut.edu.tw, then connect.';
	@override String get configureOlderAndroid => 'Use PEAP, GTC, system certificates and the domain ntut.edu.tw. Field names may vary by version.';
	@override String get copyIdentity => 'Copy username';
	@override String get copyPassword => 'Copy password';
	@override String get removeManually => 'To remove this network, forget it in system Wi-Fi settings.';
	@override String get trustIos => 'Tap Join. If prompted about a certificate, verify that it belongs to the campus server at ntut.edu.tw before trusting it.';
}

// Path: ntutWifi.removal
class _Translations$ntutWifi$removal$en_US extends Translations$ntutWifi$removal$zh_TW {
	_Translations$ntutWifi$removal$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get button => 'Remove NTUT-802.1X configuration';
	@override String get title => 'Remove NTUT-802.1X?';
	@override late final _Translations$ntutWifi$removal$confirmation$en_US confirmation = _Translations$ntutWifi$removal$confirmation$en_US._(_root);
	@override String get confirm => 'Remove configuration';
	@override String get removing => 'Removing configuration…';
	@override String get removed => 'TAT\'s suggestions were removed and automatic updates are off. Forget manually saved networks in Wi-Fi settings.';
	@override String get requested => 'Removal requested and automatic updates are off. Check Settings > Wi-Fi to confirm.';
	@override String get manualRequired => 'Automatic updates are off. Forget the saved network in Wi-Fi settings.';
	@override String get unsupported => 'Forget the network manually in Wi-Fi settings.';
	@override String get failed => 'Removal failed. Try again or forget the network in Wi-Fi settings.';
	@override late final _Translations$ntutWifi$removal$snackbar$en_US snackbar = _Translations$ntutWifi$removal$snackbar$en_US._(_root);
}

// Path: ntutWifi.ios
class _Translations$ntutWifi$ios$en_US extends Translations$ntutWifi$ios$zh_TW {
	_Translations$ntutWifi$ios$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Join NTUT-802.1X with your saved portal credentials and approve the system prompt.';
	@override String get connect => 'Connect to NTUT-802.1X';
	@override String get certificatesHint => 'Uses PEAP and system-trusted certificates for ntut.edu.tw.';
	@override String get deviceRequired => 'Automatic setup requires a physical iPhone or iPad.';
	@override String get configured => 'Configuration saved. Check Settings > Wi-Fi for connection status.';
	@override String get cancelled => 'Request cancelled.';
	@override String get alreadyAssociated => 'Already connected. Check the saved credentials in Settings > Wi-Fi.';
	@override String get updateRequired => 'Your credentials changed. Connect again to update them.';
	@override String get openSettings => '1. Open Settings > Wi-Fi.';
	@override String get enterCredentials => '3. Enter your credentials. Only trust the campus server\'s certificate.';
}

// Path: ntutWifi.sections
class _Translations$ntutWifi$sections$en_US extends Translations$ntutWifi$sections$zh_TW {
	_Translations$ntutWifi$sections$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get quickActions => 'Quick Actions';
	@override String get recommendedSettings => 'Recommended Settings';
	@override String get fallback => 'Manual Fallback';
}

// Path: ntutWifi.actions
class _Translations$ntutWifi$actions$en_US extends Translations$ntutWifi$actions$zh_TW {
	_Translations$ntutWifi$actions$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get autoProvision => 'Add NTUT-802.1X Automatically';
	@override String get autoProvisioning => 'Adding NTUT-802.1X…';
	@override String get retryCompatProvision => 'Retry with Compat Mode';
	@override String get updateCompatProvision => 'Update with Compat Mode';
	@override String get openWifiSettings => 'Open Wi-Fi Settings';
	@override String get openWifiPanel => 'Open Wi-Fi Panel';
	@override String get openWifiPermissionSettings => 'Open permission settings';
}

// Path: ntutWifi.fields
class _Translations$ntutWifi$fields$en_US extends Translations$ntutWifi$fields$zh_TW {
	_Translations$ntutWifi$fields$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get ssid => 'Network name';
	@override String get eapMethod => 'EAP method';
	@override String get phase2Auth => 'Phase 2 authentication';
	@override String get identity => 'Identity';
	@override String get password => 'Password';
	@override String get caCertificate => 'CA certificate';
	@override String get domain => 'Domain';
}

// Path: ntutWifi.fieldValues
class _Translations$ntutWifi$fieldValues$en_US extends Translations$ntutWifi$fieldValues$zh_TW {
	_Translations$ntutWifi$fieldValues$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get passwordSaved => 'Saved on this device and ready to copy';
	@override String get passwordUnavailable => 'Sign in again to copy the password';
	@override String get systemCertificates => 'Use system certificates';
}

// Path: ntutWifi.fallbackSteps
class _Translations$ntutWifi$fallbackSteps$en_US extends Translations$ntutWifi$fallbackSteps$zh_TW {
	_Translations$ntutWifi$fallbackSteps$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get openSettings => '1. Open Wi-Fi settings or the Wi-Fi quick panel.';
	@override String get selectNetwork => '2. Choose or add NTUT-802.1X.';
	@override String get useDisplayedValues => '3. Fill in the SSID, PEAP, GTC, identity, password, and domain shown below.';
}

// Path: ntutWifi.provisioning
class _Translations$ntutWifi$provisioning$en_US extends Translations$ntutWifi$provisioning$zh_TW {
	_Translations$ntutWifi$provisioning$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get success => 'Wi-Fi network suggestion added.';
	@override String get successPendingWifi => 'Network suggestion added. Turn on Wi-Fi.';
	@override String get approvalPending => 'Approve the Wi-Fi setup request from your device.';
	@override String get approvalRejected => 'Allow TAT in Wi-Fi control settings or set up Wi-Fi manually.';
	@override String get validationUnavailable => 'Wi-Fi setup could not be completed. Follow the manual guide.';
	@override String get unsupportedPlatform => 'Automatic setup is unavailable.';
	@override String get failed => 'Setup failed. Try manual setup.';
	@override String get compatSuccess => 'Wi-Fi configuration saved.';
	@override String get compatAlreadyExists => 'Network already saved. Check its password in Wi-Fi settings.';
	@override String get compatCancelled => 'Update cancelled.';
	@override String get compatFailed => 'Update failed. Try manual setup.';
}

// Path: ntutWifi.compatPrompt
class _Translations$ntutWifi$compatPrompt$en_US extends Translations$ntutWifi$compatPrompt$zh_TW {
	_Translations$ntutWifi$compatPrompt$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Update NTUT-802.1X';
	@override String get updateNow => 'Update now';
	@override String get later => 'Later';
	@override String get credentialChanged => 'Your portal credentials changed. Update the previously saved NTUT-802.1X system Wi-Fi configuration.';
	@override String get suggestionFallbackRequired => 'Automatic NTUT-802.1X refresh failed. Do you want to switch to compat mode and update it now?';
}

// Path: regedit.status
class _Translations$regedit$status$en_US extends Translations$regedit$status$zh_TW {
	_Translations$regedit$status$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get local => 'Local Default';
	@override String get remote => 'Remote Config';
	@override String get localOverride => 'User Override';
	@override String get remoteOverride => 'Forced (Remote)';
}

// Path: changePassword.errors
class _Translations$changePassword$errors$en_US extends Translations$changePassword$errors$zh_TW {
	_Translations$changePassword$errors$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get emptyFields => 'Please fill in all fields';
	@override String get mismatch => 'New passwords do not match';
	@override String failed({required Object error}) => 'Password change failed: ${error}';
	@override String get invalidLength => 'Password length must be between 8 and 14 characters';
	@override String get invalidComplexity => 'Password must contain uppercase, lowercase, numbers, and symbols';
	@override String get sameAsUsername => 'Password cannot be the same as your student ID';
	@override late final _Translations$changePassword$errors$server$en_US server = _Translations$changePassword$errors$server$en_US._(_root);
}

// Path: intro.features.courseTable
class _Translations$intro$features$courseTable$en_US extends Translations$intro$features$courseTable$zh_TW {
	_Translations$intro$features$courseTable$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Courses';
	@override String get description => 'Quickly view your course schedule and switch between semesters.';
}

// Path: intro.features.scores
class _Translations$intro$features$scores$en_US extends Translations$intro$features$scores$zh_TW {
	_Translations$intro$features$scores$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Scores';
	@override String get description => 'Check your grades and credits with integrated historical records.';
}

// Path: intro.features.campusLife
class _Translations$intro$features$campusLife$en_US extends Translations$intro$features$campusLife$zh_TW {
	_Translations$intro$features$campusLife$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Campus Life';
	@override String get description => 'Access campus life information, with more features coming soon.';
}

// Path: score.ranking.type
class _Translations$score$ranking$type$en_US extends Translations$score$ranking$type$zh_TW {
	_Translations$score$ranking$type$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get classLevel => 'Class';
	@override String get groupLevel => 'Group';
	@override String get departmentLevel => 'Dept.';
}

// Path: courseTable.detail.tabs
class _Translations$courseTable$detail$tabs$en_US extends Translations$courseTable$detail$tabs$zh_TW {
	_Translations$courseTable$detail$tabs$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get materials => 'Materials';
	@override String get roster => 'Course Roster';
	@override String get syllabus => 'Syllabus';
}

// Path: courseTable.detail.roster
class _Translations$courseTable$detail$roster$en_US extends Translations$courseTable$detail$roster$zh_TW {
	_Translations$courseTable$detail$roster$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get studentId => 'Student ID';
	@override String get name => 'Name';
	@override String get empty => 'No classmates are listed for this course';
	@override String get loadFailed => 'Unable to load the course roster.';
	@override String get networkSnackbar => 'Attempting to update the course roster. This feature requires the NTUT network.';
	@override String get updateFailed => 'Unable to update the course roster. Previously cached data is still shown.';
	@override String get updateSuccess => 'Course roster updated.';
	@override String get backToRoster => 'Back to Course Roster';
}

// Path: courseTable.detail.materials
class _Translations$courseTable$detail$materials$en_US extends Translations$courseTable$detail$materials$zh_TW {
	_Translations$courseTable$detail$materials$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get refresh => 'Refresh';
	@override String get empty => 'No course materials available';
	@override String get loadFailed => 'Unable to load course materials.';
	@override String get networkSnackbar => 'Trying to update course materials. This feature requires the campus network.';
	@override String get updateFailed => 'Unable to update course materials. This feature requires the campus network.';
	@override String get updateSuccess => 'Course materials updated.';
	@override String get backToMaterials => 'Back to course materials';
	@override String get streamUnavailable => 'Course recordings cannot be downloaded due to system limitations.';
	@override String get download => 'Download';
	@override String get downloading => 'Downloading…';
	@override String get saving => 'Choose a save location…';
	@override String get cancel => 'Cancel';
	@override late final _Translations$courseTable$detail$materials$saved$en_US saved = _Translations$courseTable$detail$materials$saved$en_US._(_root);
	@override String get downloadFailed => 'Unable to download or save this material. This feature requires the campus network.';
	@override String get unnamed => 'Untitled material';
}

// Path: profile.dangerZone.items
class _Translations$profile$dangerZone$items$en_US extends Translations$profile$dangerZone$items$zh_TW {
	_Translations$profile$dangerZone$items$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get cache => 'Cache';
	@override String get cookies => 'Cookies';
	@override String get preferences => 'Preferences';
	@override String get credentials => 'Credentials';
	@override String get userData => 'User data';
}

// Path: ntutWifi.removal.confirmation
class _Translations$ntutWifi$removal$confirmation$en_US extends Translations$ntutWifi$removal$confirmation$zh_TW {
	_Translations$ntutWifi$removal$confirmation$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get android10 => 'Remove TAT\'s network suggestions and stop automatic updates? This may disconnect Wi-Fi. Manually saved networks must be forgotten in Wi-Fi settings.';
	@override String get android => 'Remove TAT\'s network suggestions and stop automatic updates? This may disconnect Wi-Fi. Compatibility-mode or manually saved networks must be forgotten in Wi-Fi settings.';
	@override String get ios => 'Request removal of TAT\'s configuration and stop automatic updates? This may disconnect Wi-Fi. Configurations added elsewhere remain unchanged.';
}

// Path: ntutWifi.removal.snackbar
class _Translations$ntutWifi$removal$snackbar$en_US extends Translations$ntutWifi$removal$snackbar$zh_TW {
	_Translations$ntutWifi$removal$snackbar$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get removed => 'Network suggestions removed';
	@override String get requested => 'Removal requested';
	@override String get manualRequired => 'Forget the saved network in Wi-Fi settings';
	@override String get unsupported => 'Manual removal required';
	@override String get failed => 'Removal failed';
}

// Path: changePassword.errors.server
class _Translations$changePassword$errors$server$en_US extends Translations$changePassword$errors$server$zh_TW {
	_Translations$changePassword$errors$server$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get authFailed => 'Current password is incorrect';
	@override String get minAge => 'Password cannot be changed more than once per day';
	@override String get historyRepeat => 'Password cannot be the same as any of the last 3 passwords used';
	@override String get sameAsUsername => 'Password cannot be the same as your student ID';
	@override String get length => 'Password length must be between 8 and 14 characters';
	@override String get complexity => 'Password must contain uppercase, lowercase, numbers, and symbols';
}

// Path: courseTable.detail.materials.saved
class _Translations$courseTable$detail$materials$saved$en_US extends Translations$courseTable$detail$materials$saved$zh_TW {
	_Translations$courseTable$detail$materials$saved$en_US._(TranslationsEnUs root) : this._root = root, super.internal(root);

	final TranslationsEnUs _root; // ignore: unused_field

	// Translations
	@override String get ios => 'Saved to the Files app.';
	@override String get other => 'Course material saved.';
}

/// The flat map containing all translations for locale <en-US>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEnUs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'newFeatures.campusWifi.title' => 'Auto-connect to campus Wi-Fi',
			'newFeatures.campusWifi.iosDescription' => 'Automatically join the NTUT-802.1X campus Wi-Fi with your portal account, no manual setup needed.',
			'newFeatures.campusWifi.androidDescription' => 'Fixed issues connecting to the NTUT-802.1X campus Wi-Fi, so you can now connect reliably.',
			'newFeatures.androidWidget.title' => 'Home screen widget',
			'newFeatures.androidWidget.description' => 'Add your latest timetable to your home screen for easy access anytime.',
			'newFeatures.campusMap.title' => 'Campus map',
			'newFeatures.campusMap.description' => 'View campus buildings and floor plans, and search for classrooms or teachers by name.',
			'newFeatures.materialDownload.title' => 'Course material downloads',
			'newFeatures.materialDownload.description' => 'Browse and download iSchool course materials from the course details.',
			'newFeatures.ntutSu.title' => 'Student Union',
			'newFeatures.ntutSu.description' => 'Find links to student rights resources and get help from the Student Union with everyday campus issues.',
			'whatsNew.title' => 'What\'s New',
			'whatsNew.announcement' => 'TAT has new features',
			'whatsNew.view' => 'View',
			'whatsNew.gotIt' => 'Got it',
			'whatsNew.viewOnGitHub.title' => 'View more on GitHub',
			'whatsNew.viewOnGitHub.description' => 'Have a GitHub account? Give us a star to speed up development.',
			'campusMap.title' => 'Campus Map',
			'campusMap.selectBuilding' => 'Select a building',
			'campusMap.search' => 'Search',
			'campusMap.searchHint' => 'Building, room name or number',
			'campusMap.searchResults' => ({required Object count}) => 'Found ${count} locations',
			'campusMap.searchSuggestions' => 'Suggested locations',
			'campusMap.searchBuilding' => ({required Object code}) => 'Building · ${code}',
			'campusMap.noResults' => 'No matching locations. Try another name or number.',
			'campusMap.searchFailed' => 'Search failed. Check your connection and try again.',
			'campusMap.locationUnavailable' => 'This location has no available map data.',
			'campusMap.loadFailed' => 'Map data could not be loaded. Check your connection and try again.',
			'campusMap.refresh' => 'Refresh map data',
			'campusMap.resetOrientation' => 'Reset map orientation',
			'campusMap.shareSpace' => 'Share map space',
			'campusMap.roomDetails' => 'Space details',
			'campusMap.copyId' => 'Copy ID',
			'campusMap.copyDetails' => 'Copy details',
			'campusMap.copyDart' => 'Copy Dart',
			'campusMap.close' => 'Close',
			'campusMap.facility.periodProducts' => 'Period products',
			'campusMap.facility.periodProductsNotice' => ({required InlineSpanBuilder announcement}) => TextSpan(children: [ const TextSpan(text: 'A range of period products is available to anyone who needs them urgently during their period or does not have any on hand. No name registration is required. Please refer to the '), announcement('NTUT official announcement'), const TextSpan(text: '.'), ]), 
			'campusMap.facility.aed' => 'AED',
			'campusMap.facility.aedNotice' => ({required InlineSpanBuilder announcement}) => TextSpan(children: [ const TextSpan(text: 'Keep doing chest compressions and ask someone to call 119. Follow the AED instructions and remember “Open, Apply, Plug in, Shock.” Make sure no one is touching the person during a shock. Resume compressions immediately after and continue until help arrives. Locations are subject to the '), announcement('NTUT official announcement'), const TextSpan(text: '.'), ]), 
			'campusMap.facility.aedPinGroup' => ({required Object building, required Object count}) => '${building} · ${count} AEDs',
			'campusMap.facility.floorOnly' => 'Map shows the floor only',
			'campusMap.facility.buildingOnly' => 'Map shows the building only',
			'campusMap.facility.pinGroup' => ({required Object building, required Object count}) => '${building} · ${count} pickup points',
			'campusMap.campusNames."1"' => 'West Campus',
			'campusMap.campusNames."2"' => 'East Campus',
			'campusMap.campusNames."3"' => 'South Campus',
			'campusMap.campusNames."4"' => 'Linsen North Road Campus',
			'campusMap.campusNames."5"' => 'Jianguo Brewery Campus',
			'campusMap.buildingNames.A1T' => '1st Academic',
			'campusMap.buildingNames.A2T' => '2nd Academic',
			'campusMap.buildingNames.A3T' => '3rd Academic',
			'campusMap.buildingNames.A4T' => '4th Academic',
			'campusMap.buildingNames.A5T' => '5th Academic/Biotech & Alumnus Associaltion',
			'campusMap.buildingNames.A6T' => '6th Academic',
			'campusMap.buildingNames.AC' => 'Yi-Da Corridor',
			'campusMap.buildingNames.AD' => 'Administration Building',
			'campusMap.buildingNames.AM' => 'Pioneer International R&D',
			'campusMap.buildingNames.B1D' => 'Student Dormitory 1',
			'campusMap.buildingNames.B2D' => 'Student Dormitory 2',
			'campusMap.buildingNames.BA' => 'Measuring Vat Room',
			'campusMap.buildingNames.BB' => 'Green Building',
			'campusMap.buildingNames.BC' => 'Red Building',
			'campusMap.buildingNames.BD' => 'Air Compressor Room',
			'campusMap.buildingNames.BE' => 'Water Pump Room',
			'campusMap.buildingNames.BF' => 'Beer Storage Room',
			'campusMap.buildingNames.BG' => 'Refrigeration and Power Distribution Room',
			'campusMap.buildingNames.BH' => 'Brewing Building',
			'campusMap.buildingNames.BI' => 'Water Treatment Room',
			'campusMap.buildingNames.BJ' => 'Guardhouse',
			'campusMap.buildingNames.BK' => 'Boiler Room',
			'campusMap.buildingNames.BL' => 'Mashing Building',
			'campusMap.buildingNames.BM' => 'Power Distribution Room',
			'campusMap.buildingNames.BN' => 'New Fermentation and Storage Building',
			'campusMap.buildingNames.BO' => 'Reception Room',
			'campusMap.buildingNames.BP' => 'Boiler Room II',
			'campusMap.buildingNames.BQ' => 'Refrigeration Room',
			'campusMap.buildingNames.BR' => 'Boiler Room I',
			'campusMap.buildingNames.BS' => 'Beer Storage Building',
			'campusMap.buildingNames.BT' => 'Outdoor Fermentation Tanks',
			'campusMap.buildingNames.BU' => 'Pump Room',
			'campusMap.buildingNames.CB' => 'Integrated Technology Complex',
			'campusMap.buildingNames.CE' => 'Civil Engineering',
			'campusMap.buildingNames.CH' => 'Chemistry Building',
			'campusMap.buildingNames.CK' => 'Student Activity Center',
			'campusMap.buildingNames.CM' => 'Chemical Engineering',
			'campusMap.buildingNames.DB' => 'Design Building',
			'campusMap.buildingNames.EL' => 'Everlight Building',
			'campusMap.buildingNames.GB' => 'General Studies',
			'campusMap.buildingNames.GH' => 'Guanghua Building',
			'campusMap.buildingNames.GR' => 'Ecology Cabin',
			'campusMap.buildingNames.HR' => 'Hong-Yue Technology Research',
			'campusMap.buildingNames.LB' => 'Library',
			'campusMap.buildingNames.LY' => 'Lung-Yu Technology',
			'campusMap.buildingNames.ME' => 'Molecular Science and Engineering',
			'campusMap.buildingNames.MR' => 'Materials and Mineral Resources Engineering',
			'campusMap.buildingNames.RB' => 'Red House',
			'campusMap.buildingNames.SE' => 'Zhongxiao East Road Guardhouse',
			'campusMap.buildingNames.SS' => 'Xinsheng South Road Guardhouse',
			'campusMap.buildingNames.SY' => 'Sun Yat-Sen Memorial Hall',
			'preferences.startWithCourseTable.title' => 'Start with Course Table',
			'preferences.darkMode' => 'Dark Mode',
			'preferences.themeMode.system' => 'Default',
			'preferences.themeMode.light' => 'Light',
			'preferences.themeMode.dark' => 'Dark',
			'preferences.language.title' => 'Language',
			'preferences.language.followSystem' => 'Default',
			'preferences.language.traditionalChinese' => 'Traditional Chinese(繁體中文)',
			'preferences.language.english' => 'English',
			'preferences.language.iosGuideTitle' => 'Change the language in iOS Settings',
			'preferences.language.iosGuideDescription' => 'iOS manages each app\'s language in Settings. Use the button below to open TAT\'s settings, then tap Language under Preferred Language and choose the language you want. If the Preferred Language section isn\'t shown, first add another preferred language in General > Language & Region, then return to TAT\'s settings.\n',
			'preferences.language.openSettings' => 'Open System Settings',
			'preferences.language.changeFailed' => 'Unable to change the language. Please try again later.',
			'preferences.language.openFailed' => 'Unable to open system language settings. Please try again later.',
			'preferences.managed' => 'This setting is managed by the system and cannot be changed right now.',
			'preferences.loadFailed' => 'Unable to load preferences',
			'preferences.saveFailed' => 'Unable to save preferences. Please try again later.',
			'general.appTitle' => 'Project Tattoo',
			'general.notImplemented' => 'Not implemented',
			'general.dataDisclaimer' => 'For reference only',
			'general.student' => 'Student',
			'general.unknown' => 'Unknown',
			'general.notLoggedIn' => 'Not logged in',
			'general.copy' => 'Copy Object',
			'general.copied' => 'Copied',
			'general.copiedToClipboard' => 'Copied to clipboard',
			'general.copyToClipboardFailed' => 'Failed to copy to clipboard',
			'general.back' => 'Back',
			'general.ok' => 'OK',
			'general.cancel' => 'Cancel',
			'general.retry' => 'Retry',
			'errors.occurred' => 'An error occurred',
			'errors.unexpected' => 'An unexpected error occurred',
			'errors.networkError' => 'Network error occurred',
			'errors.flutterError' => 'A Flutter error occurred',
			'errors.asyncError' => 'An async error occurred',
			'errors.sessionExpired' => 'Session expired. Please sign in again.',
			'errors.credentialsInvalid' => 'Credentials are no longer valid. Please sign in again.',
			'errors.connectionFailed' => 'Cannot connect to the server. Please check your network connection.',
			'intro.features.courseTable.title' => 'Courses',
			'intro.features.courseTable.description' => 'Quickly view your course schedule and switch between semesters.',
			'intro.features.scores.title' => 'Scores',
			'intro.features.scores.description' => 'Check your grades and credits with integrated historical records.',
			'intro.features.campusLife.title' => 'Campus Life',
			'intro.features.campusLife.description' => 'Access campus life information, with more features coming soon.',
			'intro.developedBy' => 'Developed by NTUT NPC Club\nAll information is for reference only. Please refer to the official university system.',
			'intro.kContinue' => 'Continue',
			'login.welcomeLine1' => 'Welcome to',
			'login.welcomeLine2' => 'Campus Life',
			'login.instruction' => ({required InlineSpanBuilder portalLink}) => TextSpan(children: [ const TextSpan(text: 'Sign in with your '), portalLink('NTUT Portal'), const TextSpan(text: ' account credentials.'), ]), 
			'login.studentId' => 'Student ID',
			'login.password' => 'Password',
			'login.loginButton' => 'Sign In',
			'login.privacyNotice' => ({required InlineSpanBuilder privacyPolicy}) => TextSpan(children: [ const TextSpan(text: 'Your credentials are stored securely on your device\nBy signing in, you agree to our '), privacyPolicy('Privacy Policy'), const TextSpan(text: '.'), ]), 
			'login.errors.emptyFields' => 'Please enter your student ID and password',
			'login.errors.useStudentId' => 'Please use your student ID to sign in, not an email address',
			'login.errors.loginFailed' => 'Login failed. Please verify your credentials.',
			'login.errors.wrongCredentials' => 'Incorrect student ID or password.',
			'login.errors.accountLocked' => 'Account locked due to too many failed attempts. Please try again later.',
			'login.errors.mobileVerificationRequired' => 'Mobile phone verification is required. Please complete it on the NTUT portal.',
			'nav.home' => 'Home',
			'nav.courseTable' => 'Courses',
			'nav.scores' => 'Scores',
			'nav.portal' => 'Portals',
			'nav.calendar' => 'Calendar',
			'nav.profile' => 'Me',
			'nav.vote' => 'Vote Login',
			'portal.sourceNotice' => 'This feature is still under development and may change significantly.',
			'portal.openPortal' => 'Open Campus Portal',
			'portal.empty' => 'No information systems are currently available.',
			'portal.favorites' => 'My Favorites',
			'portal.addFavorite' => 'Add to favorites',
			'portal.removeFavorite' => 'Remove from favorites',
			'home.courseScheduleLoadFailed' => 'Failed to load course schedule',
			'home.coursesEnded' => 'Today\'s classes are over',
			'home.noCoursesToday' => 'No classes today',
			'home.previousDay' => 'View previous class day',
			'home.today' => 'Today',
			'home.tomorrow' => 'Tomorrow',
			'home.yesterday' => 'Yesterday',
			'home.weekday' => ({required Object day}) => '${day}',
			'home.courseStatus.ongoing' => 'Ongoing',
			'home.courseStatus.imminent' => 'Starting soon',
			'home.courseStatus.next' => 'Next course',
			'home.campusWifi' => 'Connect to Campus Wi-Fi',
			'home.about.title' => 'About TAT',
			'home.about.description' => 'Learn about Project Tattoo and support its development team',
			'studentUnion.title' => 'Student Union',
			'studentUnion.description' => 'Student rights and campus resources',
			'studentUnion.campusAffairsFeedback' => 'Campus Affairs Feedback Form',
			'studentUnion.studentRightsCaseTracker' => 'Student Rights Case Tracker',
			'studentUnion.studentCouncilMeetingDocuments' => 'Student Council Meeting Documents',
			'studentUnion.upcomingSchoolPolicies' => 'Upcoming School Policies',
			'score.loadFailed' => 'Failed to load scores',
			'score.refreshFailed' => 'Failed to refresh scores',
			'score.noRecords' => 'No score records found',
			'score.noScoresThisSemester' => 'No scores for this semester',
			'score.courseNumber' => ({required Object number, required Object code}) => 'No: ${number}  Code: ${code}',
			'score.none' => 'N/A',
			'score.summary.cumulativeGpa' => 'Cumulative GPA',
			'score.summary.conduct' => 'Conduct',
			'score.summary.semesterAverage' => 'Semester Avg',
			'score.summary.creditsPassed' => 'Credits Passed',
			'score.summary.totalCredits' => 'Total Credits',
			'score.ranking.title' => 'Rankings',
			'score.ranking.type.classLevel' => 'Class',
			'score.ranking.type.groupLevel' => 'Group',
			'score.ranking.type.departmentLevel' => 'Dept.',
			'score.ranking.semester' => 'Semester',
			'score.ranking.cumulative' => 'Cumulative',
			'score.ranking.rankAndTotal' => ({required Object rank, required Object total, required Object percentage}) => '${rank} / ${total} (${percentage}%)',
			'score.ranking.empty' => 'No rankings yet',
			'score.status.notEntered' => 'Not entered',
			'score.status.withdraw' => 'Withdrawn',
			'score.status.undelivered' => 'Not submitted',
			'score.status.pass' => 'Pass',
			'score.status.fail' => 'Fail',
			'score.status.creditTransfer' => 'Credit transfer',
			'calendar.today' => 'Today',
			'courseTable.notFound' => 'Course table not found',
			'courseTable.unscheduled' => 'Unscheduled Courses',
			'courseTable.detail.tabs.materials' => 'Materials',
			'courseTable.detail.tabs.roster' => 'Course Roster',
			'courseTable.detail.tabs.syllabus' => 'Syllabus',
			'courseTable.detail.roster.studentId' => 'Student ID',
			'courseTable.detail.roster.name' => 'Name',
			'courseTable.detail.roster.empty' => 'No classmates are listed for this course',
			'courseTable.detail.roster.loadFailed' => 'Unable to load the course roster.',
			'courseTable.detail.roster.networkSnackbar' => 'Attempting to update the course roster. This feature requires the NTUT network.',
			'courseTable.detail.roster.updateFailed' => 'Unable to update the course roster. Previously cached data is still shown.',
			'courseTable.detail.roster.updateSuccess' => 'Course roster updated.',
			'courseTable.detail.roster.backToRoster' => 'Back to Course Roster',
			'courseTable.detail.materials.refresh' => 'Refresh',
			'courseTable.detail.materials.empty' => 'No course materials available',
			'courseTable.detail.materials.loadFailed' => 'Unable to load course materials.',
			'courseTable.detail.materials.networkSnackbar' => 'Trying to update course materials. This feature requires the campus network.',
			'courseTable.detail.materials.updateFailed' => 'Unable to update course materials. This feature requires the campus network.',
			'courseTable.detail.materials.updateSuccess' => 'Course materials updated.',
			'courseTable.detail.materials.backToMaterials' => 'Back to course materials',
			'courseTable.detail.materials.streamUnavailable' => 'Course recordings cannot be downloaded due to system limitations.',
			'courseTable.detail.materials.download' => 'Download',
			'courseTable.detail.materials.downloading' => 'Downloading…',
			'courseTable.detail.materials.saving' => 'Choose a save location…',
			'courseTable.detail.materials.cancel' => 'Cancel',
			'courseTable.detail.materials.saved.ios' => 'Saved to the Files app.',
			'courseTable.detail.materials.saved.other' => 'Course material saved.',
			'courseTable.detail.materials.downloadFailed' => 'Unable to download or save this material. This feature requires the campus network.',
			'courseTable.detail.materials.unnamed' => 'Untitled material',
			'courseTable.summary.credits' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} credit', other: '${count} credits', ), 
			'courseTable.summary.hours' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} hour', other: '${count} hours', ), 
			'courseTable.actions.showMoreOptions' => 'Show more options',
			'courseTable.actions.displayOptions' => 'Display options',
			'courseTable.actions.showWeeklyView' => 'Switch to weekly view',
			'courseTable.actions.showGridView' => 'Switch to grid view',
			'courseTable.dayOfWeek.sunday' => 'Sun',
			'courseTable.dayOfWeek.monday' => 'Mon',
			'courseTable.dayOfWeek.tuesday' => 'Tue',
			'courseTable.dayOfWeek.wednesday' => 'Wed',
			'courseTable.dayOfWeek.thursday' => 'Thu',
			'courseTable.dayOfWeek.friday' => 'Fri',
			'courseTable.dayOfWeek.saturday' => 'Sat',
			'courseTable.dayOfWeekLong.sunday' => 'Sunday',
			'courseTable.dayOfWeekLong.monday' => 'Monday',
			'courseTable.dayOfWeekLong.tuesday' => 'Tuesday',
			'courseTable.dayOfWeekLong.wednesday' => 'Wednesday',
			'courseTable.dayOfWeekLong.thursday' => 'Thursday',
			'courseTable.dayOfWeekLong.friday' => 'Friday',
			'courseTable.dayOfWeekLong.saturday' => 'Saturday',
			'courseDetail.infoCard.teacher' => 'Instructor',
			'courseDetail.infoCard.classes' => 'Classes',
			'courseDetail.infoCard.period' => 'Class Time',
			'courseDetail.infoCard.credits' => 'Credits',
			'courseDetail.infoCard.hours' => 'Hours',
			'courseDetail.infoCard.phase' => 'Phase',
			'courseDetail.infoCard.type' => 'Type',
			'courseDetail.infoCard.typeDescription' => '○ Department Required\n△ University Required\n☆ General Elective\n● Department Required (Major)\n▲ University Required (Major)\n★ Major Elective',
			'courseDetail.infoCard.classroom' => 'Classroom',
			'courseDetail.infoCard.findClassroomComingSoon' => 'Classroom search is coming soon.',
			'courseDetail.infoCard.findClassroomOnMap' => 'Find classroom on map',
			'iSchoolPlus.network.loadingNetworkHint' => 'I-School Plus requires the NTUT network.',
			'iSchoolPlus.network.title' => 'Unable to connect to I-School Plus',
			'iSchoolPlus.network.description' => 'I-School Plus is restricted by NTUT security policy. Connect through campus Wi-Fi or VPN, then try this feature again.',
			'iSchoolPlus.network.stillTrying' => 'The connection attempt is still running. Retry will be available when it finishes.',
			'iSchoolPlus.network.learnMore' => 'Learn More',
			'iSchoolPlus.network.openGuide' => 'View VPN Instructions',
			'iSchoolPlus.network.openGuideFailed' => 'Unable to open the VPN instructions. Please try again later.',
			'profile.dataDisclaimer' => 'Reference only. Not official.',
			'profile.passwordExpiry.expired' => 'Your password has expired. Please change it as soon as possible.',
			'profile.passwordExpiry.warning' => ({required num days}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(days, one: 'Password expires in 1 day', other: 'Password expires in ${days} days', ), 
			'profile.passwordExpiry.action' => 'Change',
			'profile.sections.accountSettings' => 'Account Settings',
			'profile.sections.appSettings' => 'App Settings',
			'profile.sections.dangerZone' => 'Danger Zone',
			'profile.options.ntutWifi' => 'Connect to NTUT-802.1X',
			'profile.options.changePassword' => 'Change Password',
			'profile.options.changeAvatar' => 'Change Avatar',
			'profile.options.supportUs' => 'Support Us',
			'profile.options.about' => 'About TAT',
			'profile.options.npcClub' => 'NTUT Programming Club',
			'profile.options.preferences' => 'Preferences',
			'profile.options.logout' => 'Sign Out',
			'profile.logoutFailed' => 'Failed to sign out. Please try again.',
			'profile.avatar.uploading' => 'Updating avatar…',
			'profile.avatar.uploadSuccess' => 'Avatar updated',
			'profile.avatar.tooLarge' => 'Image exceeds the 20 MB size limit',
			'profile.avatar.invalidFormat' => 'Unrecognized image format',
			'profile.avatar.uploadFailed' => 'Failed to change avatar. Please try again later.',
			'profile.dangerZone.nonFlutterCrash' => 'Non-Flutter Framework Crash',
			'profile.dangerZone.nonFlutterCrashException' => 'Simulation of asynchronous error',
			'profile.dangerZone.closedTitle' => 'Bar is currently closed',
			'profile.dangerZone.closedMessage' => 'The bar is closed today, come back another time to explore!',
			'profile.dangerZone.kickedMessage' => 'You were kicked out by the staff. Better head home and rest!',
			'profile.dangerZone.fireMessage' => 'Bar is on fire',
			'profile.dangerZone.barOpen' => 'The bar is now open',
			'profile.dangerZone.barClosed' => 'The bar has closed down',
			'profile.dangerZone.goAction' => ({required Object action}) => 'Go to the bar and ${action}',
			'profile.dangerZone.actions.0' => 'order 0 beers',
			'profile.dangerZone.actions.1' => 'order 999999999 beers',
			'profile.dangerZone.actions.2' => 'order 1 lizard',
			'profile.dangerZone.actions.3' => 'order -1 beer',
			'profile.dangerZone.actions.4' => 'order 1 asdfghjkl',
			'profile.dangerZone.actions.5' => 'order 1 bowl of fried rice',
			'profile.dangerZone.actions.6' => 'get kicked out by the staff',
			'profile.dangerZone.clearCache' => 'Clear Cache',
			'profile.dangerZone.clearCookies' => 'Clear Cookies',
			'profile.dangerZone.clearPreferences' => 'Clear Preferences',
			'profile.dangerZone.clearCredentials' => 'Clear Credentials',
			'profile.dangerZone.clearUserData' => 'Clear User Data',
			'profile.dangerZone.cleared' => ({required Object item}) => '${item} cleared',
			'profile.dangerZone.clearFailed' => ({required Object item}) => 'Failed to clear ${item}',
			'profile.dangerZone.items.cache' => 'Cache',
			'profile.dangerZone.items.cookies' => 'Cookies',
			'profile.dangerZone.items.preferences' => 'Preferences',
			'profile.dangerZone.items.credentials' => 'Credentials',
			'profile.dangerZone.items.userData' => 'User data',
			'scanner.title' => 'QR Code Login',
			'scanner.scanInstruction' => 'Place the QR code in the box',
			'scanner.loginIStudy' => 'Login to iSchool Plus',
			'scanner.success' => 'Login successful',
			'scanner.failed' => 'Login failed',
			'scanner.processing' => 'Processing…',
			'scanner.loggingIn' => 'Logging in…',
			'scanner.permissionDenied' => 'Camera permission required to scan QR codes',
			'scanner.permissionDeniedDescription' => 'Please enable camera access in your device settings and try again.',
			'scanner.cameraError' => 'Unable to start the camera. Please check your hardware or try again later.',
			'scanner.errors."201"' => 'Mobile login required',
			'scanner.errors."202"' => 'Error occurred. Please go to "Home" and click "Outside school login"',
			'scanner.errors."203"' => 'You are already logged in',
			'scanner.errors."204"' => 'The QR code session has ended. Please refresh the page.',
			'scanner.errors."205"' => 'Already logged in. Log out from the portal first to switch users.',
			'scanner.errors."206"' => 'The QR code has expired. Please refresh the page on your computer.',
			'scanner.errors.unknown' => 'Login failed. Please check the QR code or refresh the page.',
			'scanner.howTo' => 'Open i.ntut.club on your computer and select QR code login',
			'scanner.guide.title' => 'How to login?',
			'scanner.guide.step1' => '1. Go to the following URL on your computer:',
			'scanner.guide.url' => 'https://i.ntut.club',
			'scanner.guide.step2' => '2. Click "Outside school login" in the navigation bar',
			'scanner.guide.step3' => '3. Click "Scan QR code"',
			'scanner.guide.button' => 'Got it',
			'scanner.invalidUrl' => 'Invalid URL',
			'ntutWifi.manualOnlyPermission' => 'NTUT-802.1X can currently only be set up manually.',
			'ntutWifi.compatAvailablePermission' => 'Wi-Fi can be set up using compatibility mode. Allow TAT to control Wi-Fi to use network suggestions.',
			'ntutWifi.compatSavedPermission' => 'Wi-Fi was last set up using compatibility mode. Allow TAT to control Wi-Fi to use network suggestions.',
			'ntutWifi.manualUpdateRequired' => 'TAT cannot update your Wi-Fi configuration. Update it manually in system Wi-Fi settings.',
			'ntutWifi.accountLockoutWarning' => 'After changing your portal password, promptly update the Wi-Fi password on all your devices to avoid locking your account.',
			'ntutWifi.openPermissionSettingsFailed' => 'Unable to open permission settings',
			'ntutWifi.permissionRequired' => 'Allow TAT to control Wi-Fi for automatic setup, or follow the manual guide below.',
			'ntutWifi.connectTitle' => 'Connect to campus WiFi',
			'ntutWifi.description' => 'Follow the manual connection guide below, or use the button at the bottom to set up NTUT-802.1X automatically.',
			'ntutWifi.addConfiguration' => 'Enable auto-join',
			'ntutWifi.removeConfiguration' => 'Remove auto-join configuration',
			'ntutWifi.autoSetup.title' => 'Automatic connection setup',
			'ntutWifi.autoSetup.automaticUpdateTitle' => 'Update your Wi-Fi password automatically',
			'ntutWifi.autoSetup.automaticUpdateDescription' => 'After setting up Wi-Fi with TAT, sign in to TAT again when your campus portal password changes to update your Wi-Fi configuration automatically.',
			'ntutWifi.autoSetup.confirmUpdateTitle' => 'Update your Wi-Fi password',
			'ntutWifi.autoSetup.confirmUpdateDescription' => 'After setting up Wi-Fi with TAT, sign in to TAT again when your campus portal password changes and follow the prompt to update your Wi-Fi configuration.',
			'ntutWifi.autoSetup.avoidAutoJoinTitle' => 'Avoid unexpected connections',
			'ntutWifi.autoSetup.avoidAutoJoinDescription' => 'To prevent your device from joining campus Wi-Fi automatically, turn off auto-join in system Wi-Fi settings and connect manually when needed.',
			'ntutWifi.autoSetup.iosSettingsHint' => 'Go to Settings → Wi-Fi.',
			'ntutWifi.setupFeedback.approvalRejectedRetry' => 'Wi-Fi control permission was denied. Try again or set up Wi-Fi manually.',
			'ntutWifi.setupFeedback.approvalRejectedManual' => 'Wi-Fi control permission was denied. Follow the manual guide.',
			'ntutWifi.setupFeedback.failedRetry' => 'Setup failed. Try again or set up Wi-Fi manually.',
			'ntutWifi.setupFeedback.cancelled' => 'Setup cancelled.',
			'ntutWifi.setupFeedback.compatSuccess' => 'Wi-Fi configuration saved. Check the connection in system settings.',
			'ntutWifi.setupFeedback.compatAlreadyExists' => 'This network already exists. Check the saved credentials in Wi-Fi settings.',
			'ntutWifi.manualGuide.title' => 'Manual connection guide',
			'ntutWifi.manualGuide.selectNetwork' => '1. Select the network',
			'ntutWifi.manualGuide.openAndroid' => 'Open Wi-Fi settings and select NTUT-802.1X.',
			'ntutWifi.manualGuide.openIos' => 'Go to Settings → Wi-Fi and select NTUT-802.1X.',
			'ntutWifi.manualGuide.enterAccount' => '2. Enter your portal credentials',
			'ntutWifi.manualGuide.connect' => '3. Confirm and connect',
			'ntutWifi.manualGuide.configureAndroid' => 'Choose PEAP, GTC and system certificates. Set the domain to ntut.edu.tw, then connect.',
			'ntutWifi.manualGuide.configureOlderAndroid' => 'Use PEAP, GTC, system certificates and the domain ntut.edu.tw. Field names may vary by version.',
			'ntutWifi.manualGuide.copyIdentity' => 'Copy username',
			'ntutWifi.manualGuide.copyPassword' => 'Copy password',
			'ntutWifi.manualGuide.removeManually' => 'To remove this network, forget it in system Wi-Fi settings.',
			'ntutWifi.manualGuide.trustIos' => 'Tap Join. If prompted about a certificate, verify that it belongs to the campus server at ntut.edu.tw before trusting it.',
			'ntutWifi.title' => 'NTUT-802.1X',
			'ntutWifi.entryDescription' => 'Automatically add NTUT-802.1X with your saved portal credentials',
			'ntutWifi.intro' => 'Add NTUT-802.1X with your saved portal credentials.',
			'ntutWifi.accountHint' => 'Use your student or staff ID directly. Do not append @ntut.edu.tw.',
			'ntutWifi.androidVersion' => ({required Object sdkInt}) => 'Android API ${sdkInt}',
			'ntutWifi.unsupportedPlatform' => 'This device only supports manual setup. Follow the guide below to connect to campus Wi-Fi.',
			'ntutWifi.notLoggedIn' => 'Sign in to use your portal credentials.',
			'ntutWifi.credentialsMissing' => 'Sign in again to save your portal password.',
			'ntutWifi.olderAndroidWarning' => 'Field names may differ on Android 10 and 11.',
			'ntutWifi.copyFailed' => 'Copy failed',
			'ntutWifi.openSettingsFailed' => 'Unable to open Wi-Fi settings',
			'ntutWifi.openPanelFailed' => 'Unable to open the Wi-Fi quick panel',
			'ntutWifi.systemCertificatesHint' => 'Uses system certificates, domain ntut.edu.tw, and PEAP/GTC.',
			'ntutWifi.automaticProvisionUnavailable' => 'Use the manual settings below.',
			'ntutWifi.compatModeSavedHint' => 'Wi-Fi was last set up using compatibility mode.',
			'ntutWifi.compatUpdateRequired' => 'Your portal credentials changed. Set up Wi-Fi again to update them.',
			'ntutWifi.suggestionFallbackRequired' => 'Automatic setup did not finish. Try again or follow the manual guide below.',
			'ntutWifi.legacyManualOnly' => 'This Android version only supports manual setup. Follow the guide below to connect to campus Wi-Fi.',
			'ntutWifi.removal.button' => 'Remove NTUT-802.1X configuration',
			'ntutWifi.removal.title' => 'Remove NTUT-802.1X?',
			'ntutWifi.removal.confirmation.android10' => 'Remove TAT\'s network suggestions and stop automatic updates? This may disconnect Wi-Fi. Manually saved networks must be forgotten in Wi-Fi settings.',
			'ntutWifi.removal.confirmation.android' => 'Remove TAT\'s network suggestions and stop automatic updates? This may disconnect Wi-Fi. Compatibility-mode or manually saved networks must be forgotten in Wi-Fi settings.',
			'ntutWifi.removal.confirmation.ios' => 'Request removal of TAT\'s configuration and stop automatic updates? This may disconnect Wi-Fi. Configurations added elsewhere remain unchanged.',
			'ntutWifi.removal.confirm' => 'Remove configuration',
			'ntutWifi.removal.removing' => 'Removing configuration…',
			'ntutWifi.removal.removed' => 'TAT\'s suggestions were removed and automatic updates are off. Forget manually saved networks in Wi-Fi settings.',
			'ntutWifi.removal.requested' => 'Removal requested and automatic updates are off. Check Settings > Wi-Fi to confirm.',
			'ntutWifi.removal.manualRequired' => 'Automatic updates are off. Forget the saved network in Wi-Fi settings.',
			'ntutWifi.removal.unsupported' => 'Forget the network manually in Wi-Fi settings.',
			'ntutWifi.removal.failed' => 'Removal failed. Try again or forget the network in Wi-Fi settings.',
			'ntutWifi.removal.snackbar.removed' => 'Network suggestions removed',
			'ntutWifi.removal.snackbar.requested' => 'Removal requested',
			'ntutWifi.removal.snackbar.manualRequired' => 'Forget the saved network in Wi-Fi settings',
			'ntutWifi.removal.snackbar.unsupported' => 'Manual removal required',
			'ntutWifi.removal.snackbar.failed' => 'Removal failed',
			'ntutWifi.ios.intro' => 'Join NTUT-802.1X with your saved portal credentials and approve the system prompt.',
			'ntutWifi.ios.connect' => 'Connect to NTUT-802.1X',
			'ntutWifi.ios.certificatesHint' => 'Uses PEAP and system-trusted certificates for ntut.edu.tw.',
			'ntutWifi.ios.deviceRequired' => 'Automatic setup requires a physical iPhone or iPad.',
			'ntutWifi.ios.configured' => 'Configuration saved. Check Settings > Wi-Fi for connection status.',
			'ntutWifi.ios.cancelled' => 'Request cancelled.',
			'ntutWifi.ios.alreadyAssociated' => 'Already connected. Check the saved credentials in Settings > Wi-Fi.',
			'ntutWifi.ios.updateRequired' => 'Your credentials changed. Connect again to update them.',
			'ntutWifi.ios.openSettings' => '1. Open Settings > Wi-Fi.',
			'ntutWifi.ios.enterCredentials' => '3. Enter your credentials. Only trust the campus server\'s certificate.',
			'ntutWifi.sections.quickActions' => 'Quick Actions',
			'ntutWifi.sections.recommendedSettings' => 'Recommended Settings',
			'ntutWifi.sections.fallback' => 'Manual Fallback',
			'ntutWifi.actions.autoProvision' => 'Add NTUT-802.1X Automatically',
			'ntutWifi.actions.autoProvisioning' => 'Adding NTUT-802.1X…',
			'ntutWifi.actions.retryCompatProvision' => 'Retry with Compat Mode',
			'ntutWifi.actions.updateCompatProvision' => 'Update with Compat Mode',
			'ntutWifi.actions.openWifiSettings' => 'Open Wi-Fi Settings',
			'ntutWifi.actions.openWifiPanel' => 'Open Wi-Fi Panel',
			'ntutWifi.actions.openWifiPermissionSettings' => 'Open permission settings',
			'ntutWifi.fields.ssid' => 'Network name',
			'ntutWifi.fields.eapMethod' => 'EAP method',
			'ntutWifi.fields.phase2Auth' => 'Phase 2 authentication',
			'ntutWifi.fields.identity' => 'Identity',
			'ntutWifi.fields.password' => 'Password',
			'ntutWifi.fields.caCertificate' => 'CA certificate',
			'ntutWifi.fields.domain' => 'Domain',
			'ntutWifi.fieldValues.passwordSaved' => 'Saved on this device and ready to copy',
			'ntutWifi.fieldValues.passwordUnavailable' => 'Sign in again to copy the password',
			'ntutWifi.fieldValues.systemCertificates' => 'Use system certificates',
			'ntutWifi.fallbackSteps.openSettings' => '1. Open Wi-Fi settings or the Wi-Fi quick panel.',
			'ntutWifi.fallbackSteps.selectNetwork' => '2. Choose or add NTUT-802.1X.',
			'ntutWifi.fallbackSteps.useDisplayedValues' => '3. Fill in the SSID, PEAP, GTC, identity, password, and domain shown below.',
			'ntutWifi.provisioning.success' => 'Wi-Fi network suggestion added.',
			'ntutWifi.provisioning.successPendingWifi' => 'Network suggestion added. Turn on Wi-Fi.',
			'ntutWifi.provisioning.approvalPending' => 'Approve the Wi-Fi setup request from your device.',
			'ntutWifi.provisioning.approvalRejected' => 'Allow TAT in Wi-Fi control settings or set up Wi-Fi manually.',
			'ntutWifi.provisioning.validationUnavailable' => 'Wi-Fi setup could not be completed. Follow the manual guide.',
			'ntutWifi.provisioning.unsupportedPlatform' => 'Automatic setup is unavailable.',
			'ntutWifi.provisioning.failed' => 'Setup failed. Try manual setup.',
			'ntutWifi.provisioning.compatSuccess' => 'Wi-Fi configuration saved.',
			'ntutWifi.provisioning.compatAlreadyExists' => 'Network already saved. Check its password in Wi-Fi settings.',
			'ntutWifi.provisioning.compatCancelled' => 'Update cancelled.',
			'ntutWifi.provisioning.compatFailed' => 'Update failed. Try manual setup.',
			'ntutWifi.compatPrompt.title' => 'Update NTUT-802.1X',
			'ntutWifi.compatPrompt.updateNow' => 'Update now',
			'ntutWifi.compatPrompt.later' => 'Later',
			'ntutWifi.compatPrompt.credentialChanged' => 'Your portal credentials changed. Update the previously saved NTUT-802.1X system Wi-Fi configuration.',
			'ntutWifi.compatPrompt.suggestionFallbackRequired' => 'Automatic NTUT-802.1X refresh failed. Do you want to switch to compat mode and update it now?',
			'kioskLogin.qrCode' => 'login QR code',
			'kioskLogin.refresh' => 'Regenerate',
			'kioskLogin.notice' => 'Use the iPad at the voting venue to scan this QR code.\nTo protect your privacy, do not share this QR code with anyone.',
			'kioskLogin.loadFailed' => 'Unable to generate the login code. Please try again later.',
			'kioskLogin.invalidSsoUrl' => 'The login URL is invalid. Unable to generate the login code.',
			'enrollmentStatus.learning' => 'Enrolled',
			'enrollmentStatus.leaveOfAbsence' => 'Leave of Absence',
			'enrollmentStatus.droppedOut' => 'Dropped Out',
			'enrollmentStatus.graduated' => 'Graduated',
			'about.description' => 'Project Tattoo (TAT) is an unofficial campus life assistant for National Taipei University of Technology (NTUT). Our goal is to provide a better student experience through a modern and user-friendly interface.',
			'about.developers' => 'Developers',
			'about.helpTranslate' => 'Help us translate TAT!',
			'about.viewSource' => 'View source code and contributions',
			'about.relatedLinks' => 'Related Links',
			'about.privacyPolicy' => 'Privacy Policy',
			'about.privacyPolicyUrl' => 'https://github.com/NTUT-NPC/tattoo/blob/main/PRIVACY.md',
			'about.viewPrivacyPolicy' => 'View our privacy policy',
			'about.openSourceLicenses' => 'Open Source Licenses',
			'about.viewOpenSourceLicenses' => 'TAT\'s implementation is made possible by the open source community',
			'about.copyright' => '© 2025 NTUT Programming Club\nLicensed under the GNU GPL v3.0',
			'forceUpdate.title' => 'Update Available',
			'forceUpdate.message' => 'Please update to the latest version to continue using TAT.',
			'forceUpdate.requiredVersion' => ({required Object version}) => 'Version ${version}',
			'forceUpdate.updateButton' => 'Update Now',
			'forceUpdate.later' => 'Later',
			'forceUpdate.view' => 'View',
			'forceUpdate.isForced' => 'This update is required.',
			'regedit.title' => 'Registry Editor',
			'regedit.fetch' => 'Fetch from remote',
			'regedit.noRegistry' => 'No Registry Keys',
			'regedit.refreshed' => 'Registry refreshed',
			_ => null,
		} ?? switch (path) {
			'regedit.reset' => 'Reset to default',
			'regedit.status.local' => 'Local Default',
			'regedit.status.remote' => 'Remote Config',
			'regedit.status.localOverride' => 'User Override',
			'regedit.status.remoteOverride' => 'Forced (Remote)',
			'regedit.invalidInput' => 'Invalid input',
			'changePassword.title' => 'Change Password',
			'changePassword.expiredNotice' => 'Your password has expired. Please change it now.',
			'changePassword.currentPassword' => 'Current Password',
			'changePassword.newPassword' => 'New Password',
			'changePassword.confirmPassword' => 'Confirm New Password',
			'changePassword.submit' => 'Change Password',
			'changePassword.success' => 'Password changed successfully',
			'changePassword.signInWithNewPassword' => 'Password changed. Sign in with your new password.',
			'changePassword.passwordRequirement' => 'Passwords must be 8 to 14 characters and include uppercase and lowercase letters, a number, and a symbol. They must not contain your account ID or match any of your previous three passwords.',
			'changePassword.afterChangeNotice' => 'After changing your password, promptly sign in again on your other devices and update saved passwords in Wi-Fi, email clients, and other apps. Repeated automatic retries may lock your account.',
			'changePassword.errors.emptyFields' => 'Please fill in all fields',
			'changePassword.errors.mismatch' => 'New passwords do not match',
			'changePassword.errors.failed' => ({required Object error}) => 'Password change failed: ${error}',
			'changePassword.errors.invalidLength' => 'Password length must be between 8 and 14 characters',
			'changePassword.errors.invalidComplexity' => 'Password must contain uppercase, lowercase, numbers, and symbols',
			'changePassword.errors.sameAsUsername' => 'Password cannot be the same as your student ID',
			'changePassword.errors.server.authFailed' => 'Current password is incorrect',
			'changePassword.errors.server.minAge' => 'Password cannot be changed more than once per day',
			'changePassword.errors.server.historyRepeat' => 'Password cannot be the same as any of the last 3 passwords used',
			'changePassword.errors.server.sameAsUsername' => 'Password cannot be the same as your student ID',
			'changePassword.errors.server.length' => 'Password length must be between 8 and 14 characters',
			'changePassword.errors.server.complexity' => 'Password must contain uppercase, lowercase, numbers, and symbols',
			_ => null,
		};
	}
}
