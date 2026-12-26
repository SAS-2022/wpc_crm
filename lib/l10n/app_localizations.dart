import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'WPC CRM'**
  String get appTitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get signInFailed;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @noAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'No access'**
  String get noAccessTitle;

  /// No description provided for @noAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is not set up or has been deactivated. Contact your sales manager.'**
  String get noAccessBody;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcome(String name);

  /// No description provided for @roleSalesExec.
  ///
  /// In en, this message translates to:
  /// **'Sales executive'**
  String get roleSalesExec;

  /// No description provided for @roleKam.
  ///
  /// In en, this message translates to:
  /// **'Key account manager'**
  String get roleKam;

  /// No description provided for @roleSalesManager.
  ///
  /// In en, this message translates to:
  /// **'Sales manager'**
  String get roleSalesManager;

  /// No description provided for @roleGm.
  ///
  /// In en, this message translates to:
  /// **'General manager'**
  String get roleGm;

  /// No description provided for @clients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clients;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @visits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visits;

  /// No description provided for @liveTracking.
  ///
  /// In en, this message translates to:
  /// **'Live tracking'**
  String get liveTracking;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get addUser;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit user'**
  String get editUser;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @keyAccountManager.
  ///
  /// In en, this message translates to:
  /// **'Key account manager'**
  String get keyAccountManager;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @hrLimitedUserNote.
  ///
  /// In en, this message translates to:
  /// **'HR can change the name, joining date, department, attendance, work sites, overtime and work schedule here. The other details are kept by the sales manager / GM.'**
  String get hrLimitedUserNote;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @errorWithMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @noUsers.
  ///
  /// In en, this message translates to:
  /// **'No users yet'**
  String get noUsers;

  /// No description provided for @clientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} clients · {green} visited recently'**
  String clientsCount(int count, int green);

  /// No description provided for @allSalespeople.
  ///
  /// In en, this message translates to:
  /// **'All sales executives'**
  String get allSalespeople;

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @noClients.
  ///
  /// In en, this message translates to:
  /// **'No clients'**
  String get noClients;

  /// No description provided for @importClients.
  ///
  /// In en, this message translates to:
  /// **'Import clients'**
  String get importClients;

  /// No description provided for @importPickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose Odoo export (.xlsx or .csv)'**
  String get importPickFile;

  /// No description provided for @importReading.
  ///
  /// In en, this message translates to:
  /// **'Reading file…'**
  String get importReading;

  /// No description provided for @importResolving.
  ///
  /// In en, this message translates to:
  /// **'Reading locations {done}/{total}'**
  String importResolving(int done, int total);

  /// No description provided for @importNew.
  ///
  /// In en, this message translates to:
  /// **'New clients'**
  String get importNew;

  /// No description provided for @importUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated clients'**
  String get importUpdated;

  /// No description provided for @importUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get importUnchanged;

  /// No description provided for @importNoLocation.
  ///
  /// In en, this message translates to:
  /// **'New clients without location'**
  String get importNoLocation;

  /// No description provided for @importUnresolved.
  ///
  /// In en, this message translates to:
  /// **'New clients – location link unreadable (saved without location)'**
  String get importUnresolved;

  /// No description provided for @importDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Same VAT number, merged'**
  String get importDuplicates;

  /// No description provided for @importUnknownSalespeople.
  ///
  /// In en, this message translates to:
  /// **'Odoo salespeople not linked to a user'**
  String get importUnknownSalespeople;

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importConfirm;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Import complete: {added} added, {updated} updated'**
  String importDone(int added, int updated);

  /// No description provided for @importResolverUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Short location links could not be read (server function not available). Those clients are saved without a location.'**
  String get importResolverUnavailable;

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

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @salesExecutive.
  ///
  /// In en, this message translates to:
  /// **'Sales executive'**
  String get salesExecutive;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get openInMaps;

  /// No description provided for @editClient.
  ///
  /// In en, this message translates to:
  /// **'Edit client'**
  String get editClient;

  /// No description provided for @lastVisit.
  ///
  /// In en, this message translates to:
  /// **'Last visit'**
  String get lastVisit;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'VAT number'**
  String get vat;

  /// No description provided for @odooSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Odoo salesperson'**
  String get odooSalesperson;

  /// No description provided for @odooSalespersonName.
  ///
  /// In en, this message translates to:
  /// **'Odoo salesperson name'**
  String get odooSalespersonName;

  /// No description provided for @odooSalespersonHelp.
  ///
  /// In en, this message translates to:
  /// **'Exactly as in the Odoo export, e.g. Sami Mansour @ Sales'**
  String get odooSalespersonHelp;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get invalidNumber;

  /// No description provided for @mergedContacts.
  ///
  /// In en, this message translates to:
  /// **'Merged contacts'**
  String get mergedContacts;

  /// No description provided for @noLocation.
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get noLocation;

  /// No description provided for @statusAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statusAll;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @showAllClients.
  ///
  /// In en, this message translates to:
  /// **'Show all clients'**
  String get showAllClients;

  /// No description provided for @addVisit.
  ///
  /// In en, this message translates to:
  /// **'Add visit'**
  String get addVisit;

  /// No description provided for @saveVisit.
  ///
  /// In en, this message translates to:
  /// **'Save visit'**
  String get saveVisit;

  /// No description provided for @visitNotes.
  ///
  /// In en, this message translates to:
  /// **'What was done at the visit'**
  String get visitNotes;

  /// No description provided for @visitNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Products discussed, orders, follow-ups…'**
  String get visitNotesHint;

  /// No description provided for @visitNotesRequired.
  ///
  /// In en, this message translates to:
  /// **'Write what was done at the visit'**
  String get visitNotesRequired;

  /// No description provided for @visitSaved.
  ///
  /// In en, this message translates to:
  /// **'Visit saved'**
  String get visitSaved;

  /// No description provided for @visitAlreadyTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Already visited today'**
  String get visitAlreadyTodayTitle;

  /// No description provided for @visitAlreadyToday.
  ///
  /// In en, this message translates to:
  /// **'You already saved a visit to this client today at {time}. Only one visit per client per day: open it to add photos or comments.'**
  String visitAlreadyToday(String time);

  /// No description provided for @openVisit.
  ///
  /// In en, this message translates to:
  /// **'Open visit'**
  String get openVisit;

  /// No description provided for @gettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Getting your location…'**
  String get gettingLocation;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable. Turn on GPS and try again.'**
  String get locationUnavailable;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Allow it in the phone settings.'**
  String get locationPermissionDenied;

  /// No description provided for @locationAccuracy.
  ///
  /// In en, this message translates to:
  /// **'GPS accuracy ±{meters} m'**
  String locationAccuracy(int meters);

  /// No description provided for @distanceFromClient.
  ///
  /// In en, this message translates to:
  /// **'{distance} from the client'**
  String distanceFromClient(String distance);

  /// No description provided for @farFromClientWarning.
  ///
  /// In en, this message translates to:
  /// **'You are {distance} from this client. The visit will be flagged as far from the client. Save anyway?'**
  String farFromClientWarning(String distance);

  /// No description provided for @mockedLocationWarning.
  ///
  /// In en, this message translates to:
  /// **'Fake GPS detected. This visit will be flagged.'**
  String get mockedLocationWarning;

  /// No description provided for @setClientLocationHere.
  ///
  /// In en, this message translates to:
  /// **'Set the client\'s location to my current position'**
  String get setClientLocationHere;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @visitHistory.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visitHistory;

  /// No description provided for @noVisits.
  ///
  /// In en, this message translates to:
  /// **'No visits yet'**
  String get noVisits;

  /// No description provided for @farFlag.
  ///
  /// In en, this message translates to:
  /// **'Far from client ({distance})'**
  String farFlag(String distance);

  /// No description provided for @fakeGpsFlag.
  ///
  /// In en, this message translates to:
  /// **'Fake GPS'**
  String get fakeGpsFlag;

  /// No description provided for @emailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Enter the password used the first time, or delete the account in Firebase Console → Authentication and try again.'**
  String get emailInUse;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteUserTitle(String name);

  /// No description provided for @deleteUserBody.
  ///
  /// In en, this message translates to:
  /// **'The user is deleted for good: their login account (the email can be used again), profile and location data. Their clients become unassigned and their team loses its KAM. Their visits, plans, attendance and leave are kept.'**
  String get deleteUserBody;

  /// No description provided for @userDeleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted'**
  String get userDeleted;

  /// No description provided for @savedWithClients.
  ///
  /// In en, this message translates to:
  /// **'Saved · {count} clients from Odoo assigned'**
  String savedWithClients(int count);

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on map'**
  String get pickOnMap;

  /// No description provided for @pickOnMapHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map so the pin is on the client\'s location'**
  String get pickOnMapHint;

  /// No description provided for @useThisLocation.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get useThisLocation;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @importLocationsOnly.
  ///
  /// In en, this message translates to:
  /// **'Import locations only (client name + location)'**
  String get importLocationsOnly;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @locationSheetColumns.
  ///
  /// In en, this message translates to:
  /// **'The sheet needs a header row with:\n• Client name (\"Name\" or \"Complete Name\") or \"Tax ID\"\n• A location: a Google Maps link (\"Location\" or \"Google Pin\"), \"24.71, 46.67\" text, or \"Latitude\" + \"Longitude\" columns'**
  String get locationSheetColumns;

  /// No description provided for @shortLinksUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Short Google Maps links can\'t be read until the server function is deployed. Use full links or coordinates for now.'**
  String get shortLinksUnavailable;

  /// No description provided for @locationsToSet.
  ///
  /// In en, this message translates to:
  /// **'Clients getting a location'**
  String get locationsToSet;

  /// No description provided for @locationsToReplace.
  ///
  /// In en, this message translates to:
  /// **'Clients whose location will change'**
  String get locationsToReplace;

  /// No description provided for @clientNotFound.
  ///
  /// In en, this message translates to:
  /// **'No matching client'**
  String get clientNotFound;

  /// No description provided for @sameNameSeveralClients.
  ///
  /// In en, this message translates to:
  /// **'Name matches several clients (add Tax ID)'**
  String get sameNameSeveralClients;

  /// No description provided for @locationUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Location couldn\'t be read'**
  String get locationUnreadable;

  /// No description provided for @replaceExistingLocations.
  ///
  /// In en, this message translates to:
  /// **'Also replace locations that are already set'**
  String get replaceExistingLocations;

  /// No description provided for @updateLocationsButton.
  ///
  /// In en, this message translates to:
  /// **'Update {count} locations'**
  String updateLocationsButton(int count);

  /// No description provided for @locationsUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count} locations updated'**
  String locationsUpdated(int count);

  /// No description provided for @everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get everyone;

  /// No description provided for @withKam.
  ///
  /// In en, this message translates to:
  /// **'With KAM {name}'**
  String withKam(String name);

  /// No description provided for @kamWasThere.
  ///
  /// In en, this message translates to:
  /// **'{name} (KAM) was at this visit'**
  String kamWasThere(String name);

  /// No description provided for @markedHoursLater.
  ///
  /// In en, this message translates to:
  /// **'Marked {hours} h after the visit'**
  String markedHoursLater(int hours);

  /// No description provided for @iWasThere.
  ///
  /// In en, this message translates to:
  /// **'I was at this visit'**
  String get iWasThere;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @visitedBy.
  ///
  /// In en, this message translates to:
  /// **'Visited by {name}'**
  String visitedBy(String name);

  /// No description provided for @openClient.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openClient;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @noComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get noComments;

  /// No description provided for @writeComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get writeComment;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @pasteMapsLink.
  ///
  /// In en, this message translates to:
  /// **'Paste Google Maps link'**
  String get pasteMapsLink;

  /// No description provided for @pasteMapsLinkHint.
  ///
  /// In en, this message translates to:
  /// **'https://maps.app.goo.gl/… or 24.63, 46.80'**
  String get pasteMapsLinkHint;

  /// No description provided for @linkUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read a location from this link. Open it in Google Maps, tap Share → Copy link, and paste that.'**
  String get linkUnreadable;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{m} min ago'**
  String minutesAgo(int m);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{h} h ago'**
  String hoursAgo(int h);

  /// No description provided for @liveUpdated.
  ///
  /// In en, this message translates to:
  /// **'Live · updated {ago}'**
  String liveUpdated(String ago);

  /// No description provided for @liveGpsOff.
  ///
  /// In en, this message translates to:
  /// **'Online, but GPS is turned off'**
  String get liveGpsOff;

  /// No description provided for @liveNoFix.
  ///
  /// In en, this message translates to:
  /// **'Online, no new location since {ago}'**
  String liveNoFix(String ago);

  /// No description provided for @liveOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline · last seen {ago}'**
  String liveOffline(String ago);

  /// No description provided for @liveNotAlways.
  ///
  /// In en, this message translates to:
  /// **'Location is not set to \"Allow all the time\" on this phone'**
  String get liveNotAlways;

  /// No description provided for @noTrackedStaff.
  ///
  /// In en, this message translates to:
  /// **'No sales staff to show'**
  String get noTrackedStaff;

  /// No description provided for @noLocationYet.
  ///
  /// In en, this message translates to:
  /// **'No location received yet'**
  String get noLocationYet;

  /// No description provided for @showEveryone.
  ///
  /// In en, this message translates to:
  /// **'Show everyone'**
  String get showEveryone;

  /// No description provided for @callPhone.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callPhone;

  /// No description provided for @sharingOn.
  ///
  /// In en, this message translates to:
  /// **'Location sharing is on'**
  String get sharingOn;

  /// No description provided for @sharingIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Location sharing is on, but needs attention'**
  String get sharingIncomplete;

  /// No description provided for @sharingOff.
  ///
  /// In en, this message translates to:
  /// **'Location sharing is off'**
  String get sharingOff;

  /// No description provided for @issueGpsOff.
  ///
  /// In en, this message translates to:
  /// **'GPS is turned off'**
  String get issueGpsOff;

  /// No description provided for @issueLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is not allowed'**
  String get issueLocationDenied;

  /// No description provided for @issueNotAlways.
  ///
  /// In en, this message translates to:
  /// **'Set location to \"Allow all the time\"'**
  String get issueNotAlways;

  /// No description provided for @issueNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications (keeps sharing running)'**
  String get issueNotifications;

  /// No description provided for @issueBattery.
  ///
  /// In en, this message translates to:
  /// **'Turn off battery optimization for this app'**
  String get issueBattery;

  /// No description provided for @fix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get fix;

  /// No description provided for @xiaomiHint.
  ///
  /// In en, this message translates to:
  /// **'On Xiaomi, Huawei or Oppo phones also open App settings → turn on Autostart and set Battery saver to \"No restrictions\".'**
  String get xiaomiHint;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get appSettings;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @myPlan.
  ///
  /// In en, this message translates to:
  /// **'My plan'**
  String get myPlan;

  /// No description provided for @planOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s plan'**
  String planOf(String name);

  /// No description provided for @addToTodaysPlan.
  ///
  /// In en, this message translates to:
  /// **'Add to today\'s plan'**
  String get addToTodaysPlan;

  /// No description provided for @onTodaysPlan.
  ///
  /// In en, this message translates to:
  /// **'On today\'s plan'**
  String get onTodaysPlan;

  /// No description provided for @moveToSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Move to another salesperson'**
  String get moveToSalesperson;

  /// No description provided for @clientType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get clientType;

  /// No description provided for @clientTypeCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get clientTypeCompany;

  /// No description provided for @clientTypeIndividual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get clientTypeIndividual;

  /// No description provided for @companyId.
  ///
  /// In en, this message translates to:
  /// **'Company ID (CR)'**
  String get companyId;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @importFillOnly.
  ///
  /// In en, this message translates to:
  /// **'Only fill missing fields'**
  String get importFillOnly;

  /// No description provided for @importFillOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Contact person, Company / Individual and Company ID of existing clients, only where empty. Nothing else changes and no clients are added.'**
  String get importFillOnlyHint;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @advancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced filters'**
  String get advancedFilters;

  /// No description provided for @fewerFilters.
  ///
  /// In en, this message translates to:
  /// **'Fewer filters'**
  String get fewerFilters;

  /// No description provided for @showMoreFilters.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMoreFilters;

  /// No description provided for @showLessFilters.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLessFilters;

  /// No description provided for @salespeopleInRegion.
  ///
  /// In en, this message translates to:
  /// **'Salespeople with clients in {region}'**
  String salespeopleInRegion(String region);

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearFilters;

  /// No description provided for @clientTags.
  ///
  /// In en, this message translates to:
  /// **'Client tags'**
  String get clientTags;

  /// No description provided for @tagFilterAny.
  ///
  /// In en, this message translates to:
  /// **'Shows clients with any of the selected tags.'**
  String get tagFilterAny;

  /// No description provided for @tagClientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags for {count} clients'**
  String tagClientsTitle(int count);

  /// No description provided for @tagClientsHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap a tag once to add it, twice to remove it. Other tags stay as they are.'**
  String get tagClientsHelp;

  /// No description provided for @tagWillAdd.
  ///
  /// In en, this message translates to:
  /// **'Will be added'**
  String get tagWillAdd;

  /// No description provided for @tagWillRemove.
  ///
  /// In en, this message translates to:
  /// **'Will be removed'**
  String get tagWillRemove;

  /// No description provided for @tagsUpdatedCount.
  ///
  /// In en, this message translates to:
  /// **'Tags updated for {count} clients'**
  String tagsUpdatedCount(int count);

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @editTag.
  ///
  /// In en, this message translates to:
  /// **'Edit tag'**
  String get editTag;

  /// No description provided for @tagNameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get tagNameEn;

  /// No description provided for @tagNameAr.
  ///
  /// In en, this message translates to:
  /// **'Name (Arabic)'**
  String get tagNameAr;

  /// No description provided for @tagDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A tag with this name already exists'**
  String get tagDuplicate;

  /// No description provided for @deleteTagTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteTagTitle(String name);

  /// No description provided for @deleteTagBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from {count} clients. This cannot be undone.'**
  String deleteTagBody(int count);

  /// No description provided for @clientTagsHelp.
  ///
  /// In en, this message translates to:
  /// **'Tags describe the client\'s business (factory, showroom, …). Use them to filter the client list and map. Tag clients on their edit screen, or select several in the client list.'**
  String get clientTagsHelp;

  /// No description provided for @clientsCountShort.
  ///
  /// In en, this message translates to:
  /// **'{count} clients'**
  String clientsCountShort(int count);

  /// No description provided for @addToPlan.
  ///
  /// In en, this message translates to:
  /// **'Add to plan'**
  String get addToPlan;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @nothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this day'**
  String get nothingPlanned;

  /// No description provided for @planSummary.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done · {pending} waiting for approval'**
  String planSummary(int done, int total, int pending);

  /// No description provided for @waitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get waitingApproval;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @toDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get toDo;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @chooseClient.
  ///
  /// In en, this message translates to:
  /// **'Choose a client'**
  String get chooseClient;

  /// No description provided for @clientVisit.
  ///
  /// In en, this message translates to:
  /// **'Client visit'**
  String get clientVisit;

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @taskDescription.
  ///
  /// In en, this message translates to:
  /// **'What needs to be done'**
  String get taskDescription;

  /// No description provided for @needsApprovalHint.
  ///
  /// In en, this message translates to:
  /// **'Your KAM will approve this before it counts in your plan.'**
  String get needsApprovalHint;

  /// No description provided for @todaysPlan.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get todaysPlan;

  /// No description provided for @openPlan.
  ///
  /// In en, this message translates to:
  /// **'Open plan'**
  String get openPlan;

  /// No description provided for @monthProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress · {month}'**
  String monthProgress(String month);

  /// No description provided for @visitsOfTarget.
  ///
  /// In en, this message translates to:
  /// **'{count} of {target} visits'**
  String visitsOfTarget(int count, int target);

  /// No description provided for @visitsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} visits this month'**
  String visitsThisMonth(int count);

  /// No description provided for @planTasksDone.
  ///
  /// In en, this message translates to:
  /// **'Planned tasks done'**
  String get planTasksDone;

  /// No description provided for @missedTasks.
  ///
  /// In en, this message translates to:
  /// **'Missed tasks'**
  String get missedTasks;

  /// No description provided for @rideAlongs.
  ///
  /// In en, this message translates to:
  /// **'Visits with KAM'**
  String get rideAlongs;

  /// No description provided for @flaggedVisits.
  ///
  /// In en, this message translates to:
  /// **'Flagged visits'**
  String get flaggedVisits;

  /// No description provided for @coverage.
  ///
  /// In en, this message translates to:
  /// **'Clients covered'**
  String get coverage;

  /// No description provided for @waitingForYourApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your approval ({count})'**
  String waitingForYourApproval(int count);

  /// No description provided for @myTeam.
  ///
  /// In en, this message translates to:
  /// **'My team'**
  String get myTeam;

  /// No description provided for @teamLine.
  ///
  /// In en, this message translates to:
  /// **'Today {done}/{total} done · Month visits {visits}'**
  String teamLine(int done, int total, String visits);

  /// No description provided for @noKamHint.
  ///
  /// In en, this message translates to:
  /// **'You have no KAM assigned yet, so your sales manager approves your plan.'**
  String get noKamHint;

  /// No description provided for @monthlyVisitTarget.
  ///
  /// In en, this message translates to:
  /// **'Monthly visit target'**
  String get monthlyVisitTarget;

  /// No description provided for @monthlyVisitTargetHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for no target'**
  String get monthlyVisitTargetHelp;

  /// No description provided for @paceOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get paceOnTrack;

  /// No description provided for @paceSlightlyBehind.
  ///
  /// In en, this message translates to:
  /// **'Slightly behind'**
  String get paceSlightlyBehind;

  /// No description provided for @paceBehind.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get paceBehind;

  /// No description provided for @completedVisits.
  ///
  /// In en, this message translates to:
  /// **'Completed visits'**
  String get completedVisits;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @targetPace.
  ///
  /// In en, this message translates to:
  /// **'Target pace'**
  String get targetPace;

  /// No description provided for @barTooltip.
  ///
  /// In en, this message translates to:
  /// **'{name}: {done} visits · target {target} · expected by today {expected}'**
  String barTooltip(String name, int done, int target, int expected);

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get lastMonth;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom dates'**
  String get customRange;

  /// No description provided for @noTargetSet.
  ///
  /// In en, this message translates to:
  /// **'No target set'**
  String get noTargetSet;

  /// No description provided for @coverageDetail.
  ///
  /// In en, this message translates to:
  /// **'{green} of {total} clients visited recently'**
  String coverageDetail(int green, int total);

  /// No description provided for @planCompletion.
  ///
  /// In en, this message translates to:
  /// **'Plan completion'**
  String get planCompletion;

  /// No description provided for @tasksDetail.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} planned tasks'**
  String tasksDetail(int done, int total);

  /// No description provided for @flaggedDetail.
  ///
  /// In en, this message translates to:
  /// **'Far from client or fake GPS'**
  String get flaggedDetail;

  /// No description provided for @visitsVsTarget.
  ///
  /// In en, this message translates to:
  /// **'Visits vs target'**
  String get visitsVsTarget;

  /// No description provided for @progressVsTarget.
  ///
  /// In en, this message translates to:
  /// **'Progress vs target pace'**
  String get progressVsTarget;

  /// No description provided for @statusRecent.
  ///
  /// In en, this message translates to:
  /// **'Visited recently'**
  String get statusRecent;

  /// No description provided for @statusDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get statusDueSoon;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @plannedToday.
  ///
  /// In en, this message translates to:
  /// **'Planned today'**
  String get plannedToday;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category {c}'**
  String categoryName(String c);

  /// No description provided for @categoryRule.
  ///
  /// In en, this message translates to:
  /// **'{c} · green up to {green} days, yellow up to {yellow} days'**
  String categoryRule(String c, int green, int yellow);

  /// No description provided for @visitStatus.
  ///
  /// In en, this message translates to:
  /// **'Visit status'**
  String get visitStatus;

  /// No description provided for @visitFrequency.
  ///
  /// In en, this message translates to:
  /// **'Visit frequency'**
  String get visitFrequency;

  /// No description provided for @visitFrequencyHelp.
  ///
  /// In en, this message translates to:
  /// **'Days since the last visit before a client turns yellow, then red. Clients never visited are red.'**
  String get visitFrequencyHelp;

  /// No description provided for @greenUpTo.
  ///
  /// In en, this message translates to:
  /// **'Green up to (days)'**
  String get greenUpTo;

  /// No description provided for @yellowUpTo.
  ///
  /// In en, this message translates to:
  /// **'Yellow up to (days)'**
  String get yellowUpTo;

  /// No description provided for @yellowAfterGreen.
  ///
  /// In en, this message translates to:
  /// **'Must be more than green'**
  String get yellowAfterGreen;

  /// No description provided for @redAfter.
  ///
  /// In en, this message translates to:
  /// **'Red after that'**
  String get redAfter;

  /// No description provided for @importDefaultCategory.
  ///
  /// In en, this message translates to:
  /// **'Category for new clients (when the sheet has no Category column)'**
  String get importDefaultCategory;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @notifPlanSubmitted.
  ///
  /// In en, this message translates to:
  /// **'{name} added {count} items to their plan for {day} – waiting for your approval'**
  String notifPlanSubmitted(String name, int count, String day);

  /// No description provided for @notifPlanApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved your plan for {day}'**
  String notifPlanApproved(String name, String day);

  /// No description provided for @notifPlanRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} rejected an item in your plan for {day}'**
  String notifPlanRejected(String name, String day);

  /// No description provided for @notifPlanChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} changed your plan for {day}'**
  String notifPlanChanged(String name, String day);

  /// No description provided for @planUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count} added to the plan'**
  String planUpdated(int count);

  /// No description provided for @planSentForApproval.
  ///
  /// In en, this message translates to:
  /// **'{count} added and sent for approval'**
  String planSentForApproval(int count);

  /// No description provided for @saveCount.
  ///
  /// In en, this message translates to:
  /// **'Save ({count})'**
  String saveCount(int count);

  /// No description provided for @showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get showOnMap;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} – plan for {day}'**
  String shareTitle(String name, String day);

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @route.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get route;

  /// No description provided for @approveAll.
  ///
  /// In en, this message translates to:
  /// **'Approve all ({count})'**
  String approveAll(int count);

  /// No description provided for @removeFromPlan.
  ///
  /// In en, this message translates to:
  /// **'Remove from plan'**
  String get removeFromPlan;

  /// No description provided for @planClientsWithoutLocation.
  ///
  /// In en, this message translates to:
  /// **'{count} planned clients have no location and are not on the map'**
  String planClientsWithoutLocation(int count);

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear plan?'**
  String get clearPlanTitle;

  /// No description provided for @clearPlanUnapproved.
  ///
  /// In en, this message translates to:
  /// **'Remove the {count} items that are not approved yet?'**
  String clearPlanUnapproved(int count);

  /// No description provided for @clearPlanAll.
  ///
  /// In en, this message translates to:
  /// **'Remove all {count} items from this day\'s plan? The sales executive will be notified.'**
  String clearPlanAll(int count);

  /// No description provided for @addClient.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get addClient;

  /// No description provided for @clientName.
  ///
  /// In en, this message translates to:
  /// **'Client name'**
  String get clientName;

  /// No description provided for @clientAdded.
  ///
  /// In en, this message translates to:
  /// **'Client added'**
  String get clientAdded;

  /// No description provided for @possibleDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Client may already exist'**
  String get possibleDuplicate;

  /// No description provided for @possibleDuplicateBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is already in the app with the same name or VAT number. Add a new client anyway?'**
  String possibleDuplicateBody(String name);

  /// No description provided for @addAnyway.
  ///
  /// In en, this message translates to:
  /// **'Add anyway'**
  String get addAnyway;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @addPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a contact number'**
  String get addPhoneTitle;

  /// No description provided for @addPhoneMessage.
  ///
  /// In en, this message translates to:
  /// **'{client} has no phone number. Add one to save this visit.'**
  String addPhoneMessage(String client);

  /// No description provided for @addPhoneMessageCall.
  ///
  /// In en, this message translates to:
  /// **'{client} has no phone number. Add one to save this call.'**
  String addPhoneMessageCall(String client);

  /// No description provided for @pickFromContacts.
  ///
  /// In en, this message translates to:
  /// **'Choose from phone contacts'**
  String get pickFromContacts;

  /// No description provided for @phoneNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number (7 to 15 digits)'**
  String get phoneNumberInvalid;

  /// No description provided for @saudiPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a Saudi mobile number: 05X XXX XXXX (10 digits)'**
  String get saudiPhoneInvalid;

  /// No description provided for @phoneNumberSaved.
  ///
  /// In en, this message translates to:
  /// **'Contact number saved'**
  String get phoneNumberSaved;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveAndContinue;

  /// No description provided for @contactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get contactPerson;

  /// No description provided for @addAnotherContact.
  ///
  /// In en, this message translates to:
  /// **'Add another contact'**
  String get addAnotherContact;

  /// No description provided for @contactNumbered.
  ///
  /// In en, this message translates to:
  /// **'Contact {n}'**
  String contactNumbered(int n);

  /// No description provided for @locationSection.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationSection;

  /// No description provided for @salesSection.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesSection;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @addedInApp.
  ///
  /// In en, this message translates to:
  /// **'Added in app'**
  String get addedInApp;

  /// No description provided for @noContactDetails.
  ///
  /// In en, this message translates to:
  /// **'No contact details yet'**
  String get noContactDetails;

  /// No description provided for @coordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinates;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String daysAgo(int days);

  /// No description provided for @importLinkedContacts.
  ///
  /// In en, this message translates to:
  /// **'Contact people linked to a company'**
  String get importLinkedContacts;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @receivable.
  ///
  /// In en, this message translates to:
  /// **'Receivable (owed to us)'**
  String get receivable;

  /// No description provided for @payable.
  ///
  /// In en, this message translates to:
  /// **'Payable (we owe)'**
  String get payable;

  /// No description provided for @street.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get street;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @teamPlansToday.
  ///
  /// In en, this message translates to:
  /// **'Team plans today'**
  String get teamPlansToday;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Photos & files'**
  String get attachments;

  /// No description provided for @noAttachments.
  ///
  /// In en, this message translates to:
  /// **'No photos or files yet'**
  String get noAttachments;

  /// No description provided for @addAttachment.
  ///
  /// In en, this message translates to:
  /// **'Add photo or file'**
  String get addAttachment;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get uploading;

  /// No description provided for @deleteAttachmentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteAttachmentConfirm(String name);

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'{name} is larger than 20 MB'**
  String fileTooLarge(String name);

  /// No description provided for @visitPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No photos} =1{1 photo or file} other{{count} photos or files}}'**
  String visitPhotos(int count);

  /// No description provided for @addUnmatchedClients.
  ///
  /// In en, this message translates to:
  /// **'Add {count} unmatched rows as new clients'**
  String addUnmatchedClients(int count);

  /// No description provided for @newClientsAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name} · {noLocation} without location'**
  String newClientsAssignedTo(String name, int noLocation);

  /// No description provided for @importApplyButton.
  ///
  /// In en, this message translates to:
  /// **'Add {added} clients · update {updated} locations'**
  String importApplyButton(int added, int updated);

  /// No description provided for @importApplyDone.
  ///
  /// In en, this message translates to:
  /// **'{added} clients added · {updated} locations updated'**
  String importApplyDone(int added, int updated);

  /// No description provided for @newVisit.
  ///
  /// In en, this message translates to:
  /// **'New visit'**
  String get newVisit;

  /// No description provided for @searchVisits.
  ///
  /// In en, this message translates to:
  /// **'Search client or notes'**
  String get searchVisits;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allTime;

  /// No description provided for @visitsTotal.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visitsTotal;

  /// No description provided for @withKamCount.
  ///
  /// In en, this message translates to:
  /// **'With KAM'**
  String get withKamCount;

  /// No description provided for @noVisitsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap \"New visit\" to check in at a client'**
  String get noVisitsHint;

  /// No description provided for @noMatchingVisits.
  ///
  /// In en, this message translates to:
  /// **'No visits match these filters'**
  String get noMatchingVisits;

  /// No description provided for @planProgress.
  ///
  /// In en, this message translates to:
  /// **'Plan progress'**
  String get planProgress;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @noPlanItems.
  ///
  /// In en, this message translates to:
  /// **'No plan items in this period'**
  String get noPlanItems;

  /// No description provided for @clientVisitsCard.
  ///
  /// In en, this message translates to:
  /// **'Client visits'**
  String get clientVisitsCard;

  /// No description provided for @visitedLabel.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get visitedLabel;

  /// No description provided for @notVisitedYet.
  ///
  /// In en, this message translates to:
  /// **'Not visited yet'**
  String get notVisitedYet;

  /// No description provided for @noAssignedClients.
  ///
  /// In en, this message translates to:
  /// **'No clients assigned'**
  String get noAssignedClients;

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'of {total}'**
  String ofTotal(int total);

  /// No description provided for @visitedOfClients.
  ///
  /// In en, this message translates to:
  /// **'{visited} of {total} clients visited · {pending} still pending'**
  String visitedOfClients(int visited, int total, int pending);

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @tripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip details'**
  String get tripDetails;

  /// No description provided for @routeHistory.
  ///
  /// In en, this message translates to:
  /// **'Route history'**
  String get routeHistory;

  /// No description provided for @person.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get person;

  /// No description provided for @clientsVisitedColumn.
  ///
  /// In en, this message translates to:
  /// **'Clients visited'**
  String get clientsVisitedColumn;

  /// No description provided for @ownClientsVisited.
  ///
  /// In en, this message translates to:
  /// **'Own clients visited'**
  String get ownClientsVisited;

  /// No description provided for @onSchedule.
  ///
  /// In en, this message translates to:
  /// **'On schedule'**
  String get onSchedule;

  /// No description provided for @unvisitedInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Not visited in this period ({count})'**
  String unvisitedInPeriod(int count);

  /// No description provided for @allClientsVisited.
  ///
  /// In en, this message translates to:
  /// **'Every client was visited in this period'**
  String get allClientsVisited;

  /// No description provided for @showAllCount.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String showAllCount(int count);

  /// No description provided for @importHistory.
  ///
  /// In en, this message translates to:
  /// **'Imports'**
  String get importHistory;

  /// No description provided for @noImports.
  ///
  /// In en, this message translates to:
  /// **'No imports yet'**
  String get noImports;

  /// No description provided for @importBatchLine.
  ///
  /// In en, this message translates to:
  /// **'{added} new · {updated} updated · {unchanged} unchanged'**
  String importBatchLine(int added, int updated, int unchanged);

  /// No description provided for @importedByName.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String importedByName(String name);

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @firstLocation.
  ///
  /// In en, this message translates to:
  /// **'First location'**
  String get firstLocation;

  /// No description provided for @lastLocation.
  ///
  /// In en, this message translates to:
  /// **'Last location'**
  String get lastLocation;

  /// No description provided for @locationPointsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} points'**
  String locationPointsCount(int count);

  /// No description provided for @fakeGpsPoints.
  ///
  /// In en, this message translates to:
  /// **'{count} fake GPS points'**
  String fakeGpsPoints(int count);

  /// No description provided for @noRouteData.
  ///
  /// In en, this message translates to:
  /// **'No locations recorded for this day'**
  String get noRouteData;

  /// No description provided for @choosePerson.
  ///
  /// In en, this message translates to:
  /// **'Choose a person'**
  String get choosePerson;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @trackingGaps.
  ///
  /// In en, this message translates to:
  /// **'{count} gaps in tracking'**
  String trackingGaps(int count);

  /// No description provided for @hiddenClients.
  ///
  /// In en, this message translates to:
  /// **'Hidden clients'**
  String get hiddenClients;

  /// No description provided for @hideClient.
  ///
  /// In en, this message translates to:
  /// **'Hide client'**
  String get hideClient;

  /// No description provided for @unhideClient.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get unhideClient;

  /// No description provided for @hideClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide this client?'**
  String get hideClientTitle;

  /// No description provided for @hideClientBody.
  ///
  /// In en, this message translates to:
  /// **'They will be left out of client lists, the map, plans, visits and all statistics, for everyone. Their visits and data are kept. To show them again, use the \"Hidden\" filter in Clients.'**
  String get hideClientBody;

  /// No description provided for @clientHiddenBanner.
  ///
  /// In en, this message translates to:
  /// **'Hidden: left out of lists and statistics'**
  String get clientHiddenBanner;

  /// No description provided for @clientHidden.
  ///
  /// In en, this message translates to:
  /// **'Client hidden'**
  String get clientHidden;

  /// No description provided for @clientUnhidden.
  ///
  /// In en, this message translates to:
  /// **'Client shown again'**
  String get clientUnhidden;

  /// No description provided for @selectClients.
  ///
  /// In en, this message translates to:
  /// **'Select clients'**
  String get selectClients;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @hideClientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide {count} clients?'**
  String hideClientsTitle(int count);

  /// No description provided for @clientsHiddenCount.
  ///
  /// In en, this message translates to:
  /// **'{count} clients hidden'**
  String clientsHiddenCount(int count);

  /// No description provided for @clientsUnhiddenCount.
  ///
  /// In en, this message translates to:
  /// **'{count} clients shown again'**
  String clientsUnhiddenCount(int count);

  /// No description provided for @liveOffDuty.
  ///
  /// In en, this message translates to:
  /// **'Off duty · outside work hours, location not shared'**
  String get liveOffDuty;

  /// No description provided for @workHours.
  ///
  /// In en, this message translates to:
  /// **'Work hours'**
  String get workHours;

  /// No description provided for @workHoursHelp.
  ///
  /// In en, this message translates to:
  /// **'Field staff locations are shared only on these days and hours (Saudi time). Outside them nothing is sent and people show as off duty.'**
  String get workHoursHelp;

  /// No description provided for @workDays.
  ///
  /// In en, this message translates to:
  /// **'Work days'**
  String get workDays;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endTime;

  /// No description provided for @endAfterStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time'**
  String get endAfterStart;

  /// No description provided for @transferClients.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferClients;

  /// No description provided for @transferClientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer {count} clients to'**
  String transferClientsTitle(int count);

  /// No description provided for @transferClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer client to'**
  String get transferClientTitle;

  /// No description provided for @transferPlanNote.
  ///
  /// In en, this message translates to:
  /// **'Open plan items for these clients from today on are removed from the current salesperson\'s plan. Past plans and visits are kept.'**
  String get transferPlanNote;

  /// No description provided for @transferSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} selected clients are not in your team and will be skipped.'**
  String transferSkipped(int count);

  /// No description provided for @transferNoneAllowed.
  ///
  /// In en, this message translates to:
  /// **'None of the selected clients belong to your team.'**
  String get transferNoneAllowed;

  /// No description provided for @noTransferTargets.
  ///
  /// In en, this message translates to:
  /// **'No sales executives to transfer to'**
  String get noTransferTargets;

  /// No description provided for @clientsTransferredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} clients moved to {name}'**
  String clientsTransferredCount(int count, String name);

  /// No description provided for @transferHistory.
  ///
  /// In en, this message translates to:
  /// **'Transfer history'**
  String get transferHistory;

  /// No description provided for @transferBy.
  ///
  /// In en, this message translates to:
  /// **'by {name} · {when}'**
  String transferBy(String name, String when);

  /// No description provided for @notifClientsTransferredIn.
  ///
  /// In en, this message translates to:
  /// **'{name} moved {count} clients to you'**
  String notifClientsTransferredIn(String name, int count);

  /// No description provided for @notifClientsTransferredOut.
  ///
  /// In en, this message translates to:
  /// **'{name} moved {count} of your clients to {other}'**
  String notifClientsTransferredOut(String name, int count, String other);

  /// No description provided for @teamPlans.
  ///
  /// In en, this message translates to:
  /// **'Team plans'**
  String get teamPlans;

  /// No description provided for @noTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'No team members yet'**
  String get noTeamMembers;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @notifGpsOff.
  ///
  /// In en, this message translates to:
  /// **'{name} turned off location (GPS)'**
  String notifGpsOff(String name);

  /// No description provided for @notifLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'{name} removed the app\'s location permission'**
  String notifLocationDenied(String name);

  /// No description provided for @notifLocationNotAlways.
  ///
  /// In en, this message translates to:
  /// **'{name} allowed location only while using the app – tracking stops in the background'**
  String notifLocationNotAlways(String name);

  /// No description provided for @visitDetails.
  ///
  /// In en, this message translates to:
  /// **'Visit details'**
  String get visitDetails;

  /// No description provided for @otherPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your location is shared from another phone'**
  String get otherPhoneTitle;

  /// No description provided for @otherPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'Another phone signed in to your account shares your location, so this phone sends nothing. If this is the phone you work with, tap \"Use this phone\".'**
  String get otherPhoneBody;

  /// No description provided for @useThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Use this phone'**
  String get useThisPhone;

  /// No description provided for @otherTrackIgnored.
  ///
  /// In en, this message translates to:
  /// **'{count} points from another phone ignored'**
  String otherTrackIgnored(int count);

  /// No description provided for @reportNewClients.
  ///
  /// In en, this message translates to:
  /// **'New clients ({count})'**
  String reportNewClients(int count);

  /// No description provided for @reportNoNewClients.
  ///
  /// In en, this message translates to:
  /// **'No clients were added in this period.'**
  String get reportNoNewClients;

  /// No description provided for @reportAddedInApp.
  ///
  /// In en, this message translates to:
  /// **'Added in the app'**
  String get reportAddedInApp;

  /// No description provided for @reportImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get reportImported;

  /// No description provided for @reportAddedBy.
  ///
  /// In en, this message translates to:
  /// **'added by {name}'**
  String reportAddedBy(String name);

  /// No description provided for @reportRouting.
  ///
  /// In en, this message translates to:
  /// **'Routing performance & efficiency'**
  String get reportRouting;

  /// No description provided for @reportNoRoutingDays.
  ///
  /// In en, this message translates to:
  /// **'No day with two or more visits in this period.'**
  String get reportNoRoutingDays;

  /// No description provided for @reportAvgEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Average efficiency'**
  String get reportAvgEfficiency;

  /// No description provided for @reportDaysCounted.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get reportDaysCounted;

  /// No description provided for @reportVisitsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Visits / day'**
  String get reportVisitsPerDay;

  /// No description provided for @reportShortestOrderDays.
  ///
  /// In en, this message translates to:
  /// **'Shortest order'**
  String get reportShortestOrderDays;

  /// No description provided for @reportExtraDistance.
  ///
  /// In en, this message translates to:
  /// **'Extra distance'**
  String get reportExtraDistance;

  /// No description provided for @reportNeededTook.
  ///
  /// In en, this message translates to:
  /// **'Needed / took'**
  String get reportNeededTook;

  /// No description provided for @reportLowestDays.
  ///
  /// In en, this message translates to:
  /// **'Lowest days'**
  String get reportLowestDays;

  /// No description provided for @reportRoutingHelp.
  ///
  /// In en, this message translates to:
  /// **'Days with two or more visits. Each day\'s GPS is split into time at clients, driving, office, lunch (up to 60 min around midday), stopped elsewhere (15+ min) and no GPS data. The team benchmark is the median of the salespeople\'s own averages: time per visit, driving speed, and how much longer the roads are than a straight line. Efficiency = needed (visits × time per visit + shortest route at that speed) ÷ took (first client arrival to last client departure, without lunch and office), at most 100%. Days without GPS use the check-in times.'**
  String get reportRoutingHelp;

  /// No description provided for @reportCatalogs.
  ///
  /// In en, this message translates to:
  /// **'Catalog distribution'**
  String get reportCatalogs;

  /// No description provided for @reportNoCatalogs.
  ///
  /// In en, this message translates to:
  /// **'No catalogs or stands were handed over in this period.'**
  String get reportNoCatalogs;

  /// No description provided for @reportTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get reportTotal;

  /// No description provided for @reportClientsReached.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get reportClientsReached;

  /// No description provided for @reportCatalogsDue.
  ///
  /// In en, this message translates to:
  /// **'Clients due for a new one'**
  String get reportCatalogsDue;

  /// No description provided for @reportDueNever.
  ///
  /// In en, this message translates to:
  /// **'{item}: {due} due · {never} never given'**
  String reportDueNever(String item, int due, int never);

  /// No description provided for @reportCatalogsHelp.
  ///
  /// In en, this message translates to:
  /// **'From hand-overs at visits and recorded on client pages, counted for the person who gave them. Tap an item to see its due clients.'**
  String get reportCatalogsHelp;

  /// No description provided for @givenSwitchCatalog.
  ///
  /// In en, this message translates to:
  /// **'Swatch catalog'**
  String get givenSwitchCatalog;

  /// No description provided for @givenBookletCatalog.
  ///
  /// In en, this message translates to:
  /// **'Booklet catalog'**
  String get givenBookletCatalog;

  /// No description provided for @givenDisplayStand.
  ///
  /// In en, this message translates to:
  /// **'Display stand'**
  String get givenDisplayStand;

  /// No description provided for @givenA4Samples.
  ///
  /// In en, this message translates to:
  /// **'A4 samples'**
  String get givenA4Samples;

  /// No description provided for @itemsGiven.
  ///
  /// In en, this message translates to:
  /// **'Catalogs & stands given'**
  String get itemsGiven;

  /// No description provided for @givenNever.
  ///
  /// In en, this message translates to:
  /// **'Never given'**
  String get givenNever;

  /// No description provided for @givenLast.
  ///
  /// In en, this message translates to:
  /// **'Last: {qty} on {date}'**
  String givenLast(int qty, String date);

  /// No description provided for @givenTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} in all'**
  String givenTotal(int count);

  /// No description provided for @givenDueOn.
  ///
  /// In en, this message translates to:
  /// **'new one due {date}'**
  String givenDueOn(String date);

  /// No description provided for @givenDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get givenDue;

  /// No description provided for @givenDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get givenDueSoon;

  /// No description provided for @givenItemsSettings.
  ///
  /// In en, this message translates to:
  /// **'Catalogs & stands'**
  String get givenItemsSettings;

  /// No description provided for @givenItemsHelp.
  ///
  /// In en, this message translates to:
  /// **'After how many days a client should get a new one. Clients past this show \"Due\" on their page, at check-in and in the filter.'**
  String get givenItemsHelp;

  /// No description provided for @givenEveryDaysSuffix.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get givenEveryDaysSuffix;

  /// No description provided for @givenDueFilter.
  ///
  /// In en, this message translates to:
  /// **'New catalog / stand due'**
  String get givenDueFilter;

  /// No description provided for @givenHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get givenHistory;

  /// No description provided for @givenRecord.
  ///
  /// In en, this message translates to:
  /// **'Record catalog / stand given'**
  String get givenRecord;

  /// No description provided for @givenRecordedByHand.
  ///
  /// In en, this message translates to:
  /// **'recorded'**
  String get givenRecordedByHand;

  /// No description provided for @givenAtVisit.
  ///
  /// In en, this message translates to:
  /// **'at a visit'**
  String get givenAtVisit;

  /// No description provided for @givenOn.
  ///
  /// In en, this message translates to:
  /// **'Given on'**
  String get givenOn;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @notAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not assigned to a sales executive'**
  String get notAssignedTitle;

  /// No description provided for @notAssignedBody.
  ///
  /// In en, this message translates to:
  /// **'{count} of the selected clients have no sales executive, so they can\'t go on a plan: {names}. Move them to someone first.'**
  String notAssignedBody(int count, String names);

  /// No description provided for @moveThemFirst.
  ///
  /// In en, this message translates to:
  /// **'Move them'**
  String get moveThemFirst;

  /// No description provided for @planTheOthers.
  ///
  /// In en, this message translates to:
  /// **'Plan the other {count}'**
  String planTheOthers(int count);

  /// No description provided for @planNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'{count} clients belong to people outside your team and are left out.'**
  String planNotAllowed(int count);

  /// No description provided for @planSelectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {count} clients to plans'**
  String planSelectedTitle(int count);

  /// No description provided for @planSelectedHint.
  ///
  /// In en, this message translates to:
  /// **'Each client goes on the plan of the salesperson it belongs to, approved; they are notified.'**
  String get planSelectedHint;

  /// No description provided for @plannedFromSelection.
  ///
  /// In en, this message translates to:
  /// **'Added {count} clients to {plans} plans'**
  String plannedFromSelection(int count, int plans);

  /// No description provided for @alreadyOnPlanCount.
  ///
  /// In en, this message translates to:
  /// **'{count} already on the plan'**
  String alreadyOnPlanCount(int count);

  /// No description provided for @dupSameCompanyId.
  ///
  /// In en, this message translates to:
  /// **'Same CR number'**
  String get dupSameCompanyId;

  /// No description provided for @duplicatesFoundBody.
  ///
  /// In en, this message translates to:
  /// **'These clients look like the one you are adding:'**
  String get duplicatesFoundBody;

  /// No description provided for @duplicateOverrideHint.
  ///
  /// In en, this message translates to:
  /// **'If you checked and it is a different client, you can add it.'**
  String get duplicateOverrideHint;

  /// No description provided for @duplicateAskManager.
  ///
  /// In en, this message translates to:
  /// **'If it is a different client, ask a sales manager to add it.'**
  String get duplicateAskManager;

  /// No description provided for @notDuplicateAdd.
  ///
  /// In en, this message translates to:
  /// **'Not a duplicate – add'**
  String get notDuplicateAdd;

  /// No description provided for @useThisClient.
  ///
  /// In en, this message translates to:
  /// **'Use this client'**
  String get useThisClient;

  /// No description provided for @addNewClientNamed.
  ///
  /// In en, this message translates to:
  /// **'Add \"{name}\" as a new client'**
  String addNewClientNamed(String name);

  /// No description provided for @selectClientsToMove.
  ///
  /// In en, this message translates to:
  /// **'Select clients to plan or move'**
  String get selectClientsToMove;

  /// No description provided for @tapPinsToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap pins to select clients'**
  String get tapPinsToSelect;

  /// No description provided for @selectSeveralToMove.
  ///
  /// In en, this message translates to:
  /// **'Select several clients to plan or move'**
  String get selectSeveralToMove;

  /// No description provided for @showRouteMap.
  ///
  /// In en, this message translates to:
  /// **'Show on route map'**
  String get showRouteMap;

  /// No description provided for @shortestOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Numbers follow the shortest route'**
  String get shortestOrderHint;

  /// No description provided for @efficiency.
  ///
  /// In en, this message translates to:
  /// **'Efficiency'**
  String get efficiency;

  /// No description provided for @efficiencyDetail.
  ///
  /// In en, this message translates to:
  /// **'Needed about {needed} at the team\'s pace (median visit length + shortest route at the median driving speed), took {took} from arriving at the first client to leaving the last, without lunch and office time'**
  String efficiencyDetail(String needed, String took);

  /// No description provided for @efficiencyBestOrder.
  ///
  /// In en, this message translates to:
  /// **'Visits made in the shortest order'**
  String get efficiencyBestOrder;

  /// No description provided for @efficiencyOtherOrder.
  ///
  /// In en, this message translates to:
  /// **'Shortest order: {shortest} between visits instead of {taken}'**
  String efficiencyOtherOrder(String shortest, String taken);

  /// No description provided for @notifNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'{name} turned off notifications for WPC CRM'**
  String notifNotificationsOff(String name);

  /// No description provided for @logNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications turned off'**
  String get logNotificationsOff;

  /// No description provided for @logNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Notifications turned on'**
  String get logNotificationsOn;

  /// No description provided for @notifBatteryOptimized.
  ///
  /// In en, this message translates to:
  /// **'{name} turned on battery optimization for WPC CRM – tracking may stop'**
  String notifBatteryOptimized(String name);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @showLocation.
  ///
  /// In en, this message translates to:
  /// **'Show location'**
  String get showLocation;

  /// No description provided for @deleteVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete visit'**
  String get deleteVisitTitle;

  /// No description provided for @deleteVisitBody.
  ///
  /// In en, this message translates to:
  /// **'The visit, its comments, photos and files are deleted for everyone. Plan items it completed become open again. This can\'t be undone.'**
  String get deleteVisitBody;

  /// No description provided for @visitDeleted.
  ///
  /// In en, this message translates to:
  /// **'Visit deleted'**
  String get visitDeleted;

  /// No description provided for @colourBy.
  ///
  /// In en, this message translates to:
  /// **'Colour by'**
  String get colourBy;

  /// No description provided for @salesperson.
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get salesperson;

  /// No description provided for @notifPlanItemsAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added {count} item(s) to your plan for {day}'**
  String notifPlanItemsAdded(String name, int count, String day);

  /// No description provided for @notifTrackingOffline.
  ///
  /// In en, this message translates to:
  /// **'{name} has been offline for over 30 minutes during work hours'**
  String notifTrackingOffline(String name);

  /// No description provided for @trackingLog.
  ///
  /// In en, this message translates to:
  /// **'Tracking log'**
  String get trackingLog;

  /// No description provided for @trackingLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes recorded for this day'**
  String get trackingLogEmpty;

  /// No description provided for @logOffline.
  ///
  /// In en, this message translates to:
  /// **'Lost connection'**
  String get logOffline;

  /// No description provided for @logQuiet.
  ///
  /// In en, this message translates to:
  /// **'Phone stopped sending'**
  String get logQuiet;

  /// No description provided for @logWoken.
  ///
  /// In en, this message translates to:
  /// **'Woken by the wake-up check – sending again'**
  String get logWoken;

  /// No description provided for @logResumed.
  ///
  /// In en, this message translates to:
  /// **'Sending again'**
  String get logResumed;

  /// No description provided for @logRestarted.
  ///
  /// In en, this message translates to:
  /// **'The phone closed the app – started again automatically'**
  String get logRestarted;

  /// No description provided for @logRestartedIos.
  ///
  /// In en, this message translates to:
  /// **'App was closed – iPhone started it again after the phone moved'**
  String get logRestartedIos;

  /// No description provided for @logNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer to the wake-up check – managers told'**
  String get logNoAnswer;

  /// No description provided for @notifPhoneNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s phone has sent nothing since {time} ({minutes} min) and didn\'t answer a wake-up check – the app may be closed, or the phone off or without signal'**
  String notifPhoneNoAnswer(String name, String time, int minutes);

  /// No description provided for @logOnline.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get logOnline;

  /// No description provided for @logGpsOff.
  ///
  /// In en, this message translates to:
  /// **'GPS turned off'**
  String get logGpsOff;

  /// No description provided for @logGpsOn.
  ///
  /// In en, this message translates to:
  /// **'GPS turned on'**
  String get logGpsOn;

  /// No description provided for @logOnDuty.
  ///
  /// In en, this message translates to:
  /// **'Work hours started'**
  String get logOnDuty;

  /// No description provided for @logOffDuty.
  ///
  /// In en, this message translates to:
  /// **'Work hours ended'**
  String get logOffDuty;

  /// No description provided for @logBatteryOn.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization turned on'**
  String get logBatteryOn;

  /// No description provided for @logBatteryOff.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization turned off'**
  String get logBatteryOff;

  /// No description provided for @logPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission: {value}'**
  String logPermission(String value);

  /// No description provided for @permissionAlways.
  ///
  /// In en, this message translates to:
  /// **'Allow all the time'**
  String get permissionAlways;

  /// No description provided for @permissionWhileInUse.
  ///
  /// In en, this message translates to:
  /// **'Only while using the app'**
  String get permissionWhileInUse;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get permissionDenied;

  /// No description provided for @logLasted.
  ///
  /// In en, this message translates to:
  /// **'for {duration}'**
  String logLasted(String duration);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String durationMinutes(int m);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String durationHoursMinutes(int h, int m);

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTask;

  /// No description provided for @commentOptional.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get commentOptional;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get markDone;

  /// No description provided for @markNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get markNotDone;

  /// No description provided for @visitTasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Tasks at the client'**
  String get visitTasksLabel;

  /// No description provided for @checklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} tasks'**
  String checklistProgress(int done, int total);

  /// No description provided for @possibleDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicates'**
  String get possibleDuplicates;

  /// No description provided for @dupSameVat.
  ///
  /// In en, this message translates to:
  /// **'Same Tax ID'**
  String get dupSameVat;

  /// No description provided for @dupSameName.
  ///
  /// In en, this message translates to:
  /// **'Same name'**
  String get dupSameName;

  /// No description provided for @dupSamePhone.
  ///
  /// In en, this message translates to:
  /// **'Same phone'**
  String get dupSamePhone;

  /// No description provided for @dupSimilarName.
  ///
  /// In en, this message translates to:
  /// **'Similar name'**
  String get dupSimilarName;

  /// No description provided for @dupNearby.
  ///
  /// In en, this message translates to:
  /// **'Same place'**
  String get dupNearby;

  /// No description provided for @noDuplicates.
  ///
  /// In en, this message translates to:
  /// **'No possible duplicates'**
  String get noDuplicates;

  /// No description provided for @notDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Not duplicates'**
  String get notDuplicates;

  /// No description provided for @markedNotDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Marked as different clients'**
  String get markedNotDuplicates;

  /// No description provided for @mergeClients.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get mergeClients;

  /// No description provided for @mergeClientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge clients'**
  String get mergeClientsTitle;

  /// No description provided for @mergeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the client to keep. The others are deleted: their visits, plan items, files, contacts and names move to the kept client, and its empty details are filled from them. The kept client\'s name, category and salesperson stay. This can\'t be undone.'**
  String get mergeHint;

  /// No description provided for @mergeKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this client'**
  String get mergeKeep;

  /// No description provided for @mergeCount.
  ///
  /// In en, this message translates to:
  /// **'Merge {count}'**
  String mergeCount(int count);

  /// No description provided for @clientsMerged.
  ///
  /// In en, this message translates to:
  /// **'{count} clients merged into one'**
  String clientsMerged(int count);

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal info'**
  String get personalInfo;

  /// No description provided for @emailChangeByAdmin.
  ///
  /// In en, this message translates to:
  /// **'To change your email or role, ask a sales manager.'**
  String get emailChangeByAdmin;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @wrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password is wrong'**
  String get wrongCurrentPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @resetPasswordByEmail.
  ///
  /// In en, this message translates to:
  /// **'Reset password by email'**
  String get resetPasswordByEmail;

  /// No description provided for @resetPasswordInfo.
  ///
  /// In en, this message translates to:
  /// **'Forgot your current password? We\'ll email you a link to set a new one.'**
  String get resetPasswordInfo;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendResetLink;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent to {email}'**
  String resetEmailSent(String email);

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetEmailSentIfExists.
  ///
  /// In en, this message translates to:
  /// **'If this email has an account, a reset link was sent to it.'**
  String get resetEmailSentIfExists;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get tooManyAttempts;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'A new version of WPC CRM is available. Please update the app to continue.'**
  String get updateRequiredBody;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @exportClients.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get exportClients;

  /// No description provided for @exportClientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Export clients to Excel'**
  String get exportClientsTitle;

  /// No description provided for @exportClientsBody.
  ///
  /// In en, this message translates to:
  /// **'{count} clients (the current list with its search and filters). Choose the columns:'**
  String exportClientsBody(int count);

  /// No description provided for @exportColumnsCount.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} columns'**
  String exportColumnsCount(int selected, int total);

  /// No description provided for @exportSelectNone.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get exportSelectNone;

  /// No description provided for @exportButton.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportButton;

  /// No description provided for @exportLegalName.
  ///
  /// In en, this message translates to:
  /// **'Legal name'**
  String get exportLegalName;

  /// No description provided for @exportVisitStatus.
  ///
  /// In en, this message translates to:
  /// **'Visit status'**
  String get exportVisitStatus;

  /// No description provided for @exportDaysSinceVisit.
  ///
  /// In en, this message translates to:
  /// **'Days since last visit'**
  String get exportDaysSinceVisit;

  /// No description provided for @exportOtherContacts.
  ///
  /// In en, this message translates to:
  /// **'Other contacts'**
  String get exportOtherContacts;

  /// No description provided for @exportMapsLink.
  ///
  /// In en, this message translates to:
  /// **'Google Maps link'**
  String get exportMapsLink;

  /// No description provided for @exportGooglePin.
  ///
  /// In en, this message translates to:
  /// **'Odoo Google Pin'**
  String get exportGooglePin;

  /// No description provided for @exportOdooTags.
  ///
  /// In en, this message translates to:
  /// **'Odoo tags'**
  String get exportOdooTags;

  /// No description provided for @exportCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get exportCurrency;

  /// No description provided for @exportSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get exportSource;

  /// No description provided for @exportSourceImport.
  ///
  /// In en, this message translates to:
  /// **'Odoo import'**
  String get exportSourceImport;

  /// No description provided for @exportHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get exportHidden;

  /// No description provided for @exportAddedOn.
  ///
  /// In en, this message translates to:
  /// **'Added on'**
  String get exportAddedOn;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @calls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get calls;

  /// No description provided for @logCall.
  ///
  /// In en, this message translates to:
  /// **'Log call'**
  String get logCall;

  /// No description provided for @saveCall.
  ///
  /// In en, this message translates to:
  /// **'Save call'**
  String get saveCall;

  /// No description provided for @callSaved.
  ///
  /// In en, this message translates to:
  /// **'Call saved'**
  String get callSaved;

  /// No description provided for @callNotes.
  ///
  /// In en, this message translates to:
  /// **'What was discussed on the call'**
  String get callNotes;

  /// No description provided for @callNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Orders, follow-ups, next visit…'**
  String get callNotesHint;

  /// No description provided for @callNotesRequired.
  ///
  /// In en, this message translates to:
  /// **'Write what was discussed on the call'**
  String get callNotesRequired;

  /// No description provided for @callFromApp.
  ///
  /// In en, this message translates to:
  /// **'Called from the app'**
  String get callFromApp;

  /// No description provided for @callLoggedByHand.
  ///
  /// In en, this message translates to:
  /// **'Logged by hand'**
  String get callLoggedByHand;

  /// No description provided for @callDuration.
  ///
  /// In en, this message translates to:
  /// **'About {duration} away from the app'**
  String callDuration(String duration);

  /// No description provided for @notThisCall.
  ///
  /// In en, this message translates to:
  /// **'Not this call'**
  String get notThisCall;

  /// No description provided for @logThisCall.
  ///
  /// In en, this message translates to:
  /// **'Back from a call ({duration}). Log it?'**
  String logThisCall(String duration);

  /// No description provided for @calledBy.
  ///
  /// In en, this message translates to:
  /// **'Call by {name}'**
  String calledBy(String name);

  /// No description provided for @visitsAndCalls.
  ///
  /// In en, this message translates to:
  /// **'Visits and calls'**
  String get visitsAndCalls;

  /// No description provided for @visitsPlusCalls.
  ///
  /// In en, this message translates to:
  /// **'Visits + calls'**
  String get visitsPlusCalls;

  /// No description provided for @visitsAndCallsDetail.
  ///
  /// In en, this message translates to:
  /// **'{visits} visits + {calls} calls'**
  String visitsAndCallsDetail(int visits, int calls);

  /// No description provided for @barTooltipCalls.
  ///
  /// In en, this message translates to:
  /// **'{name}: {done} visits + {calls} calls · target {target} · expected by today {expected}'**
  String barTooltipCalls(
    String name,
    int done,
    int calls,
    int target,
    int expected,
  );

  /// No description provided for @roleHr.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get roleHr;

  /// No description provided for @roleAccounting.
  ///
  /// In en, this message translates to:
  /// **'Accounting'**
  String get roleAccounting;

  /// No description provided for @roleProcurement.
  ///
  /// In en, this message translates to:
  /// **'Procurement'**
  String get roleProcurement;

  /// No description provided for @roleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown role'**
  String get roleUnknown;

  /// No description provided for @updateAppForRole.
  ///
  /// In en, this message translates to:
  /// **'Your account uses a role this version of the app doesn\'t know yet. Please update the app (Google Play / TestFlight) or reload the web page.'**
  String get updateAppForRole;

  /// No description provided for @backOfficeHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your attendance and leave requests will appear here.'**
  String get backOfficeHomeBody;

  /// No description provided for @hrArea.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get hrArea;

  /// No description provided for @myLeave.
  ///
  /// In en, this message translates to:
  /// **'My leave'**
  String get myLeave;

  /// No description provided for @myLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'Balances and requests'**
  String get myLeaveHint;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get myRequests;

  /// No description provided for @myReportedAbsences.
  ///
  /// In en, this message translates to:
  /// **'Reported absences'**
  String get myReportedAbsences;

  /// No description provided for @openAbsence.
  ///
  /// In en, this message translates to:
  /// **'Open absence'**
  String get openAbsence;

  /// No description provided for @newLeaveRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get newLeaveRequest;

  /// No description provided for @noLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests'**
  String get noLeaveRequests;

  /// No description provided for @leaveRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get leaveRequests;

  /// No description provided for @leaveBalances.
  ///
  /// In en, this message translates to:
  /// **'Balances'**
  String get leaveBalances;

  /// No description provided for @leaveTypesAndHolidays.
  ///
  /// In en, this message translates to:
  /// **'Leave types & holidays'**
  String get leaveTypesAndHolidays;

  /// No description provided for @leaveBalanceYear.
  ///
  /// In en, this message translates to:
  /// **'Leave balance {year}'**
  String leaveBalanceYear(int year);

  /// No description provided for @leavePendingDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days waiting for approval'**
  String leavePendingDays(String days);

  /// No description provided for @leaveRemainingOf.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} left'**
  String leaveRemainingOf(String left, String total);

  /// No description provided for @leaveDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String leaveDaysCount(String days);

  /// No description provided for @leaveLeftAfter.
  ///
  /// In en, this message translates to:
  /// **'{days} left after this'**
  String leaveLeftAfter(String days);

  /// No description provided for @leaveOverBalance.
  ///
  /// In en, this message translates to:
  /// **'This is more than the days left. HR decides whether it is allowed.'**
  String get leaveOverBalance;

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {who}'**
  String waitingFor(String who);

  /// No description provided for @waitingForMe.
  ///
  /// In en, this message translates to:
  /// **'Waiting for me'**
  String get waitingForMe;

  /// No description provided for @pendingStatus.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingStatus;

  /// No description provided for @leaveApprovedStatus.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get leaveApprovedStatus;

  /// No description provided for @leaveCancelledStatus.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get leaveCancelledStatus;

  /// No description provided for @leaveWaitingForYou.
  ///
  /// In en, this message translates to:
  /// **'Requests waiting for your approval ({count})'**
  String leaveWaitingForYou(int count);

  /// No description provided for @requestType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get requestType;

  /// No description provided for @pickLeaveDates.
  ///
  /// In en, this message translates to:
  /// **'Choose the dates'**
  String get pickLeaveDates;

  /// No description provided for @halfDay.
  ///
  /// In en, this message translates to:
  /// **'Half day'**
  String get halfDay;

  /// No description provided for @countsCalendarDays.
  ///
  /// In en, this message translates to:
  /// **'Counts every calendar day'**
  String get countsCalendarDays;

  /// No description provided for @countsWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Counts work days only'**
  String get countsWorkDays;

  /// No description provided for @leaveReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get leaveReasonOptional;

  /// No description provided for @leaveRequestDetails.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get leaveRequestDetails;

  /// No description provided for @leaveReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Write what you need'**
  String get leaveReasonRequired;

  /// No description provided for @leaveDocumentRequired.
  ///
  /// In en, this message translates to:
  /// **'Required: {document}'**
  String leaveDocumentRequired(String document);

  /// No description provided for @approvalOrder.
  ///
  /// In en, this message translates to:
  /// **'Approval order'**
  String get approvalOrder;

  /// No description provided for @noApproverYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody can approve this request yet. Ask the GM to add an HR user.'**
  String get noApproverYet;

  /// No description provided for @leaveAcrossYears.
  ///
  /// In en, this message translates to:
  /// **'A request can\'t cross the new year. Send one request per year.'**
  String get leaveAcrossYears;

  /// No description provided for @leaveNoWorkDays.
  ///
  /// In en, this message translates to:
  /// **'These dates have no work days.'**
  String get leaveNoWorkDays;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @leaveRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get leaveRequestSent;

  /// No description provided for @approveRequest.
  ///
  /// In en, this message translates to:
  /// **'Approve request'**
  String get approveRequest;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get rejectRequest;

  /// No description provided for @rejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get rejectReason;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @leaveAlreadyDecided.
  ///
  /// In en, this message translates to:
  /// **'Someone already decided this step.'**
  String get leaveAlreadyDecided;

  /// No description provided for @leaveTypesHint.
  ///
  /// In en, this message translates to:
  /// **'Starting values follow Saudi labour law – HR should check them. Tap a type to edit it.'**
  String get leaveTypesHint;

  /// No description provided for @noYearlyLimit.
  ///
  /// In en, this message translates to:
  /// **'No yearly limit'**
  String get noYearlyLimit;

  /// No description provided for @daysPerYear.
  ///
  /// In en, this message translates to:
  /// **'{days} days a year'**
  String daysPerYear(int days);

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @otherRequest.
  ///
  /// In en, this message translates to:
  /// **'Request (no days)'**
  String get otherRequest;

  /// No description provided for @needsDocumentNamed.
  ///
  /// In en, this message translates to:
  /// **'Needs: {document}'**
  String needsDocumentNamed(String document);

  /// No description provided for @addLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Add type'**
  String get addLeaveType;

  /// No description provided for @editLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Edit type'**
  String get editLeaveType;

  /// No description provided for @nameEnglish.
  ///
  /// In en, this message translates to:
  /// **'Name (English)'**
  String get nameEnglish;

  /// No description provided for @nameArabic.
  ///
  /// In en, this message translates to:
  /// **'Name (Arabic)'**
  String get nameArabic;

  /// No description provided for @isLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Leave (has dates)'**
  String get isLeaveType;

  /// No description provided for @isLeaveTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Off for requests like a salary certificate'**
  String get isLeaveTypeHint;

  /// No description provided for @daysPerYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Days per year'**
  String get daysPerYearLabel;

  /// No description provided for @daysPerYearHelper.
  ///
  /// In en, this message translates to:
  /// **'Empty = no limit'**
  String get daysPerYearHelper;

  /// No description provided for @paidLeave.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidLeave;

  /// No description provided for @needsDocument.
  ///
  /// In en, this message translates to:
  /// **'Needs a document'**
  String get needsDocument;

  /// No description provided for @documentNameEnglish.
  ///
  /// In en, this message translates to:
  /// **'Document (English)'**
  String get documentNameEnglish;

  /// No description provided for @documentNameArabic.
  ///
  /// In en, this message translates to:
  /// **'Document (Arabic)'**
  String get documentNameArabic;

  /// No description provided for @publicHolidays.
  ///
  /// In en, this message translates to:
  /// **'Public holidays'**
  String get publicHolidays;

  /// No description provided for @publicHolidaysHint.
  ///
  /// In en, this message translates to:
  /// **'These days don\'t count as leave days.'**
  String get publicHolidaysHint;

  /// No description provided for @addHoliday.
  ///
  /// In en, this message translates to:
  /// **'Add holiday'**
  String get addHoliday;

  /// No description provided for @tapTypeToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap a type to set this person\'s days or add an adjustment.'**
  String get tapTypeToEdit;

  /// No description provided for @daysThisYear.
  ///
  /// In en, this message translates to:
  /// **'Days this year for this person'**
  String get daysThisYear;

  /// No description provided for @daysThisYearHelper.
  ///
  /// In en, this message translates to:
  /// **'Empty = the type\'s {days} days'**
  String daysThisYearHelper(int days);

  /// No description provided for @adjustDays.
  ///
  /// In en, this message translates to:
  /// **'Add or remove days'**
  String get adjustDays;

  /// No description provided for @adjustDaysHelper.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5 carried over, or -2'**
  String get adjustDaysHelper;

  /// No description provided for @adjustNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get adjustNote;

  /// No description provided for @adjustments.
  ///
  /// In en, this message translates to:
  /// **'Adjustments'**
  String get adjustments;

  /// No description provided for @notifLeaveRequested.
  ///
  /// In en, this message translates to:
  /// **'Request from {owner} – waiting for your approval'**
  String notifLeaveRequested(String owner);

  /// No description provided for @notifLeaveApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved your request'**
  String notifLeaveApproved(String name);

  /// No description provided for @notifLeaveStepApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved your request – now waiting for the final approval'**
  String notifLeaveStepApproved(String name);

  /// No description provided for @notifLeaveReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {owner}\'s request has been waiting {days, plural, =1{1 day} other{{days} days}} for your approval'**
  String notifLeaveReminder(String owner, int days);

  /// No description provided for @notifLeaveUpdateSent.
  ///
  /// In en, this message translates to:
  /// **'{owner} sent a leave request – for your information'**
  String notifLeaveUpdateSent(String owner);

  /// No description provided for @notifLeaveUpdateStepApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved {owner}\'s request – now waiting for the final approval'**
  String notifLeaveUpdateStepApproved(String name, String owner);

  /// No description provided for @notifLeaveUpdateApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} gave the final approval to {owner}\'s request'**
  String notifLeaveUpdateApproved(String name, String owner);

  /// No description provided for @notifLeaveUpdateRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} rejected {owner}\'s request'**
  String notifLeaveUpdateRejected(String name, String owner);

  /// No description provided for @notifLeaveUpdateCancelled.
  ///
  /// In en, this message translates to:
  /// **'{owner} cancelled their request'**
  String notifLeaveUpdateCancelled(String owner);

  /// No description provided for @notifLeaveRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} rejected your request'**
  String notifLeaveRejected(String name);

  /// No description provided for @addLocation.
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get addLocation;

  /// No description provided for @editLocation.
  ///
  /// In en, this message translates to:
  /// **'Edit location'**
  String get editLocation;

  /// No description provided for @locationType.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get locationType;

  /// No description provided for @noLocationType.
  ///
  /// In en, this message translates to:
  /// **'No label'**
  String get noLocationType;

  /// No description provided for @mainLocationType.
  ///
  /// In en, this message translates to:
  /// **'Main location label'**
  String get mainLocationType;

  /// No description provided for @moreLocationsOnClientPage.
  ///
  /// In en, this message translates to:
  /// **'Add more locations (factory, showroom, …) on the client page'**
  String get moreLocationsOnClientPage;

  /// No description provided for @mainLocation.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get mainLocation;

  /// No description provided for @makeMainLocation.
  ///
  /// In en, this message translates to:
  /// **'Make main location'**
  String get makeMainLocation;

  /// No description provided for @locationNumber.
  ///
  /// In en, this message translates to:
  /// **'Location {n}'**
  String locationNumber(int n);

  /// No description provided for @deleteLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteLocationTitle(String name);

  /// No description provided for @visitLocation.
  ///
  /// In en, this message translates to:
  /// **'Visit location'**
  String get visitLocation;

  /// No description provided for @nearestLocation.
  ///
  /// In en, this message translates to:
  /// **'nearest'**
  String get nearestLocation;

  /// No description provided for @locationTypes.
  ///
  /// In en, this message translates to:
  /// **'Location types'**
  String get locationTypes;

  /// No description provided for @locationTypesHelp.
  ///
  /// In en, this message translates to:
  /// **'Labels for a client\'s locations, e.g. Office, Factory, Showroom. Deleting one leaves those locations unlabelled.'**
  String get locationTypesHelp;

  /// No description provided for @otherLocations.
  ///
  /// In en, this message translates to:
  /// **'Other locations'**
  String get otherLocations;

  /// No description provided for @saveClientFirstForLocations.
  ///
  /// In en, this message translates to:
  /// **'Save the client first, then add more locations here.'**
  String get saveClientFirstForLocations;

  /// No description provided for @setMainLocationFirst.
  ///
  /// In en, this message translates to:
  /// **'Set and save the main location first, then add more locations.'**
  String get setMainLocationFirst;

  /// No description provided for @visitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 visit} other{{count} visits}}'**
  String visitsCount(int count);

  /// No description provided for @callsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 call} other{{count} calls}}'**
  String callsCount(int count);

  /// No description provided for @deleteClient.
  ///
  /// In en, this message translates to:
  /// **'Delete client'**
  String get deleteClient;

  /// No description provided for @deleteClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteClientTitle(String name);

  /// No description provided for @deleteClientBody.
  ///
  /// In en, this message translates to:
  /// **'The client, its plan items and its photos / files will be deleted. This can\'t be undone.'**
  String get deleteClientBody;

  /// No description provided for @deleteClientWithVisits.
  ///
  /// In en, this message translates to:
  /// **'This client has {count} visits. The visits stay in the visits list and reports; the client, its plan items and its photos / files are deleted. This can\'t be undone.\n\nEnter your password to confirm.'**
  String deleteClientWithVisits(int count);

  /// No description provided for @yourPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get yourPassword;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password'**
  String get wrongPassword;

  /// No description provided for @clientDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String clientDeleted(String name);

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @docCr.
  ///
  /// In en, this message translates to:
  /// **'Commercial Registration (CR)'**
  String get docCr;

  /// No description provided for @docVat.
  ///
  /// In en, this message translates to:
  /// **'VAT certificate'**
  String get docVat;

  /// No description provided for @docNationalAddress.
  ///
  /// In en, this message translates to:
  /// **'National Address'**
  String get docNationalAddress;

  /// No description provided for @docsHelp.
  ///
  /// In en, this message translates to:
  /// **'Upload the PDF from the portal (best) or a clear photo. The app reads the numbers and the address and offers to fill the fields.'**
  String get docsHelp;

  /// No description provided for @docNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get docNotAdded;

  /// No description provided for @docWillUpload.
  ///
  /// In en, this message translates to:
  /// **'{name} – uploaded when you save'**
  String docWillUpload(String name);

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @docUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The document was attached, but no text could be read from it. Fill the fields by hand.'**
  String get docUnreadable;

  /// No description provided for @docPhotoOnWeb.
  ///
  /// In en, this message translates to:
  /// **'The document was attached. Photos are read only in the phone app; on the web upload the PDF to fill the fields.'**
  String get docPhotoOnWeb;

  /// No description provided for @docNothingFound.
  ///
  /// In en, this message translates to:
  /// **'The document was attached, but no CR / VAT number or address was found in it.'**
  String get docNothingFound;

  /// No description provided for @docFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Found in the {document}'**
  String docFoundTitle(String document);

  /// No description provided for @docFoundHelp.
  ///
  /// In en, this message translates to:
  /// **'Check the values before filling them in. Ticked fields replace what is in the form.'**
  String get docFoundHelp;

  /// No description provided for @docCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'Now: {value}'**
  String docCurrentValue(String value);

  /// No description provided for @docFill.
  ///
  /// In en, this message translates to:
  /// **'Fill in'**
  String get docFill;

  /// No description provided for @clientStatus.
  ///
  /// In en, this message translates to:
  /// **'Client status'**
  String get clientStatus;

  /// No description provided for @clientStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get clientStatusActive;

  /// No description provided for @clientStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get clientStatusClosed;

  /// No description provided for @clientStatusNotWorking.
  ///
  /// In en, this message translates to:
  /// **'Not working'**
  String get clientStatusNotWorking;

  /// No description provided for @changeClientStatus.
  ///
  /// In en, this message translates to:
  /// **'Change client status'**
  String get changeClientStatus;

  /// No description provided for @clientStatusReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get clientStatusReason;

  /// No description provided for @clientStatusNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'Your KAM, the sales manager or the GM will approve the change.'**
  String get clientStatusNeedsApproval;

  /// No description provided for @sendForApproval.
  ///
  /// In en, this message translates to:
  /// **'Send for approval'**
  String get sendForApproval;

  /// No description provided for @clientStatusChanged.
  ///
  /// In en, this message translates to:
  /// **'Client status changed'**
  String get clientStatusChanged;

  /// No description provided for @clientStatusRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Sent for approval'**
  String get clientStatusRequestSent;

  /// No description provided for @clientStatusRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get clientStatusRequestCancelled;

  /// No description provided for @clientStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get clientStatusApproved;

  /// No description provided for @clientStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get clientStatusRejected;

  /// No description provided for @clientStatusSince.
  ///
  /// In en, this message translates to:
  /// **'{status} since {date}'**
  String clientStatusSince(String status, String date);

  /// No description provided for @clientStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval: {status}'**
  String clientStatusWaiting(String status);

  /// No description provided for @clientStatusAsked.
  ///
  /// In en, this message translates to:
  /// **'{name} asked to mark this client as {status}'**
  String clientStatusAsked(String name, String status);

  /// No description provided for @clientStatusRejectedEntry.
  ///
  /// In en, this message translates to:
  /// **'{status} – rejected'**
  String clientStatusRejectedEntry(String status);

  /// No description provided for @clientStatusRequestedBy.
  ///
  /// In en, this message translates to:
  /// **'asked by {name}'**
  String clientStatusRequestedBy(String name);

  /// No description provided for @clientStatusDecidedBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String clientStatusDecidedBy(String name);

  /// No description provided for @clientStatusHistory.
  ///
  /// In en, this message translates to:
  /// **'Status history'**
  String get clientStatusHistory;

  /// No description provided for @clientStatusRequests.
  ///
  /// In en, this message translates to:
  /// **'Status requests'**
  String get clientStatusRequests;

  /// No description provided for @clientStatusFilterHelp.
  ///
  /// In en, this message translates to:
  /// **'Closed and not working clients show only when ticked here.'**
  String get clientStatusFilterHelp;

  /// No description provided for @notifClientStatusRequested.
  ///
  /// In en, this message translates to:
  /// **'{name} asked to mark {client} as {status} – waiting for your approval'**
  String notifClientStatusRequested(String name, String client, String status);

  /// No description provided for @notifClientStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved: {client} is now {status}'**
  String notifClientStatusApproved(String name, String client, String status);

  /// No description provided for @notifClientStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} rejected marking {client} as {status}'**
  String notifClientStatusRejected(String name, String client, String status);

  /// No description provided for @transferredClients.
  ///
  /// In en, this message translates to:
  /// **'Transferred clients'**
  String get transferredClients;

  /// No description provided for @transfersHelp.
  ///
  /// In en, this message translates to:
  /// **'Clients moved from one salesperson to another, and whether the new salesperson has visited or called them since.'**
  String get transfersHelp;

  /// No description provided for @lastNDays.
  ///
  /// In en, this message translates to:
  /// **'Last {n} days'**
  String lastNDays(int n);

  /// No description provided for @transfersNotVisitedOnly.
  ///
  /// In en, this message translates to:
  /// **'Not visited yet'**
  String get transfersNotVisitedOnly;

  /// No description provided for @transfersSummary.
  ///
  /// In en, this message translates to:
  /// **'{total} moved · {visited} visited · {waiting} not yet'**
  String transfersSummary(int total, int visited, int waiting);

  /// No description provided for @transfersNone.
  ///
  /// In en, this message translates to:
  /// **'No clients were moved in this period.'**
  String get transfersNone;

  /// No description provided for @transferMovedBy.
  ///
  /// In en, this message translates to:
  /// **'Moved by {name} · {date}'**
  String transferMovedBy(String name, String date);

  /// No description provided for @transferVisitedAfter.
  ///
  /// In en, this message translates to:
  /// **'Visited {date} · {days} days after the move'**
  String transferVisitedAfter(String date, int days);

  /// No description provided for @transferCalledAfter.
  ///
  /// In en, this message translates to:
  /// **'Called {date} · {days} days after the move'**
  String transferCalledAfter(String date, int days);

  /// No description provided for @transferNotVisited.
  ///
  /// In en, this message translates to:
  /// **'Not visited · {days} days since the move'**
  String transferNotVisited(int days);

  /// No description provided for @transferMovedAgain.
  ///
  /// In en, this message translates to:
  /// **'Moved again later'**
  String get transferMovedAgain;

  /// No description provided for @newSalesperson.
  ///
  /// In en, this message translates to:
  /// **'New salesperson'**
  String get newSalesperson;

  /// No description provided for @movedBy.
  ///
  /// In en, this message translates to:
  /// **'Moved by'**
  String get movedBy;

  /// No description provided for @movedByName.
  ///
  /// In en, this message translates to:
  /// **'Moved by: {name}'**
  String movedByName(String name);

  /// No description provided for @motionDriving.
  ///
  /// In en, this message translates to:
  /// **'Driving'**
  String get motionDriving;

  /// No description provided for @motionWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get motionWalking;

  /// No description provided for @motionStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get motionStopped;

  /// No description provided for @motionIdleFor.
  ///
  /// In en, this message translates to:
  /// **'Idle for {time}'**
  String motionIdleFor(String time);

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @newerVersionAvailable.
  ///
  /// In en, this message translates to:
  /// **'A newer version is available'**
  String get newerVersionAvailable;

  /// No description provided for @updateApp.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateApp;

  /// No description provided for @latestAppVersion.
  ///
  /// In en, this message translates to:
  /// **'Latest version: {version}'**
  String latestAppVersion(String version);

  /// No description provided for @everyoneUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Everyone\'s phone is on the latest version'**
  String get everyoneUpToDate;

  /// No description provided for @peopleOnOlderVersion.
  ///
  /// In en, this message translates to:
  /// **'{n} people on an older version'**
  String peopleOnOlderVersion(int n);

  /// No description provided for @remindAll.
  ///
  /// In en, this message translates to:
  /// **'Remind ({n})'**
  String remindAll(int n);

  /// No description provided for @remindToUpdate.
  ///
  /// In en, this message translates to:
  /// **'Remind to update'**
  String get remindToUpdate;

  /// No description provided for @remindedWait.
  ///
  /// In en, this message translates to:
  /// **'Reminded – wait {seconds} s'**
  String remindedWait(int seconds);

  /// No description provided for @noAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version not reported yet'**
  String get noAppVersion;

  /// No description provided for @updateRemindersSent.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent to {n}'**
  String updateRemindersSent(int n);

  /// No description provided for @notifUpdateReminder.
  ///
  /// In en, this message translates to:
  /// **'{name} asks you to update WPC CRM to the latest version – tap to update'**
  String notifUpdateReminder(String name);

  /// No description provided for @linkedClients.
  ///
  /// In en, this message translates to:
  /// **'Linked clients'**
  String get linkedClients;

  /// No description provided for @mainCompany.
  ///
  /// In en, this message translates to:
  /// **'Main company'**
  String get mainCompany;

  /// No description provided for @branch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branch;

  /// No description provided for @linkToMainCompany.
  ///
  /// In en, this message translates to:
  /// **'Link to a main company'**
  String get linkToMainCompany;

  /// No description provided for @addBranch.
  ///
  /// In en, this message translates to:
  /// **'Add branch'**
  String get addBranch;

  /// No description provided for @unlinkClient.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get unlinkClient;

  /// No description provided for @moveBranchConfirm.
  ///
  /// In en, this message translates to:
  /// **'{branch} is a branch of {from}. Move it under {to}?'**
  String moveBranchConfirm(String branch, String from, String to);

  /// No description provided for @noLinkedClients.
  ///
  /// In en, this message translates to:
  /// **'No linked clients. Link a branch from the client page.'**
  String get noLinkedClients;

  /// No description provided for @branchCount.
  ///
  /// In en, this message translates to:
  /// **'{n} branches'**
  String branchCount(int n);

  /// No description provided for @addCompany.
  ///
  /// In en, this message translates to:
  /// **'Add company'**
  String get addCompany;

  /// No description provided for @addWorkSite.
  ///
  /// In en, this message translates to:
  /// **'Add work site'**
  String get addWorkSite;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @allowAlwaysForAttendance.
  ///
  /// In en, this message translates to:
  /// **'Allow location \"Always\" so you\'re checked in automatically when you arrive'**
  String get allowAlwaysForAttendance;

  /// No description provided for @atTheSite.
  ///
  /// In en, this message translates to:
  /// **'At the work site'**
  String get atTheSite;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @autoCheckInHelp.
  ///
  /// In en, this message translates to:
  /// **'You\'re checked in automatically when you arrive at your work site.'**
  String get autoCheckInHelp;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkIn;

  /// No description provided for @checkInAgain.
  ///
  /// In en, this message translates to:
  /// **'Check in again'**
  String get checkInAgain;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check out'**
  String get checkOut;

  /// No description provided for @checkOutAuto.
  ///
  /// In en, this message translates to:
  /// **'closed automatically (no exit seen)'**
  String get checkOutAuto;

  /// No description provided for @checkOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Check out now? Your day ends at this time.'**
  String get checkOutConfirm;

  /// No description provided for @checkOutEndOfDay.
  ///
  /// In en, this message translates to:
  /// **'end of the work day'**
  String get checkOutEndOfDay;

  /// No description provided for @checkOutLeft.
  ///
  /// In en, this message translates to:
  /// **'left the site'**
  String get checkOutLeft;

  /// No description provided for @checkOutLeftEarly.
  ///
  /// In en, this message translates to:
  /// **'left early'**
  String get checkOutLeftEarly;

  /// No description provided for @checkOutManual.
  ///
  /// In en, this message translates to:
  /// **'checked out by hand'**
  String get checkOutManual;

  /// No description provided for @companies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get companies;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @editWorkSite.
  ///
  /// In en, this message translates to:
  /// **'Edit work site'**
  String get editWorkSite;

  /// No description provided for @noCompanies.
  ///
  /// In en, this message translates to:
  /// **'No companies yet. Add the companies people can choose when they register.'**
  String get noCompanies;

  /// No description provided for @noOneAssignedToSites.
  ///
  /// In en, this message translates to:
  /// **'Nobody is assigned to a work site yet. Assign people at More → Work sites or on their user page.'**
  String get noOneAssignedToSites;

  /// No description provided for @noWorkSiteAssigned.
  ///
  /// In en, this message translates to:
  /// **'You\'re not assigned to a work site.'**
  String get noWorkSiteAssigned;

  /// No description provided for @noWorkSites.
  ///
  /// In en, this message translates to:
  /// **'No work sites yet.'**
  String get noWorkSites;

  /// No description provided for @notCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Not checked in'**
  String get notCheckedIn;

  /// No description provided for @overtimeAllowed.
  ///
  /// In en, this message translates to:
  /// **'Overtime allowed'**
  String get overtimeAllowed;

  /// No description provided for @overtimeMax.
  ///
  /// In en, this message translates to:
  /// **'Most overtime a day'**
  String get overtimeMax;

  /// No description provided for @overtimeMaxHelp.
  ///
  /// In en, this message translates to:
  /// **'Overtime beyond this isn\'t counted (recorded as time stayed after hours). Standard: 3 hours.'**
  String get overtimeMaxHelp;

  /// No description provided for @hoursCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour} other{{n} hours}}'**
  String hoursCount(int n);

  /// No description provided for @notifOvertimeStarted.
  ///
  /// In en, this message translates to:
  /// **'{name} is still at {site} after the end of the shift ({time}) – overtime is counting'**
  String notifOvertimeStarted(String name, String site, String time);

  /// No description provided for @notifOvertimeStartedSelf.
  ///
  /// In en, this message translates to:
  /// **'Your shift ended at {time} and you\'re still at {site} – overtime is counting. Press Check out when you leave.'**
  String notifOvertimeStartedSelf(String site, String time);

  /// No description provided for @overtimeAllowedHelp.
  ///
  /// In en, this message translates to:
  /// **'Overtime counts once it\'s started: site staff are asked 10 min after the end of their work day; drivers still on the road then start it automatically. A manager approves it later.'**
  String get overtimeAllowedHelp;

  /// No description provided for @attendanceRequired.
  ///
  /// In en, this message translates to:
  /// **'Attendance required'**
  String get attendanceRequired;

  /// No description provided for @attendanceRequiredHelp.
  ///
  /// In en, this message translates to:
  /// **'Checks in and out at their work sites. Off: no attendance (usually the sales team).'**
  String get attendanceRequiredHelp;

  /// No description provided for @position.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get position;

  /// No description provided for @positionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Accountant, Driver, Site engineer'**
  String get positionHint;

  /// No description provided for @radiusHelp.
  ///
  /// In en, this message translates to:
  /// **'How close counts as \"at the site\". Phones need at least 100 m to notice arriving and leaving reliably.'**
  String get radiusHelp;

  /// No description provided for @registerEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in, or use \"Forgot password?\".'**
  String get registerEmailInUse;

  /// No description provided for @registerHelp.
  ///
  /// In en, this message translates to:
  /// **'For people without a company account. After you register, the sales manager or GM approves your account.'**
  String get registerHelp;

  /// No description provided for @registrationPendingBanner.
  ///
  /// In en, this message translates to:
  /// **'Registered account – waiting for approval'**
  String get registrationPendingBanner;

  /// No description provided for @registrationPendingHelp.
  ///
  /// In en, this message translates to:
  /// **'Check the details, choose the role, company and work sites, then approve.'**
  String get registrationPendingHelp;

  /// No description provided for @registrationRejected.
  ///
  /// In en, this message translates to:
  /// **'Registration turned down'**
  String get registrationRejected;

  /// No description provided for @registrationRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your registration was not approved. Contact your manager if this is a mistake.'**
  String get registrationRejectedBody;

  /// No description provided for @registrationRejectedShort.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get registrationRejectedShort;

  /// No description provided for @registrationRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration not approved'**
  String get registrationRejectedTitle;

  /// No description provided for @renameCompany.
  ///
  /// In en, this message translates to:
  /// **'Rename company'**
  String get renameCompany;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriver;

  /// No description provided for @roleEngineer.
  ///
  /// In en, this message translates to:
  /// **'Engineer'**
  String get roleEngineer;

  /// No description provided for @roleWorker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get roleWorker;

  /// No description provided for @waitingForApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get waitingForApprovalTitle;

  /// No description provided for @workSiteNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Head office, Warehouse'**
  String get workSiteNameHint;

  /// No description provided for @workSiteNeedsNameAndPlace.
  ///
  /// In en, this message translates to:
  /// **'Give the work site a name and pick its place on the map.'**
  String get workSiteNeedsNameAndPlace;

  /// No description provided for @workSiteNoPlace.
  ///
  /// In en, this message translates to:
  /// **'No place picked yet'**
  String get workSiteNoPlace;

  /// No description provided for @workSites.
  ///
  /// In en, this message translates to:
  /// **'Work sites'**
  String get workSites;

  /// No description provided for @attendanceAbsent.
  ///
  /// In en, this message translates to:
  /// **'Not in: {n}'**
  String attendanceAbsent(int n);

  /// No description provided for @attendanceIn.
  ///
  /// In en, this message translates to:
  /// **'In: {n}'**
  String attendanceIn(int n);

  /// No description provided for @attendanceOut.
  ///
  /// In en, this message translates to:
  /// **'Checked out: {n}'**
  String attendanceOut(int n);

  /// No description provided for @checkedInAt.
  ///
  /// In en, this message translates to:
  /// **'Checked in at {site}'**
  String checkedInAt(String site);

  /// No description provided for @checkedInSince.
  ///
  /// In en, this message translates to:
  /// **'Checked in at {time} · {site}'**
  String checkedInSince(String time, String site);

  /// No description provided for @checkedOutAt.
  ///
  /// In en, this message translates to:
  /// **'Checked out at {time}'**
  String checkedOutAt(String time);

  /// No description provided for @deleteWorkSiteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? People assigned to it are unassigned.'**
  String deleteWorkSiteConfirm(String name);

  /// No description provided for @inSince.
  ///
  /// In en, this message translates to:
  /// **'In since {time}'**
  String inSince(String time);

  /// No description provided for @leftSiteAt.
  ///
  /// In en, this message translates to:
  /// **'Left the site at {time}'**
  String leftSiteAt(String time);

  /// No description provided for @notAtWorkSite.
  ///
  /// In en, this message translates to:
  /// **'You\'re not at your work site ({distance} away).'**
  String notAtWorkSite(String distance);

  /// No description provided for @notifRegistrationRequested.
  ///
  /// In en, this message translates to:
  /// **'{name} registered an account – waiting for your approval'**
  String notifRegistrationRequested(String name);

  /// No description provided for @overtimeTime.
  ///
  /// In en, this message translates to:
  /// **'overtime {time}'**
  String overtimeTime(String time);

  /// No description provided for @peopleAtSite.
  ///
  /// In en, this message translates to:
  /// **'People working here ({n})'**
  String peopleAtSite(int n);

  /// No description provided for @peopleCount.
  ///
  /// In en, this message translates to:
  /// **'{n} people'**
  String peopleCount(int n);

  /// No description provided for @radiusMeters.
  ///
  /// In en, this message translates to:
  /// **'Radius {m} m'**
  String radiusMeters(int m);

  /// No description provided for @rejectRegistrationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn down {name}\'s registration? They can\'t use the app.'**
  String rejectRegistrationConfirm(String name);

  /// No description provided for @waitingForApprovalBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks {name}. Your account was created; the sales manager or GM will approve it. You\'ll be able to use the app then.'**
  String waitingForApprovalBody(String name);

  /// No description provided for @workedTime.
  ///
  /// In en, this message translates to:
  /// **'worked {time}'**
  String workedTime(String time);

  /// No description provided for @positions.
  ///
  /// In en, this message translates to:
  /// **'Positions'**
  String get positions;

  /// No description provided for @positionsHelp.
  ///
  /// In en, this message translates to:
  /// **'Job positions people choose when they register or that you set on their user page.'**
  String get positionsHelp;

  /// No description provided for @addPosition.
  ///
  /// In en, this message translates to:
  /// **'Add position'**
  String get addPosition;

  /// No description provided for @deletePositionBody.
  ///
  /// In en, this message translates to:
  /// **'{count} people have this position; it will show as removed. This cannot be undone.'**
  String deletePositionBody(int count);

  /// No description provided for @moreSectionSales.
  ///
  /// In en, this message translates to:
  /// **'Field sales'**
  String get moreSectionSales;

  /// No description provided for @moreSectionPeople.
  ///
  /// In en, this message translates to:
  /// **'People & attendance'**
  String get moreSectionPeople;

  /// No description provided for @moreSectionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get moreSectionSettings;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search name, email, phone, position'**
  String get searchUsers;

  /// No description provided for @olderAppVersion.
  ///
  /// In en, this message translates to:
  /// **'Older app'**
  String get olderAppVersion;

  /// No description provided for @usersShown.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} users'**
  String usersShown(int shown, int total);

  /// No description provided for @noUsersMatch.
  ///
  /// In en, this message translates to:
  /// **'No users match the search or filters.'**
  String get noUsersMatch;

  /// No description provided for @dayMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed – no check-in'**
  String get dayMissed;

  /// No description provided for @dayOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get dayOnLeave;

  /// No description provided for @dayOff.
  ///
  /// In en, this message translates to:
  /// **'Day off or holiday'**
  String get dayOff;

  /// No description provided for @daysAttended.
  ///
  /// In en, this message translates to:
  /// **'Attended {n}'**
  String daysAttended(int n);

  /// No description provided for @daysMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed {n}'**
  String daysMissed(int n);

  /// No description provided for @leaveLegend.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveLegend;

  /// No description provided for @monthHours.
  ///
  /// In en, this message translates to:
  /// **'{time} this month'**
  String monthHours(String time);

  /// No description provided for @checkedInFor.
  ///
  /// In en, this message translates to:
  /// **'{time} so far'**
  String checkedInFor(String time);

  /// No description provided for @noWorkSiteYet.
  ///
  /// In en, this message translates to:
  /// **'You\'re not assigned to a work site yet. Ask your manager to add you to one.'**
  String get noWorkSiteYet;

  /// No description provided for @sendGap.
  ///
  /// In en, this message translates to:
  /// **'Your location wasn\'t sent from {from} to {to} today – your phone paused the app. Check the settings below.'**
  String sendGap(String from, String to);

  /// No description provided for @issueBackgroundRestricted.
  ///
  /// In en, this message translates to:
  /// **'Battery use for WPC CRM is set to “Restricted”: set it to “Unrestricted”'**
  String get issueBackgroundRestricted;

  /// No description provided for @issueAppSleeping.
  ///
  /// In en, this message translates to:
  /// **'Android has put WPC CRM to sleep – allow it to run in the background'**
  String get issueAppSleeping;

  /// No description provided for @phoneSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'One more setting on this phone'**
  String get phoneSetupTitle;

  /// No description provided for @phoneSetupXiaomi.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi / Redmi / POCO pause apps on their own. Turn on Autostart for WPC CRM, and set Battery saver to “No restrictions”.'**
  String get phoneSetupXiaomi;

  /// No description provided for @phoneSetupSamsung.
  ///
  /// In en, this message translates to:
  /// **'Samsung puts unused apps to sleep. In Settings → Battery → Background usage limits, remove WPC CRM from “Sleeping apps” and “Deep sleeping apps”, and add it to “Never sleeping apps”.'**
  String get phoneSetupSamsung;

  /// No description provided for @phoneSetupHuawei.
  ///
  /// In en, this message translates to:
  /// **'Huawei / Honor stop apps in the background. In Settings → Battery → App launch, set WPC CRM to manage manually and turn on Auto-launch, Secondary launch and Run in background.'**
  String get phoneSetupHuawei;

  /// No description provided for @phoneSetupOppo.
  ///
  /// In en, this message translates to:
  /// **'Oppo / Realme stop apps in the background. Allow Auto launch for WPC CRM, and in its Battery settings allow background activity.'**
  String get phoneSetupOppo;

  /// No description provided for @phoneSetupVivo.
  ///
  /// In en, this message translates to:
  /// **'Vivo stops apps in the background. Allow Auto start and “High background power consumption” for WPC CRM.'**
  String get phoneSetupVivo;

  /// No description provided for @phoneSetupOneplus.
  ///
  /// In en, this message translates to:
  /// **'OnePlus stops apps in the background. Set Battery optimization for WPC CRM to “Don\'t optimize” and allow Auto-launch.'**
  String get phoneSetupOneplus;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @phoneSetupDone.
  ///
  /// In en, this message translates to:
  /// **'I\'ve done this'**
  String get phoneSetupDone;

  /// No description provided for @pickWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one work day'**
  String get pickWorkDays;

  /// No description provided for @ownWorkSchedule.
  ///
  /// In en, this message translates to:
  /// **'Own work schedule'**
  String get ownWorkSchedule;

  /// No description provided for @ownWorkScheduleHelp.
  ///
  /// In en, this message translates to:
  /// **'Attendance, lateness and the end of their day use these days and hours.'**
  String get ownWorkScheduleHelp;

  /// No description provided for @companyWorkHoursNote.
  ///
  /// In en, this message translates to:
  /// **'Off: company work hours ({hours})'**
  String companyWorkHoursNote(String hours);

  /// No description provided for @stayedAfterTime.
  ///
  /// In en, this message translates to:
  /// **'stayed after hours {time} (not counted)'**
  String stayedAfterTime(String time);

  /// No description provided for @lateBy.
  ///
  /// In en, this message translates to:
  /// **'late {time}'**
  String lateBy(String time);

  /// No description provided for @lateDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 late day} other{{n} late days}}'**
  String lateDays(int n);

  /// No description provided for @notifCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'{name} checked in at {time}'**
  String notifCheckedIn(String name, String time);

  /// No description provided for @notifCheckedInSelf.
  ///
  /// In en, this message translates to:
  /// **'You\'re checked in at {time}'**
  String notifCheckedInSelf(String time);

  /// No description provided for @notifMinutesLate.
  ///
  /// In en, this message translates to:
  /// **'{n} min late'**
  String notifMinutesLate(int n);

  /// No description provided for @notifAttendanceLate.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t checked in yet – your work day started at {time}. Please be at work soon.'**
  String notifAttendanceLate(String time);

  /// No description provided for @attendanceReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly report'**
  String get attendanceReport;

  /// No description provided for @attendanceReportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one needs attendance yet. Turn on \"Attendance required\" and pick a work site on the user form.'**
  String get attendanceReportEmpty;

  /// No description provided for @reportEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get reportEmployee;

  /// No description provided for @reportSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get reportSchedule;

  /// No description provided for @reportWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Work days'**
  String get reportWorkDays;

  /// No description provided for @reportMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get reportMissed;

  /// No description provided for @reportLateDays.
  ///
  /// In en, this message translates to:
  /// **'Late days'**
  String get reportLateDays;

  /// No description provided for @reportLateHours.
  ///
  /// In en, this message translates to:
  /// **'Late (hours)'**
  String get reportLateHours;

  /// No description provided for @reportLateMinutes.
  ///
  /// In en, this message translates to:
  /// **'Late (minutes)'**
  String get reportLateMinutes;

  /// No description provided for @reportWorkedHours.
  ///
  /// In en, this message translates to:
  /// **'Hours worked'**
  String get reportWorkedHours;

  /// No description provided for @reportOvertimeApprovedHours.
  ///
  /// In en, this message translates to:
  /// **'Overtime approved (hours)'**
  String get reportOvertimeApprovedHours;

  /// No description provided for @reportOvertimeHours.
  ///
  /// In en, this message translates to:
  /// **'Overtime (hours)'**
  String get reportOvertimeHours;

  /// No description provided for @reportStayedAfterHours.
  ///
  /// In en, this message translates to:
  /// **'Stayed after hours, no overtime (hours)'**
  String get reportStayedAfterHours;

  /// No description provided for @reportDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get reportDate;

  /// No description provided for @reportStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get reportStatus;

  /// No description provided for @reportSite.
  ///
  /// In en, this message translates to:
  /// **'Work site'**
  String get reportSite;

  /// No description provided for @reportCheckOutType.
  ///
  /// In en, this message translates to:
  /// **'How the day ended'**
  String get reportCheckOutType;

  /// No description provided for @dayAttended.
  ///
  /// In en, this message translates to:
  /// **'Attended'**
  String get dayAttended;

  /// No description provided for @reportSummaryLine.
  ///
  /// In en, this message translates to:
  /// **'Attended {attended} of {workDays} · missed {missed} · leave {leave}'**
  String reportSummaryLine(int attended, int workDays, int missed, int leave);

  /// No description provided for @reportLateLine.
  ///
  /// In en, this message translates to:
  /// **'late {days}× ({time})'**
  String reportLateLine(int days, String time);

  /// No description provided for @reportStayedLine.
  ///
  /// In en, this message translates to:
  /// **'stayed after {time}'**
  String reportStayedLine(String time);

  /// No description provided for @noClientsFound.
  ///
  /// In en, this message translates to:
  /// **'No clients found'**
  String get noClientsFound;

  /// No description provided for @searchContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get searchContact;

  /// No description provided for @searchOtherName.
  ///
  /// In en, this message translates to:
  /// **'Other name'**
  String get searchOtherName;

  /// No description provided for @salesTeam.
  ///
  /// In en, this message translates to:
  /// **'Sales team'**
  String get salesTeam;

  /// No description provided for @drivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get drivers;

  /// No description provided for @salesTeamCount.
  ///
  /// In en, this message translates to:
  /// **'Sales team ({n})'**
  String salesTeamCount(int n);

  /// No description provided for @driversCount.
  ///
  /// In en, this message translates to:
  /// **'Drivers ({n})'**
  String driversCount(int n);

  /// No description provided for @searchClientsHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, contact, phone, VAT, CR, salesperson'**
  String get searchClientsHint;

  /// No description provided for @searchResultsOnMap.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 client} other{{n} clients}}'**
  String searchResultsOnMap(int n);

  /// No description provided for @noDriversYet.
  ///
  /// In en, this message translates to:
  /// **'No drivers yet. Give a user the Driver role on the Users page; they appear here once their phone has the latest app.'**
  String get noDriversYet;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesShort(int n);

  /// No description provided for @kmPerHour.
  ///
  /// In en, this message translates to:
  /// **'{n} km/h'**
  String kmPerHour(int n);

  /// No description provided for @reportBenchmarkDefault.
  ///
  /// In en, this message translates to:
  /// **'Team benchmark (fixed guesses until there are enough GPS days)'**
  String get reportBenchmarkDefault;

  /// No description provided for @reportBenchmarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Team benchmark · median of {n} salespeople'**
  String reportBenchmarkTitle(int n);

  /// No description provided for @reportBenchVisit.
  ///
  /// In en, this message translates to:
  /// **'Time per visit'**
  String get reportBenchVisit;

  /// No description provided for @reportBenchSpeed.
  ///
  /// In en, this message translates to:
  /// **'Driving speed'**
  String get reportBenchSpeed;

  /// No description provided for @reportBenchRoad.
  ///
  /// In en, this message translates to:
  /// **'Roads vs straight line'**
  String get reportBenchRoad;

  /// No description provided for @reportBenchExample.
  ///
  /// In en, this message translates to:
  /// **'10 visits with 30 km (straight line) between them ≈ {time}'**
  String reportBenchExample(String time);

  /// No description provided for @reportBenchPartly.
  ///
  /// In en, this message translates to:
  /// **'Some values are still the fixed guesses (30 min a visit, 40 km/h, roads 1.4×) until at least two salespeople have two GPS days each.'**
  String get reportBenchPartly;

  /// No description provided for @reportTimeSplit.
  ///
  /// In en, this message translates to:
  /// **'Where the work day went'**
  String get reportTimeSplit;

  /// No description provided for @deliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get deliveries;

  /// No description provided for @deliveryStopsNote.
  ///
  /// In en, this message translates to:
  /// **'Stops of 5 min or more within 200 m of a client\'s location. Times are from the driver\'s GPS: arrival to departure.'**
  String get deliveryStopsNote;

  /// No description provided for @deliveryFromPin.
  ///
  /// In en, this message translates to:
  /// **'{meters} m from the pin'**
  String deliveryFromPin(int meters);

  /// No description provided for @noDeliveriesFound.
  ///
  /// In en, this message translates to:
  /// **'No stops at a client\'s location found for this day.'**
  String get noDeliveriesFound;

  /// No description provided for @deliveryLocationOther.
  ///
  /// In en, this message translates to:
  /// **'other location'**
  String get deliveryLocationOther;

  /// No description provided for @timeAtClients.
  ///
  /// In en, this message translates to:
  /// **'At clients'**
  String get timeAtClients;

  /// No description provided for @timeDriving.
  ///
  /// In en, this message translates to:
  /// **'Driving'**
  String get timeDriving;

  /// No description provided for @timeOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get timeOffice;

  /// No description provided for @timeLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get timeLunch;

  /// No description provided for @timeStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped elsewhere'**
  String get timeStopped;

  /// No description provided for @timeNoData.
  ///
  /// In en, this message translates to:
  /// **'No GPS data'**
  String get timeNoData;

  /// No description provided for @reportNoGpsDay.
  ///
  /// In en, this message translates to:
  /// **'no GPS – from check-in times'**
  String get reportNoGpsDay;

  /// No description provided for @efficiencyDetailNoGps.
  ///
  /// In en, this message translates to:
  /// **'Needed about {needed} at the team\'s pace, took {took} (no GPS timeline: first to last check-in plus one visit)'**
  String efficiencyDetailNoGps(String needed, String took);

  /// No description provided for @roleLogisticsManager.
  ///
  /// In en, this message translates to:
  /// **'Logistics manager'**
  String get roleLogisticsManager;

  /// No description provided for @roleWarehouseSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Warehouse supervisor'**
  String get roleWarehouseSupervisor;

  /// No description provided for @roleFactoryManager.
  ///
  /// In en, this message translates to:
  /// **'Factory manager'**
  String get roleFactoryManager;

  /// No description provided for @roleOperator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get roleOperator;

  /// No description provided for @driversPage.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get driversPage;

  /// No description provided for @routeHistoryToday.
  ///
  /// In en, this message translates to:
  /// **'Route history'**
  String get routeHistoryToday;

  /// No description provided for @checkInNeedsLocation.
  ///
  /// In en, this message translates to:
  /// **'To check in, turn on:'**
  String get checkInNeedsLocation;

  /// No description provided for @checkInGpsOff.
  ///
  /// In en, this message translates to:
  /// **'Location (GPS) on the phone'**
  String get checkInGpsOff;

  /// No description provided for @checkInNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Location permission for the app'**
  String get checkInNoPermission;

  /// No description provided for @checkInNotAlways.
  ///
  /// In en, this message translates to:
  /// **'Location access set to \"Allow all the time\"'**
  String get checkInNotAlways;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'Map view'**
  String get mapView;

  /// No description provided for @mapViewMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapViewMap;

  /// No description provided for @mapViewSatellite.
  ///
  /// In en, this message translates to:
  /// **'Satellite'**
  String get mapViewSatellite;

  /// No description provided for @mapViewHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid (satellite + labels)'**
  String get mapViewHybrid;

  /// No description provided for @settingsSectionTracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking & work hours'**
  String get settingsSectionTracking;

  /// No description provided for @settingsSectionClients.
  ///
  /// In en, this message translates to:
  /// **'Clients & visits'**
  String get settingsSectionClients;

  /// No description provided for @settingsSectionPeople.
  ///
  /// In en, this message translates to:
  /// **'People & attendance'**
  String get settingsSectionPeople;

  /// No description provided for @trackingSchedules.
  ///
  /// In en, this message translates to:
  /// **'Tracking schedules'**
  String get trackingSchedules;

  /// No description provided for @trackingSchedulesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Everyone follows the company work hours} =1{1 person has their own schedule} other{{count} people have their own schedule}}'**
  String trackingSchedulesCount(int count);

  /// No description provided for @trackingSchedulesHelp.
  ///
  /// In en, this message translates to:
  /// **'Whose location is shared live and when. By default the sales team follows the company work hours ({hours}), drivers are tracked all day and other staff aren\'t tracked live. Tap a person to turn tracking on or off for them, or give them their own days and hours.'**
  String trackingSchedulesHelp(String hours);

  /// No description provided for @noTrackedPeople.
  ///
  /// In en, this message translates to:
  /// **'Nobody is tracked yet.'**
  String get noTrackedPeople;

  /// No description provided for @trackingAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day, every day'**
  String get trackingAllDay;

  /// No description provided for @trackingAllDayDriver.
  ///
  /// In en, this message translates to:
  /// **'All day (driver)'**
  String get trackingAllDayDriver;

  /// No description provided for @trackingCompanyHours.
  ///
  /// In en, this message translates to:
  /// **'Company work hours'**
  String get trackingCompanyHours;

  /// No description provided for @trackingScheduleOf.
  ///
  /// In en, this message translates to:
  /// **'Tracking hours · {name}'**
  String trackingScheduleOf(String name);

  /// No description provided for @trackingModeStandard.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get trackingModeStandard;

  /// No description provided for @trackingModeOwn.
  ///
  /// In en, this message translates to:
  /// **'Own hours'**
  String get trackingModeOwn;

  /// No description provided for @trackingModeAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get trackingModeAllDay;

  /// No description provided for @trackingStandardDriverHelp.
  ///
  /// In en, this message translates to:
  /// **'Drivers keep the company car, so their location is shared all day.'**
  String get trackingStandardDriverHelp;

  /// No description provided for @trackingStandardHelp.
  ///
  /// In en, this message translates to:
  /// **'Location shared during the company work hours: {hours}.'**
  String trackingStandardHelp(String hours);

  /// No description provided for @trackingAllDayHelp.
  ///
  /// In en, this message translates to:
  /// **'Location shared at all times, also on days off. Tracking alerts are still sent only during the company work hours.'**
  String get trackingAllDayHelp;

  /// No description provided for @trackingOwnHelp.
  ///
  /// In en, this message translates to:
  /// **'Location shared only on these days and hours. Tracking and offline alerts follow them too.'**
  String get trackingOwnHelp;

  /// No description provided for @trackingHours.
  ///
  /// In en, this message translates to:
  /// **'Tracking hours'**
  String get trackingHours;

  /// No description provided for @settingTrackingInterval.
  ///
  /// In en, this message translates to:
  /// **'Location sending interval'**
  String get settingTrackingInterval;

  /// No description provided for @settingTrackingIntervalHelp.
  ///
  /// In en, this message translates to:
  /// **'How often a tracked phone sends its position. Shorter = more detailed routes, more battery use.'**
  String get settingTrackingIntervalHelp;

  /// No description provided for @settingOfflineAlert.
  ///
  /// In en, this message translates to:
  /// **'Offline alert after'**
  String get settingOfflineAlert;

  /// No description provided for @settingOfflineAlertHelp.
  ///
  /// In en, this message translates to:
  /// **'A tracked phone offline this long during work time is reported to the KAM or managers.'**
  String get settingOfflineAlertHelp;

  /// No description provided for @settingVisitRadius.
  ///
  /// In en, this message translates to:
  /// **'Check-in distance limit'**
  String get settingVisitRadius;

  /// No description provided for @settingVisitRadiusHelp.
  ///
  /// In en, this message translates to:
  /// **'Visits checked in farther than this from the client are flagged as far.'**
  String get settingVisitRadiusHelp;

  /// No description provided for @settingLateGrace.
  ///
  /// In en, this message translates to:
  /// **'Late check-in grace'**
  String get settingLateGrace;

  /// No description provided for @settingLateGraceHelp.
  ///
  /// In en, this message translates to:
  /// **'Attendance check-ins up to this long after the start of the day count as on time.'**
  String get settingLateGraceHelp;

  /// No description provided for @settingGivenDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Catalog \"due soon\" warning'**
  String get settingGivenDueSoon;

  /// No description provided for @settingGivenDueSoonHelp.
  ///
  /// In en, this message translates to:
  /// **'Catalogs and stands show \"due soon\" this many days before a new one is due.'**
  String get settingGivenDueSoonHelp;

  /// No description provided for @valueSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count} s'**
  String valueSeconds(int count);

  /// No description provided for @valueMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String valueMinutes(int count);

  /// No description provided for @valueMeters.
  ///
  /// In en, this message translates to:
  /// **'{count} m'**
  String valueMeters(int count);

  /// No description provided for @valueDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String valueDays(int count);

  /// No description provided for @settingRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a value from {min} to {max}'**
  String settingRange(String min, String max);

  /// No description provided for @settingDefault.
  ///
  /// In en, this message translates to:
  /// **'Default: {value}'**
  String settingDefault(String value);

  /// No description provided for @resetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get resetToDefault;

  /// No description provided for @deleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete user'**
  String get deleteUser;

  /// No description provided for @checkInBatteryOptimized.
  ///
  /// In en, this message translates to:
  /// **'Let WPC CRM run in the background (battery optimization off)'**
  String get checkInBatteryOptimized;

  /// No description provided for @checkInAutostartOff.
  ///
  /// In en, this message translates to:
  /// **'Autostart is off for WPC CRM'**
  String get checkInAutostartOff;

  /// No description provided for @allowBackgroundForAttendance.
  ///
  /// In en, this message translates to:
  /// **'Let the app run in the background, so arriving at your site checks you in'**
  String get allowBackgroundForAttendance;

  /// No description provided for @openAutostart.
  ///
  /// In en, this message translates to:
  /// **'Autostart'**
  String get openAutostart;

  /// No description provided for @openBatterySaver.
  ///
  /// In en, this message translates to:
  /// **'Battery saver'**
  String get openBatterySaver;

  /// No description provided for @locationDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'Location use in the background'**
  String get locationDisclosureTitle;

  /// No description provided for @locationDisclosureTracking.
  ///
  /// In en, this message translates to:
  /// **'WPC CRM collects location data to show your position to your managers on the live team map, to save your daily route history and to confirm that client visits happen at the client, during your work hours, even when the app is closed or not in use.'**
  String get locationDisclosureTracking;

  /// No description provided for @locationDisclosureAttendance.
  ///
  /// In en, this message translates to:
  /// **'WPC CRM collects location data to check you in automatically when you arrive at your work site and to record when you leave it, even when the app is closed or not in use. For office staff the app also records your location from 08:00 to 18:00 on your work days, so your arrival and check-in times are correct; it is not shown on any live map.'**
  String get locationDisclosureAttendance;

  /// No description provided for @locationDisclosureNext.
  ///
  /// In en, this message translates to:
  /// **'Your location is used only for your work with the company and is not used for advertising. On the next screen, choose \"Allow all the time\".'**
  String get locationDisclosureNext;

  /// No description provided for @locationDisclosureNo.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get locationDisclosureNo;

  /// No description provided for @locationDisclosureContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get locationDisclosureContinue;

  /// No description provided for @addToWhosePlan.
  ///
  /// In en, this message translates to:
  /// **'Add to whose plan today?'**
  String get addToWhosePlan;

  /// No description provided for @personsPlan.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s plan'**
  String personsPlan(String name);

  /// No description provided for @addToPersonsPlanToday.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}\'s plan today'**
  String addToPersonsPlanToday(String name);

  /// No description provided for @onPersonsPlanToday.
  ///
  /// In en, this message translates to:
  /// **'On {name}\'s plan today'**
  String onPersonsPlanToday(String name);

  /// No description provided for @addedToPersonsPlan.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}\'s plan for today'**
  String addedToPersonsPlan(String name);

  /// No description provided for @dayView.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayView;

  /// No description provided for @weekView.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get weekView;

  /// No description provided for @monthView.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthView;

  /// No description provided for @clearAllFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear all filters'**
  String get clearAllFilters;

  /// No description provided for @workedOf.
  ///
  /// In en, this message translates to:
  /// **'{worked} of {scheduled}'**
  String workedOf(String worked, String scheduled);

  /// No description provided for @stillIn.
  ///
  /// In en, this message translates to:
  /// **'still in'**
  String get stillIn;

  /// No description provided for @startAt.
  ///
  /// In en, this message translates to:
  /// **'Start {time}'**
  String startAt(String time);

  /// No description provided for @notInYet.
  ///
  /// In en, this message translates to:
  /// **'Not in yet'**
  String get notInYet;

  /// No description provided for @checkedInAtTime.
  ///
  /// In en, this message translates to:
  /// **'Checked in {time}'**
  String checkedInAtTime(String time);

  /// No description provided for @onSite.
  ///
  /// In en, this message translates to:
  /// **'On site'**
  String get onSite;

  /// No description provided for @notOnSite.
  ///
  /// In en, this message translates to:
  /// **'Not on site'**
  String get notOnSite;

  /// No description provided for @leftTheSite.
  ///
  /// In en, this message translates to:
  /// **'Left the site'**
  String get leftTheSite;

  /// No description provided for @checkedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checked out'**
  String get checkedOutTitle;

  /// No description provided for @workedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Worked so far'**
  String get workedSoFar;

  /// No description provided for @delaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Delays} =1{1 late} other{{count} late}}'**
  String delaysCount(int count);

  /// No description provided for @noDelays.
  ///
  /// In en, this message translates to:
  /// **'No one was late'**
  String get noDelays;

  /// No description provided for @searchByName.
  ///
  /// In en, this message translates to:
  /// **'Search name'**
  String get searchByName;

  /// No description provided for @viewStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get viewStatus;

  /// No description provided for @viewWorkedHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get viewWorkedHours;

  /// No description provided for @viewDelays.
  ///
  /// In en, this message translates to:
  /// **'Delays'**
  String get viewDelays;

  /// No description provided for @noOneMatches.
  ///
  /// In en, this message translates to:
  /// **'No one matches'**
  String get noOneMatches;

  /// No description provided for @mrScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get mrScore;

  /// No description provided for @mrHowScored.
  ///
  /// In en, this message translates to:
  /// **'Score out of 100: each part gives its points × the share of the target reached, up to 100%.'**
  String get mrHowScored;

  /// No description provided for @mrTargetAchieved.
  ///
  /// In en, this message translates to:
  /// **'Target achieved'**
  String get mrTargetAchieved;

  /// No description provided for @mrTargetMissed.
  ///
  /// In en, this message translates to:
  /// **'Target not reached'**
  String get mrTargetMissed;

  /// No description provided for @mrNoTarget.
  ///
  /// In en, this message translates to:
  /// **'No target set'**
  String get mrNoTarget;

  /// No description provided for @mrWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Days in the field'**
  String get mrWorkDays;

  /// No description provided for @mrVisitsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Visits a day'**
  String get mrVisitsPerDay;

  /// No description provided for @mrClientsVisited.
  ///
  /// In en, this message translates to:
  /// **'Clients visited'**
  String get mrClientsVisited;

  /// No description provided for @mrFirstVisits.
  ///
  /// In en, this message translates to:
  /// **'First visits'**
  String get mrFirstVisits;

  /// No description provided for @mrRevisited.
  ///
  /// In en, this message translates to:
  /// **'Re-visited'**
  String get mrRevisited;

  /// No description provided for @mrNewClients.
  ///
  /// In en, this message translates to:
  /// **'New clients'**
  String get mrNewClients;

  /// No description provided for @mrEfficiencyHint.
  ///
  /// In en, this message translates to:
  /// **'Time the visits should take at the team\'s pace ÷ time they took, average of {days} days with 2+ visits'**
  String mrEfficiencyHint(int days);

  /// No description provided for @mrDrivingKmColumn.
  ///
  /// In en, this message translates to:
  /// **'Km driven a day'**
  String get mrDrivingKmColumn;

  /// No description provided for @mrClientType.
  ///
  /// In en, this message translates to:
  /// **'Client type'**
  String get mrClientType;

  /// No description provided for @mrClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get mrClient;

  /// No description provided for @mrNoVisits.
  ///
  /// In en, this message translates to:
  /// **'No visits in this period'**
  String get mrNoVisits;

  /// No description provided for @mrClientTypes.
  ///
  /// In en, this message translates to:
  /// **'Client types visited'**
  String get mrClientTypes;

  /// No description provided for @mrTypesHint.
  ///
  /// In en, this message translates to:
  /// **'clients · visits'**
  String get mrTypesHint;

  /// No description provided for @mrNoTag.
  ///
  /// In en, this message translates to:
  /// **'No type'**
  String get mrNoTag;

  /// No description provided for @mrAverageDay.
  ///
  /// In en, this message translates to:
  /// **'Average day'**
  String get mrAverageDay;

  /// No description provided for @mrAverageDayHint.
  ///
  /// In en, this message translates to:
  /// **'From {days} days with a GPS timeline'**
  String mrAverageDayHint(int days);

  /// No description provided for @mrNoGps.
  ///
  /// In en, this message translates to:
  /// **'No GPS day timelines in this period'**
  String get mrNoGps;

  /// No description provided for @mrTimePerClient.
  ///
  /// In en, this message translates to:
  /// **'Time at each client'**
  String get mrTimePerClient;

  /// No description provided for @mrAtClientsDay.
  ///
  /// In en, this message translates to:
  /// **'At clients a day'**
  String get mrAtClientsDay;

  /// No description provided for @mrDrivingDay.
  ///
  /// In en, this message translates to:
  /// **'Driving a day'**
  String get mrDrivingDay;

  /// No description provided for @mrDayStartEnd.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String mrDayStartEnd(String start, String end);

  /// No description provided for @mrFirstToLast.
  ///
  /// In en, this message translates to:
  /// **'First to last client'**
  String get mrFirstToLast;

  /// No description provided for @mrKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String mrKm(String km);

  /// No description provided for @mrDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance travelled'**
  String get mrDistance;

  /// No description provided for @mrGpsDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days with GPS'**
  String mrGpsDays(int days);

  /// No description provided for @transfersShowMap.
  ///
  /// In en, this message translates to:
  /// **'Show on a map'**
  String get transfersShowMap;

  /// No description provided for @transfersShowList.
  ///
  /// In en, this message translates to:
  /// **'Show as a list'**
  String get transfersShowList;

  /// No description provided for @transfersNoLocation.
  ///
  /// In en, this message translates to:
  /// **'{count} of these clients have no location and are not on the map'**
  String transfersNoLocation(int count);

  /// No description provided for @transferLegendVisited.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get transferLegendVisited;

  /// No description provided for @transferLegendCalled.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get transferLegendCalled;

  /// No description provided for @transferLegendWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not visited yet'**
  String get transferLegendWaiting;

  /// No description provided for @transferLegendLate.
  ///
  /// In en, this message translates to:
  /// **'Not visited, 14+ days'**
  String get transferLegendLate;

  /// No description provided for @transferPinHelp.
  ///
  /// In en, this message translates to:
  /// **'Pins: the new salesperson\'s colour and initials; the ring shows whether they visited.'**
  String get transferPinHelp;

  /// No description provided for @mrFirstVisitList.
  ///
  /// In en, this message translates to:
  /// **'Visited for the first time ({count})'**
  String mrFirstVisitList(int count);

  /// No description provided for @mrRevisitedList.
  ///
  /// In en, this message translates to:
  /// **'Re-visited ({count})'**
  String mrRevisitedList(int count);

  /// No description provided for @mrFirstVisitsHint.
  ///
  /// In en, this message translates to:
  /// **'First visit = nobody had visited the client before in the app. Re-visited = visited before this period, or by a colleague earlier in it.'**
  String get mrFirstVisitsHint;

  /// No description provided for @mrPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} / 100'**
  String mrPoints(String points);

  /// No description provided for @reportPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales report'**
  String get reportPdfTitle;

  /// No description provided for @rankOfTeam.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank} of {count}'**
  String rankOfTeam(int rank, int count);

  /// No description provided for @keyNumbers.
  ///
  /// In en, this message translates to:
  /// **'Key numbers'**
  String get keyNumbers;

  /// No description provided for @scoreBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Score breakdown'**
  String get scoreBreakdown;

  /// No description provided for @pdfCreated.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String pdfCreated(String date);

  /// No description provided for @pdfPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String pdfPage(int page, int pages);

  /// No description provided for @downloadPdfs.
  ///
  /// In en, this message translates to:
  /// **'Download PDF reports'**
  String get downloadPdfs;

  /// No description provided for @pdfChoosePeople.
  ///
  /// In en, this message translates to:
  /// **'One PDF file per salesperson'**
  String get pdfChoosePeople;

  /// No description provided for @pdfDownloadCount.
  ///
  /// In en, this message translates to:
  /// **'Download ({count})'**
  String pdfDownloadCount(int count);

  /// No description provided for @pdfOne.
  ///
  /// In en, this message translates to:
  /// **'PDF report'**
  String get pdfOne;

  /// No description provided for @mrFirstAndRevisited.
  ///
  /// In en, this message translates to:
  /// **'First visits and re-visits'**
  String get mrFirstAndRevisited;

  /// No description provided for @scoreInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'How the score is calculated'**
  String get scoreInfoTitle;

  /// No description provided for @scoreInfoIntro.
  ///
  /// In en, this message translates to:
  /// **'Up to 100 points. Each part gives its points × done ÷ target, up to its maximum. Targets are monthly and shrink with shorter periods, holidays and leave. Equal scores share a rank; KAMs are ranked among themselves with their own targets.'**
  String get scoreInfoIntro;

  /// No description provided for @scoreInfoPart.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get scoreInfoPart;

  /// No description provided for @scoreInfoMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get scoreInfoMax;

  /// No description provided for @scoreInfoHow.
  ///
  /// In en, this message translates to:
  /// **'How it is measured'**
  String get scoreInfoHow;

  /// No description provided for @scoreInfoPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get scoreInfoPoints;

  /// No description provided for @scoreInfoExample.
  ///
  /// In en, this message translates to:
  /// **'Example: 216 visits + calls with a target of 240 = 90%, so 0.9 × 30 = 27 points. The points and targets are set in App settings → Score.'**
  String get scoreInfoExample;

  /// No description provided for @scoreFor.
  ///
  /// In en, this message translates to:
  /// **'Score of {name}: {points} / 100'**
  String scoreFor(String name, String points);

  /// No description provided for @salesExecutivesSection.
  ///
  /// In en, this message translates to:
  /// **'Sales executives'**
  String get salesExecutivesSection;

  /// No description provided for @kamSection.
  ///
  /// In en, this message translates to:
  /// **'Key account managers'**
  String get kamSection;

  /// No description provided for @kamSectionNote.
  ///
  /// In en, this message translates to:
  /// **'Ranked among the KAMs with the same score as the sales executives (their own visits, calls and sales) and their own targets. Visits with their team and Team (their sales executives\' visits + calls) are shown but not scored.'**
  String get kamSectionNote;

  /// No description provided for @kamVisitsWithTeam.
  ///
  /// In en, this message translates to:
  /// **'Visits with their team'**
  String get kamVisitsWithTeam;

  /// No description provided for @kamTeamSize.
  ///
  /// In en, this message translates to:
  /// **'Team members'**
  String get kamTeamSize;

  /// No description provided for @kamTeamVisits.
  ///
  /// In en, this message translates to:
  /// **'Team visits + calls'**
  String get kamTeamVisits;

  /// No description provided for @firstAndRevisitedShort.
  ///
  /// In en, this message translates to:
  /// **'{first} first · {revisited} re-visited'**
  String firstAndRevisitedShort(int first, int revisited);

  /// No description provided for @onScheduleShort.
  ///
  /// In en, this message translates to:
  /// **'On schedule {value}'**
  String onScheduleShort(String value);

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @settingAwayGrace.
  ///
  /// In en, this message translates to:
  /// **'Away from the site before check-out'**
  String get settingAwayGrace;

  /// No description provided for @settingAwayGraceHelp.
  ///
  /// In en, this message translates to:
  /// **'People not allowed to leave their work site who stay away longer than this are checked out at the time they left. Coming back checks them in again.'**
  String get settingAwayGraceHelp;

  /// No description provided for @leaveSiteAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed to leave the site'**
  String get leaveSiteAllowed;

  /// No description provided for @leaveSiteAllowedHelp.
  ///
  /// In en, this message translates to:
  /// **'Leaving the site during the work day doesn\'t check them out (usually the sales team and drivers).'**
  String get leaveSiteAllowedHelp;

  /// No description provided for @leaveSiteNotAllowedHelp.
  ///
  /// In en, this message translates to:
  /// **'Away from the site for more than {minutes} min → checked out at the time they left. Coming back checks them in again; the time away doesn\'t count.'**
  String leaveSiteNotAllowedHelp(int minutes);

  /// No description provided for @checkOutLeftSite.
  ///
  /// In en, this message translates to:
  /// **'left the site'**
  String get checkOutLeftSite;

  /// No description provided for @absenceSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get absenceSick;

  /// No description provided for @absenceTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get absenceTired;

  /// No description provided for @absenceCantCome.
  ///
  /// In en, this message translates to:
  /// **'Can\'t come'**
  String get absenceCantCome;

  /// No description provided for @absencePickReason.
  ///
  /// In en, this message translates to:
  /// **'Pick a reason'**
  String get absencePickReason;

  /// No description provided for @absenceWriteReason.
  ///
  /// In en, this message translates to:
  /// **'Write the reason'**
  String get absenceWriteReason;

  /// No description provided for @absenceSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. HR and your manager have been told.'**
  String get absenceSent;

  /// No description provided for @absenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Not coming to work'**
  String get absenceTitle;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @absenceReasonField.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get absenceReasonField;

  /// No description provided for @absenceSickHelp.
  ///
  /// In en, this message translates to:
  /// **'Attach your medical report (now or later). HR accepts the day as sick leave only with the report.'**
  String get absenceSickHelp;

  /// No description provided for @absenceSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get absenceSend;

  /// No description provided for @absentToday.
  ///
  /// In en, this message translates to:
  /// **'Not coming today · {reason}'**
  String absentToday(String reason);

  /// No description provided for @absentOn.
  ///
  /// In en, this message translates to:
  /// **'Not coming on {date} · {reason}'**
  String absentOn(String date, String reason);

  /// No description provided for @absenceUndoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Take back this absence?'**
  String get absenceUndoConfirm;

  /// No description provided for @absenceUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get absenceUndo;

  /// No description provided for @sickReportMissing.
  ///
  /// In en, this message translates to:
  /// **'Medical report not attached yet – needed to approve the sick leave'**
  String get sickReportMissing;

  /// No description provided for @attachSickReport.
  ///
  /// In en, this message translates to:
  /// **'Attach medical report'**
  String get attachSickReport;

  /// No description provided for @openRequest.
  ///
  /// In en, this message translates to:
  /// **'Open request'**
  String get openRequest;

  /// No description provided for @absenceButton.
  ///
  /// In en, this message translates to:
  /// **'Not coming to work?'**
  String get absenceButton;

  /// No description provided for @dayReportedAbsent.
  ///
  /// In en, this message translates to:
  /// **'Reported absent: {reason}'**
  String dayReportedAbsent(String reason);

  /// No description provided for @daysReportedAbsent.
  ///
  /// In en, this message translates to:
  /// **'{count} reported absent'**
  String daysReportedAbsent(int count);

  /// No description provided for @reportedAbsent.
  ///
  /// In en, this message translates to:
  /// **'Reported absent'**
  String get reportedAbsent;

  /// No description provided for @leaveDocumentMissingMine.
  ///
  /// In en, this message translates to:
  /// **'Attach the {document} – the request can be approved only with it.'**
  String leaveDocumentMissingMine(String document);

  /// No description provided for @leaveDocumentMissing.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the {document} – it can be approved once it is attached.'**
  String leaveDocumentMissing(String document);

  /// No description provided for @notifAbsenceReported.
  ///
  /// In en, this message translates to:
  /// **'{name} won\'t be at work on {day} – {reason}'**
  String notifAbsenceReported(String name, String day, String reason);

  /// No description provided for @asSickLeave.
  ///
  /// In en, this message translates to:
  /// **'sick leave'**
  String get asSickLeave;

  /// No description provided for @asAnnualLeave.
  ///
  /// In en, this message translates to:
  /// **'annual leave'**
  String get asAnnualLeave;

  /// No description provided for @absenceWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for HR'**
  String get absenceWaiting;

  /// No description provided for @absenceAcceptedAs.
  ///
  /// In en, this message translates to:
  /// **'Accepted as {leave}'**
  String absenceAcceptedAs(String leave);

  /// No description provided for @absenceRejectedText.
  ///
  /// In en, this message translates to:
  /// **'Not accepted – counts as an absence day'**
  String get absenceRejectedText;

  /// No description provided for @absenceWaitingManager.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the manager\'s approval'**
  String get absenceWaitingManager;

  /// No description provided for @absenceWaitingChip.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get absenceWaitingChip;

  /// No description provided for @absenceWaitingForManager.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {who} (direct manager)'**
  String absenceWaitingForManager(String who);

  /// No description provided for @absenceRejectedByManager.
  ///
  /// In en, this message translates to:
  /// **'Not accepted by the manager – counts as an absence day (HR can still change it)'**
  String get absenceRejectedByManager;

  /// No description provided for @absenceManagerDecide.
  ///
  /// In en, this message translates to:
  /// **'Your approval'**
  String get absenceManagerDecide;

  /// No description provided for @absenceManagerHelp.
  ///
  /// In en, this message translates to:
  /// **'Approve to send it on to HR, who decide whether it counts as sick or annual leave. Rejected, it counts as an absence day; HR can still change that.'**
  String get absenceManagerHelp;

  /// No description provided for @absenceHrMayChange.
  ///
  /// In en, this message translates to:
  /// **'The manager didn\'t accept it. You can still accept it as leave, or confirm the rejection.'**
  String get absenceHrMayChange;

  /// No description provided for @absenceApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve this absence?'**
  String get absenceApproveTitle;

  /// No description provided for @absenceRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this absence?'**
  String get absenceRejectTitle;

  /// No description provided for @attachDocument.
  ///
  /// In en, this message translates to:
  /// **'Attach document'**
  String get attachDocument;

  /// No description provided for @documentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} document(s)'**
  String documentsCount(int count);

  /// No description provided for @rejectAbsence.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectAbsence;

  /// No description provided for @acceptAbsenceAs.
  ///
  /// In en, this message translates to:
  /// **'Accept as {leave}'**
  String acceptAbsenceAs(String leave);

  /// No description provided for @rejectAbsenceHelp.
  ///
  /// In en, this message translates to:
  /// **'The day counts as an absence day.'**
  String get rejectAbsenceHelp;

  /// No description provided for @acceptAbsenceHelp.
  ///
  /// In en, this message translates to:
  /// **'An approved leave request is saved for this day and taken from their balance. Their direct manager is told.'**
  String get acceptAbsenceHelp;

  /// No description provided for @absenceNotFound.
  ///
  /// In en, this message translates to:
  /// **'This absence was taken back.'**
  String get absenceNotFound;

  /// No description provided for @sickReportMissingMine.
  ///
  /// In en, this message translates to:
  /// **'Attach your medical report – the day can be accepted as sick leave only with it.'**
  String get sickReportMissingMine;

  /// No description provided for @decideAbsence.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get decideAbsence;

  /// No description provided for @sickNeedsDocument.
  ///
  /// In en, this message translates to:
  /// **'Sick leave needs a document (medical report) attached.'**
  String get sickNeedsDocument;

  /// No description provided for @annualLeaveLeft.
  ///
  /// In en, this message translates to:
  /// **'Annual leave left: {days} days'**
  String annualLeaveLeft(String days);

  /// No description provided for @absencesWaiting.
  ///
  /// In en, this message translates to:
  /// **'Absences to decide ({count})'**
  String absencesWaiting(int count);

  /// No description provided for @notifAbsenceAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your absence on {day} as {leave}'**
  String notifAbsenceAccepted(String name, String day, String leave);

  /// No description provided for @notifAbsenceRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} didn\'t accept your absence on {day} – it counts as an absence day'**
  String notifAbsenceRejected(String name, String day);

  /// No description provided for @notifTeamOnLeave.
  ///
  /// In en, this message translates to:
  /// **'{name} is on leave: {dates}'**
  String notifTeamOnLeave(String name, String dates);

  /// No description provided for @corrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get corrected;

  /// No description provided for @checkOutInFuture.
  ///
  /// In en, this message translates to:
  /// **'This check-out time hasn\'t come yet. Leave it empty: the phone records when they leave.'**
  String get checkOutInFuture;

  /// No description provided for @overtimeEndUnknown.
  ///
  /// In en, this message translates to:
  /// **'Overtime end not confirmed · last seen {time}'**
  String overtimeEndUnknown(String time);

  /// No description provided for @overtimeEndUnknownHelp.
  ///
  /// In en, this message translates to:
  /// **'No exit or arrival was seen and the phone didn\'t confirm where they were after that, so overtime stops there. If they worked longer, correct this day.'**
  String get overtimeEndUnknownHelp;

  /// No description provided for @awayTime.
  ///
  /// In en, this message translates to:
  /// **'Away {time} (not counted)'**
  String awayTime(String time);

  /// No description provided for @correctedBy.
  ///
  /// In en, this message translates to:
  /// **'Corrected by {name}'**
  String correctedBy(String name);

  /// No description provided for @correctDay.
  ///
  /// In en, this message translates to:
  /// **'Correct this day'**
  String get correctDay;

  /// No description provided for @removeCorrection.
  ///
  /// In en, this message translates to:
  /// **'Remove correction'**
  String get removeCorrection;

  /// No description provided for @openUser.
  ///
  /// In en, this message translates to:
  /// **'Open user'**
  String get openUser;

  /// No description provided for @correctionNoteNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write why the day is corrected'**
  String get correctionNoteNeeded;

  /// No description provided for @correctDayOf.
  ///
  /// In en, this message translates to:
  /// **'Correct {name}\'s day'**
  String correctDayOf(String name);

  /// No description provided for @correctDayHelp.
  ///
  /// In en, this message translates to:
  /// **'Replaces what the phone recorded. Without a check-out, the phone\'s later events still count.'**
  String get correctDayHelp;

  /// No description provided for @checkOutFromPhone.
  ///
  /// In en, this message translates to:
  /// **'From the phone'**
  String get checkOutFromPhone;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @correctionNote.
  ///
  /// In en, this message translates to:
  /// **'Reason for the correction'**
  String get correctionNote;

  /// No description provided for @identityReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to check in or out'**
  String get identityReason;

  /// No description provided for @identityLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many tries – unlock the phone with your PIN and try again.'**
  String get identityLocked;

  /// No description provided for @absencesTab.
  ///
  /// In en, this message translates to:
  /// **'Absences'**
  String get absencesTab;

  /// No description provided for @absenceAcceptedFilter.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get absenceAcceptedFilter;

  /// No description provided for @absenceRejectedFilter.
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get absenceRejectedFilter;

  /// No description provided for @noAbsences.
  ///
  /// In en, this message translates to:
  /// **'No absences here.'**
  String get noAbsences;

  /// No description provided for @transfersWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not visited yet ({count})'**
  String transfersWaiting(int count);

  /// No description provided for @transfersArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived ({count})'**
  String transfersArchived(int count);

  /// No description provided for @transfersAllVisited.
  ///
  /// In en, this message translates to:
  /// **'Every moved client has been visited – see Archived.'**
  String get transfersAllVisited;

  /// No description provided for @transfersNoneArchived.
  ///
  /// In en, this message translates to:
  /// **'Nothing archived yet. Clients go here once the new salesperson visits or calls them, or when they\'re moved again.'**
  String get transfersNoneArchived;

  /// No description provided for @deletedUser.
  ///
  /// In en, this message translates to:
  /// **'Deleted user'**
  String get deletedUser;

  /// No description provided for @emailOrUsername.
  ///
  /// In en, this message translates to:
  /// **'Email or username'**
  String get emailOrUsername;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @signInWith.
  ///
  /// In en, this message translates to:
  /// **'Signs in with'**
  String get signInWith;

  /// No description provided for @usernameHelp.
  ///
  /// In en, this message translates to:
  /// **'Letters, numbers, . _ - (3–30). They sign in with this; no email is needed.'**
  String get usernameHelp;

  /// No description provided for @invalidUsername.
  ///
  /// In en, this message translates to:
  /// **'3–30 letters (a–z), numbers, . _ or -'**
  String get invalidUsername;

  /// No description provided for @usernameInUse.
  ///
  /// In en, this message translates to:
  /// **'This username is taken. Choose another one.'**
  String get usernameInUse;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get setPassword;

  /// No description provided for @setPasswordFor.
  ///
  /// In en, this message translates to:
  /// **'New password for {name}'**
  String setPasswordFor(String name);

  /// No description provided for @passwordSetFor.
  ///
  /// In en, this message translates to:
  /// **'Password changed for {name}. Tell them the new one.'**
  String passwordSetFor(String name);

  /// No description provided for @usernameResetByManager.
  ///
  /// In en, this message translates to:
  /// **'Accounts with a username can\'t get a reset email. Ask your manager to set a new password.'**
  String get usernameResetByManager;

  /// No description provided for @usernameAccountInfo.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password? Ask your manager to set a new one.'**
  String get usernameAccountInfo;

  /// No description provided for @reservedEmail.
  ///
  /// In en, this message translates to:
  /// **'This address can\'t be used. Enter your own email.'**
  String get reservedEmail;

  /// No description provided for @selectRole.
  ///
  /// In en, this message translates to:
  /// **'Select a role'**
  String get selectRole;

  /// No description provided for @usernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get usernameAvailable;

  /// No description provided for @usernameTaken.
  ///
  /// In en, this message translates to:
  /// **'Already used by another account'**
  String get usernameTaken;

  /// No description provided for @isManager.
  ///
  /// In en, this message translates to:
  /// **'Is a manager'**
  String get isManager;

  /// No description provided for @isManagerHelp.
  ///
  /// In en, this message translates to:
  /// **'Can be chosen as someone\'s direct manager, e.g. the accounting manager.'**
  String get isManagerHelp;

  /// No description provided for @isManagerByRole.
  ///
  /// In en, this message translates to:
  /// **'Already a manager by the role ({role}): approves their team\'s leave and overtime.'**
  String isManagerByRole(String role);

  /// No description provided for @directManager.
  ///
  /// In en, this message translates to:
  /// **'Direct manager'**
  String get directManager;

  /// No description provided for @directManagerAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic ({names})'**
  String directManagerAuto(String names);

  /// No description provided for @directManagerHelp.
  ///
  /// In en, this message translates to:
  /// **'Approves leaving early and is told when they\'re on leave or absent.'**
  String get directManagerHelp;

  /// No description provided for @askLeaveEarly.
  ///
  /// In en, this message translates to:
  /// **'Ask to leave early'**
  String get askLeaveEarly;

  /// No description provided for @askLeaveEarlyHelp.
  ///
  /// In en, this message translates to:
  /// **'Your work day ends at {time}. {names} must approve before you can check out.'**
  String askLeaveEarlyHelp(String time, String names);

  /// No description provided for @earlyRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {names}'**
  String earlyRequestSent(String names);

  /// No description provided for @earlyWaiting.
  ///
  /// In en, this message translates to:
  /// **'Asked to leave early – waiting for {names}'**
  String earlyWaiting(String names);

  /// No description provided for @earlyApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved – you can check out'**
  String earlyApproved(String name);

  /// No description provided for @earlyRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} didn\'t approve leaving early'**
  String earlyRejected(String name);

  /// No description provided for @earlyAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get earlyAskAgain;

  /// No description provided for @earlyRequestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Asking to leave early ({count})'**
  String earlyRequestsWaiting(int count);

  /// No description provided for @notifEarlyCheckoutRequested.
  ///
  /// In en, this message translates to:
  /// **'{name} asks to leave early today'**
  String notifEarlyCheckoutRequested(String name);

  /// No description provided for @notifEarlyCheckoutApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved your early check-out – you can check out now'**
  String notifEarlyCheckoutApproved(String name);

  /// No description provided for @notifEarlyCheckoutRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} didn\'t approve your early check-out'**
  String notifEarlyCheckoutRejected(String name);

  /// No description provided for @balanceColType.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get balanceColType;

  /// No description provided for @balanceColEntitled.
  ///
  /// In en, this message translates to:
  /// **'Entitled'**
  String get balanceColEntitled;

  /// No description provided for @balanceColUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get balanceColUsed;

  /// No description provided for @balanceColWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get balanceColWaiting;

  /// No description provided for @balanceColLeft.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get balanceColLeft;

  /// No description provided for @pageAccess.
  ///
  /// In en, this message translates to:
  /// **'Page access'**
  String get pageAccess;

  /// No description provided for @pageAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Which roles may open each page'**
  String get pageAccessSubtitle;

  /// No description provided for @pageAccessHelp.
  ///
  /// In en, this message translates to:
  /// **'Highlighted pages are open to the role; tap a page to allow or remove it (saved right away). Greyed pages with a lock can\'t be given to that role, because the data they show is protected for it (e.g. drivers can\'t see clients).'**
  String get pageAccessHelp;

  /// No description provided for @pageAccessLocked.
  ///
  /// In en, this message translates to:
  /// **'Always on for sales managers and GMs, so nobody is locked out of the settings.'**
  String get pageAccessLocked;

  /// No description provided for @pageAccessMarkedManagers.
  ///
  /// In en, this message translates to:
  /// **'People marked \"Is a manager\" always see their team\'s attendance.'**
  String get pageAccessMarkedManagers;

  /// No description provided for @settingsSectionAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get settingsSectionAccess;

  /// No description provided for @pageNotForRole.
  ///
  /// In en, this message translates to:
  /// **'Not available for this role: the data this page shows is protected for it.'**
  String get pageNotForRole;

  /// No description provided for @showSalespeople.
  ///
  /// In en, this message translates to:
  /// **'Show salespeople'**
  String get showSalespeople;

  /// No description provided for @hideSalespeople.
  ///
  /// In en, this message translates to:
  /// **'Hide salespeople'**
  String get hideSalespeople;

  /// No description provided for @searchAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Area, e.g. Riyadh, Al Salam'**
  String get searchAreaHint;

  /// No description provided for @searchAreaHelp.
  ///
  /// In en, this message translates to:
  /// **'Press Enter to go there'**
  String get searchAreaHelp;

  /// No description provided for @searchAreaGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get searchAreaGo;

  /// No description provided for @areaNotFound.
  ///
  /// In en, this message translates to:
  /// **'No place found for \"{query}\"'**
  String areaNotFound(String query);

  /// No description provided for @areaSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search the place. Check the internet and try again.'**
  String get areaSearchFailed;

  /// No description provided for @searchArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get searchArea;

  /// No description provided for @searchAsArea.
  ///
  /// In en, this message translates to:
  /// **'Search \"{text}\" as an area'**
  String searchAsArea(String text);

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @vehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehicles;

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get addVehicle;

  /// No description provided for @editVehicle.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get editVehicle;

  /// No description provided for @noVehicles.
  ///
  /// In en, this message translates to:
  /// **'No vehicles yet. Add the company\'s vehicles with their drivers and renewal dates.'**
  String get noVehicles;

  /// No description provided for @vehiclePlate.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get vehiclePlate;

  /// No description provided for @vehiclePlateRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the plate number'**
  String get vehiclePlateRequired;

  /// No description provided for @vehicleMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get vehicleMake;

  /// No description provided for @vehicleModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get vehicleModel;

  /// No description provided for @vehicleYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get vehicleYear;

  /// No description provided for @vehicleColor.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get vehicleColor;

  /// No description provided for @vehicleVin.
  ///
  /// In en, this message translates to:
  /// **'Chassis number (VIN)'**
  String get vehicleVin;

  /// No description provided for @vehicleFirstReading.
  ///
  /// In en, this message translates to:
  /// **'Odometer now (km, optional)'**
  String get vehicleFirstReading;

  /// No description provided for @renewals.
  ///
  /// In en, this message translates to:
  /// **'Renewals'**
  String get renewals;

  /// No description provided for @renewalRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration (Istimara)'**
  String get renewalRegistration;

  /// No description provided for @renewalInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get renewalInsurance;

  /// No description provided for @renewalInspection.
  ///
  /// In en, this message translates to:
  /// **'Periodic inspection (Fahas)'**
  String get renewalInspection;

  /// No description provided for @renewalNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get renewalNotSet;

  /// No description provided for @renewalDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String renewalDaysLeft(int days);

  /// No description provided for @renewalExpiresToday.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get renewalExpiresToday;

  /// No description provided for @renewalExpiredAgo.
  ///
  /// In en, this message translates to:
  /// **'Expired {days} days ago'**
  String renewalExpiredAgo(int days);

  /// No description provided for @renewalUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String renewalUntil(String date);

  /// No description provided for @renewalExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get renewalExpiry;

  /// No description provided for @markRenewed.
  ///
  /// In en, this message translates to:
  /// **'Renewed'**
  String get markRenewed;

  /// No description provided for @renewDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Renew {item}'**
  String renewDialogTitle(String item);

  /// No description provided for @renewDialogHint.
  ///
  /// In en, this message translates to:
  /// **'New expiry date'**
  String get renewDialogHint;

  /// No description provided for @changeDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get changeDate;

  /// No description provided for @setDate.
  ///
  /// In en, this message translates to:
  /// **'Set date'**
  String get setDate;

  /// No description provided for @renewalHistory.
  ///
  /// In en, this message translates to:
  /// **'Renewal history'**
  String get renewalHistory;

  /// No description provided for @renewalHistoryRow.
  ///
  /// In en, this message translates to:
  /// **'{item} renewed until {date}'**
  String renewalHistoryRow(String item, String date);

  /// No description provided for @needsRenewalFilter.
  ///
  /// In en, this message translates to:
  /// **'Renewal or oil due ({count})'**
  String needsRenewalFilter(int count);

  /// No description provided for @showInactiveVehicles.
  ///
  /// In en, this message translates to:
  /// **'Show inactive'**
  String get showInactiveVehicles;

  /// No description provided for @mileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get mileage;

  /// No description provided for @kmValue.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kmValue(String km);

  /// No description provided for @odometerEstimate.
  ///
  /// In en, this message translates to:
  /// **'≈ {km} km now'**
  String odometerEstimate(String km);

  /// No description provided for @lastReading.
  ///
  /// In en, this message translates to:
  /// **'Last reading {km} km on {date}'**
  String lastReading(String km, String date);

  /// No description provided for @gpsKmSince.
  ///
  /// In en, this message translates to:
  /// **'+ {km} km driven since then (drivers\' GPS)'**
  String gpsKmSince(String km);

  /// No description provided for @gpsKmNoReading.
  ///
  /// In en, this message translates to:
  /// **'{km} km driven by its drivers (GPS) since they were assigned'**
  String gpsKmNoReading(String km);

  /// No description provided for @noReadingYet.
  ///
  /// In en, this message translates to:
  /// **'No odometer reading yet – record one so the app can estimate the mileage.'**
  String get noReadingYet;

  /// No description provided for @gpsKmHelp.
  ///
  /// In en, this message translates to:
  /// **'GPS km are straight lines between the drivers\' location fixes, counted from the day after the last reading, so they read a little under the odometer. Record a reading now and then to correct it.'**
  String get gpsKmHelp;

  /// No description provided for @recordReading.
  ///
  /// In en, this message translates to:
  /// **'Record reading'**
  String get recordReading;

  /// No description provided for @odometerKm.
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get odometerKm;

  /// No description provided for @readingNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get readingNote;

  /// No description provided for @readingLower.
  ///
  /// In en, this message translates to:
  /// **'This is lower than the reading before it ({km} km). Save anyway?'**
  String readingLower(String km);

  /// No description provided for @readings.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get readings;

  /// No description provided for @deleteReadingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the reading {km} km?'**
  String deleteReadingConfirm(String km);

  /// No description provided for @noDriverAssigned.
  ///
  /// In en, this message translates to:
  /// **'No driver'**
  String get noDriverAssigned;

  /// No description provided for @changeDrivers.
  ///
  /// In en, this message translates to:
  /// **'Change drivers'**
  String get changeDrivers;

  /// No description provided for @driverOnOtherVehicle.
  ///
  /// In en, this message translates to:
  /// **'Now on {plate} – moves to this vehicle'**
  String driverOnOtherVehicle(String plate);

  /// No description provided for @noDriverUsers.
  ///
  /// In en, this message translates to:
  /// **'No drivers yet – add users with the Driver role.'**
  String get noDriverUsers;

  /// No description provided for @deleteVehicleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the vehicle {plate}? Its readings and renewal history are deleted too.'**
  String deleteVehicleConfirm(String plate);

  /// No description provided for @vehicleRenewalsDue.
  ///
  /// In en, this message translates to:
  /// **'Vehicle renewals and oil changes due ({count})'**
  String vehicleRenewalsDue(int count);

  /// No description provided for @notifVehicleRenewalDue.
  ///
  /// In en, this message translates to:
  /// **'{vehicle}: {item} expires in {days} days ({date})'**
  String notifVehicleRenewalDue(
    String vehicle,
    String item,
    int days,
    String date,
  );

  /// No description provided for @notifVehicleRenewalExpired.
  ///
  /// In en, this message translates to:
  /// **'{vehicle}: {item} has expired ({date})'**
  String notifVehicleRenewalExpired(String vehicle, String item, String date);

  /// No description provided for @settingVehicleRenewal.
  ///
  /// In en, this message translates to:
  /// **'Vehicle renewal reminder'**
  String get settingVehicleRenewal;

  /// No description provided for @settingVehicleRenewalHelp.
  ///
  /// In en, this message translates to:
  /// **'The GM, sales manager and logistics manager are reminded this many days before a vehicle\'s registration, insurance, periodic inspection or operating card expires; it stays on their Home until the new date is entered.'**
  String get settingVehicleRenewalHelp;

  /// No description provided for @settingsSectionHr.
  ///
  /// In en, this message translates to:
  /// **'HR'**
  String get settingsSectionHr;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @departments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get departments;

  /// No description provided for @departmentAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic ({name})'**
  String departmentAutomatic(String name);

  /// No description provided for @noDepartment.
  ///
  /// In en, this message translates to:
  /// **'No department'**
  String get noDepartment;

  /// No description provided for @addDepartment.
  ///
  /// In en, this message translates to:
  /// **'Add department'**
  String get addDepartment;

  /// No description provided for @departmentsHelp.
  ///
  /// In en, this message translates to:
  /// **'Departments people belong to. HR filters employees by them; until one is chosen, people get the department of their role.'**
  String get departmentsHelp;

  /// No description provided for @deleteDepartmentBody.
  ///
  /// In en, this message translates to:
  /// **'{count} people are in this department; it will show as removed. This cannot be undone.'**
  String deleteDepartmentBody(int count);

  /// No description provided for @joiningDate.
  ///
  /// In en, this message translates to:
  /// **'Joining date'**
  String get joiningDate;

  /// No description provided for @joiningDateNotSet.
  ///
  /// In en, this message translates to:
  /// **'Joining date not set'**
  String get joiningDateNotSet;

  /// No description provided for @joinedOn.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String joinedOn(String date);

  /// No description provided for @leaveYearCalendarHint.
  ///
  /// In en, this message translates to:
  /// **'No joining date: leave balances run by calendar year (1 January – 31 December).'**
  String get leaveYearCalendarHint;

  /// No description provided for @leaveYearJoiningHint.
  ///
  /// In en, this message translates to:
  /// **'Leave balances start again every year on the joining date. Annual days overdrawn are taken from the next year; days left carry over only if HR allows it.'**
  String get leaveYearJoiningHint;

  /// No description provided for @leaveBalancePeriod.
  ///
  /// In en, this message translates to:
  /// **'Leave balance {period}'**
  String leaveBalancePeriod(String period);

  /// No description provided for @balanceColCarried.
  ///
  /// In en, this message translates to:
  /// **'Carried'**
  String get balanceColCarried;

  /// No description provided for @leaveCarriedDays.
  ///
  /// In en, this message translates to:
  /// **'{days} from last year'**
  String leaveCarriedDays(String days);

  /// No description provided for @pastLeaveYears.
  ///
  /// In en, this message translates to:
  /// **'Past leave years'**
  String get pastLeaveYears;

  /// No description provided for @annualTaken.
  ///
  /// In en, this message translates to:
  /// **'Annual: {used} of {of} days taken'**
  String annualTaken(String used, String of);

  /// No description provided for @carriedToNextYear.
  ///
  /// In en, this message translates to:
  /// **'{days} to the next year'**
  String carriedToNextYear(String days);

  /// No description provided for @pastYearRow.
  ///
  /// In en, this message translates to:
  /// **'{used} of {of} · {left} left'**
  String pastYearRow(String used, String of, String left);

  /// No description provided for @annualCarryOver.
  ///
  /// In en, this message translates to:
  /// **'Annual leave carries over'**
  String get annualCarryOver;

  /// No description provided for @annualCarryOverOn.
  ///
  /// In en, this message translates to:
  /// **'Days left at the end of a leave year move to the next year. Overdrawn days are always taken from the next year.'**
  String get annualCarryOverOn;

  /// No description provided for @annualCarryOverOff.
  ///
  /// In en, this message translates to:
  /// **'Days left at the end of a leave year are lost (the balance resets). Overdrawn days are always taken from the next year.'**
  String get annualCarryOverOff;

  /// No description provided for @overtimeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Your shift ended at {time}. Working overtime?'**
  String overtimeQuestion(String time);

  /// No description provided for @overtimeQuestionHelp.
  ///
  /// In en, this message translates to:
  /// **'Overtime counts from {time} once you start it, while you\'re at the work site.'**
  String overtimeQuestionHelp(String time);

  /// No description provided for @overtimeDeclinedText.
  ///
  /// In en, this message translates to:
  /// **'No overtime today – changed your mind?'**
  String get overtimeDeclinedText;

  /// No description provided for @startOvertime.
  ///
  /// In en, this message translates to:
  /// **'Start overtime'**
  String get startOvertime;

  /// No description provided for @notToday.
  ///
  /// In en, this message translates to:
  /// **'Not today'**
  String get notToday;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @overtimeNotAtSite.
  ///
  /// In en, this message translates to:
  /// **'You\'re not at the work site – overtime can only be started there.'**
  String get overtimeNotAtSite;

  /// No description provided for @overtimeStartedToast.
  ///
  /// In en, this message translates to:
  /// **'Overtime started – it counts from {time}'**
  String overtimeStartedToast(String time);

  /// No description provided for @overtimeSince.
  ///
  /// In en, this message translates to:
  /// **'Overtime since {time} · {duration}'**
  String overtimeSince(String time, String duration);

  /// No description provided for @driveOvertimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Overtime started'**
  String get driveOvertimeTitle;

  /// No description provided for @driveOvertimeRunning.
  ///
  /// In en, this message translates to:
  /// **'Overtime since {time} – it ends when you arrive home or at the work site.'**
  String driveOvertimeRunning(String time);

  /// No description provided for @overtimeWaiting.
  ///
  /// In en, this message translates to:
  /// **'Overtime {duration} · waiting for approval'**
  String overtimeWaiting(String duration);

  /// No description provided for @overtimeApprovedText.
  ///
  /// In en, this message translates to:
  /// **'Overtime approved: {duration}'**
  String overtimeApprovedText(String duration);

  /// No description provided for @overtimeApprovedBy.
  ///
  /// In en, this message translates to:
  /// **'Approved {duration} by {name}'**
  String overtimeApprovedBy(String duration, String name);

  /// No description provided for @approveOvertime.
  ///
  /// In en, this message translates to:
  /// **'Approve overtime'**
  String get approveOvertime;

  /// No description provided for @overtimeRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded: {duration} ({from} – {to})'**
  String overtimeRecorded(String duration, String from, String to);

  /// No description provided for @overtimeToApprove.
  ///
  /// In en, this message translates to:
  /// **'Overtime to approve ({count})'**
  String overtimeToApprove(int count);

  /// No description provided for @overtimeApprovedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Approved overtime'**
  String get overtimeApprovedMinutes;

  /// No description provided for @rejectOvertime.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectOvertime;

  /// No description provided for @overtimeRejectedText.
  ///
  /// In en, this message translates to:
  /// **'Overtime not approved'**
  String get overtimeRejectedText;

  /// No description provided for @overtimeRejectedBy.
  ///
  /// In en, this message translates to:
  /// **'Not approved by {name}'**
  String overtimeRejectedBy(String name);

  /// No description provided for @overtimeRejectHelp.
  ///
  /// In en, this message translates to:
  /// **'Rejecting counts none of this overtime. To count part of it, change the time and approve instead.'**
  String get overtimeRejectHelp;

  /// No description provided for @settingDriveHomeGrace.
  ///
  /// In en, this message translates to:
  /// **'Drive home after work (drivers)'**
  String get settingDriveHomeGrace;

  /// No description provided for @settingDriveHomeGraceHelp.
  ///
  /// In en, this message translates to:
  /// **'A driver still driving when the work day ends who gets home within this time is driving home: no overtime. At a work site or home at the end: no overtime. Arriving at a work site after the end, or home later than this, counts as overtime from the end.'**
  String get settingDriveHomeGraceHelp;

  /// No description provided for @setHomeLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your home location'**
  String get setHomeLocationTitle;

  /// No description provided for @setHomeLocationText.
  ///
  /// In en, this message translates to:
  /// **'Needed for your overtime: the drive home after work isn\'t overtime. At home, tap \"Use my location\", or pick it on the map. Once saved, only your manager can change it.'**
  String get setHomeLocationText;

  /// No description provided for @homeLocationSaved.
  ///
  /// In en, this message translates to:
  /// **'Home location saved'**
  String get homeLocationSaved;

  /// No description provided for @checkOutArrivedHome.
  ///
  /// In en, this message translates to:
  /// **'arrived home (driving overtime)'**
  String get checkOutArrivedHome;

  /// No description provided for @checkOutArrivedSite.
  ///
  /// In en, this message translates to:
  /// **'arrived at the work site (driving overtime)'**
  String get checkOutArrivedSite;

  /// No description provided for @checkOutOvertimeCap.
  ///
  /// In en, this message translates to:
  /// **'overtime limit reached'**
  String get checkOutOvertimeCap;

  /// No description provided for @homeLocation.
  ///
  /// In en, this message translates to:
  /// **'Home location'**
  String get homeLocation;

  /// No description provided for @homeLocationHelp.
  ///
  /// In en, this message translates to:
  /// **'A driver\'s overtime ends when they arrive here or at a work site; getting home soon after the end of the work day is the drive home, not overtime.'**
  String get homeLocationHelp;

  /// No description provided for @homeLocationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get homeLocationNotSet;

  /// No description provided for @notifOvertimeAsk.
  ///
  /// In en, this message translates to:
  /// **'Your shift ended at {time} and you\'re still at {site}. Working overtime? Tap to start it.'**
  String notifOvertimeAsk(String time, String site);

  /// No description provided for @notifOvertimeAskReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder: your shift ended at {time}. Working overtime? Tap to start it.'**
  String notifOvertimeAskReminder(String time);

  /// No description provided for @notifOvertimeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{name} started overtime{site} (from {time}) – approve it on the Attendance page'**
  String notifOvertimeConfirmed(String name, String site, String time);

  /// No description provided for @notifDriveOvertime.
  ///
  /// In en, this message translates to:
  /// **'{name} is still driving after the end of the shift ({time}) – overtime started'**
  String notifDriveOvertime(String name, String time);

  /// No description provided for @notifDriveOvertimeSelf.
  ///
  /// In en, this message translates to:
  /// **'Your shift ended at {time} while you\'re on the road – overtime started. It ends when you arrive home or at the work site.'**
  String notifDriveOvertimeSelf(String time);

  /// No description provided for @renewalOperatingCard.
  ///
  /// In en, this message translates to:
  /// **'Operating card (work permit)'**
  String get renewalOperatingCard;

  /// No description provided for @oilChange.
  ///
  /// In en, this message translates to:
  /// **'Oil change'**
  String get oilChange;

  /// No description provided for @oilIntervalKm.
  ///
  /// In en, this message translates to:
  /// **'Oil change every (km, optional)'**
  String get oilIntervalKm;

  /// No description provided for @oilEvery.
  ///
  /// In en, this message translates to:
  /// **'Every {km} km'**
  String oilEvery(String km);

  /// No description provided for @oilNextAt.
  ///
  /// In en, this message translates to:
  /// **'Next at {km} km'**
  String oilNextAt(String km);

  /// No description provided for @oilLastChange.
  ///
  /// In en, this message translates to:
  /// **'Last changed at {km} km on {date}'**
  String oilLastChange(String km, String date);

  /// No description provided for @oilKmLeft.
  ///
  /// In en, this message translates to:
  /// **'{km} km left'**
  String oilKmLeft(String km);

  /// No description provided for @oilOverdue.
  ///
  /// In en, this message translates to:
  /// **'Due – {km} km over'**
  String oilOverdue(String km);

  /// No description provided for @oilNoChangeYet.
  ///
  /// In en, this message translates to:
  /// **'No oil change recorded'**
  String get oilNoChangeYet;

  /// No description provided for @oilNotTracked.
  ///
  /// In en, this message translates to:
  /// **'Set how often the oil is changed (in km) and the GM, sales manager and logistics manager are reminded before it\'s due.'**
  String get oilNotTracked;

  /// No description provided for @setOilInterval.
  ///
  /// In en, this message translates to:
  /// **'Set interval'**
  String get setOilInterval;

  /// No description provided for @recordOilChange.
  ///
  /// In en, this message translates to:
  /// **'Oil changed'**
  String get recordOilChange;

  /// No description provided for @recordOilChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Record oil change'**
  String get recordOilChangeTitle;

  /// No description provided for @deleteOilChangeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove the oil change at {km} km? Its odometer reading stays.'**
  String deleteOilChangeConfirm(String km);

  /// No description provided for @notifVehicleOilDueSoon.
  ///
  /// In en, this message translates to:
  /// **'{vehicle}: oil change due in {km} km (at {at} km)'**
  String notifVehicleOilDueSoon(String vehicle, int km, String at);

  /// No description provided for @notifVehicleOilDue.
  ///
  /// In en, this message translates to:
  /// **'{vehicle}: oil change is due (was due at {at} km)'**
  String notifVehicleOilDue(String vehicle, String at);

  /// No description provided for @settingOilDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Oil change reminder'**
  String get settingOilDueSoon;

  /// No description provided for @settingOilDueSoonHelp.
  ///
  /// In en, this message translates to:
  /// **'The GM, sales manager and logistics manager are reminded this many km before a vehicle\'s oil change is due (estimated from the last reading and its drivers\' GPS km), and again when it\'s due; it stays on their Home until the change is recorded.'**
  String get settingOilDueSoonHelp;

  /// No description provided for @lastOilChangeKm.
  ///
  /// In en, this message translates to:
  /// **'Last oil change at (km, optional)'**
  String get lastOilChangeKm;

  /// No description provided for @lastOilChangeDay.
  ///
  /// In en, this message translates to:
  /// **'Day of the last oil change'**
  String get lastOilChangeDay;

  /// No description provided for @oilOdometerHelp.
  ///
  /// In en, this message translates to:
  /// **'The app estimates ≈ {km} km now. Enter what the odometer shows: if it\'s different, your number becomes the car\'s km.'**
  String oilOdometerHelp(String km);

  /// No description provided for @oilOdometerHelpNoEstimate.
  ///
  /// In en, this message translates to:
  /// **'Enter what the odometer shows; it also becomes the car\'s km.'**
  String get oilOdometerHelpNoEstimate;

  /// No description provided for @oilMileageCorrected.
  ///
  /// In en, this message translates to:
  /// **'Mileage corrected to {km} km (the estimate was {estimate} km)'**
  String oilMileageCorrected(String km, String estimate);

  /// No description provided for @arrivedByGps.
  ///
  /// In en, this message translates to:
  /// **'Counted from the arrival at the site (GPS) · Check in pressed at {time}'**
  String arrivedByGps(String time);

  /// No description provided for @atSiteNotCheckedInTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re at the work site'**
  String get atSiteNotCheckedInTitle;

  /// No description provided for @atSiteNotCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re at {site} but not checked in. Check in now.'**
  String atSiteNotCheckedIn(String site);

  /// No description provided for @notifAtSite.
  ///
  /// In en, this message translates to:
  /// **'You\'re at {site} since {time} but not checked in – check in'**
  String notifAtSite(String site, String time);

  /// No description provided for @earlyCheckoutsTab.
  ///
  /// In en, this message translates to:
  /// **'Leaving early'**
  String get earlyCheckoutsTab;

  /// No description provided for @noEarlyCheckouts.
  ///
  /// In en, this message translates to:
  /// **'No requests to leave early'**
  String get noEarlyCheckouts;

  /// No description provided for @approvedByName.
  ///
  /// In en, this message translates to:
  /// **'Approved by {name}'**
  String approvedByName(String name);

  /// No description provided for @rejectedByName.
  ///
  /// In en, this message translates to:
  /// **'Rejected by {name}'**
  String rejectedByName(String name);

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get yourTurn;

  /// No description provided for @calIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get calIn;

  /// No description provided for @calOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get calOut;

  /// No description provided for @calWorked.
  ///
  /// In en, this message translates to:
  /// **'Worked'**
  String get calWorked;

  /// No description provided for @calAway.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get calAway;

  /// No description provided for @calLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get calLate;

  /// No description provided for @calOvertime.
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get calOvertime;

  /// No description provided for @calAfterHours.
  ///
  /// In en, this message translates to:
  /// **'After hours'**
  String get calAfterHours;

  /// No description provided for @calMore.
  ///
  /// In en, this message translates to:
  /// **'+{n} more'**
  String calMore(int n);

  /// No description provided for @calOvertimeWaiting.
  ///
  /// In en, this message translates to:
  /// **'waiting'**
  String get calOvertimeWaiting;

  /// No description provided for @calOvertimeApproved.
  ///
  /// In en, this message translates to:
  /// **'approved {time}'**
  String calOvertimeApproved(String time);

  /// No description provided for @personMonthEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attendance for this person in this month.'**
  String get personMonthEmpty;

  /// No description provided for @leaveDocumentLater.
  ///
  /// In en, this message translates to:
  /// **'{document} – attach it now or later'**
  String leaveDocumentLater(String document);

  /// No description provided for @leaveTicketMissingMine.
  ///
  /// In en, this message translates to:
  /// **'Attach your {document} when you have it.'**
  String leaveTicketMissingMine(String document);

  /// No description provided for @leaveTicketMissing.
  ///
  /// In en, this message translates to:
  /// **'{document} not attached yet.'**
  String leaveTicketMissing(String document);

  /// No description provided for @documentCanComeLater.
  ///
  /// In en, this message translates to:
  /// **'Can be attached later (not needed to send or approve)'**
  String get documentCanComeLater;

  /// No description provided for @departureTimeOn.
  ///
  /// In en, this message translates to:
  /// **'Departure time on {day}'**
  String departureTimeOn(String day);

  /// No description provided for @setTime.
  ///
  /// In en, this message translates to:
  /// **'Set time'**
  String get setTime;

  /// No description provided for @departureHelp.
  ///
  /// In en, this message translates to:
  /// **'Leaving after work ({end}) on {day}? That day isn\'t counted.'**
  String departureHelp(String end, String day);

  /// No description provided for @departureAfterWork.
  ///
  /// In en, this message translates to:
  /// **'After working hours – the leave counts from {start}'**
  String departureAfterWork(String start);

  /// No description provided for @departureDuringWork.
  ///
  /// In en, this message translates to:
  /// **'During working hours – {day} counts as a leave day'**
  String departureDuringWork(String day);

  /// No description provided for @travelAfterWorkOn.
  ///
  /// In en, this message translates to:
  /// **'Departs {day} at {time}'**
  String travelAfterWorkOn(String day, String time);

  /// No description provided for @companyDocs.
  ///
  /// In en, this message translates to:
  /// **'Company documents'**
  String get companyDocs;

  /// No description provided for @moreSectionCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get moreSectionCompany;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @docSectionOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official documents'**
  String get docSectionOfficial;

  /// No description provided for @docSectionOfficialHint.
  ///
  /// In en, this message translates to:
  /// **'CR, VAT, National Address … of each company'**
  String get docSectionOfficialHint;

  /// No description provided for @docSectionExpiring.
  ///
  /// In en, this message translates to:
  /// **'Services that expire'**
  String get docSectionExpiring;

  /// No description provided for @docSectionExpiringHint.
  ///
  /// In en, this message translates to:
  /// **'Health insurance, Moqeem … with renewal reminders (management only)'**
  String get docSectionExpiringHint;

  /// No description provided for @docSectionProduct.
  ///
  /// In en, this message translates to:
  /// **'Product documents'**
  String get docSectionProduct;

  /// No description provided for @docSectionProductHint.
  ///
  /// In en, this message translates to:
  /// **'Company profile, datasheets, certificates'**
  String get docSectionProductHint;

  /// No description provided for @docFileCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No files} =1{1 file} other{{count} files}}'**
  String docFileCount(int count);

  /// No description provided for @docEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get docEmpty;

  /// No description provided for @docEmptyEditable.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Tap + to add files or a folder.'**
  String get docEmptyEditable;

  /// No description provided for @docNoResults.
  ///
  /// In en, this message translates to:
  /// **'No document matches.'**
  String get docNoResults;

  /// No description provided for @docNotFound.
  ///
  /// In en, this message translates to:
  /// **'This document doesn\'t exist or you can\'t open it.'**
  String get docNotFound;

  /// No description provided for @docSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search documents'**
  String get docSearchHint;

  /// No description provided for @docUploadFiles.
  ///
  /// In en, this message translates to:
  /// **'Upload files'**
  String get docUploadFiles;

  /// No description provided for @docNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get docNewFolder;

  /// No description provided for @docEditFolder.
  ///
  /// In en, this message translates to:
  /// **'Edit folder'**
  String get docEditFolder;

  /// No description provided for @docFolderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get docFolderName;

  /// No description provided for @docAddFile.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get docAddFile;

  /// No description provided for @docEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get docEditDetails;

  /// No description provided for @docName.
  ///
  /// In en, this message translates to:
  /// **'Document name'**
  String get docName;

  /// No description provided for @docNoCompany.
  ///
  /// In en, this message translates to:
  /// **'No company'**
  String get docNoCompany;

  /// No description provided for @docEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get docEmployee;

  /// No description provided for @docForCompany.
  ///
  /// In en, this message translates to:
  /// **'The company (no employee)'**
  String get docForCompany;

  /// No description provided for @docNumber.
  ///
  /// In en, this message translates to:
  /// **'Document number'**
  String get docNumber;

  /// No description provided for @docIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get docIssueDate;

  /// No description provided for @docExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get docExpiryDate;

  /// No description provided for @docExpiryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the expiry date'**
  String get docExpiryRequired;

  /// No description provided for @docUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get docUpload;

  /// No description provided for @docManagementOnly.
  ///
  /// In en, this message translates to:
  /// **'Management only'**
  String get docManagementOnly;

  /// No description provided for @docManagementOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Hidden from the sales team'**
  String get docManagementOnlyHint;

  /// No description provided for @docSalesCanSee.
  ///
  /// In en, this message translates to:
  /// **'The sales team can see and share it'**
  String get docSalesCanSee;

  /// No description provided for @docNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'No expiry date'**
  String get docNoExpiry;

  /// No description provided for @docValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String docValidUntil(String date);

  /// No description provided for @docExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Expires tomorrow} other{Expires in {days} days}}'**
  String docExpiresIn(int days);

  /// No description provided for @docExpiresToday.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get docExpiresToday;

  /// No description provided for @docExpiredAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Expired yesterday} other{Expired {days} days ago}}'**
  String docExpiredAgo(int days);

  /// No description provided for @docShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get docShare;

  /// No description provided for @docSelectToShare.
  ///
  /// In en, this message translates to:
  /// **'Select files to share'**
  String get docSelectToShare;

  /// No description provided for @docOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get docOpen;

  /// No description provided for @docRenewTitle.
  ///
  /// In en, this message translates to:
  /// **'Renew {name}'**
  String docRenewTitle(String name);

  /// No description provided for @docNewExpiry.
  ///
  /// In en, this message translates to:
  /// **'New expiry date'**
  String get docNewExpiry;

  /// No description provided for @docNewFileOptional.
  ///
  /// In en, this message translates to:
  /// **'New document file (optional)'**
  String get docNewFileOptional;

  /// No description provided for @docOldFileKept.
  ///
  /// In en, this message translates to:
  /// **'The current file is kept in the history'**
  String get docOldFileKept;

  /// No description provided for @docReplaceFile.
  ///
  /// In en, this message translates to:
  /// **'Replace file'**
  String get docReplaceFile;

  /// No description provided for @docFileReplaced.
  ///
  /// In en, this message translates to:
  /// **'File replaced – the old one is in the history'**
  String get docFileReplaced;

  /// No description provided for @docMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get docMove;

  /// No description provided for @docMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move {name} to'**
  String docMoveTo(String name);

  /// No description provided for @docDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String docDeleteTitle(String name);

  /// No description provided for @docDeleteFileText.
  ///
  /// In en, this message translates to:
  /// **'The file and its earlier versions are deleted for everyone.'**
  String get docDeleteFileText;

  /// No description provided for @docDeleteFolderText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The folder is deleted for everyone.} =1{The folder and the 1 file in it are deleted for everyone.} other{The folder and the {count} files in it are deleted for everyone.}}'**
  String docDeleteFolderText(int count);

  /// No description provided for @docLocation.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get docLocation;

  /// No description provided for @docLastChange.
  ///
  /// In en, this message translates to:
  /// **'Last change'**
  String get docLastChange;

  /// No description provided for @docHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get docHistory;

  /// No description provided for @docRenewedTo.
  ///
  /// In en, this message translates to:
  /// **'Renewed – valid until {date}'**
  String docRenewedTo(String date);

  /// No description provided for @docWasUntil.
  ///
  /// In en, this message translates to:
  /// **'was until {date}'**
  String docWasUntil(String date);

  /// No description provided for @docReplacedOn.
  ///
  /// In en, this message translates to:
  /// **'Replaced {date}'**
  String docReplacedOn(String date);

  /// No description provided for @docRenewalsDue.
  ///
  /// In en, this message translates to:
  /// **'Documents to renew ({count})'**
  String docRenewalsDue(int count);

  /// No description provided for @notifCompanyDocDue.
  ///
  /// In en, this message translates to:
  /// **'{name} expires in {days} days ({date})'**
  String notifCompanyDocDue(String name, int days, String date);

  /// No description provided for @notifCompanyDocExpired.
  ///
  /// In en, this message translates to:
  /// **'{name} has expired ({date})'**
  String notifCompanyDocExpired(String name, String date);

  /// No description provided for @settingDocRenewal.
  ///
  /// In en, this message translates to:
  /// **'Document renewal reminder'**
  String get settingDocRenewal;

  /// No description provided for @settingDocRenewalHelp.
  ///
  /// In en, this message translates to:
  /// **'HR, the GM and the sales manager are reminded this many days before a service or subscription expires, again 15 days before and every day after it has expired; it stays on their Home until it\'s renewed.'**
  String get settingDocRenewalHelp;

  /// No description provided for @docShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t prepare the file to share. Check the connection and try again.'**
  String get docShareFailed;

  /// No description provided for @productionLogisticsCount.
  ///
  /// In en, this message translates to:
  /// **'Production & logistics ({n})'**
  String productionLogisticsCount(int n);

  /// No description provided for @productionLogisticsNote.
  ///
  /// In en, this message translates to:
  /// **'Position recorded for attendance, 08:00–18:00 on work days, every 30 seconds.'**
  String get productionLogisticsNote;

  /// No description provided for @noProductionLogisticsStaff.
  ///
  /// In en, this message translates to:
  /// **'No production or logistics staff with a work site yet. They appear here once they record attendance at a work site.'**
  String get noProductionLogisticsStaff;

  /// No description provided for @noPositionRecordedToday.
  ///
  /// In en, this message translates to:
  /// **'No position recorded today'**
  String get noPositionRecordedToday;

  /// No description provided for @lastPositionRecorded.
  ///
  /// In en, this message translates to:
  /// **'Last position {ago}'**
  String lastPositionRecorded(String ago);

  /// No description provided for @productionLogistics.
  ///
  /// In en, this message translates to:
  /// **'Production & logistics'**
  String get productionLogistics;

  /// No description provided for @catalogsPage.
  ///
  /// In en, this message translates to:
  /// **'Catalogs & stands'**
  String get catalogsPage;

  /// No description provided for @catalogsGivenInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Given in a period'**
  String get catalogsGivenInPeriod;

  /// No description provided for @catalogsClientsHelp.
  ///
  /// In en, this message translates to:
  /// **'One row per client who got a catalogue, stand or samples. Item columns: how many in all and the last date (red = a new one is due). Tap a column title to sort, a row to open the client.'**
  String get catalogsClientsHelp;

  /// No description provided for @catalogsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get catalogsUpToDate;

  /// No description provided for @catalogsClientsShown.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 client} other{{n} clients}}'**
  String catalogsClientsShown(int n);

  /// No description provided for @catalogsNoClients.
  ///
  /// In en, this message translates to:
  /// **'No clients to show.'**
  String get catalogsNoClients;

  /// No description provided for @catalogsNeverVisited.
  ///
  /// In en, this message translates to:
  /// **'Never visited'**
  String get catalogsNeverVisited;

  /// No description provided for @catalogsPeriodHelp.
  ///
  /// In en, this message translates to:
  /// **'Every catalog, stand and sample handed over in the period, at visits and recorded on client pages, counted for the person who gave it. Tap a salesperson to see only theirs.'**
  String get catalogsPeriodHelp;

  /// No description provided for @catalogsBySalesperson.
  ///
  /// In en, this message translates to:
  /// **'By salesperson'**
  String get catalogsBySalesperson;

  /// No description provided for @catalogsHandovers.
  ///
  /// In en, this message translates to:
  /// **'Hand-overs ({n})'**
  String catalogsHandovers(int n);

  /// No description provided for @catalogsShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({n})'**
  String catalogsShowAll(int n);

  /// No description provided for @catalogsType.
  ///
  /// In en, this message translates to:
  /// **'Catalogue type'**
  String get catalogsType;

  /// No description provided for @catalogsAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get catalogsAllTypes;

  /// No description provided for @catalogsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get catalogsStatus;

  /// No description provided for @catalogsAnyStatusShort.
  ///
  /// In en, this message translates to:
  /// **'Any status'**
  String get catalogsAnyStatusShort;

  /// No description provided for @catalogsAllCities.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get catalogsAllCities;

  /// No description provided for @catalogsItemColumnHelp.
  ///
  /// In en, this message translates to:
  /// **'How many in all, and the last date given. Red = a new one is due.'**
  String get catalogsItemColumnHelp;

  /// No description provided for @catalogsCalls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get catalogsCalls;

  /// No description provided for @catalogsDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get catalogsDate;

  /// No description provided for @catalogsHow.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get catalogsHow;

  /// No description provided for @allCompanies.
  ///
  /// In en, this message translates to:
  /// **'All companies'**
  String get allCompanies;

  /// No description provided for @otherEmployeesCount.
  ///
  /// In en, this message translates to:
  /// **'Other employees ({n})'**
  String otherEmployeesCount(int n);

  /// No description provided for @noOtherEmployees.
  ///
  /// In en, this message translates to:
  /// **'No other employees with a work site yet. They appear here once they record attendance at a work site.'**
  String get noOtherEmployees;

  /// No description provided for @mapPeople.
  ///
  /// In en, this message translates to:
  /// **'People on the map'**
  String get mapPeople;

  /// No description provided for @mapPeopleSales.
  ///
  /// In en, this message translates to:
  /// **'Salespeople'**
  String get mapPeopleSales;

  /// No description provided for @mapPeopleDrivers.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get mapPeopleDrivers;

  /// No description provided for @mapPeopleStaff.
  ///
  /// In en, this message translates to:
  /// **'Other employees'**
  String get mapPeopleStaff;

  /// No description provided for @phoneStatus.
  ///
  /// In en, this message translates to:
  /// **'Phone status'**
  String get phoneStatus;

  /// No description provided for @phoneStatusShowMap.
  ///
  /// In en, this message translates to:
  /// **'Show on the map'**
  String get phoneStatusShowMap;

  /// No description provided for @phoneStatusProblemsOnly.
  ///
  /// In en, this message translates to:
  /// **'Problems only'**
  String get phoneStatusProblemsOnly;

  /// No description provided for @phoneStatusNoReport.
  ///
  /// In en, this message translates to:
  /// **'Phone settings not reported – needs the latest app version'**
  String get phoneStatusNoReport;

  /// No description provided for @phoneStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String phoneStatusUpdated(String time);

  /// No description provided for @phoneStatusStale.
  ///
  /// In en, this message translates to:
  /// **'Last report {time}'**
  String phoneStatusStale(String time);

  /// No description provided for @phoneStatusAllGood.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get phoneStatusAllGood;

  /// No description provided for @phoneStatusProblems.
  ///
  /// In en, this message translates to:
  /// **'{n} to fix'**
  String phoneStatusProblems(int n);

  /// No description provided for @phoneStatusSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name'**
  String get phoneStatusSearch;

  /// No description provided for @phoneStatusNoPeople.
  ///
  /// In en, this message translates to:
  /// **'Nobody to show'**
  String get phoneStatusNoPeople;

  /// No description provided for @phoneStatusNote.
  ///
  /// In en, this message translates to:
  /// **'Phones report when the app is opened, every 5 minutes while it is open, and every 2 minutes while sharing the location. “Stopped reporting” = a phone that should share its location now has sent nothing for 15 minutes. On Wi-Fi a phone can\'t tell whether mobile data is also switched on.'**
  String get phoneStatusNote;

  /// No description provided for @phoneStatusApp.
  ///
  /// In en, this message translates to:
  /// **'App {version}'**
  String phoneStatusApp(String version);

  /// No description provided for @checkGps.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get checkGps;

  /// No description provided for @checkLocation.
  ///
  /// In en, this message translates to:
  /// **'Location permission'**
  String get checkLocation;

  /// No description provided for @checkPrecise.
  ///
  /// In en, this message translates to:
  /// **'Precise location'**
  String get checkPrecise;

  /// No description provided for @checkNetwork.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get checkNetwork;

  /// No description provided for @checkNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get checkNotifications;

  /// No description provided for @checkBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization'**
  String get checkBattery;

  /// No description provided for @checkBackground.
  ///
  /// In en, this message translates to:
  /// **'Background use'**
  String get checkBackground;

  /// No description provided for @checkCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get checkCamera;

  /// No description provided for @valueOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get valueOn;

  /// No description provided for @valueOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get valueOff;

  /// No description provided for @valueAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get valueAllowed;

  /// No description provided for @valueNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get valueNotAllowed;

  /// No description provided for @valueNotReported.
  ///
  /// In en, this message translates to:
  /// **'Not reported'**
  String get valueNotReported;

  /// No description provided for @locationAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get locationAlways;

  /// No description provided for @locationWhileInUse.
  ///
  /// In en, this message translates to:
  /// **'Only while using the app'**
  String get locationWhileInUse;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get locationDenied;

  /// No description provided for @precisePrecise.
  ///
  /// In en, this message translates to:
  /// **'Precise'**
  String get precisePrecise;

  /// No description provided for @preciseApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate'**
  String get preciseApproximate;

  /// No description provided for @networkWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get networkWifi;

  /// No description provided for @networkMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile data'**
  String get networkMobile;

  /// No description provided for @networkNone.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get networkNone;

  /// No description provided for @networkOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get networkOther;

  /// No description provided for @batteryOptimizedValue.
  ///
  /// In en, this message translates to:
  /// **'On – may pause the app'**
  String get batteryOptimizedValue;

  /// No description provided for @batteryUnrestricted.
  ///
  /// In en, this message translates to:
  /// **'Off (unrestricted)'**
  String get batteryUnrestricted;

  /// No description provided for @backgroundRestrictedValue.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get backgroundRestrictedValue;

  /// No description provided for @backgroundSleeping.
  ///
  /// In en, this message translates to:
  /// **'Put to sleep by Android'**
  String get backgroundSleeping;

  /// No description provided for @phoneStatusNoPhone.
  ///
  /// In en, this message translates to:
  /// **'Never signed in on a phone'**
  String get phoneStatusNoPhone;

  /// No description provided for @phoneStatusLastHeard.
  ///
  /// In en, this message translates to:
  /// **'Last heard from the phone {time}'**
  String phoneStatusLastHeard(String time);

  /// No description provided for @phoneStatusStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped reporting · last heard {time}'**
  String phoneStatusStopped(String time);

  /// No description provided for @phoneStatusStoppedNever.
  ///
  /// In en, this message translates to:
  /// **'Stopped reporting · nothing received'**
  String get phoneStatusStoppedNever;

  /// No description provided for @phoneStatusStoppedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} stopped reporting'**
  String phoneStatusStoppedCount(int n);

  /// No description provided for @phoneStatusOldApp.
  ///
  /// In en, this message translates to:
  /// **'Older app version: only GPS, location permission, notifications and battery are known'**
  String get phoneStatusOldApp;

  /// No description provided for @fromPhoneStatus.
  ///
  /// In en, this message translates to:
  /// **'From Phone status ({n})'**
  String fromPhoneStatus(int n);

  /// No description provided for @filterGpsOff.
  ///
  /// In en, this message translates to:
  /// **'GPS off'**
  String get filterGpsOff;

  /// No description provided for @filterNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get filterNoInternet;

  /// No description provided for @filterBatteryOptimized.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization on'**
  String get filterBatteryOptimized;

  /// No description provided for @filterAppClosed.
  ///
  /// In en, this message translates to:
  /// **'App closed by the phone'**
  String get filterAppClosed;

  /// No description provided for @filterNotRecording.
  ///
  /// In en, this message translates to:
  /// **'Not sending location'**
  String get filterNotRecording;

  /// No description provided for @filterNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Location not \"all the time\"'**
  String get filterNoPermission;

  /// No description provided for @filterApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate location'**
  String get filterApproximate;

  /// No description provided for @filterBackground.
  ///
  /// In en, this message translates to:
  /// **'Background restricted'**
  String get filterBackground;

  /// No description provided for @filterNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications off'**
  String get filterNotificationsOff;

  /// No description provided for @filterNeverSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Never signed in'**
  String get filterNeverSignedIn;

  /// No description provided for @docSectionSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get docSectionSubscription;

  /// No description provided for @docSectionSubscriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Website logins with renewal reminders (management only)'**
  String get docSectionSubscriptionHint;

  /// No description provided for @docAddSubscription.
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get docAddSubscription;

  /// No description provided for @docAddService.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get docAddService;

  /// No description provided for @docHealthInsurance.
  ///
  /// In en, this message translates to:
  /// **'Health insurance'**
  String get docHealthInsurance;

  /// No description provided for @docHealthInsuranceHint.
  ///
  /// In en, this message translates to:
  /// **'Covers every employee; each person\'s class can be changed'**
  String get docHealthInsuranceHint;

  /// No description provided for @docUsualClass.
  ///
  /// In en, this message translates to:
  /// **'Usual class'**
  String get docUsualClass;

  /// No description provided for @docUsualClassHint.
  ///
  /// In en, this message translates to:
  /// **'The class most employees have'**
  String get docUsualClassHint;

  /// No description provided for @docLoginUrl.
  ///
  /// In en, this message translates to:
  /// **'Login page (URL)'**
  String get docLoginUrl;

  /// No description provided for @docLoginSteps.
  ///
  /// In en, this message translates to:
  /// **'How to log in'**
  String get docLoginSteps;

  /// No description provided for @docUsername.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get docUsername;

  /// No description provided for @docPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get docPassword;

  /// No description provided for @docPolicyNumber.
  ///
  /// In en, this message translates to:
  /// **'Policy number'**
  String get docPolicyNumber;

  /// No description provided for @docClassValue.
  ///
  /// In en, this message translates to:
  /// **'Class {cls}'**
  String docClassValue(String cls);

  /// No description provided for @docNoFile.
  ///
  /// In en, this message translates to:
  /// **'No file attached'**
  String get docNoFile;

  /// No description provided for @docAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get docAttachFile;

  /// No description provided for @docInsuredEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees covered ({count})'**
  String docInsuredEmployees(int count);

  /// No description provided for @docInsuredHint.
  ///
  /// In en, this message translates to:
  /// **'Every active employee is covered unless their HR record says otherwise.'**
  String get docInsuredHint;

  /// No description provided for @docInsuredHintEdit.
  ///
  /// In en, this message translates to:
  /// **'Every active employee is covered unless their HR record says otherwise. Tap a person to change their class (bold = their own class).'**
  String get docInsuredHintEdit;

  /// No description provided for @docClassOf.
  ///
  /// In en, this message translates to:
  /// **'Insurance class – {name}'**
  String docClassOf(String name);

  /// No description provided for @docInsuranceClass.
  ///
  /// In en, this message translates to:
  /// **'Insurance class'**
  String get docInsuranceClass;

  /// No description provided for @docClassEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = the usual class ({cls})'**
  String docClassEmptyHint(String cls);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @idTypeIqama.
  ///
  /// In en, this message translates to:
  /// **'Iqama'**
  String get idTypeIqama;

  /// No description provided for @idTypeNationalId.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get idTypeNationalId;

  /// No description provided for @idNumber.
  ///
  /// In en, this message translates to:
  /// **'ID number'**
  String get idNumber;

  /// No description provided for @idExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'ID expiry date'**
  String get idExpiryDate;

  /// No description provided for @idExpiryNotSet.
  ///
  /// In en, this message translates to:
  /// **'No expiry date'**
  String get idExpiryNotSet;

  /// No description provided for @idNotEntered.
  ///
  /// In en, this message translates to:
  /// **'Not entered'**
  String get idNotEntered;

  /// No description provided for @idReminderHint.
  ///
  /// In en, this message translates to:
  /// **'HR, the GM and the sales manager are reminded 30 and 15 days before it expires, and every day after it has expired.'**
  String get idReminderHint;

  /// No description provided for @employeeRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'ID, nationality and insurance'**
  String get employeeRecordTitle;

  /// No description provided for @nationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get nationality;

  /// No description provided for @insuranceNotCovered.
  ///
  /// In en, this message translates to:
  /// **'Not covered'**
  String get insuranceNotCovered;

  /// No description provided for @insuranceNoPolicy.
  ///
  /// In en, this message translates to:
  /// **'No health insurance entered (Company documents → Services that expire)'**
  String get insuranceNoPolicy;

  /// No description provided for @insuranceUsual.
  ///
  /// In en, this message translates to:
  /// **'Company policy ({name})'**
  String insuranceUsual(String name);

  /// No description provided for @idRenewalsDue.
  ///
  /// In en, this message translates to:
  /// **'Iqamas / IDs to renew ({count})'**
  String idRenewalsDue(int count);

  /// No description provided for @notifIdDue.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s {idType} expires in {days} days ({date})'**
  String notifIdDue(String name, String idType, int days, String date);

  /// No description provided for @notifIdExpired.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s {idType} has expired ({date})'**
  String notifIdExpired(String name, String idType, String date);

  /// No description provided for @regionEastern.
  ///
  /// In en, this message translates to:
  /// **'Eastern'**
  String get regionEastern;

  /// No description provided for @regionCentral.
  ///
  /// In en, this message translates to:
  /// **'Central'**
  String get regionCentral;

  /// No description provided for @regionWestern.
  ///
  /// In en, this message translates to:
  /// **'Western'**
  String get regionWestern;

  /// No description provided for @employeesMap.
  ///
  /// In en, this message translates to:
  /// **'Employee Map'**
  String get employeesMap;

  /// No description provided for @allSites.
  ///
  /// In en, this message translates to:
  /// **'All sites'**
  String get allSites;

  /// No description provided for @onTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get onTime;

  /// No description provided for @lateByLong.
  ///
  /// In en, this message translates to:
  /// **'Late by {time}'**
  String lateByLong(String time);

  /// No description provided for @notOnAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance not recorded'**
  String get notOnAttendance;

  /// No description provided for @locationNotShared.
  ///
  /// In en, this message translates to:
  /// **'Location not shared'**
  String get locationNotShared;

  /// No description provided for @attendanceToday.
  ///
  /// In en, this message translates to:
  /// **'Attendance today'**
  String get attendanceToday;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationTitle;

  /// No description provided for @siteName.
  ///
  /// In en, this message translates to:
  /// **'Site: {name}'**
  String siteName(String name);

  /// No description provided for @employeesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 employee} other{{n} employees}}'**
  String employeesCount(int n);

  /// No description provided for @employeesMapNote.
  ///
  /// In en, this message translates to:
  /// **'Positions of everyone on the attendance page whose phone shares or records its location. Tap a person for their phone and attendance.'**
  String get employeesMapNote;

  /// No description provided for @clientMap.
  ///
  /// In en, this message translates to:
  /// **'Client Map'**
  String get clientMap;

  /// No description provided for @supervisesTitle.
  ///
  /// In en, this message translates to:
  /// **'Supervises'**
  String get supervisesTitle;

  /// No description provided for @supervisesNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get supervisesNone;

  /// No description provided for @supervisesChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose people'**
  String get supervisesChoose;

  /// No description provided for @supervisesNote.
  ///
  /// In en, this message translates to:
  /// **'Drivers and workers this warehouse supervisor follows: they see their attendance, phones and places on the employee map.'**
  String get supervisesNote;

  /// No description provided for @editMenu.
  ///
  /// In en, this message translates to:
  /// **'Edit menu'**
  String get editMenu;

  /// No description provided for @editMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the entries into the order you want.'**
  String get editMenuHint;

  /// No description provided for @menuOrderSaved.
  ///
  /// In en, this message translates to:
  /// **'Menu order saved'**
  String get menuOrderSaved;

  /// No description provided for @quietGpsOff.
  ///
  /// In en, this message translates to:
  /// **'GPS is off on the phone'**
  String get quietGpsOff;

  /// No description provided for @quietNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Location isn\'t allowed all the time'**
  String get quietNoPermission;

  /// No description provided for @quietNotRecording.
  ///
  /// In en, this message translates to:
  /// **'Phone is on, but the app isn\'t sending its location'**
  String get quietNotRecording;

  /// No description provided for @quietNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet on the phone'**
  String get quietNoInternet;

  /// No description provided for @quietAppClosed.
  ///
  /// In en, this message translates to:
  /// **'App closed by the phone (battery saving / autostart)'**
  String get quietAppClosed;

  /// No description provided for @quietAsOf.
  ///
  /// In en, this message translates to:
  /// **'{reason} (phone\'s last report {ago})'**
  String quietAsOf(String reason, String ago);

  /// No description provided for @focusZoomLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String focusZoomLevel(int n);

  /// No description provided for @settingMapFocusZoom.
  ///
  /// In en, this message translates to:
  /// **'Map zoom when clicking'**
  String get settingMapFocusZoom;

  /// No description provided for @settingMapFocusZoomHelp.
  ///
  /// In en, this message translates to:
  /// **'How close the Employee Map, Live tracking and Route history zoom when you click a person or a work site: 12 = a wide area, 16 = streets (default), 20 = one building.'**
  String get settingMapFocusZoomHelp;

  /// No description provided for @quietLine.
  ///
  /// In en, this message translates to:
  /// **'{reason} · last location {ago}'**
  String quietLine(String reason, String ago);

  /// No description provided for @quietLineNone.
  ///
  /// In en, this message translates to:
  /// **'{reason} · no location today'**
  String quietLineNone(String reason);

  /// No description provided for @phoneSetupGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone setup – {brand}'**
  String phoneSetupGuideTitle(String brand);

  /// No description provided for @phoneSetupGuideNote.
  ///
  /// In en, this message translates to:
  /// **'Do these once so the phone doesn\'t stop WPC CRM in the background. Menu names can differ a little between phone versions.'**
  String get phoneSetupGuideNote;

  /// No description provided for @openAppInfo.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get openAppInfo;

  /// No description provided for @phoneSetupShowSteps.
  ///
  /// In en, this message translates to:
  /// **'Setup steps'**
  String get phoneSetupShowSteps;

  /// No description provided for @phoneSetupMotorola.
  ///
  /// In en, this message translates to:
  /// **'Motorola stops apps in the background. Set WPC CRM\'s battery usage to “Unrestricted” and lock it in recent apps.'**
  String get phoneSetupMotorola;

  /// No description provided for @phoneSetupTranssion.
  ///
  /// In en, this message translates to:
  /// **'Tecno / Infinix / itel stop apps in the background. Turn on Auto-start for WPC CRM and set its battery usage to “Unrestricted”.'**
  String get phoneSetupTranssion;

  /// No description provided for @siteTripsSummary.
  ///
  /// In en, this message translates to:
  /// **'Left and came back {count, plural, =1{once} other{{count} times}} ({time})'**
  String siteTripsSummary(int count, String time);

  /// No description provided for @siteTripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Left the site and came back'**
  String get siteTripsTitle;

  /// No description provided for @siteTripLine.
  ///
  /// In en, this message translates to:
  /// **'Out {left} – back {back} · {time}'**
  String siteTripLine(String left, String back, String time);

  /// No description provided for @requestBreak.
  ///
  /// In en, this message translates to:
  /// **'Request a break'**
  String get requestBreak;

  /// No description provided for @breakDialogHelp.
  ///
  /// In en, this message translates to:
  /// **'{names} must approve your break before you leave the site. Leaving without an approved break is recorded as left without permission.'**
  String breakDialogHelp(String names);

  /// No description provided for @breakLength.
  ///
  /// In en, this message translates to:
  /// **'Break length'**
  String get breakLength;

  /// No description provided for @breakMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String breakMinutes(int count);

  /// No description provided for @breakReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get breakReasonOptional;

  /// No description provided for @breakRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Break request sent to {names}'**
  String breakRequestSent(String names);

  /// No description provided for @breakWaiting.
  ///
  /// In en, this message translates to:
  /// **'Break ({minutes} min) – waiting for {names}'**
  String breakWaiting(int minutes, String names);

  /// No description provided for @breakApprovedLine.
  ///
  /// In en, this message translates to:
  /// **'{name} approved your {minutes} min break – you may leave the site'**
  String breakApprovedLine(String name, int minutes);

  /// No description provided for @breakRejectedLine.
  ///
  /// In en, this message translates to:
  /// **'{name} didn\'t approve your break'**
  String breakRejectedLine(String name);

  /// No description provided for @breakRequestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Break requests ({count})'**
  String breakRequestsWaiting(int count);

  /// No description provided for @breakNoApprover.
  ///
  /// In en, this message translates to:
  /// **'No supervisor to approve breaks yet – ask HR to set one.'**
  String get breakNoApprover;

  /// No description provided for @breakAfterCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in to request a break.'**
  String get breakAfterCheckIn;

  /// No description provided for @breakOnlyWorkHours.
  ///
  /// In en, this message translates to:
  /// **'Breaks can be requested on work days until {time}.'**
  String breakOnlyWorkHours(String time);

  /// No description provided for @breaksTitle.
  ///
  /// In en, this message translates to:
  /// **'Breaks and leaving the site'**
  String get breaksTitle;

  /// No description provided for @breakAskedLine.
  ///
  /// In en, this message translates to:
  /// **'Asked at {time} · {minutes} min'**
  String breakAskedLine(String time, int minutes);

  /// No description provided for @breakStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get breakStatusPending;

  /// No description provided for @breakStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved by {name}'**
  String breakStatusApproved(String name);

  /// No description provided for @breakStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved by {name}'**
  String breakStatusRejected(String name);

  /// No description provided for @breakStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Not answered that day'**
  String get breakStatusExpired;

  /// No description provided for @leftWithoutPermission.
  ///
  /// In en, this message translates to:
  /// **'Left without permission'**
  String get leftWithoutPermission;

  /// No description provided for @leftWithoutPermissionCount.
  ///
  /// In en, this message translates to:
  /// **'Left without permission {count, plural, =1{once} other{{count} times}}'**
  String leftWithoutPermissionCount(int count);

  /// No description provided for @exitOnBreak.
  ///
  /// In en, this message translates to:
  /// **'On break ({minutes} min approved)'**
  String exitOnBreak(int minutes);

  /// No description provided for @exitBreakOver.
  ///
  /// In en, this message translates to:
  /// **'{time} longer than the break'**
  String exitBreakOver(String time);

  /// No description provided for @exitBreakWaiting.
  ///
  /// In en, this message translates to:
  /// **'Break not approved yet'**
  String get exitBreakWaiting;

  /// No description provided for @exitBreakRefused.
  ///
  /// In en, this message translates to:
  /// **'Break not approved – left without permission'**
  String get exitBreakRefused;

  /// No description provided for @exitStillOut.
  ///
  /// In en, this message translates to:
  /// **'Out since {time}'**
  String exitStillOut(String time);

  /// No description provided for @notifBreakRequested.
  ///
  /// In en, this message translates to:
  /// **'{name} asks for a {minutes} min break'**
  String notifBreakRequested(String name, int minutes);

  /// No description provided for @notifBreakApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved your {minutes} min break – you may leave the site'**
  String notifBreakApproved(String name, int minutes);

  /// No description provided for @notifBreakRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} didn\'t approve your break'**
  String notifBreakRejected(String name);

  /// No description provided for @overtimePermission.
  ///
  /// In en, this message translates to:
  /// **'Overtime permission'**
  String get overtimePermission;

  /// No description provided for @overtimePermissionHelp.
  ///
  /// In en, this message translates to:
  /// **'Only the people switched on here earn overtime. For the others, time after the end of the work day isn\'t counted, even when they stay.'**
  String get overtimePermissionHelp;

  /// No description provided for @overtimePermissionNone.
  ///
  /// In en, this message translates to:
  /// **'No employees under you to set overtime for.'**
  String get overtimePermissionNone;

  /// No description provided for @overtimeUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {time} a day'**
  String overtimeUpTo(String time);

  /// No description provided for @settingBreakAllowance.
  ///
  /// In en, this message translates to:
  /// **'Break time a day'**
  String get settingBreakAllowance;

  /// No description provided for @settingBreakAllowanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Workers, operators and warehouse supervisors: up to this much time out of the site a day in total (approved breaks) is part of the work day – no deduction, no warning. Time beyond it comes off the counted hours and shows as a warning. Each break still needs approval.'**
  String get settingBreakAllowanceHelp;

  /// No description provided for @breakTimeLine.
  ///
  /// In en, this message translates to:
  /// **'Breaks today: {time} of {allowance}'**
  String breakTimeLine(String time, String allowance);

  /// No description provided for @breakOverWarning.
  ///
  /// In en, this message translates to:
  /// **'Break over by {time} – deducted'**
  String breakOverWarning(String time);

  /// No description provided for @breakLeftToday.
  ///
  /// In en, this message translates to:
  /// **'{time} of today\'s break left'**
  String breakLeftToday(String time);

  /// No description provided for @breakNoneLeftToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s break time is used up – more time out comes off your hours.'**
  String get breakNoneLeftToday;

  /// No description provided for @reportBreakOverLine.
  ///
  /// In en, this message translates to:
  /// **'Break over on {count} days ({time} deducted)'**
  String reportBreakOverLine(int count, String time);

  /// No description provided for @reportBreakOverDays.
  ///
  /// In en, this message translates to:
  /// **'Break over (days)'**
  String get reportBreakOverDays;

  /// No description provided for @reportBreakOverHours.
  ///
  /// In en, this message translates to:
  /// **'Break over, deducted (hours)'**
  String get reportBreakOverHours;

  /// No description provided for @reportBreakMinutes.
  ///
  /// In en, this message translates to:
  /// **'Breaks (min)'**
  String get reportBreakMinutes;

  /// No description provided for @reportBreakOverMinutes.
  ///
  /// In en, this message translates to:
  /// **'Break over, deducted (min)'**
  String get reportBreakOverMinutes;

  /// No description provided for @calBreakOver.
  ///
  /// In en, this message translates to:
  /// **'Break over'**
  String get calBreakOver;

  /// No description provided for @notifVisitComment.
  ///
  /// In en, this message translates to:
  /// **'{name} commented on your visit to {client}: “{comment}”'**
  String notifVisitComment(String name, String client, String comment);

  /// No description provided for @notifVisitReply.
  ///
  /// In en, this message translates to:
  /// **'{name} replied on the visit to {client}: “{comment}”'**
  String notifVisitReply(String name, String client, String comment);

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @reasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reasonOptional;

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @payroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get payroll;

  /// No description provided for @annualEarnedLine.
  ///
  /// In en, this message translates to:
  /// **'Earned {earned} of {yearly} so far ({monthly} a month)'**
  String annualEarnedLine(String earned, String yearly, String monthly);

  /// No description provided for @annualDaysHelper.
  ///
  /// In en, this message translates to:
  /// **'Empty = {base} days a year ({senior} after {years} years of service). Earned month by month from the joining date.'**
  String annualDaysHelper(int base, int senior, int years);

  /// No description provided for @deleteLeaveTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteLeaveTypeTitle(String name);

  /// No description provided for @deleteLeaveTypeBody.
  ///
  /// In en, this message translates to:
  /// **'Employees won\'t be able to ask for this type any more. Requests already made keep their type name.'**
  String get deleteLeaveTypeBody;

  /// No description provided for @hrActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Warnings & deductions'**
  String get hrActionsTitle;

  /// No description provided for @hrKindWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get hrKindWarning;

  /// No description provided for @hrKindDeduction.
  ///
  /// In en, this message translates to:
  /// **'Deduction'**
  String get hrKindDeduction;

  /// No description provided for @hrKindReward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get hrKindReward;

  /// No description provided for @hrKindNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get hrKindNote;

  /// No description provided for @warningVerbal.
  ///
  /// In en, this message translates to:
  /// **'Verbal warning'**
  String get warningVerbal;

  /// No description provided for @warningFirst.
  ///
  /// In en, this message translates to:
  /// **'First written warning'**
  String get warningFirst;

  /// No description provided for @warningSecond.
  ///
  /// In en, this message translates to:
  /// **'Second written warning'**
  String get warningSecond;

  /// No description provided for @warningLast.
  ///
  /// In en, this message translates to:
  /// **'Final warning'**
  String get warningLast;

  /// No description provided for @warningLevel.
  ///
  /// In en, this message translates to:
  /// **'Warning level'**
  String get warningLevel;

  /// No description provided for @warningLevelSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested from the warnings of the last {days} days'**
  String warningLevelSuggested(int days);

  /// No description provided for @warningsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 warning} other{{count} warnings}} on record'**
  String warningsCount(int count);

  /// No description provided for @amountSar.
  ///
  /// In en, this message translates to:
  /// **'{amount} SAR'**
  String amountSar(String amount);

  /// No description provided for @daysOfSalary.
  ///
  /// In en, this message translates to:
  /// **'{days} days of salary'**
  String daysOfSalary(String days);

  /// No description provided for @amountSarLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (SAR)'**
  String get amountSarLabel;

  /// No description provided for @daysOfSalaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Or days of salary'**
  String get daysOfSalaryLabel;

  /// No description provided for @deductionAmount.
  ///
  /// In en, this message translates to:
  /// **'Deducted'**
  String get deductionAmount;

  /// No description provided for @rewardAmount.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get rewardAmount;

  /// No description provided for @payrollMonth.
  ///
  /// In en, this message translates to:
  /// **'Payroll month'**
  String get payrollMonth;

  /// No description provided for @payrollMonthOf.
  ///
  /// In en, this message translates to:
  /// **'Payroll {month}'**
  String payrollMonthOf(String month);

  /// No description provided for @payrollMonthHelper.
  ///
  /// In en, this message translates to:
  /// **'Payroll isn\'t active yet; it will use this month'**
  String get payrollMonthHelper;

  /// No description provided for @hrActionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get hrActionCancelled;

  /// No description provided for @cancelHrAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel it'**
  String get cancelHrAction;

  /// No description provided for @cancelHrActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this record?'**
  String get cancelHrActionTitle;

  /// No description provided for @restoreHrAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreHrAction;

  /// No description provided for @deleteHrActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this record?'**
  String get deleteHrActionTitle;

  /// No description provided for @deleteHrActionBody.
  ///
  /// In en, this message translates to:
  /// **'It and its documents are removed for good. To keep it on record without counting it, cancel it instead.'**
  String get deleteHrActionBody;

  /// No description provided for @recordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get recordedBy;

  /// No description provided for @showCancelled.
  ///
  /// In en, this message translates to:
  /// **'Show cancelled'**
  String get showCancelled;

  /// No description provided for @noHrActions.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded'**
  String get noHrActions;

  /// No description provided for @searchEmployeeOrTitle.
  ///
  /// In en, this message translates to:
  /// **'Search employee or title'**
  String get searchEmployeeOrTitle;

  /// No description provided for @newHrAction.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get newHrAction;

  /// No description provided for @editHrAction.
  ///
  /// In en, this message translates to:
  /// **'Edit record'**
  String get editHrAction;

  /// No description provided for @chooseEmployee.
  ///
  /// In en, this message translates to:
  /// **'Choose the employee'**
  String get chooseEmployee;

  /// No description provided for @hrTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get hrTitleRequired;

  /// No description provided for @amountOrDaysRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount or days of salary'**
  String get amountOrDaysRequired;

  /// No description provided for @hrActionTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title / reason'**
  String get hrActionTitleLabel;

  /// No description provided for @hrActionTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Late 3 times this week'**
  String get hrActionTitleHint;

  /// No description provided for @hrAttachAfterSave.
  ///
  /// In en, this message translates to:
  /// **'Documents (signed warning, proof) can be attached after saving.'**
  String get hrAttachAfterSave;

  /// No description provided for @payrollNotActive.
  ///
  /// In en, this message translates to:
  /// **'Payroll is not active yet'**
  String get payrollNotActive;

  /// No description provided for @payrollNotActiveBody.
  ///
  /// In en, this message translates to:
  /// **'This section is prepared and will be turned on later. Deductions and rewards recorded under Warnings & deductions already carry their payroll month, so they will be included.'**
  String get payrollNotActiveBody;

  /// No description provided for @payrollPlanSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary per employee: basic, housing, transport and other allowances'**
  String get payrollPlanSalary;

  /// No description provided for @payrollPlanDeductions.
  ///
  /// In en, this message translates to:
  /// **'Deductions and rewards of the month (amount or days of salary, a day = monthly salary ÷ 30)'**
  String get payrollPlanDeductions;

  /// No description provided for @payrollPlanPayslips.
  ///
  /// In en, this message translates to:
  /// **'Monthly payslips'**
  String get payrollPlanPayslips;

  /// No description provided for @noAccess.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this'**
  String get noAccess;

  /// No description provided for @searchEmployee.
  ///
  /// In en, this message translates to:
  /// **'Search employee'**
  String get searchEmployee;

  /// No description provided for @payrollEmployees.
  ///
  /// In en, this message translates to:
  /// **'Salaries set'**
  String get payrollEmployees;

  /// No description provided for @payrollGross.
  ///
  /// In en, this message translates to:
  /// **'Gross'**
  String get payrollGross;

  /// No description provided for @payrollDeductions.
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get payrollDeductions;

  /// No description provided for @payrollRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get payrollRewards;

  /// No description provided for @payrollNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get payrollNet;

  /// No description provided for @payrollHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an employee to set their salary. Deductions and rewards come from Warnings & deductions for this payroll month (a day of salary = monthly ÷ 30). Visible to you only.'**
  String get payrollHint;

  /// No description provided for @salaryBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get salaryBasic;

  /// No description provided for @salaryHousing.
  ///
  /// In en, this message translates to:
  /// **'Home allowance'**
  String get salaryHousing;

  /// No description provided for @salaryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get salaryTransport;

  /// No description provided for @salaryOther.
  ///
  /// In en, this message translates to:
  /// **'Other allowances'**
  String get salaryOther;

  /// No description provided for @salaryNotSet.
  ///
  /// In en, this message translates to:
  /// **'Salary not set'**
  String get salaryNotSet;

  /// No description provided for @salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// No description provided for @salaryOf.
  ///
  /// In en, this message translates to:
  /// **'Salary · {name}'**
  String salaryOf(String name);

  /// No description provided for @allowanceName.
  ///
  /// In en, this message translates to:
  /// **'Allowance name'**
  String get allowanceName;

  /// No description provided for @addAllowance.
  ///
  /// In en, this message translates to:
  /// **'Add allowance'**
  String get addAllowance;

  /// No description provided for @sar.
  ///
  /// In en, this message translates to:
  /// **'SAR'**
  String get sar;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @hrGateTitle.
  ///
  /// In en, this message translates to:
  /// **'From HR'**
  String get hrGateTitle;

  /// No description provided for @hrGateMore.
  ///
  /// In en, this message translates to:
  /// **'{count} records to read, one at a time'**
  String hrGateMore(int count);

  /// No description provided for @hrGateBody.
  ///
  /// In en, this message translates to:
  /// **'Please read the above. By pressing \"Agreed and Accepted\" you confirm you have read and accept it; this is saved in your HR record and HR is informed. The app opens after that.'**
  String get hrGateBody;

  /// No description provided for @hrAgreedAccepted.
  ///
  /// In en, this message translates to:
  /// **'Agreed and Accepted'**
  String get hrAgreedAccepted;

  /// No description provided for @hrAcceptedOn.
  ///
  /// In en, this message translates to:
  /// **'Accepted by the employee {date}'**
  String hrAcceptedOn(String date);

  /// No description provided for @hrAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get hrAccepted;

  /// No description provided for @hrAwaitingAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the employee to accept'**
  String get hrAwaitingAcceptance;

  /// No description provided for @hrInternalOnly.
  ///
  /// In en, this message translates to:
  /// **'Internal (not sent to the employee)'**
  String get hrInternalOnly;

  /// No description provided for @hrEmployeeAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Employee\'s acceptance'**
  String get hrEmployeeAcceptance;

  /// No description provided for @hrSendNote.
  ///
  /// In en, this message translates to:
  /// **'Send to the employee'**
  String get hrSendNote;

  /// No description provided for @hrSendNoteHint.
  ///
  /// In en, this message translates to:
  /// **'They must read it and press \"Agreed and Accepted\" before using the app'**
  String get hrSendNoteHint;

  /// No description provided for @hrWillBeSent.
  ///
  /// In en, this message translates to:
  /// **'The employee is notified and must press \"Agreed and Accepted\" before using the app; HR is told when they do.'**
  String get hrWillBeSent;

  /// No description provided for @hrWillAskAgain.
  ///
  /// In en, this message translates to:
  /// **'The employee already accepted this. If you change what it says, they will be asked to accept it again.'**
  String get hrWillAskAgain;

  /// No description provided for @notifHrActionIssued.
  ///
  /// In en, this message translates to:
  /// **'HR sent you a {kind}: “{title}” – open the app to read and accept it'**
  String notifHrActionIssued(String kind, String title);

  /// No description provided for @notifHrActionAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted the {kind}: “{title}”'**
  String notifHrActionAccepted(String name, String kind, String title);

  /// No description provided for @phoneChecksFromLastReport.
  ///
  /// In en, this message translates to:
  /// **'Last report {ago} – the settings below are from then, not now'**
  String phoneChecksFromLastReport(String ago);

  /// No description provided for @addPastLeave.
  ///
  /// In en, this message translates to:
  /// **'Record leave'**
  String get addPastLeave;

  /// No description provided for @pastLeaveHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave the employee didn\'t request in the app: already taken, going on now or booked ahead. It is saved as approved and counts in the balance of its leave year.'**
  String get pastLeaveHelp;

  /// No description provided for @pastLeaveType.
  ///
  /// In en, this message translates to:
  /// **'Leave type'**
  String get pastLeaveType;

  /// No description provided for @pastLeavePickDates.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get pastLeavePickDates;

  /// No description provided for @pastLeaveDaysUsed.
  ///
  /// In en, this message translates to:
  /// **'Days used'**
  String get pastLeaveDaysUsed;

  /// No description provided for @pastLeaveDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Counted from the person\'s work days and public holidays; change it if needed.'**
  String get pastLeaveDaysHint;

  /// No description provided for @pastLeaveOneYear.
  ///
  /// In en, this message translates to:
  /// **'The dates must be in one leave year. Enter each leave year separately.'**
  String get pastLeaveOneYear;

  /// No description provided for @pastLeaveRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded by HR (no request)'**
  String get pastLeaveRecorded;

  /// No description provided for @deletePastLeave.
  ///
  /// In en, this message translates to:
  /// **'Delete this past record?'**
  String get deletePastLeave;

  /// No description provided for @deleteHolidayQ.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteHolidayQ(String name);

  /// No description provided for @publicHolidaysByYearHint.
  ///
  /// In en, this message translates to:
  /// **'Holidays by name, one year at a time. Eid dates change every year: add each year\'s dates under the same name. Holiday days don\'t count as leave or as missed days.'**
  String get publicHolidaysByYearHint;

  /// No description provided for @noHolidaysThisYear.
  ///
  /// In en, this message translates to:
  /// **'No holidays entered for {year}'**
  String noHolidaysThisYear(int year);

  /// No description provided for @holidayNoName.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get holidayNoName;

  /// No description provided for @holidayDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String holidayDays(int count);

  /// No description provided for @holidaysFromOtherYears.
  ///
  /// In en, this message translates to:
  /// **'From other years — add with the dates for {year}:'**
  String holidaysFromOtherYears(int year);

  /// No description provided for @editHoliday.
  ///
  /// In en, this message translates to:
  /// **'Edit holiday'**
  String get editHoliday;

  /// No description provided for @holidayName.
  ///
  /// In en, this message translates to:
  /// **'Holiday name'**
  String get holidayName;

  /// No description provided for @holidayLastTime.
  ///
  /// In en, this message translates to:
  /// **'In {year}: {dates}'**
  String holidayLastTime(int year, String dates);

  /// No description provided for @overtimeDays.
  ///
  /// In en, this message translates to:
  /// **'Overtime on a day'**
  String get overtimeDays;

  /// No description provided for @overtimeDaysArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get overtimeDaysArchived;

  /// No description provided for @overtimeDaysArchivedHelp.
  ///
  /// In en, this message translates to:
  /// **'Overtime days move here by themselves one day after the day has passed.'**
  String get overtimeDaysArchivedHelp;

  /// No description provided for @overtimeDaysArchivedNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing archived yet.'**
  String get overtimeDaysArchivedNone;

  /// No description provided for @overtimeDaysOlder.
  ///
  /// In en, this message translates to:
  /// **'Show older'**
  String get overtimeDaysOlder;

  /// No description provided for @overtimeDaysHelp.
  ///
  /// In en, this message translates to:
  /// **'Allow overtime on one date, e.g. a Friday, without making it a work day. On a day off or a holiday everything from arrival until leaving counts as overtime; on a work day the time after the end counts without \"Start overtime\". It still waits for approval.'**
  String get overtimeDaysHelp;

  /// No description provided for @allowOvertimeDay.
  ///
  /// In en, this message translates to:
  /// **'Allow overtime on a day'**
  String get allowOvertimeDay;

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Choose the day'**
  String get pickDay;

  /// No description provided for @allowedBy.
  ///
  /// In en, this message translates to:
  /// **'Allowed by {name}'**
  String allowedBy(String name);

  /// No description provided for @removeOvertimeDayQ.
  ///
  /// In en, this message translates to:
  /// **'Remove overtime for {name} on {date}?'**
  String removeOvertimeDayQ(String name, String date);

  /// No description provided for @allowForCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Allow} =1{Allow for 1 person} other{Allow for {count} people}}'**
  String allowForCount(int count);

  /// No description provided for @overtimeDayToday.
  ///
  /// In en, this message translates to:
  /// **'{name} allowed overtime for you today – your time at the site counts as overtime'**
  String overtimeDayToday(String name);

  /// No description provided for @notifOvertimeDayAllowed.
  ///
  /// In en, this message translates to:
  /// **'{name} allowed you overtime on {date} – your time at the site counts as overtime'**
  String notifOvertimeDayAllowed(String name, String date);

  /// No description provided for @userLogTitle.
  ///
  /// In en, this message translates to:
  /// **'User history'**
  String get userLogTitle;

  /// No description provided for @userLogTitleFor.
  ///
  /// In en, this message translates to:
  /// **'History: {name}'**
  String userLogTitleFor(String name);

  /// No description provided for @userLogSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by user or by who made the change'**
  String get userLogSearch;

  /// No description provided for @userLogNote.
  ///
  /// In en, this message translates to:
  /// **'Every user added, registered, approved, changed, given a new password or deleted, and who did it. Recorded from 8 Nov 2026; changes from older app versions show \"Unknown\".'**
  String get userLogNote;

  /// No description provided for @userLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes recorded yet'**
  String get userLogEmpty;

  /// No description provided for @userLogUnknownActor.
  ///
  /// In en, this message translates to:
  /// **'Unknown (older app version)'**
  String get userLogUnknownActor;

  /// No description provided for @userLogRegistered.
  ///
  /// In en, this message translates to:
  /// **'{target} registered themselves (Create account)'**
  String userLogRegistered(String target);

  /// No description provided for @userLogCreated.
  ///
  /// In en, this message translates to:
  /// **'{actor} added {target}'**
  String userLogCreated(String actor, String target);

  /// No description provided for @userLogApproved.
  ///
  /// In en, this message translates to:
  /// **'{actor} approved {target}'**
  String userLogApproved(String actor, String target);

  /// No description provided for @userLogRejected.
  ///
  /// In en, this message translates to:
  /// **'{actor} turned down {target}'**
  String userLogRejected(String actor, String target);

  /// No description provided for @userLogUpdated.
  ///
  /// In en, this message translates to:
  /// **'{actor} changed {target}'**
  String userLogUpdated(String actor, String target);

  /// No description provided for @userLogDeleted.
  ///
  /// In en, this message translates to:
  /// **'{actor} deleted {target}'**
  String userLogDeleted(String actor, String target);

  /// No description provided for @userLogPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'{actor} set a new password for {target}'**
  String userLogPasswordSet(String actor, String target);

  /// No description provided for @userLogHours.
  ///
  /// In en, this message translates to:
  /// **'{h} h'**
  String userLogHours(String h);

  /// No description provided for @userLogHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get userLogHistory;

  /// No description provided for @userLogFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get userLogFieldName;

  /// No description provided for @userLogFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get userLogFieldEmail;

  /// No description provided for @userLogFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get userLogFieldPhone;

  /// No description provided for @userLogFieldRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get userLogFieldRole;

  /// No description provided for @userLogFieldPosition.
  ///
  /// In en, this message translates to:
  /// **'Job asked for'**
  String get userLogFieldPosition;

  /// No description provided for @userLogFieldActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get userLogFieldActive;

  /// No description provided for @userLogFieldApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get userLogFieldApproval;

  /// No description provided for @userLogFieldKam.
  ///
  /// In en, this message translates to:
  /// **'KAM'**
  String get userLogFieldKam;

  /// No description provided for @userLogFieldManager.
  ///
  /// In en, this message translates to:
  /// **'Direct manager'**
  String get userLogFieldManager;

  /// No description provided for @userLogFieldIsManager.
  ///
  /// In en, this message translates to:
  /// **'Is a manager'**
  String get userLogFieldIsManager;

  /// No description provided for @userLogFieldSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Warehouse supervisor'**
  String get userLogFieldSupervisor;

  /// No description provided for @userLogFieldOdooName.
  ///
  /// In en, this message translates to:
  /// **'Odoo name'**
  String get userLogFieldOdooName;

  /// No description provided for @userLogFieldTarget.
  ///
  /// In en, this message translates to:
  /// **'Monthly target'**
  String get userLogFieldTarget;

  /// No description provided for @userLogFieldCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get userLogFieldCompany;

  /// No description provided for @userLogFieldSites.
  ///
  /// In en, this message translates to:
  /// **'Work sites'**
  String get userLogFieldSites;

  /// No description provided for @userLogFieldOvertime.
  ///
  /// In en, this message translates to:
  /// **'Overtime allowed'**
  String get userLogFieldOvertime;

  /// No description provided for @userLogFieldOvertimeMax.
  ///
  /// In en, this message translates to:
  /// **'Most overtime a day'**
  String get userLogFieldOvertimeMax;

  /// No description provided for @userLogFieldAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance required'**
  String get userLogFieldAttendance;

  /// No description provided for @userLogFieldLeaveSite.
  ///
  /// In en, this message translates to:
  /// **'Allowed to leave the site'**
  String get userLogFieldLeaveSite;

  /// No description provided for @userLogFieldSchedule.
  ///
  /// In en, this message translates to:
  /// **'Own work schedule'**
  String get userLogFieldSchedule;

  /// No description provided for @userLogFieldHome.
  ///
  /// In en, this message translates to:
  /// **'Home location'**
  String get userLogFieldHome;

  /// No description provided for @userLogFieldJoining.
  ///
  /// In en, this message translates to:
  /// **'Joining date'**
  String get userLogFieldJoining;

  /// No description provided for @userLogFieldDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get userLogFieldDepartment;

  /// No description provided for @otFilterEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get otFilterEveryone;

  /// No description provided for @otFilterAll.
  ///
  /// In en, this message translates to:
  /// **'Overtime ({n})'**
  String otFilterAll(int n);

  /// No description provided for @otFilterApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved ({n})'**
  String otFilterApproved(int n);

  /// No description provided for @otFilterPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval ({n})'**
  String otFilterPending(int n);

  /// No description provided for @otFilterRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved ({n})'**
  String otFilterRejected(int n);

  /// No description provided for @otSectionApproved.
  ///
  /// In en, this message translates to:
  /// **'Overtime approved'**
  String get otSectionApproved;

  /// No description provided for @otSectionPending.
  ///
  /// In en, this message translates to:
  /// **'Overtime waiting for approval'**
  String get otSectionPending;

  /// No description provided for @otSectionRejected.
  ///
  /// In en, this message translates to:
  /// **'Overtime not approved'**
  String get otSectionRejected;

  /// No description provided for @otSectionTotal.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person} other{{n} people}} · {time}'**
  String otSectionTotal(int n, String time);

  /// No description provided for @otSectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody this month'**
  String get otSectionEmpty;

  /// No description provided for @otDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String otDays(int n);

  /// No description provided for @otStateApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get otStateApproved;

  /// No description provided for @otStatePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get otStatePending;

  /// No description provided for @otStateRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get otStateRejected;

  /// No description provided for @reportOvertimePendingHours.
  ///
  /// In en, this message translates to:
  /// **'Overtime waiting (hours)'**
  String get reportOvertimePendingHours;

  /// No description provided for @reportOvertimeRejectedHours.
  ///
  /// In en, this message translates to:
  /// **'Overtime not approved (hours)'**
  String get reportOvertimeRejectedHours;

  /// No description provided for @reportOvertimeStatus.
  ///
  /// In en, this message translates to:
  /// **'Overtime status'**
  String get reportOvertimeStatus;

  /// No description provided for @bottomTabs.
  ///
  /// In en, this message translates to:
  /// **'Bottom tabs'**
  String get bottomTabs;

  /// No description provided for @bottomTabsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose up to 4 tabs for the bar at the bottom of the screen on phones. More is always the last tab. Drag to change the order.'**
  String get bottomTabsHint;

  /// No description provided for @bottomTabsYours.
  ///
  /// In en, this message translates to:
  /// **'Your tabs'**
  String get bottomTabsYours;

  /// No description provided for @bottomTabsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a tab'**
  String get bottomTabsAdd;

  /// No description provided for @bottomTabsFull.
  ///
  /// In en, this message translates to:
  /// **'5 tabs is the most. Remove one to add another.'**
  String get bottomTabsFull;

  /// No description provided for @bottomTabsSaved.
  ///
  /// In en, this message translates to:
  /// **'Bottom tabs saved'**
  String get bottomTabsSaved;

  /// No description provided for @bottomTabsMoreFixed.
  ///
  /// In en, this message translates to:
  /// **'Always the last tab'**
  String get bottomTabsMoreFixed;

  /// No description provided for @bottomTabsKeepOne.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one tab besides More.'**
  String get bottomTabsKeepOne;

  /// No description provided for @bottomTabsPhonesOnly.
  ///
  /// In en, this message translates to:
  /// **'Used on phones. On the web the side menu is used instead (Edit menu at its bottom).'**
  String get bottomTabsPhonesOnly;

  /// No description provided for @clientTypeTags.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get clientTypeTags;

  /// No description provided for @clientTypeTagsHelp.
  ///
  /// In en, this message translates to:
  /// **'What the client is – pick at least one'**
  String get clientTypeTagsHelp;

  /// No description provided for @pickClientType.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one type'**
  String get pickClientType;

  /// No description provided for @phoneOrMobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone or mobile number'**
  String get phoneOrMobileRequired;

  /// No description provided for @clientLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Set the location: Use my location, Pick on map or Paste Maps link'**
  String get clientLocationRequired;

  /// No description provided for @fillRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Fill in the required fields marked *'**
  String get fillRequiredFields;

  /// No description provided for @settingMinOvertime.
  ///
  /// In en, this message translates to:
  /// **'Shortest overtime'**
  String get settingMinOvertime;

  /// No description provided for @settingMinOvertimeHelp.
  ///
  /// In en, this message translates to:
  /// **'Overtime shorter than this isn\'t counted or shown for approval; the time is kept as after hours'**
  String get settingMinOvertimeHelp;

  /// No description provided for @shortName.
  ///
  /// In en, this message translates to:
  /// **'Short name'**
  String get shortName;

  /// No description provided for @shortNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on the map filters. Leave empty to use {auto}'**
  String shortNameHelp(String auto);

  /// No description provided for @siteCompanyHelp.
  ///
  /// In en, this message translates to:
  /// **'Picking this company on the maps shows only its sites'**
  String get siteCompanyHelp;

  /// No description provided for @editCompany.
  ///
  /// In en, this message translates to:
  /// **'Edit company'**
  String get editCompany;

  /// No description provided for @routeHistoryPickPerson.
  ///
  /// In en, this message translates to:
  /// **'Tap a person to see their route history'**
  String get routeHistoryPickPerson;

  /// No description provided for @routeHistoryAllPeople.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get routeHistoryAllPeople;

  /// No description provided for @orgChart.
  ///
  /// In en, this message translates to:
  /// **'Employee chart'**
  String get orgChart;

  /// No description provided for @orgChartTree.
  ///
  /// In en, this message translates to:
  /// **'Show as a tree'**
  String get orgChartTree;

  /// No description provided for @orgChartList.
  ///
  /// In en, this message translates to:
  /// **'Show as a list'**
  String get orgChartList;

  /// No description provided for @orgChartReset.
  ///
  /// In en, this message translates to:
  /// **'Back to the start'**
  String get orgChartReset;

  /// No description provided for @orgChartFoldAll.
  ///
  /// In en, this message translates to:
  /// **'Fold all teams'**
  String get orgChartFoldAll;

  /// No description provided for @orgChartUnfoldAll.
  ///
  /// In en, this message translates to:
  /// **'Open all teams'**
  String get orgChartUnfoldAll;

  /// No description provided for @orgChartTeam.
  ///
  /// In en, this message translates to:
  /// **'{direct} report directly · {total} in the team'**
  String orgChartTeam(int direct, int total);

  /// No description provided for @orgChartAlsoUnder.
  ///
  /// In en, this message translates to:
  /// **'Also reports to: {names}'**
  String orgChartAlsoUnder(String names);

  /// No description provided for @orgChartOpenUser.
  ///
  /// In en, this message translates to:
  /// **'Open user'**
  String get orgChartOpenUser;

  /// No description provided for @teamAlerts.
  ///
  /// In en, this message translates to:
  /// **'Team follow-ups'**
  String get teamAlerts;

  /// No description provided for @teamAlertsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting ({count})'**
  String teamAlertsWaiting(int count);

  /// No description provided for @teamAlertsHandled.
  ///
  /// In en, this message translates to:
  /// **'Handled ({count})'**
  String teamAlertsHandled(int count);

  /// No description provided for @teamAlertsCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your action ({count})'**
  String teamAlertsCardTitle(int count);

  /// No description provided for @teamAlertsViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get teamAlertsViewAll;

  /// No description provided for @alertLate.
  ///
  /// In en, this message translates to:
  /// **'Not checked in – work day started at {time}'**
  String alertLate(String time);

  /// No description provided for @alertBreak.
  ///
  /// In en, this message translates to:
  /// **'Asked for a {minutes} min break'**
  String alertBreak(int minutes);

  /// No description provided for @alertBreakAsked.
  ///
  /// In en, this message translates to:
  /// **'asked for a break'**
  String get alertBreakAsked;

  /// No description provided for @alertEarlyCheckout.
  ///
  /// In en, this message translates to:
  /// **'Asked to leave early'**
  String get alertEarlyCheckout;

  /// No description provided for @alertAbsence.
  ///
  /// In en, this message translates to:
  /// **'Reported they won\'t come to work'**
  String get alertAbsence;

  /// No description provided for @alertWaitingForYou.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get alertWaitingForYou;

  /// No description provided for @alertSentUp.
  ///
  /// In en, this message translates to:
  /// **'Sent up to {names}'**
  String alertSentUp(String names);

  /// No description provided for @alertHandled.
  ///
  /// In en, this message translates to:
  /// **'Handled'**
  String get alertHandled;

  /// No description provided for @alertNoActionTaken.
  ///
  /// In en, this message translates to:
  /// **'No action taken'**
  String get alertNoActionTaken;

  /// No description provided for @alertLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String alertLevel(int level);

  /// No description provided for @alertActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Action taken'**
  String get alertActionTitle;

  /// No description provided for @alertNotFound.
  ///
  /// In en, this message translates to:
  /// **'This follow-up was not found'**
  String get alertNotFound;

  /// No description provided for @alertOpenRequest.
  ///
  /// In en, this message translates to:
  /// **'Open the request'**
  String get alertOpenRequest;

  /// No description provided for @alertStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Who was told'**
  String get alertStepsTitle;

  /// No description provided for @alertTopReached.
  ///
  /// In en, this message translates to:
  /// **'Reached the top – there is nobody above to tell'**
  String get alertTopReached;

  /// No description provided for @alertDayOver.
  ///
  /// In en, this message translates to:
  /// **'The day is over – no more reminders'**
  String get alertDayOver;

  /// No description provided for @alertNextLevelAt.
  ///
  /// In en, this message translates to:
  /// **'If no action is recorded, the next level is told at {time}'**
  String alertNextLevelAt(String time);

  /// No description provided for @alertOnlyTold.
  ///
  /// In en, this message translates to:
  /// **'Only the people who were told can record the action.'**
  String get alertOnlyTold;

  /// No description provided for @alertWhatDone.
  ///
  /// In en, this message translates to:
  /// **'What did you do?'**
  String get alertWhatDone;

  /// No description provided for @alertTaken.
  ///
  /// In en, this message translates to:
  /// **'Action taken'**
  String get alertTaken;

  /// No description provided for @alertPickAction.
  ///
  /// In en, this message translates to:
  /// **'Pick the action taken'**
  String get alertPickAction;

  /// No description provided for @alertNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Write what was done'**
  String get alertNoteRequired;

  /// No description provided for @alertNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get alertNoteLabel;

  /// No description provided for @alertNoteNoAction.
  ///
  /// In en, this message translates to:
  /// **'Why no action (optional)'**
  String get alertNoteNoAction;

  /// No description provided for @alertSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get alertSaved;

  /// No description provided for @alertDecideOnHome.
  ///
  /// In en, this message translates to:
  /// **'To approve or reject the request itself, use its card on Home – that closes this follow-up too.'**
  String get alertDecideOnHome;

  /// No description provided for @alertAutoApproved.
  ///
  /// In en, this message translates to:
  /// **'The request was approved'**
  String get alertAutoApproved;

  /// No description provided for @alertAutoRejected.
  ///
  /// In en, this message translates to:
  /// **'The request was rejected'**
  String get alertAutoRejected;

  /// No description provided for @alertAutoCancelled.
  ///
  /// In en, this message translates to:
  /// **'The employee took the request back – nothing to do'**
  String get alertAutoCancelled;

  /// No description provided for @presetCalled.
  ///
  /// In en, this message translates to:
  /// **'Called the employee'**
  String get presetCalled;

  /// No description provided for @presetToldInAdvance.
  ///
  /// In en, this message translates to:
  /// **'They told me in advance'**
  String get presetToldInAdvance;

  /// No description provided for @presetReminded.
  ///
  /// In en, this message translates to:
  /// **'Reminded them'**
  String get presetReminded;

  /// No description provided for @presetTalked.
  ///
  /// In en, this message translates to:
  /// **'Talked to them'**
  String get presetTalked;

  /// No description provided for @presetAskedDocument.
  ///
  /// In en, this message translates to:
  /// **'Asked for a document (e.g. medical report)'**
  String get presetAskedDocument;

  /// No description provided for @presetToHr.
  ///
  /// In en, this message translates to:
  /// **'Passed it to HR'**
  String get presetToHr;

  /// No description provided for @presetApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved it'**
  String get presetApproved;

  /// No description provided for @presetRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected it'**
  String get presetRejected;

  /// No description provided for @presetOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get presetOther;

  /// No description provided for @notifTeamAlertFirst.
  ///
  /// In en, this message translates to:
  /// **'{name} hasn\'t checked in yet – their work day started at {time}. Tap to record the action taken.'**
  String notifTeamAlertFirst(String name, String time);

  /// No description provided for @notifTeamAlertEscalated.
  ///
  /// In en, this message translates to:
  /// **'No action yet ({minutes} min): {name} – {what}. {first} was told first. Tap to take action.'**
  String notifTeamAlertEscalated(
    int minutes,
    String name,
    String what,
    String first,
  );

  /// No description provided for @settingAlertEscalate.
  ///
  /// In en, this message translates to:
  /// **'Follow-up escalation'**
  String get settingAlertEscalate;

  /// No description provided for @settingAlertEscalateHelp.
  ///
  /// In en, this message translates to:
  /// **'When an employee is late, asks for a break, asks to leave early or reports an absence, the people they report to are told. If none of them records an action within this time, the people above them are told, and so on up to the top.'**
  String get settingAlertEscalateHelp;

  /// No description provided for @alertNothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get alertNothingWaiting;

  /// No description provided for @alertAutoCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in – HR follows it up through attendance'**
  String get alertAutoCheckedIn;

  /// No description provided for @alertLateClosesOnCheckIn.
  ///
  /// In en, this message translates to:
  /// **'If they check in, this closes by itself and nobody above is told – HR follows up the late arrival through attendance.'**
  String get alertLateClosesOnCheckIn;

  /// No description provided for @alertWaitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {names}'**
  String alertWaitingFor(String names);

  /// No description provided for @extraRoles.
  ///
  /// In en, this message translates to:
  /// **'Also has these roles'**
  String get extraRoles;

  /// No description provided for @extraRolesHelp.
  ///
  /// In en, this message translates to:
  /// **'Each extra role adds its pages, permissions and notices. The main role above decides Home, location tracking, attendance and who they report to.'**
  String get extraRolesHelp;

  /// No description provided for @siteKind.
  ///
  /// In en, this message translates to:
  /// **'Type of place'**
  String get siteKind;

  /// No description provided for @siteKindOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get siteKindOffice;

  /// No description provided for @siteKindWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get siteKindWarehouse;

  /// No description provided for @siteKindShowroom.
  ///
  /// In en, this message translates to:
  /// **'Showroom'**
  String get siteKindShowroom;

  /// No description provided for @siteKindFactory.
  ///
  /// In en, this message translates to:
  /// **'Factory'**
  String get siteKindFactory;

  /// No description provided for @radiusSmallNote.
  ///
  /// In en, this message translates to:
  /// **'Under 100 m the phone notices arriving at about 100 m; check-in still needs GPS within the radius.'**
  String get radiusSmallNote;

  /// No description provided for @registeredFrom.
  ///
  /// In en, this message translates to:
  /// **'Registered from'**
  String get registeredFrom;

  /// No description provided for @registeredFromUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not recorded: registered before 12 Nov 2026 or from an older app version.'**
  String get registeredFromUnknown;

  /// No description provided for @registeredFromIp.
  ///
  /// In en, this message translates to:
  /// **'IP address {ip}'**
  String registeredFromIp(String ip);

  /// No description provided for @registeredFromEmulator.
  ///
  /// In en, this message translates to:
  /// **'Emulator / simulator, not a real phone'**
  String get registeredFromEmulator;

  /// No description provided for @registeredFromApp.
  ///
  /// In en, this message translates to:
  /// **'App {version}'**
  String registeredFromApp(String version);

  /// No description provided for @registeredFromWeb.
  ///
  /// In en, this message translates to:
  /// **'Web browser'**
  String get registeredFromWeb;

  /// No description provided for @employmentContract.
  ///
  /// In en, this message translates to:
  /// **'Employment contract'**
  String get employmentContract;

  /// No description provided for @contractNone.
  ///
  /// In en, this message translates to:
  /// **'No contract uploaded yet.'**
  String get contractNone;

  /// No description provided for @contractUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload contract'**
  String get contractUpload;

  /// No description provided for @contractReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get contractReplace;

  /// No description provided for @contractOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get contractOpen;

  /// No description provided for @contractUploadedOn.
  ///
  /// In en, this message translates to:
  /// **'Uploaded {date}'**
  String contractUploadedOn(String date);

  /// No description provided for @contractCardHint.
  ///
  /// In en, this message translates to:
  /// **'Uploading a contract reads its salary and allowances into the payroll and locks them: only a new contract can change them.'**
  String get contractCardHint;

  /// No description provided for @contractReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the contract…'**
  String get contractReading;

  /// No description provided for @contractReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Salary from the contract · {name}'**
  String contractReviewTitle(String name);

  /// No description provided for @contractReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Ticked amounts update the salary. Check them against the contract before saving.'**
  String get contractReviewHint;

  /// No description provided for @contractNothingFound.
  ///
  /// In en, this message translates to:
  /// **'No amounts could be read from this contract. Enter them below, or save just the file.'**
  String get contractNothingFound;

  /// No description provided for @contractUnreadable.
  ///
  /// In en, this message translates to:
  /// **'No text could be read from this file (photos and scanned pages are read only in the phone app). Enter the amounts below, or save just the file.'**
  String get contractUnreadable;

  /// No description provided for @contractTotalMismatch.
  ///
  /// In en, this message translates to:
  /// **'The contract\'s total ({total}) doesn\'t match the amounts found ({parts}).'**
  String contractTotalMismatch(String total, String parts);

  /// No description provided for @contractYearly.
  ///
  /// In en, this message translates to:
  /// **'Written as a yearly amount, divided by 12'**
  String get contractYearly;

  /// No description provided for @contractPercent.
  ///
  /// In en, this message translates to:
  /// **'Percentage of the basic salary'**
  String get contractPercent;

  /// No description provided for @contractNow.
  ///
  /// In en, this message translates to:
  /// **'Now {amount}'**
  String contractNow(String amount);

  /// No description provided for @contractOthersReplace.
  ///
  /// In en, this message translates to:
  /// **'Ticked other allowances replace the current ones.'**
  String get contractOthersReplace;

  /// No description provided for @contractAddOther.
  ///
  /// In en, this message translates to:
  /// **'Add allowance'**
  String get contractAddOther;

  /// No description provided for @contractSaved.
  ///
  /// In en, this message translates to:
  /// **'Contract saved and salary updated'**
  String get contractSaved;

  /// No description provided for @contractSavedFileOnly.
  ///
  /// In en, this message translates to:
  /// **'Contract saved'**
  String get contractSavedFileOnly;

  /// No description provided for @salaryFromContract.
  ///
  /// In en, this message translates to:
  /// **'From the employment contract'**
  String get salaryFromContract;

  /// No description provided for @salaryLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Locked amounts come from the employment contract. Upload a new contract to change them.'**
  String get salaryLockedHint;

  /// No description provided for @roleForkliftDriver.
  ///
  /// In en, this message translates to:
  /// **'Forklift driver'**
  String get roleForkliftDriver;

  /// No description provided for @atTheSiteCount.
  ///
  /// In en, this message translates to:
  /// **'At the site ({n})'**
  String atTheSiteCount(int n);

  /// No description provided for @outsideTheSiteCount.
  ///
  /// In en, this message translates to:
  /// **'Outside the site ({n})'**
  String outsideTheSiteCount(int n);

  /// No description provided for @issueIdExpired.
  ///
  /// In en, this message translates to:
  /// **'ID expired ({n})'**
  String issueIdExpired(int n);

  /// No description provided for @issueIdExpiring.
  ///
  /// In en, this message translates to:
  /// **'ID expiring soon ({n})'**
  String issueIdExpiring(int n);

  /// No description provided for @issueMissingDetails.
  ///
  /// In en, this message translates to:
  /// **'Details missing ({n})'**
  String issueMissingDetails(int n);

  /// No description provided for @issueNoSalary.
  ///
  /// In en, this message translates to:
  /// **'No salary ({n})'**
  String issueNoSalary(int n);

  /// No description provided for @issueNoContract.
  ///
  /// In en, this message translates to:
  /// **'No contract ({n})'**
  String issueNoContract(int n);

  /// No description provided for @issueNoInsurance.
  ///
  /// In en, this message translates to:
  /// **'No health insurance ({n})'**
  String issueNoInsurance(int n);

  /// No description provided for @missingDetailsList.
  ///
  /// In en, this message translates to:
  /// **'Missing: {items}'**
  String missingDetailsList(String items);

  /// No description provided for @contractColumn.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get contractColumn;

  /// No description provided for @idColumn.
  ///
  /// In en, this message translates to:
  /// **'Iqama / ID'**
  String get idColumn;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projects;

  /// No description provided for @addProject.
  ///
  /// In en, this message translates to:
  /// **'Add project'**
  String get addProject;

  /// No description provided for @editProject.
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get editProject;

  /// No description provided for @searchProjects.
  ///
  /// In en, this message translates to:
  /// **'Search projects'**
  String get searchProjects;

  /// No description provided for @ledByMe.
  ///
  /// In en, this message translates to:
  /// **'Led by me'**
  String get ledByMe;

  /// No description provided for @noProjectsYet.
  ///
  /// In en, this message translates to:
  /// **'No projects yet.'**
  String get noProjectsYet;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get noMatches;

  /// No description provided for @projectNotFound.
  ///
  /// In en, this message translates to:
  /// **'This project no longer exists.'**
  String get projectNotFound;

  /// No description provided for @projectStageInitiated.
  ///
  /// In en, this message translates to:
  /// **'Initiated'**
  String get projectStageInitiated;

  /// No description provided for @projectStageSamples.
  ///
  /// In en, this message translates to:
  /// **'Samples submitted'**
  String get projectStageSamples;

  /// No description provided for @projectStageApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get projectStageApproved;

  /// No description provided for @projectStageRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get projectStageRejected;

  /// No description provided for @projectStage.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get projectStage;

  /// No description provided for @projectDetails.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get projectDetails;

  /// No description provided for @projectName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectName;

  /// No description provided for @contractingCompany.
  ///
  /// In en, this message translates to:
  /// **'Contracting company'**
  String get contractingCompany;

  /// No description provided for @projectLead.
  ///
  /// In en, this message translates to:
  /// **'Project lead'**
  String get projectLead;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @addedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by'**
  String get addedBy;

  /// No description provided for @projectLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get projectLocation;

  /// No description provided for @projectNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location yet'**
  String get projectNoLocation;

  /// No description provided for @projectLocationLater.
  ///
  /// In en, this message translates to:
  /// **'Not set – it can be added later.'**
  String get projectLocationLater;

  /// No description provided for @clearLocationButton.
  ///
  /// In en, this message translates to:
  /// **'Remove location'**
  String get clearLocationButton;

  /// No description provided for @designerAndContact.
  ///
  /// In en, this message translates to:
  /// **'Designer and contact'**
  String get designerAndContact;

  /// No description provided for @designerAndContactOptional.
  ///
  /// In en, this message translates to:
  /// **'Designer and contact (optional)'**
  String get designerAndContactOptional;

  /// No description provided for @designerName.
  ///
  /// In en, this message translates to:
  /// **'Designer name'**
  String get designerName;

  /// No description provided for @designerPhone.
  ///
  /// In en, this message translates to:
  /// **'Designer phone'**
  String get designerPhone;

  /// No description provided for @designerEmail.
  ///
  /// In en, this message translates to:
  /// **'Designer email'**
  String get designerEmail;

  /// No description provided for @contactPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact phone'**
  String get contactPhone;

  /// No description provided for @linkClients.
  ///
  /// In en, this message translates to:
  /// **'Link clients'**
  String get linkClients;

  /// No description provided for @searchClients.
  ///
  /// In en, this message translates to:
  /// **'Search clients'**
  String get searchClients;

  /// No description provided for @typeToSearchClients.
  ///
  /// In en, this message translates to:
  /// **'Type a client\'s name to find it.'**
  String get typeToSearchClients;

  /// No description provided for @noClientsLinked.
  ///
  /// In en, this message translates to:
  /// **'No clients linked yet.'**
  String get noClientsLinked;

  /// No description provided for @clientNotYours.
  ///
  /// In en, this message translates to:
  /// **'Another salesperson\'s client'**
  String get clientNotYours;

  /// No description provided for @materialsFromCollection.
  ///
  /// In en, this message translates to:
  /// **'Materials from our collection'**
  String get materialsFromCollection;

  /// No description provided for @material.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get material;

  /// No description provided for @addMaterial.
  ///
  /// In en, this message translates to:
  /// **'Add material'**
  String get addMaterial;

  /// No description provided for @materialProposed.
  ///
  /// In en, this message translates to:
  /// **'Proposed'**
  String get materialProposed;

  /// No description provided for @materialApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get materialApproved;

  /// No description provided for @markApproved.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get markApproved;

  /// No description provided for @markProposed.
  ///
  /// In en, this message translates to:
  /// **'Back to proposed'**
  String get markProposed;

  /// No description provided for @noMaterialsYet.
  ///
  /// In en, this message translates to:
  /// **'No materials yet.'**
  String get noMaterialsYet;

  /// No description provided for @materialsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products yet – ask the sales manager to import them from Odoo.'**
  String get materialsEmpty;

  /// No description provided for @materialsEmptyAdmin.
  ///
  /// In en, this message translates to:
  /// **'No products yet – import them at Settings → Import → Products.'**
  String get materialsEmptyAdmin;

  /// No description provided for @removedMaterial.
  ///
  /// In en, this message translates to:
  /// **'Removed material'**
  String get removedMaterial;

  /// No description provided for @samplesSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Samples submitted'**
  String get samplesSubmitted;

  /// No description provided for @recordSamples.
  ///
  /// In en, this message translates to:
  /// **'Record samples'**
  String get recordSamples;

  /// No description provided for @otherSample.
  ///
  /// In en, this message translates to:
  /// **'Other (describe)'**
  String get otherSample;

  /// No description provided for @sampleDescription.
  ///
  /// In en, this message translates to:
  /// **'What was submitted'**
  String get sampleDescription;

  /// No description provided for @noSamplesYet.
  ///
  /// In en, this message translates to:
  /// **'No samples submitted yet.'**
  String get noSamplesYet;

  /// No description provided for @projectHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get projectHistory;

  /// No description provided for @changeProjectLead.
  ///
  /// In en, this message translates to:
  /// **'Change project lead'**
  String get changeProjectLead;

  /// No description provided for @deleteProject.
  ///
  /// In en, this message translates to:
  /// **'Delete project'**
  String get deleteProject;

  /// No description provided for @deleteProjectBody.
  ///
  /// In en, this message translates to:
  /// **'The project, its materials and samples are deleted. The clients stay.'**
  String get deleteProjectBody;

  /// No description provided for @chooseProjects.
  ///
  /// In en, this message translates to:
  /// **'Choose projects'**
  String get chooseProjects;

  /// No description provided for @projectFilterHelp.
  ///
  /// In en, this message translates to:
  /// **'Shows the clients linked to the chosen projects / stages.'**
  String get projectFilterHelp;

  /// No description provided for @noProjectsForClient.
  ///
  /// In en, this message translates to:
  /// **'Not linked to any project.'**
  String get noProjectsForClient;

  /// No description provided for @projectLeadIs.
  ///
  /// In en, this message translates to:
  /// **'Lead: {name}'**
  String projectLeadIs(String name);

  /// No description provided for @materialsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} materials'**
  String materialsCount(int count);

  /// No description provided for @samplesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} samples'**
  String samplesCount(int count);

  /// No description provided for @moveProjectToStage.
  ///
  /// In en, this message translates to:
  /// **'Move to \"{stage}\"?'**
  String moveProjectToStage(String stage);

  /// No description provided for @projectMovedTo.
  ///
  /// In en, this message translates to:
  /// **'Stage changed to {stage}'**
  String projectMovedTo(String stage);

  /// No description provided for @deleteProjectQ.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteProjectQ(String name);

  /// No description provided for @linkedClientsCount.
  ///
  /// In en, this message translates to:
  /// **'Clients ({count})'**
  String linkedClientsCount(int count);

  /// No description provided for @leadChanged.
  ///
  /// In en, this message translates to:
  /// **'Lead: {from} → {to}'**
  String leadChanged(String from, String to);

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importData;

  /// No description provided for @importDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clients, client locations and more from Odoo / Excel'**
  String get importDataSubtitle;

  /// No description provided for @importHubHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick what to import. Each import shows a preview of the changes before anything is saved.'**
  String get importHubHelp;

  /// No description provided for @importClientsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Odoo contacts export (Excel / CSV): adds new clients and updates existing ones'**
  String get importClientsSubtitle;

  /// No description provided for @importLocationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Client locations'**
  String get importLocationsTitle;

  /// No description provided for @importLocationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Client name (or Tax ID) + location: updates the locations of existing clients'**
  String get importLocationsSubtitle;

  /// No description provided for @importProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get importProducts;

  /// No description provided for @designerOffice.
  ///
  /// In en, this message translates to:
  /// **'Designer office'**
  String get designerOffice;

  /// No description provided for @designerOffices.
  ///
  /// In en, this message translates to:
  /// **'Designer offices'**
  String get designerOffices;

  /// No description provided for @consultant.
  ///
  /// In en, this message translates to:
  /// **'Consultant'**
  String get consultant;

  /// No description provided for @consultants.
  ///
  /// In en, this message translates to:
  /// **'Consultants'**
  String get consultants;

  /// No description provided for @contractors.
  ///
  /// In en, this message translates to:
  /// **'Contracting companies'**
  String get contractors;

  /// No description provided for @addContractor.
  ///
  /// In en, this message translates to:
  /// **'Add contracting company'**
  String get addContractor;

  /// No description provided for @addDesignerOffice.
  ///
  /// In en, this message translates to:
  /// **'Add designer office'**
  String get addDesignerOffice;

  /// No description provided for @addConsultant.
  ///
  /// In en, this message translates to:
  /// **'Add consultant'**
  String get addConsultant;

  /// No description provided for @noContactsYet.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet'**
  String get noContactsYet;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @editContact.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get editContact;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @contactTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title / role'**
  String get contactTitle;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products, colour codes, colours'**
  String get searchProducts;

  /// No description provided for @noProductsYet.
  ///
  /// In en, this message translates to:
  /// **'No products yet – the sales manager imports them from Odoo (Settings → Import → Products).'**
  String get noProductsYet;

  /// No description provided for @productsWithoutDecor.
  ///
  /// In en, this message translates to:
  /// **'Accessories and other products'**
  String get productsWithoutDecor;

  /// No description provided for @productPanels.
  ///
  /// In en, this message translates to:
  /// **'Panels'**
  String get productPanels;

  /// No description provided for @productEdgeBands.
  ///
  /// In en, this message translates to:
  /// **'Edge bands'**
  String get productEdgeBands;

  /// No description provided for @productLaminates.
  ///
  /// In en, this message translates to:
  /// **'Laminates'**
  String get productLaminates;

  /// No description provided for @productSamples.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get productSamples;

  /// No description provided for @productAccessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get productAccessories;

  /// No description provided for @chooseDecor.
  ///
  /// In en, this message translates to:
  /// **'Choose a decor'**
  String get chooseDecor;

  /// No description provided for @searchDecors.
  ///
  /// In en, this message translates to:
  /// **'Colour code, colour or product'**
  String get searchDecors;

  /// No description provided for @anyProductOfDecor.
  ///
  /// In en, this message translates to:
  /// **'The decor (no specific product)'**
  String get anyProductOfDecor;

  /// No description provided for @otherDecor.
  ///
  /// In en, this message translates to:
  /// **'Other decor'**
  String get otherDecor;

  /// No description provided for @importProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Odoo \"Product Variant\" export (CSV / Excel): our collection by decor, with prices'**
  String get importProductsSubtitle;

  /// No description provided for @productImportHelp.
  ///
  /// In en, this message translates to:
  /// **'In Odoo: Sales → Products → Product Variants, select all, Export (CSV or Excel). Name is required; Color Code (= decor), Color, Sales Price and Unit of Measure are used; stock and Total Value are ignored. Add \"Internal Reference\" to the export so renamed products stay matched. Machines and test items are left out. Nothing is deleted.'**
  String get productImportHelp;

  /// No description provided for @productImportNoRef.
  ///
  /// In en, this message translates to:
  /// **'This file has no Internal Reference column, so products are matched by name: a product renamed in Odoo will come in as a new one.'**
  String get productImportNoRef;

  /// No description provided for @productImportNewList.
  ///
  /// In en, this message translates to:
  /// **'New products'**
  String get productImportNewList;

  /// No description provided for @productImportUpdatedList.
  ///
  /// In en, this message translates to:
  /// **'Changed products'**
  String get productImportUpdatedList;

  /// No description provided for @productImportExcluded.
  ///
  /// In en, this message translates to:
  /// **'Left out (machines, test items)'**
  String get productImportExcluded;

  /// No description provided for @productImportDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Repeated rows (imported once)'**
  String get productImportDuplicates;

  /// No description provided for @productImportNotInFile.
  ///
  /// In en, this message translates to:
  /// **'In the app but not in this file (kept)'**
  String get productImportNotInFile;

  /// No description provided for @productImportNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String productImportNew(int count);

  /// No description provided for @productImportUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count} changed'**
  String productImportUpdated(int count);

  /// No description provided for @productImportUnchanged.
  ///
  /// In en, this message translates to:
  /// **'{count} unchanged'**
  String productImportUnchanged(int count);

  /// No description provided for @decorsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} decors'**
  String decorsCount(int count);

  /// No description provided for @productsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String productsCount(int count);

  /// No description provided for @productImportSave.
  ///
  /// In en, this message translates to:
  /// **'Save {count} products'**
  String productImportSave(int count);

  /// No description provided for @productImportDone.
  ///
  /// In en, this message translates to:
  /// **'Products imported: {added} new, {updated} changed'**
  String productImportDone(int added, int updated);

  /// No description provided for @selectClientsToPlan.
  ///
  /// In en, this message translates to:
  /// **'Select several clients to add to your plan'**
  String get selectClientsToPlan;

  /// No description provided for @planSelectedOwnHint.
  ///
  /// In en, this message translates to:
  /// **'They go on your plan for that day and wait for your KAM\'s approval.'**
  String get planSelectedOwnHint;

  /// No description provided for @recentProjects.
  ///
  /// In en, this message translates to:
  /// **'Latest projects'**
  String get recentProjects;

  /// No description provided for @viewAllCount.
  ///
  /// In en, this message translates to:
  /// **'View all ({count})'**
  String viewAllCount(int count);

  /// No description provided for @kamTeamColumn.
  ///
  /// In en, this message translates to:
  /// **'Team visits + calls'**
  String get kamTeamColumn;

  /// No description provided for @kamTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String kamTeamMembers(int count);

  /// No description provided for @trackedLive.
  ///
  /// In en, this message translates to:
  /// **'Tracked live'**
  String get trackedLive;

  /// No description provided for @notTrackedLive.
  ///
  /// In en, this message translates to:
  /// **'Not tracked'**
  String get notTrackedLive;

  /// No description provided for @notTrackedLiveRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not tracked live · GPS recorded for attendance'**
  String get notTrackedLiveRecorded;

  /// No description provided for @trackingSetForPerson.
  ///
  /// In en, this message translates to:
  /// **'Set for this person (not the role\'s default)'**
  String get trackingSetForPerson;

  /// No description provided for @trackLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Track live location'**
  String get trackLiveLocation;

  /// No description provided for @trackingRoleDefaultOn.
  ///
  /// In en, this message translates to:
  /// **'On, like everyone with this role'**
  String get trackingRoleDefaultOn;

  /// No description provided for @trackingRoleDefaultOff.
  ///
  /// In en, this message translates to:
  /// **'Off, like everyone with this role'**
  String get trackingRoleDefaultOff;

  /// No description provided for @trackingTurnedOnForPerson.
  ///
  /// In en, this message translates to:
  /// **'Turned on for this person (their role isn\'t tracked)'**
  String get trackingTurnedOnForPerson;

  /// No description provided for @trackingTurnedOffForPerson.
  ///
  /// In en, this message translates to:
  /// **'Turned off for this person (their role is tracked)'**
  String get trackingTurnedOffForPerson;

  /// No description provided for @notTrackedHelp.
  ///
  /// In en, this message translates to:
  /// **'Their location isn\'t shared. Their phone needs the app open once after this change.'**
  String get notTrackedHelp;

  /// No description provided for @notTrackedRecordedHelp.
  ///
  /// In en, this message translates to:
  /// **'Not shared live. If they check attendance, their GPS is still recorded 08:00–18:00 for the attendance checks.'**
  String get notTrackedRecordedHelp;

  /// No description provided for @trackingOnForPersonHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on Live tracking and Route history like the sales team; their phone asks for location \"all the time\" and shares it in the hours below. Tracking problems and unanswered phones are reported to the sales managers.'**
  String get trackingOnForPersonHelp;

  /// No description provided for @trackingBackToRole.
  ///
  /// In en, this message translates to:
  /// **'Back to the role\'s default'**
  String get trackingBackToRole;

  /// No description provided for @liveLocationTracking.
  ///
  /// In en, this message translates to:
  /// **'Live location tracking'**
  String get liveLocationTracking;

  /// No description provided for @clientBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 client} other{{count} clients}} · by type and tag'**
  String clientBreakdownTitle(int count);

  /// No description provided for @noTag.
  ///
  /// In en, this message translates to:
  /// **'No tag'**
  String get noTag;

  /// No description provided for @leaveNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get leaveNotesLabel;

  /// No description provided for @leaveNotesHelp.
  ///
  /// In en, this message translates to:
  /// **'The employee, the next approvers (e.g. HR) and the people informed will see this note.'**
  String get leaveNotesHelp;

  /// No description provided for @leaveEarlierNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes from earlier approvals'**
  String get leaveEarlierNotes;

  /// No description provided for @leaveNoteFrom.
  ///
  /// In en, this message translates to:
  /// **'Note from {name}: “{note}”'**
  String leaveNoteFrom(String name, String note);

  /// No description provided for @clientBreakdownShow.
  ///
  /// In en, this message translates to:
  /// **'Types & tags'**
  String get clientBreakdownShow;

  /// No description provided for @clientBreakdownHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the legend'**
  String get clientBreakdownHide;

  /// No description provided for @alsoVisitedBy.
  ///
  /// In en, this message translates to:
  /// **'Also visited by'**
  String get alsoVisitedBy;

  /// No description provided for @addVisitor.
  ///
  /// In en, this message translates to:
  /// **'Ask someone to visit'**
  String get addVisitor;

  /// No description provided for @allLocations.
  ///
  /// In en, this message translates to:
  /// **'All locations'**
  String get allLocations;

  /// No description provided for @visitorLocationsGone.
  ///
  /// In en, this message translates to:
  /// **'Its locations were removed'**
  String get visitorLocationsGone;

  /// No description provided for @visitingForOwner.
  ///
  /// In en, this message translates to:
  /// **'You visit this client for {owner}'**
  String visitingForOwner(String owner);

  /// No description provided for @visitorHelp.
  ///
  /// In en, this message translates to:
  /// **'They see only the ticked locations of this client, can check in, log calls and record catalogs there. The visits count for them, and the client\'s salesperson is told. The client stays with its salesperson.'**
  String get visitorHelp;

  /// No description provided for @addToPlanOfToday.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}\'s plan today'**
  String addToPlanOfToday(String name);

  /// No description provided for @addedToPlanOf.
  ///
  /// In en, this message translates to:
  /// **'Added to {name}\'s plan for today'**
  String addedToPlanOf(String name);

  /// No description provided for @notifClientVisitAssigned.
  ///
  /// In en, this message translates to:
  /// **'{name} asked you to visit {client} ({count, plural, =1{1 location} other{{count} locations}})'**
  String notifClientVisitAssigned(String name, String client, int count);

  /// No description provided for @notifClientVisitAssignedAll.
  ///
  /// In en, this message translates to:
  /// **'{name} asked you to visit {client}'**
  String notifClientVisitAssignedAll(String name, String client);

  /// No description provided for @notifClientVisitedByOther.
  ///
  /// In en, this message translates to:
  /// **'{name} visited your client {client}'**
  String notifClientVisitedByOther(String name, String client);

  /// No description provided for @notifClientCalledByOther.
  ///
  /// In en, this message translates to:
  /// **'{name} called your client {client}'**
  String notifClientCalledByOther(String name, String client);

  /// No description provided for @visitorLinkedClients.
  ///
  /// In en, this message translates to:
  /// **'Linked companies and showrooms'**
  String get visitorLinkedClients;

  /// No description provided for @locationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} locations'**
  String locationsCount(int count);

  /// No description provided for @locationName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get locationName;

  /// No description provided for @locationNameHelp.
  ///
  /// In en, this message translates to:
  /// **'To tell places apart, e.g. \"Olaya showroom\"'**
  String get locationNameHelp;

  /// No description provided for @visitedByPeople.
  ///
  /// In en, this message translates to:
  /// **'Visited by {names}'**
  String visitedByPeople(String names);

  /// No description provided for @askToVisit.
  ///
  /// In en, this message translates to:
  /// **'Ask to visit'**
  String get askToVisit;

  /// No description provided for @askToVisitSummary.
  ///
  /// In en, this message translates to:
  /// **'{clients, plural, =1{1 client} other{{clients} clients}} · {locations, plural, =1{1 location} other{{locations} locations}} picked'**
  String askToVisitSummary(int clients, int locations);

  /// No description provided for @askToVisitSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 client} other{{count} clients}} left out: you can\'t assign visitors for them'**
  String askToVisitSkipped(int count);

  /// No description provided for @askToVisitOwnSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of them is} other{{count} of them are}} already theirs and stay as they are'**
  String askToVisitOwnSkipped(int count);

  /// No description provided for @askToVisitNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t assign visitors for these clients'**
  String get askToVisitNotAllowed;

  /// No description provided for @askToVisitDone.
  ///
  /// In en, this message translates to:
  /// **'{name} now visits {count, plural, =1{1 client} other{{count} clients}}'**
  String askToVisitDone(String name, int count);

  /// No description provided for @endOvertime.
  ///
  /// In en, this message translates to:
  /// **'End overtime'**
  String get endOvertime;

  /// No description provided for @checkOutLastJob.
  ///
  /// In en, this message translates to:
  /// **'left the last job (overtime away from the site)'**
  String get checkOutLastJob;

  /// No description provided for @fieldOvertimeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Your shift ended at {time} – still working?'**
  String fieldOvertimeQuestion(String time);

  /// No description provided for @fieldOvertimeConfirmHelp.
  ///
  /// In en, this message translates to:
  /// **'You\'re not at home, so your overtime from {time} is being recorded. Confirm you\'re working, and tap \"End overtime\" when you finish. The drive home doesn\'t count.'**
  String fieldOvertimeConfirmHelp(String time);

  /// No description provided for @fieldOvertimeStartHelp.
  ///
  /// In en, this message translates to:
  /// **'Working away from the site? Start overtime – it counts from {time} until you tap \"End overtime\". Set your home location so the app can end it when you get home.'**
  String fieldOvertimeStartHelp(String time);

  /// No description provided for @imWorking.
  ///
  /// In en, this message translates to:
  /// **'Yes, I\'m working'**
  String get imWorking;

  /// No description provided for @notWorking.
  ///
  /// In en, this message translates to:
  /// **'I\'m not working'**
  String get notWorking;

  /// No description provided for @fieldOvertimeRunning.
  ///
  /// In en, this message translates to:
  /// **'Overtime away from the site since {time} – tap \"End overtime\" when you finish'**
  String fieldOvertimeRunning(String time);

  /// No description provided for @notifFieldOvertime.
  ///
  /// In en, this message translates to:
  /// **'{name} is still working away from the site after the end of the shift ({time}) – overtime is recorded'**
  String notifFieldOvertime(String name, String time);

  /// No description provided for @notifFieldOvertimeAsk.
  ///
  /// In en, this message translates to:
  /// **'Your shift ended at {time} and you\'re not at home – your overtime is being recorded. Confirm you\'re working.'**
  String notifFieldOvertimeAsk(String time);

  /// No description provided for @notifFieldOvertimeStartAsk.
  ///
  /// In en, this message translates to:
  /// **'Your shift ended at {time}. Still working? Start overtime in the app.'**
  String notifFieldOvertimeStartAsk(String time);

  /// No description provided for @fieldOvertimeNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Away from the site · not confirmed by them – check Route history before approving'**
  String get fieldOvertimeNotConfirmed;

  /// No description provided for @fieldOvertimeConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Away from the site · confirmed by them'**
  String get fieldOvertimeConfirmed;

  /// No description provided for @workFromHome.
  ///
  /// In en, this message translates to:
  /// **'Work from home'**
  String get workFromHome;

  /// No description provided for @wfhCounts.
  ///
  /// In en, this message translates to:
  /// **'Every {ratio} work days from home use 1 day of annual leave'**
  String wfhCounts(String ratio);

  /// No description provided for @wfhNote.
  ///
  /// In en, this message translates to:
  /// **'Employees working from home must be available on Microsoft Teams from 8:00 AM to 5:00 PM every day and have an internet connection at all times.'**
  String get wfhNote;

  /// No description provided for @wfhDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{workDays} work days from home = {days} days of annual leave'**
  String wfhDaysCount(String workDays, String days);

  /// No description provided for @wfhRatioTitle.
  ///
  /// In en, this message translates to:
  /// **'Work from home'**
  String get wfhRatioTitle;

  /// No description provided for @wfhRatioValue.
  ///
  /// In en, this message translates to:
  /// **'{ratio} work days from home = 1 day of annual leave'**
  String wfhRatioValue(String ratio);

  /// No description provided for @wfhRatioLabel.
  ///
  /// In en, this message translates to:
  /// **'Work days from home per annual leave day'**
  String get wfhRatioLabel;

  /// No description provided for @wfhRatioHelp.
  ///
  /// In en, this message translates to:
  /// **'E.g. 2: two days working from home use one day of annual leave. Applies to requests sent after the change.'**
  String get wfhRatioHelp;

  /// No description provided for @wfhRatioRange.
  ///
  /// In en, this message translates to:
  /// **'Between 1 and 10'**
  String get wfhRatioRange;

  /// No description provided for @dayWorkingFromHome.
  ///
  /// In en, this message translates to:
  /// **'Working from home · On leave'**
  String get dayWorkingFromHome;

  /// No description provided for @wfhLegend.
  ///
  /// In en, this message translates to:
  /// **'Working from home'**
  String get wfhLegend;

  /// No description provided for @wfhDaysInMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} of them from home'**
  String wfhDaysInMonth(int count);

  /// No description provided for @clientBreakdownHeading.
  ///
  /// In en, this message translates to:
  /// **'Clients by type and tag'**
  String get clientBreakdownHeading;

  /// No description provided for @clientBreakdownWho.
  ///
  /// In en, this message translates to:
  /// **'{count} clients · {who}'**
  String clientBreakdownWho(int count, String who);

  /// No description provided for @askToVisitAddToPlan.
  ///
  /// In en, this message translates to:
  /// **'Also add to their plan'**
  String get askToVisitAddToPlan;

  /// No description provided for @askToVisitPlanned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 added} other{{count} added}} to {name}\'s plan'**
  String askToVisitPlanned(int count, String name);

  /// No description provided for @visitsCalendar.
  ///
  /// In en, this message translates to:
  /// **'Visits calendar'**
  String get visitsCalendar;

  /// No description provided for @visitKind.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get visitKind;

  /// No description provided for @calVisitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 visit} other{{count} visits}}'**
  String calVisitsCount(int count);

  /// No description provided for @calCallsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 call} other{{count} calls}}'**
  String calCallsCount(int count);

  /// No description provided for @calTargetLine.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} target'**
  String calTargetLine(int done, int target);

  /// No description provided for @calFieldDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in the field} other{{count} days in the field}}'**
  String calFieldDays(int count);

  /// No description provided for @calClientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 client} other{{count} clients}}'**
  String calClientsCount(int count);

  /// No description provided for @kamMeetings.
  ///
  /// In en, this message translates to:
  /// **'KAM meetings'**
  String get kamMeetings;

  /// No description provided for @kamMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get kamMeeting;

  /// No description provided for @kamMeetingsTab.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get kamMeetingsTab;

  /// No description provided for @kamTasksTab.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get kamTasksTab;

  /// No description provided for @kamMyTasksTab.
  ///
  /// In en, this message translates to:
  /// **'My tasks'**
  String get kamMyTasksTab;

  /// No description provided for @kamNewMeeting.
  ///
  /// In en, this message translates to:
  /// **'New meeting'**
  String get kamNewMeeting;

  /// No description provided for @kamEditMeeting.
  ///
  /// In en, this message translates to:
  /// **'Edit meeting'**
  String get kamEditMeeting;

  /// No description provided for @kamAllKams.
  ///
  /// In en, this message translates to:
  /// **'All KAMs'**
  String get kamAllKams;

  /// No description provided for @kamLabel.
  ///
  /// In en, this message translates to:
  /// **'Key account manager'**
  String get kamLabel;

  /// No description provided for @kamPickKam.
  ///
  /// In en, this message translates to:
  /// **'Choose the KAM'**
  String get kamPickKam;

  /// No description provided for @kamMeetingTime.
  ///
  /// In en, this message translates to:
  /// **'Meeting time'**
  String get kamMeetingTime;

  /// No description provided for @kamConclusion.
  ///
  /// In en, this message translates to:
  /// **'Meeting conclusion'**
  String get kamConclusion;

  /// No description provided for @kamConclusionHelp.
  ///
  /// In en, this message translates to:
  /// **'What was discussed and agreed. Can be added after the meeting.'**
  String get kamConclusionHelp;

  /// No description provided for @kamNoConclusion.
  ///
  /// In en, this message translates to:
  /// **'No conclusion written yet.'**
  String get kamNoConclusion;

  /// No description provided for @kamTaskHint.
  ///
  /// In en, this message translates to:
  /// **'Task for the KAM'**
  String get kamTaskHint;

  /// No description provided for @kamTaskAddDue.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get kamTaskAddDue;

  /// No description provided for @kamTaskNoDue.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get kamTaskNoDue;

  /// No description provided for @kamTaskAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'Done already'**
  String get kamTaskAlreadyDone;

  /// No description provided for @kamTaskRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove task'**
  String get kamTaskRemove;

  /// No description provided for @kamAddTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get kamAddTask;

  /// No description provided for @kamTaskMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get kamTaskMarkDone;

  /// No description provided for @kamTaskComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get kamTaskComment;

  /// No description provided for @kamTaskCommentHelp.
  ///
  /// In en, this message translates to:
  /// **'Required: what was done and the result.'**
  String get kamTaskCommentHelp;

  /// No description provided for @kamTaskCommentRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a comment to mark it done'**
  String get kamTaskCommentRequired;

  /// No description provided for @kamTaskDoneSaved.
  ///
  /// In en, this message translates to:
  /// **'Task marked as done'**
  String get kamTaskDoneSaved;

  /// No description provided for @kamTaskReopen.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get kamTaskReopen;

  /// No description provided for @kamMeetingUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming meeting'**
  String get kamMeetingUpcoming;

  /// No description provided for @kamUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get kamUpcoming;

  /// No description provided for @kamNoMeetings.
  ///
  /// In en, this message translates to:
  /// **'No meetings yet.'**
  String get kamNoMeetings;

  /// No description provided for @kamNoMeetingsManager.
  ///
  /// In en, this message translates to:
  /// **'No meetings yet. Tap \"New meeting\" to set one.'**
  String get kamNoMeetingsManager;

  /// No description provided for @kamNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks.'**
  String get kamNoTasks;

  /// No description provided for @kamNoOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'No open tasks.'**
  String get kamNoOpenTasks;

  /// No description provided for @kamMeetingNotFound.
  ///
  /// In en, this message translates to:
  /// **'This meeting was deleted or you can\'t open it.'**
  String get kamMeetingNotFound;

  /// No description provided for @kamDeleteMeeting.
  ///
  /// In en, this message translates to:
  /// **'Delete meeting?'**
  String get kamDeleteMeeting;

  /// No description provided for @kamTaskOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue since {date}'**
  String kamTaskOverdue(String date);

  /// No description provided for @kamTaskDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String kamTaskDue(String date);

  /// No description provided for @kamTaskDoneOn.
  ///
  /// In en, this message translates to:
  /// **'Done {date}'**
  String kamTaskDoneOn(String date);

  /// No description provided for @kamMeetingBy.
  ///
  /// In en, this message translates to:
  /// **'Set by {name}'**
  String kamMeetingBy(String name);

  /// No description provided for @kamTasksDoneOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String kamTasksDoneOf(int done, int total);

  /// No description provided for @kamOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'Open tasks ({count})'**
  String kamOpenTasks(int count);

  /// No description provided for @kamAllTasks.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String kamAllTasks(int count);

  /// No description provided for @kamUpcomingMeetings.
  ///
  /// In en, this message translates to:
  /// **'Upcoming ({count})'**
  String kamUpcomingMeetings(int count);

  /// No description provided for @kamPastMeetings.
  ///
  /// In en, this message translates to:
  /// **'Past meetings ({count})'**
  String kamPastMeetings(int count);

  /// No description provided for @kamDeleteMeetingConfirm.
  ///
  /// In en, this message translates to:
  /// **'The meeting and its {count, plural, =1{task} other{{count} tasks}} will be deleted.'**
  String kamDeleteMeetingConfirm(int count);

  /// No description provided for @notifKamMeeting.
  ///
  /// In en, this message translates to:
  /// **'{name} set a meeting with you on {day}{count, plural, =0{} =1{ with 1 task} other{ with {count} tasks}}'**
  String notifKamMeeting(String name, String day, int count);

  /// No description provided for @notifKamTasksAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added {count, plural, =1{a task} other{{count} tasks}} to your meeting of {day}'**
  String notifKamTasksAdded(String name, int count, String day);

  /// No description provided for @notifKamTaskDone.
  ///
  /// In en, this message translates to:
  /// **'{name} finished “{task}”: “{comment}”'**
  String notifKamTaskDone(String name, String task, String comment);

  /// No description provided for @overtimeRecordedKind.
  ///
  /// In en, this message translates to:
  /// **'Record staying late'**
  String get overtimeRecordedKind;

  /// No description provided for @overtimeAssignedKind.
  ///
  /// In en, this message translates to:
  /// **'Assign hours (drivers)'**
  String get overtimeAssignedKind;

  /// No description provided for @overtimeRecordedHelp.
  ///
  /// In en, this message translates to:
  /// **'The time they stay after the end of the day is recorded as overtime and waits for approval.'**
  String get overtimeRecordedHelp;

  /// No description provided for @overtimeAssignedHelp.
  ///
  /// In en, this message translates to:
  /// **'Only drivers. The hours you give are their overtime for that day, approved at once and counted even without a check-in. Staying late that day is not recorded as overtime.'**
  String get overtimeAssignedHelp;

  /// No description provided for @overtimeAssignedHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Overtime hours'**
  String get overtimeAssignedHoursLabel;

  /// No description provided for @overtimeAssignedHours.
  ///
  /// In en, this message translates to:
  /// **'Assigned: {hours}'**
  String overtimeAssignedHours(String hours);

  /// No description provided for @overtimeAssignedToday.
  ///
  /// In en, this message translates to:
  /// **'{name} gave you {hours} of overtime today – staying late isn\'t recorded as overtime'**
  String overtimeAssignedToday(String name, String hours);

  /// No description provided for @notifOvertimeAssigned.
  ///
  /// In en, this message translates to:
  /// **'{name} gave you {hours} of overtime on {date} – staying late that day isn\'t recorded as overtime'**
  String notifOvertimeAssigned(String name, String date, String hours);

  /// No description provided for @announcements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcements;

  /// No description provided for @announcement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get announcement;

  /// No description provided for @announcementNew.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get announcementNew;

  /// No description provided for @announcementTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get announcementTitle;

  /// No description provided for @announcementMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get announcementMessage;

  /// No description provided for @announcementMustRead.
  ///
  /// In en, this message translates to:
  /// **'Must be read'**
  String get announcementMustRead;

  /// No description provided for @announcementMustReadHelp.
  ///
  /// In en, this message translates to:
  /// **'Covers the app until the person scrolls to the end and presses \"I have read this\"'**
  String get announcementMustReadHelp;

  /// No description provided for @announcementOptionalHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown once as a pop-up; the person can close it'**
  String get announcementOptionalHelp;

  /// No description provided for @announcementPhonesNote.
  ///
  /// In en, this message translates to:
  /// **'Phones get a push notification now; the pop-up appears on phones once they have the next app update. On the website it appears right away.'**
  String get announcementPhonesNote;

  /// No description provided for @announcementSendTo.
  ///
  /// In en, this message translates to:
  /// **'To everyone ({count} people)'**
  String announcementSendTo(int count);

  /// No description provided for @announcementConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send this announcement to {count} people? It can\'t be changed after it\'s sent.'**
  String announcementConfirm(int count);

  /// No description provided for @announcementSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {count} people'**
  String announcementSent(int count);

  /// No description provided for @announcementReadBy.
  ///
  /// In en, this message translates to:
  /// **'Read by {read} of {total}'**
  String announcementReadBy(int read, int total);

  /// No description provided for @announcementRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get announcementRead;

  /// No description provided for @announcementNotRead.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get announcementNotRead;

  /// No description provided for @announcementNone.
  ///
  /// In en, this message translates to:
  /// **'No announcements sent yet'**
  String get announcementNone;

  /// No description provided for @announcementFrom.
  ///
  /// In en, this message translates to:
  /// **'Announcement from {name}'**
  String announcementFrom(String name);

  /// No description provided for @announcementIHaveRead.
  ///
  /// In en, this message translates to:
  /// **'I have read this'**
  String get announcementIHaveRead;

  /// No description provided for @announcementScrollHint.
  ///
  /// In en, this message translates to:
  /// **'Scroll to the end to continue'**
  String get announcementScrollHint;

  /// No description provided for @announcementsWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} to read'**
  String announcementsWaiting(int count);

  /// No description provided for @announcementDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete announcement?'**
  String get announcementDeleteTitle;

  /// No description provided for @announcementDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'People who haven\'t read it yet won\'t see it any more.'**
  String get announcementDeleteBody;

  /// No description provided for @announcementSendToLabel.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get announcementSendToLabel;

  /// No description provided for @announcementPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get announcementPeople;

  /// No description provided for @announcementRecipientCount.
  ///
  /// In en, this message translates to:
  /// **'{count} people will get it'**
  String announcementRecipientCount(int count);

  /// No description provided for @announcementToEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone ({count} people)'**
  String announcementToEveryone(int count);

  /// No description provided for @announcementToDepartments.
  ///
  /// In en, this message translates to:
  /// **'{departments} ({count} people)'**
  String announcementToDepartments(String departments, int count);

  /// No description provided for @announcementToPeople.
  ///
  /// In en, this message translates to:
  /// **'{names}'**
  String announcementToPeople(String names);

  /// No description provided for @announcementEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get announcementEnglish;

  /// No description provided for @announcementArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get announcementArabic;

  /// No description provided for @announcementLanguageHelp.
  ///
  /// In en, this message translates to:
  /// **'Write it in English, Arabic or both. Each person gets the language their phone / app is set to; if you write only one language, everyone gets that one.'**
  String get announcementLanguageHelp;

  /// No description provided for @announcementNoText.
  ///
  /// In en, this message translates to:
  /// **'Write the title and message in at least one language'**
  String get announcementNoText;

  /// No description provided for @announcementPushed.
  ///
  /// In en, this message translates to:
  /// **'Push delivered to {sent} phones of {people} people'**
  String announcementPushed(int sent, int people);

  /// No description provided for @announcementNoPhone.
  ///
  /// In en, this message translates to:
  /// **'{count} not reached by push – they see it when they open the app'**
  String announcementNoPhone(int count);

  /// No description provided for @announcementNoPhoneTag.
  ///
  /// In en, this message translates to:
  /// **'No phone reached'**
  String get announcementNoPhoneTag;

  /// No description provided for @announcementPushPending.
  ///
  /// In en, this message translates to:
  /// **'Sending the push…'**
  String get announcementPushPending;

  /// No description provided for @announcementRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind the {count} who haven\'t read'**
  String announcementRemind(int count);

  /// No description provided for @announcementRemindConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send the announcement again to the {count} people who haven\'t read it?'**
  String announcementRemindConfirm(int count);

  /// No description provided for @announcementReminderSent.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent'**
  String get announcementReminderSent;

  /// No description provided for @announcementReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders sent: {count} · last {date}'**
  String announcementReminders(int count, String date);

  /// No description provided for @changeLeave.
  ///
  /// In en, this message translates to:
  /// **'Change leave'**
  String get changeLeave;

  /// No description provided for @changeLeaveHelp.
  ///
  /// In en, this message translates to:
  /// **'Correct this approved leave. The balance is worked out again from the new type, dates and days. The employee is told.'**
  String get changeLeaveHelp;

  /// No description provided for @changeLeaveReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for the change (required)'**
  String get changeLeaveReason;

  /// No description provided for @cancelApprovedLeave.
  ///
  /// In en, this message translates to:
  /// **'Cancel this leave'**
  String get cancelApprovedLeave;

  /// No description provided for @cancelApprovedLeaveHelp.
  ///
  /// In en, this message translates to:
  /// **'The leave stops counting: its days go back to the balance and it no longer shows as leave on attendance. It stays on record as cancelled, and the employee is told.'**
  String get cancelApprovedLeaveHelp;

  /// No description provided for @leaveChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes after approval'**
  String get leaveChangesTitle;

  /// No description provided for @leaveChangedBy.
  ///
  /// In en, this message translates to:
  /// **'Changed by {name}'**
  String leaveChangedBy(String name);

  /// No description provided for @leaveCancelledBy.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {name}'**
  String leaveCancelledBy(String name);

  /// No description provided for @leaveWasBefore.
  ///
  /// In en, this message translates to:
  /// **'Was: {before}'**
  String leaveWasBefore(String before);

  /// No description provided for @absenceLeaveChangeThere.
  ///
  /// In en, this message translates to:
  /// **'This leave was made from a reported absence – change it on the absence page.'**
  String get absenceLeaveChangeThere;

  /// No description provided for @notifLeaveChangedByHr.
  ///
  /// In en, this message translates to:
  /// **'{name} changed your approved leave'**
  String notifLeaveChangedByHr(String name);

  /// No description provided for @notifLeaveCancelledByHr.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled your approved leave'**
  String notifLeaveCancelledByHr(String name);

  /// No description provided for @changeAbsenceDecision.
  ///
  /// In en, this message translates to:
  /// **'Change the decision'**
  String get changeAbsenceDecision;

  /// No description provided for @absenceChangeWarning.
  ///
  /// In en, this message translates to:
  /// **'This replaces the earlier decision (and the leave made from it). The employee is told.'**
  String get absenceChangeWarning;

  /// No description provided for @absenceEarlierDecisions.
  ///
  /// In en, this message translates to:
  /// **'Earlier decisions'**
  String get absenceEarlierDecisions;

  /// No description provided for @absenceChangedBy.
  ///
  /// In en, this message translates to:
  /// **'Changed by {name} {time}'**
  String absenceChangedBy(String name, String time);

  /// No description provided for @absenceWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather / roads'**
  String get absenceWeather;

  /// No description provided for @asExcusedLeave.
  ///
  /// In en, this message translates to:
  /// **'excused (not deducted)'**
  String get asExcusedLeave;

  /// No description provided for @loansTab.
  ///
  /// In en, this message translates to:
  /// **'Advances & loans'**
  String get loansTab;

  /// No description provided for @loanKindAdvance.
  ///
  /// In en, this message translates to:
  /// **'Salary advance'**
  String get loanKindAdvance;

  /// No description provided for @loanKindLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get loanKindLoan;

  /// No description provided for @loanKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other payment'**
  String get loanKindOther;

  /// No description provided for @loanStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GM approval'**
  String get loanStatusPending;

  /// No description provided for @loanStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected by the GM'**
  String get loanStatusRejected;

  /// No description provided for @loanStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get loanStatusCancelled;

  /// No description provided for @loanPaidOff.
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get loanPaidOff;

  /// No description provided for @loanFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Being repaid'**
  String get loanFilterActive;

  /// No description provided for @loanFilterClosed.
  ///
  /// In en, this message translates to:
  /// **'Rejected / cancelled'**
  String get loanFilterClosed;

  /// No description provided for @loanRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining {amount} SAR'**
  String loanRemaining(String amount);

  /// No description provided for @loanRepaid.
  ///
  /// In en, this message translates to:
  /// **'Repaid {amount} SAR'**
  String loanRepaid(String amount);

  /// No description provided for @loanPaymentsRange.
  ///
  /// In en, this message translates to:
  /// **'{count} payments · {from} – {to}'**
  String loanPaymentsRange(int count, String from, String to);

  /// No description provided for @loanDueInMonth.
  ///
  /// In en, this message translates to:
  /// **'Deducted in {month}: {amount} SAR'**
  String loanDueInMonth(String month, String amount);

  /// No description provided for @loanOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Still to repay: {amount} SAR'**
  String loanOutstanding(String amount);

  /// No description provided for @noLoans.
  ///
  /// In en, this message translates to:
  /// **'No advances or loans'**
  String get noLoans;

  /// No description provided for @loansWaitingForYou.
  ///
  /// In en, this message translates to:
  /// **'Advances & loans to approve ({count})'**
  String loansWaitingForYou(int count);

  /// No description provided for @loanApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve this advance / loan?'**
  String get loanApproveTitle;

  /// No description provided for @loanRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this advance / loan?'**
  String get loanRejectTitle;

  /// No description provided for @loanCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this advance / loan?'**
  String get loanCancelTitle;

  /// No description provided for @loanCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing more will be deducted; it stays on record.'**
  String get loanCancelBody;

  /// No description provided for @loanCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel advance / loan'**
  String get loanCancel;

  /// No description provided for @loanDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this advance / loan?'**
  String get loanDeleteTitle;

  /// No description provided for @loanNothingDeducted.
  ///
  /// In en, this message translates to:
  /// **'Nothing is deducted until a GM approves it.'**
  String get loanNothingDeducted;

  /// No description provided for @loanNotOwnApproval.
  ///
  /// In en, this message translates to:
  /// **'Another GM approves your own advance / loan.'**
  String get loanNotOwnApproval;

  /// No description provided for @loanReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get loanReason;

  /// No description provided for @loanReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rent, car repair (optional)'**
  String get loanReasonHint;

  /// No description provided for @loanDateGiven.
  ///
  /// In en, this message translates to:
  /// **'Date given'**
  String get loanDateGiven;

  /// No description provided for @loanProgress.
  ///
  /// In en, this message translates to:
  /// **'Repayment'**
  String get loanProgress;

  /// No description provided for @loanSchedule.
  ///
  /// In en, this message translates to:
  /// **'Repayment schedule'**
  String get loanSchedule;

  /// No description provided for @loanDeducted.
  ///
  /// In en, this message translates to:
  /// **'Deducted'**
  String get loanDeducted;

  /// No description provided for @loanThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month\'s payroll'**
  String get loanThisMonth;

  /// No description provided for @loanUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get loanUpcoming;

  /// No description provided for @loanScheduleTotal.
  ///
  /// In en, this message translates to:
  /// **'Payments total {total} of {amount} SAR'**
  String loanScheduleTotal(String total, String amount);

  /// No description provided for @loanScheduleOff.
  ///
  /// In en, this message translates to:
  /// **'{diff} SAR off'**
  String loanScheduleOff(String diff);

  /// No description provided for @loanHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get loanHistory;

  /// No description provided for @loanLogCreated.
  ///
  /// In en, this message translates to:
  /// **'Recorded by {name}'**
  String loanLogCreated(String name);

  /// No description provided for @loanLogChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed by {name}'**
  String loanLogChanged(String name);

  /// No description provided for @loanLogApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved by {name}'**
  String loanLogApproved(String name);

  /// No description provided for @loanLogRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected by {name}'**
  String loanLogRejected(String name);

  /// No description provided for @loanLogCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {name}'**
  String loanLogCancelled(String name);

  /// No description provided for @newLoan.
  ///
  /// In en, this message translates to:
  /// **'New advance / loan'**
  String get newLoan;

  /// No description provided for @editLoan.
  ///
  /// In en, this message translates to:
  /// **'Edit advance / loan'**
  String get editLoan;

  /// No description provided for @loanMonthlySalary.
  ///
  /// In en, this message translates to:
  /// **'Monthly salary {amount} SAR'**
  String loanMonthlySalary(String amount);

  /// No description provided for @loanOtherOpen.
  ///
  /// In en, this message translates to:
  /// **'Other advances / loans still open: {amount} SAR'**
  String loanOtherOpen(String amount);

  /// No description provided for @loanAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount given (SAR)'**
  String get loanAmountLabel;

  /// No description provided for @loanStartMonth.
  ///
  /// In en, this message translates to:
  /// **'First deduction'**
  String get loanStartMonth;

  /// No description provided for @loanPaymentsCount.
  ///
  /// In en, this message translates to:
  /// **'Number of payments'**
  String get loanPaymentsCount;

  /// No description provided for @loanSplitEqually.
  ///
  /// In en, this message translates to:
  /// **'Split equally'**
  String get loanSplitEqually;

  /// No description provided for @loanAddPayment.
  ///
  /// In en, this message translates to:
  /// **'Add a payment'**
  String get loanAddPayment;

  /// No description provided for @loanProblemNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get loanProblemNoAmount;

  /// No description provided for @loanProblemNoInstallments.
  ///
  /// In en, this message translates to:
  /// **'Add at least one payment'**
  String get loanProblemNoInstallments;

  /// No description provided for @loanProblemZero.
  ///
  /// In en, this message translates to:
  /// **'Every payment needs an amount'**
  String get loanProblemZero;

  /// No description provided for @loanProblemSameMonth.
  ///
  /// In en, this message translates to:
  /// **'Two payments in the same month'**
  String get loanProblemSameMonth;

  /// No description provided for @loanProblemTotal.
  ///
  /// In en, this message translates to:
  /// **'The payments must add up to the amount'**
  String get loanProblemTotal;

  /// No description provided for @loanNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'A GM must approve it before anything is deducted from the salary.'**
  String get loanNeedsApproval;

  /// No description provided for @loanChangeNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'Saving a change sends it back to a GM for approval; deductions stop until then.'**
  String get loanChangeNeedsApproval;

  /// No description provided for @notifLoanRequested.
  ///
  /// In en, this message translates to:
  /// **'{name} asks you to approve {employee}\'s {kind} of {amount} SAR'**
  String notifLoanRequested(
    String name,
    String employee,
    String kind,
    String amount,
  );

  /// No description provided for @notifLoanApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved {employee}\'s {kind} of {amount} SAR'**
  String notifLoanApproved(
    String name,
    String employee,
    String kind,
    String amount,
  );

  /// No description provided for @notifLoanRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} rejected {employee}\'s {kind} of {amount} SAR'**
  String notifLoanRejected(
    String name,
    String employee,
    String kind,
    String amount,
  );

  /// No description provided for @archivedUsers.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedUsers;

  /// No description provided for @archivedUser.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedUser;

  /// No description provided for @archiveUser.
  ///
  /// In en, this message translates to:
  /// **'Archive user'**
  String get archiveUser;

  /// No description provided for @restoreUser.
  ///
  /// In en, this message translates to:
  /// **'Restore from archive'**
  String get restoreUser;

  /// No description provided for @archiveUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}?'**
  String archiveUserTitle(String name);

  /// No description provided for @archiveUserBody.
  ///
  /// In en, this message translates to:
  /// **'For someone who left the company. The account is deactivated (they can\'t sign in) and they no longer show anywhere in the app, the Users list included — only under its \"Archived\" chip. Their visits, attendance, leave and other records stay in the history. You can restore them later.'**
  String get archiveUserBody;

  /// No description provided for @restoreUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}?'**
  String restoreUserTitle(String name);

  /// No description provided for @restoreUserBody.
  ///
  /// In en, this message translates to:
  /// **'They come back to the Users list, still inactive. Switch Active on and save if they should use the app again.'**
  String get restoreUserBody;

  /// No description provided for @userArchived.
  ///
  /// In en, this message translates to:
  /// **'User archived'**
  String get userArchived;

  /// No description provided for @userRestored.
  ///
  /// In en, this message translates to:
  /// **'User restored – still inactive'**
  String get userRestored;

  /// No description provided for @archivedOn.
  ///
  /// In en, this message translates to:
  /// **'Archived on {date}'**
  String archivedOn(String date);

  /// No description provided for @archivedByName.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String archivedByName(String name);

  /// No description provided for @archivedUserNote.
  ///
  /// In en, this message translates to:
  /// **'Restore to change Active'**
  String get archivedUserNote;

  /// No description provided for @userLogArchived.
  ///
  /// In en, this message translates to:
  /// **'{actor} archived {target}'**
  String userLogArchived(String actor, String target);

  /// No description provided for @userLogRestored.
  ///
  /// In en, this message translates to:
  /// **'{actor} restored {target} from the archive'**
  String userLogRestored(String actor, String target);

  /// No description provided for @odooPage.
  ///
  /// In en, this message translates to:
  /// **'Odoo'**
  String get odooPage;

  /// No description provided for @odooReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Read only: nothing is changed in Odoo or in the CRM'**
  String get odooReadOnlyNote;

  /// No description provided for @odooMatchRules.
  ///
  /// In en, this message translates to:
  /// **'Matched in this order: Name → Tax ID → CR → Phone. When a step finds several clients, the next step chooses among them.'**
  String get odooMatchRules;

  /// No description provided for @odooCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check matches'**
  String get odooCheckNow;

  /// No description provided for @odooChecking.
  ///
  /// In en, this message translates to:
  /// **'Reading Odoo and the CRM clients…'**
  String get odooChecking;

  /// No description provided for @odooNoReport.
  ///
  /// In en, this message translates to:
  /// **'No check yet. Read the Odoo contacts and match them with the CRM clients.'**
  String get odooNoReport;

  /// No description provided for @odooLastChecked.
  ///
  /// In en, this message translates to:
  /// **'Last checked {when}'**
  String odooLastChecked(String when);

  /// No description provided for @odooFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read Odoo: {error}'**
  String odooFailed(String error);

  /// No description provided for @odooContacts.
  ///
  /// In en, this message translates to:
  /// **'Odoo contacts'**
  String get odooContacts;

  /// No description provided for @odooCrmClients.
  ///
  /// In en, this message translates to:
  /// **'CRM clients'**
  String get odooCrmClients;

  /// No description provided for @odooCompared.
  ///
  /// In en, this message translates to:
  /// **'Compared (of {total} in Odoo)'**
  String odooCompared(int total);

  /// No description provided for @odooAllClients.
  ///
  /// In en, this message translates to:
  /// **'All clients'**
  String get odooAllClients;

  /// No description provided for @odooMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get odooMatched;

  /// No description provided for @odooSeveral.
  ///
  /// In en, this message translates to:
  /// **'Several possible'**
  String get odooSeveral;

  /// No description provided for @odooNotMatched.
  ///
  /// In en, this message translates to:
  /// **'Not matched'**
  String get odooNotMatched;

  /// No description provided for @odooCustomers.
  ///
  /// In en, this message translates to:
  /// **'of them customers'**
  String get odooCustomers;

  /// No description provided for @odooMatchedBySeveral.
  ///
  /// In en, this message translates to:
  /// **'matched by more than one Odoo contact'**
  String get odooMatchedBySeveral;

  /// No description provided for @odooLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Left out: {archived} archived, {oldCompany} of \"DONT USE - SC\", {children} child contacts'**
  String odooLeftOut(int archived, int oldCompany, int children);

  /// No description provided for @odooStepName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get odooStepName;

  /// No description provided for @odooStepVat.
  ///
  /// In en, this message translates to:
  /// **'Tax ID'**
  String get odooStepVat;

  /// No description provided for @odooStepCr.
  ///
  /// In en, this message translates to:
  /// **'CR'**
  String get odooStepCr;

  /// No description provided for @odooStepPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get odooStepPhone;

  /// No description provided for @odooFilterDifferences.
  ///
  /// In en, this message translates to:
  /// **'Different Tax ID / CR'**
  String get odooFilterDifferences;

  /// No description provided for @odooTabMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched ({n})'**
  String odooTabMatched(int n);

  /// No description provided for @odooTabSeveral.
  ///
  /// In en, this message translates to:
  /// **'Several possible ({n})'**
  String odooTabSeveral(int n);

  /// No description provided for @odooTabOdooOnly.
  ///
  /// In en, this message translates to:
  /// **'In Odoo, not in the CRM ({n})'**
  String odooTabOdooOnly(int n);

  /// No description provided for @odooTabCrmOnly.
  ///
  /// In en, this message translates to:
  /// **'In the CRM, not in Odoo ({n})'**
  String odooTabCrmOnly(int n);

  /// No description provided for @odooMatchedBy.
  ///
  /// In en, this message translates to:
  /// **'Matched by {steps}'**
  String odooMatchedBy(String steps);

  /// No description provided for @odooDiffers.
  ///
  /// In en, this message translates to:
  /// **'{what} differs'**
  String odooDiffers(String what);

  /// No description provided for @odooSharedWith.
  ///
  /// In en, this message translates to:
  /// **'+{n} other Odoo contacts on this client'**
  String odooSharedWith(int n);

  /// No description provided for @odooPossible.
  ///
  /// In en, this message translates to:
  /// **'{n} possible clients'**
  String odooPossible(int n);

  /// No description provided for @odooNotCustomer.
  ///
  /// In en, this message translates to:
  /// **'Not a customer in Odoo'**
  String get odooNotCustomer;

  /// No description provided for @odooShowingFirst.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}. Search to narrow.'**
  String odooShowingFirst(int shown, int total);

  /// No description provided for @odooSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name, Tax ID, CR, phone'**
  String get odooSearch;

  /// No description provided for @odooSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Added in the app'**
  String get odooSourceManual;

  /// No description provided for @odooSourceImport.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get odooSourceImport;

  /// No description provided for @odooHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get odooHidden;

  /// No description provided for @odooBalanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String odooBalanceAfter(String amount);

  /// No description provided for @odooByDecor.
  ///
  /// In en, this message translates to:
  /// **'By decor'**
  String get odooByDecor;

  /// No description provided for @odooByMonth.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get odooByMonth;

  /// No description provided for @odooByProduct.
  ///
  /// In en, this message translates to:
  /// **'By product'**
  String get odooByProduct;

  /// No description provided for @odooClientTile.
  ///
  /// In en, this message translates to:
  /// **'Odoo: quotations, orders, statement'**
  String get odooClientTile;

  /// No description provided for @odooClientTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visible only to you for now'**
  String get odooClientTileSubtitle;

  /// No description provided for @odooClosingBalance.
  ///
  /// In en, this message translates to:
  /// **'Closing balance {amount}'**
  String odooClosingBalance(String amount);

  /// No description provided for @odooColBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get odooColBalance;

  /// No description provided for @odooColCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get odooColCredit;

  /// No description provided for @odooColDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get odooColDate;

  /// No description provided for @odooColDebit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get odooColDebit;

  /// No description provided for @odooColDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get odooColDue;

  /// No description provided for @odooColEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get odooColEntry;

  /// No description provided for @odooColLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get odooColLabel;

  /// No description provided for @odooColOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get odooColOpen;

  /// No description provided for @odooCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get odooCompany;

  /// No description provided for @odooContactsLinked.
  ///
  /// In en, this message translates to:
  /// **'Odoo contact: {names}'**
  String odooContactsLinked(String names);

  /// No description provided for @odooCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get odooCopied;

  /// No description provided for @odooCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get odooCopy;

  /// No description provided for @odooCreditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get odooCreditLimit;

  /// No description provided for @odooCreditTotal.
  ///
  /// In en, this message translates to:
  /// **'Credit {amount}'**
  String odooCreditTotal(String amount);

  /// No description provided for @odooCustomDates.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get odooCustomDates;

  /// No description provided for @odooCustomerRef.
  ///
  /// In en, this message translates to:
  /// **'Customer reference: {ref}'**
  String odooCustomerRef(String ref);

  /// No description provided for @odooDebitTotal.
  ///
  /// In en, this message translates to:
  /// **'Debit {amount}'**
  String odooDebitTotal(String amount);

  /// No description provided for @odooDecor.
  ///
  /// In en, this message translates to:
  /// **'Decor'**
  String get odooDecor;

  /// No description provided for @odooDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get odooDelivered;

  /// No description provided for @odooDeliveredQty.
  ///
  /// In en, this message translates to:
  /// **'{qty} delivered'**
  String odooDeliveredQty(String qty);

  /// No description provided for @odooDiscount.
  ///
  /// In en, this message translates to:
  /// **'{pct}% discount'**
  String odooDiscount(String pct);

  /// No description provided for @odooDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get odooDue;

  /// No description provided for @odooDueOn.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String odooDueOn(String date);

  /// No description provided for @odooEmptyQuotation.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get odooEmptyQuotation;

  /// No description provided for @odooInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get odooInvoiced;

  /// No description provided for @odooLast12Months.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get odooLast12Months;

  /// No description provided for @odooLastOrder.
  ///
  /// In en, this message translates to:
  /// **'Last order'**
  String get odooLastOrder;

  /// No description provided for @odooLastSold.
  ///
  /// In en, this message translates to:
  /// **'last {date}'**
  String odooLastSold(String date);

  /// No description provided for @odooLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get odooLines;

  /// No description provided for @odooLinksNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet. Saving links each matched CRM client to its Odoo contact(s); nothing changes in Odoo or on the clients.'**
  String get odooLinksNotSaved;

  /// No description provided for @odooLinksSaved.
  ///
  /// In en, this message translates to:
  /// **'Odoo ids saved for {n} clients'**
  String odooLinksSaved(int n);

  /// No description provided for @odooLinksSavedAt.
  ///
  /// In en, this message translates to:
  /// **'{n} clients linked {when}'**
  String odooLinksSavedAt(int n, String when);

  /// No description provided for @odooLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Odoo ids of the matched clients'**
  String get odooLinksTitle;

  /// No description provided for @odooNoDecor.
  ///
  /// In en, this message translates to:
  /// **'No decor (accessories)'**
  String get odooNoDecor;

  /// No description provided for @odooNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries'**
  String get odooNoEntries;

  /// No description provided for @odooNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No sales orders'**
  String get odooNoOrders;

  /// No description provided for @odooNoQuotations.
  ///
  /// In en, this message translates to:
  /// **'No quotations'**
  String get odooNoQuotations;

  /// No description provided for @odooNoSales.
  ///
  /// In en, this message translates to:
  /// **'No sales'**
  String get odooNoSales;

  /// No description provided for @odooNotDelivered.
  ///
  /// In en, this message translates to:
  /// **'Not delivered'**
  String get odooNotDelivered;

  /// No description provided for @odooNotLinked.
  ///
  /// In en, this message translates to:
  /// **'This client isn\'t linked to Odoo yet. Check the matches on the Odoo page and save the Odoo ids.'**
  String get odooNotLinked;

  /// No description provided for @odooOpenAmount.
  ///
  /// In en, this message translates to:
  /// **'open {amount}'**
  String odooOpenAmount(String amount);

  /// No description provided for @odooOpenItemsOnly.
  ///
  /// In en, this message translates to:
  /// **'Open items only'**
  String get odooOpenItemsOnly;

  /// No description provided for @odooOpenTotal.
  ///
  /// In en, this message translates to:
  /// **'Open {amount}'**
  String odooOpenTotal(String amount);

  /// No description provided for @odooOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance {amount}'**
  String odooOpeningBalance(String amount);

  /// No description provided for @odooOrdersCount.
  ///
  /// In en, this message translates to:
  /// **'{n} orders'**
  String odooOrdersCount(int n);

  /// No description provided for @odooOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get odooOverdue;

  /// No description provided for @odooPartlyDelivered.
  ///
  /// In en, this message translates to:
  /// **'Partly delivered'**
  String get odooPartlyDelivered;

  /// No description provided for @odooPaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get odooPaymentTerms;

  /// No description provided for @odooProductsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} products'**
  String odooProductsCount(int n);

  /// No description provided for @odooReadAgain.
  ///
  /// In en, this message translates to:
  /// **'Read again from Odoo'**
  String get odooReadAgain;

  /// No description provided for @odooReadAt.
  ///
  /// In en, this message translates to:
  /// **'Read from Odoo {when}'**
  String odooReadAt(String when);

  /// No description provided for @odooReadingClient.
  ///
  /// In en, this message translates to:
  /// **'Reading this client from Odoo…'**
  String get odooReadingClient;

  /// No description provided for @odooSalesTotal.
  ///
  /// In en, this message translates to:
  /// **'Sales {amount} (excl. VAT)'**
  String odooSalesTotal(String amount);

  /// No description provided for @odooSalesUntaxed.
  ///
  /// In en, this message translates to:
  /// **'Sales (excl. VAT)'**
  String get odooSalesUntaxed;

  /// No description provided for @odooSaveLinks.
  ///
  /// In en, this message translates to:
  /// **'Save Odoo ids'**
  String get odooSaveLinks;

  /// No description provided for @odooSaveLinksConfirm.
  ///
  /// In en, this message translates to:
  /// **'Link {n} CRM clients to their Odoo contacts? Nothing changes in Odoo or on the clients; you can run it again after a new check.'**
  String odooSaveLinksConfirm(int n);

  /// No description provided for @odooSearchOrders.
  ///
  /// In en, this message translates to:
  /// **'Search order number, product'**
  String get odooSearchOrders;

  /// No description provided for @odooSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search product, code, colour'**
  String get odooSearchProducts;

  /// No description provided for @odooShowCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled ({n})'**
  String odooShowCancelled(int n);

  /// No description provided for @odooShowEmptyQuotations.
  ///
  /// In en, this message translates to:
  /// **'Empty quotations ({n})'**
  String odooShowEmptyQuotations(int n);

  /// No description provided for @odooStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get odooStateCancelled;

  /// No description provided for @odooStateOrder.
  ///
  /// In en, this message translates to:
  /// **'Sales order'**
  String get odooStateOrder;

  /// No description provided for @odooStateQuotation.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get odooStateQuotation;

  /// No description provided for @odooStateSent.
  ///
  /// In en, this message translates to:
  /// **'Quotation sent'**
  String get odooStateSent;

  /// No description provided for @odooTabOrders.
  ///
  /// In en, this message translates to:
  /// **'Sales orders ({n})'**
  String odooTabOrders(int n);

  /// No description provided for @odooTabQuotations.
  ///
  /// In en, this message translates to:
  /// **'Quotations ({n})'**
  String odooTabQuotations(int n);

  /// No description provided for @odooTabSalesHistory.
  ///
  /// In en, this message translates to:
  /// **'Sales history'**
  String get odooTabSalesHistory;

  /// No description provided for @odooTabStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get odooTabStatement;

  /// No description provided for @odooThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get odooThisYear;

  /// No description provided for @odooToInvoice.
  ///
  /// In en, this message translates to:
  /// **'To invoice'**
  String get odooToInvoice;

  /// No description provided for @odooToInvoiceCount.
  ///
  /// In en, this message translates to:
  /// **'To invoice ({n})'**
  String odooToInvoiceCount(int n);

  /// No description provided for @odooTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get odooTotal;

  /// No description provided for @odooUntaxed.
  ///
  /// In en, this message translates to:
  /// **'Untaxed'**
  String get odooUntaxed;

  /// No description provided for @odooUpselling.
  ///
  /// In en, this message translates to:
  /// **'Upselling'**
  String get odooUpselling;

  /// No description provided for @odooValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String odooValidUntil(String date);

  /// No description provided for @odooVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get odooVat;

  /// No description provided for @odooWebhookHelp.
  ///
  /// In en, this message translates to:
  /// **'In Odoo, an automation rule on sales orders, invoices and payments (on create and update) with the action \"Send Webhook Notification\" to this address tells the CRM which client changed. Keep the address secret.'**
  String get odooWebhookHelp;

  /// No description provided for @odooWebhookNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing received yet'**
  String get odooWebhookNone;

  /// No description provided for @odooWebhookReceived.
  ///
  /// In en, this message translates to:
  /// **'{n} received, last {when} ({model})'**
  String odooWebhookReceived(String model, int n, String when);

  /// No description provided for @odooWebhookShow.
  ///
  /// In en, this message translates to:
  /// **'Show address'**
  String get odooWebhookShow;

  /// No description provided for @odooWebhookTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates from Odoo (webhook)'**
  String get odooWebhookTitle;

  /// No description provided for @odooColItem.
  ///
  /// In en, this message translates to:
  /// **'Item description'**
  String get odooColItem;

  /// No description provided for @odooColQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get odooColQty;

  /// No description provided for @odooColPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get odooColPrice;

  /// No description provided for @odooColDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get odooColDiscount;

  /// No description provided for @odooColTotalValue.
  ///
  /// In en, this message translates to:
  /// **'Total value'**
  String get odooColTotalValue;

  /// No description provided for @odooSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get odooSharePdf;

  /// No description provided for @odooNoPdfYet.
  ///
  /// In en, this message translates to:
  /// **'Odoo has no PDF link for this one yet: it appears once it\'s shared or sent from Odoo.'**
  String get odooNoPdfYet;

  /// No description provided for @odooStatementPdf.
  ///
  /// In en, this message translates to:
  /// **'Statement PDF'**
  String get odooStatementPdf;

  /// No description provided for @odooStJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get odooStJournal;

  /// No description provided for @odooStDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get odooStDueDate;

  /// No description provided for @odooStMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching'**
  String get odooStMatching;

  /// No description provided for @odooStTaxId.
  ///
  /// In en, this message translates to:
  /// **'VAT No.'**
  String get odooStTaxId;

  /// No description provided for @odooStPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get odooStPartner;

  /// No description provided for @odooStPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get odooStPeriod;

  /// No description provided for @odooStCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get odooStCurrency;

  /// No description provided for @odooStatementTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement of account'**
  String get odooStatementTitle;

  /// No description provided for @odooStatementAllEntries.
  ///
  /// In en, this message translates to:
  /// **'All entries'**
  String get odooStatementAllEntries;

  /// No description provided for @odooStatementPeriod.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String odooStatementPeriod(String from, String to);

  /// No description provided for @odooPrintedOn.
  ///
  /// In en, this message translates to:
  /// **'Printed on {date}'**
  String odooPrintedOn(String date);

  /// No description provided for @odooOpeningBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get odooOpeningBalanceLabel;

  /// No description provided for @odooClosingBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get odooClosingBalanceLabel;

  /// No description provided for @odooTabAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get odooTabAnalytics;

  /// No description provided for @anMonthly.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get anMonthly;

  /// No description provided for @anFunnel.
  ///
  /// In en, this message translates to:
  /// **'From visit to order'**
  String get anFunnel;

  /// No description provided for @anRhythm.
  ///
  /// In en, this message translates to:
  /// **'Ordering rhythm vs visits'**
  String get anRhythm;

  /// No description provided for @anVisitors.
  ///
  /// In en, this message translates to:
  /// **'Visits by salesperson'**
  String get anVisitors;

  /// No description provided for @anTopSold.
  ///
  /// In en, this message translates to:
  /// **'Top sold'**
  String get anTopSold;

  /// No description provided for @anProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get anProducts;

  /// No description provided for @anColours.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get anColours;

  /// No description provided for @anPeriodNote.
  ///
  /// In en, this message translates to:
  /// **'{period} · a visit is productive when a quotation or order follows within {days} days · amounts excl. VAT'**
  String anPeriodNote(String period, int days);

  /// No description provided for @anDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String anDays(int n);

  /// No description provided for @anOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get anOrders;

  /// No description provided for @anQuotations.
  ///
  /// In en, this message translates to:
  /// **'Quotations'**
  String get anQuotations;

  /// No description provided for @anQuotesValue.
  ///
  /// In en, this message translates to:
  /// **'from {n} quotations ({value})'**
  String anQuotesValue(int n, String value);

  /// No description provided for @anQuoteToOrder.
  ///
  /// In en, this message translates to:
  /// **'Quotation → order'**
  String get anQuoteToOrder;

  /// No description provided for @anVisitsCalls.
  ///
  /// In en, this message translates to:
  /// **'Visits + calls'**
  String get anVisitsCalls;

  /// No description provided for @anProductiveVisits.
  ///
  /// In en, this message translates to:
  /// **'Productive visits'**
  String get anProductiveVisits;

  /// No description provided for @anOfVisits.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} visits'**
  String anOfVisits(int n, int total);

  /// No description provided for @anSalesPerVisit.
  ///
  /// In en, this message translates to:
  /// **'Sales per visit'**
  String get anSalesPerVisit;

  /// No description provided for @anHintLate.
  ///
  /// In en, this message translates to:
  /// **'Usually orders every {gap} days, but the last order was {days} days ago — worth a visit or a call.'**
  String anHintLate(int gap, int days);

  /// No description provided for @anHintVisitLess.
  ///
  /// In en, this message translates to:
  /// **'Visited about every {visit} days, while they order about every {order} days.'**
  String anHintVisitLess(int visit, int order);

  /// No description provided for @anHintLowProductive.
  ///
  /// In en, this message translates to:
  /// **'{n} visits in this period, but few were followed by a quotation or order.'**
  String anHintLowProductive(int n);

  /// No description provided for @anHintNoVisits.
  ///
  /// In en, this message translates to:
  /// **'{n} orders in this period without any visit.'**
  String anHintNoVisits(int n);

  /// No description provided for @anHintOpenQuotes.
  ///
  /// In en, this message translates to:
  /// **'{n} quotations still open — follow them up.'**
  String anHintOpenQuotes(int n);

  /// No description provided for @anQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quoted ({n})'**
  String anQuoted(int n);

  /// No description provided for @anSold.
  ///
  /// In en, this message translates to:
  /// **'Sold ({n})'**
  String anSold(int n);

  /// No description provided for @anVisitsN.
  ///
  /// In en, this message translates to:
  /// **'{n} visits'**
  String anVisitsN(int n);

  /// No description provided for @anCallsN.
  ///
  /// In en, this message translates to:
  /// **'{n} calls'**
  String anCallsN(int n);

  /// No description provided for @anLegendQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quoted'**
  String get anLegendQuoted;

  /// No description provided for @anLegendSold.
  ///
  /// In en, this message translates to:
  /// **'Sold (confirmed orders)'**
  String get anLegendSold;

  /// No description provided for @anLegendVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get anLegendVisits;

  /// No description provided for @anLegendCalls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get anLegendCalls;

  /// No description provided for @anCancelled.
  ///
  /// In en, this message translates to:
  /// **'{n} cancelled'**
  String anCancelled(int n);

  /// No description provided for @anOpenQuotes.
  ///
  /// In en, this message translates to:
  /// **'{n} still open'**
  String anOpenQuotes(int n);

  /// No description provided for @anVisitsPerOrder.
  ///
  /// In en, this message translates to:
  /// **'{n} visits per order'**
  String anVisitsPerOrder(String n);

  /// No description provided for @anOrdersEvery.
  ///
  /// In en, this message translates to:
  /// **'Orders every'**
  String get anOrdersEvery;

  /// No description provided for @anVisitedEvery.
  ///
  /// In en, this message translates to:
  /// **'Visited every'**
  String get anVisitedEvery;

  /// No description provided for @anVisitToOrder.
  ///
  /// In en, this message translates to:
  /// **'From a visit to the next order: {days}'**
  String anVisitToOrder(String days);

  /// No description provided for @anLastOrderAgo.
  ///
  /// In en, this message translates to:
  /// **'Last order {date} ({days} days ago)'**
  String anLastOrderAgo(String date, int days);

  /// No description provided for @anRhythmNote.
  ///
  /// In en, this message translates to:
  /// **'Typical (median) gaps over all time; visit → order within the period.'**
  String get anRhythmNote;

  /// No description provided for @anUnknownPerson.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get anUnknownPerson;

  /// No description provided for @anVisitorLine.
  ///
  /// In en, this message translates to:
  /// **'{visits} visits · {productive} productive ({pct})'**
  String anVisitorLine(int visits, int productive, String pct);

  /// No description provided for @anMoreRows.
  ///
  /// In en, this message translates to:
  /// **'+{n} more'**
  String anMoreRows(int n);

  /// No description provided for @anChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Arrows compare with the same length of time just before.'**
  String get anChangeNote;

  /// No description provided for @anNew.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get anNew;

  /// No description provided for @anDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get anDashboardTitle;

  /// No description provided for @anReadOdooAgain.
  ///
  /// In en, this message translates to:
  /// **'Read Odoo again (about 1 minute)'**
  String get anReadOdooAgain;

  /// No description provided for @anReadingOdoo.
  ///
  /// In en, this message translates to:
  /// **'Reading sales from Odoo… the first time takes about a minute.'**
  String get anReadingOdoo;

  /// No description provided for @anNoSalesperson.
  ///
  /// In en, this message translates to:
  /// **'No salesperson'**
  String get anNoSalesperson;

  /// No description provided for @anThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get anThisMonth;

  /// No description provided for @anLast3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get anLast3Months;

  /// No description provided for @anPeoplePicked.
  ///
  /// In en, this message translates to:
  /// **'{n} salespeople'**
  String anPeoplePicked(int n);

  /// No description provided for @anDashboardNote.
  ///
  /// In en, this message translates to:
  /// **'sales counted for the client\'s current salesperson and main location · a visit is productive when a quotation or order follows within {days} days · amounts excl. VAT'**
  String anDashboardNote(int days);

  /// No description provided for @anUnlinkedLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Odoo customers not linked to a CRM client are left out'**
  String get anUnlinkedLeftOut;

  /// No description provided for @anUnlinkedIncluded.
  ///
  /// In en, this message translates to:
  /// **'includes {amount} from Odoo customers not linked to a CRM client'**
  String anUnlinkedIncluded(String amount);

  /// No description provided for @anProductsFrom.
  ///
  /// In en, this message translates to:
  /// **'Product sums are kept for 24 months: shown from {date}.'**
  String anProductsFrom(String date);

  /// No description provided for @anLateTitle.
  ///
  /// In en, this message translates to:
  /// **'Late to order ({n})'**
  String anLateTitle(int n);

  /// No description provided for @anLateHelp.
  ///
  /// In en, this message translates to:
  /// **'Ordered 3+ times; the last order is now well past their usual gap. Most valuable first.'**
  String get anLateHelp;

  /// No description provided for @anLateLine.
  ///
  /// In en, this message translates to:
  /// **'usually every {gap} days · last order {days} days ago · {amount} in 12 months'**
  String anLateLine(int gap, int days, String amount);

  /// No description provided for @anVisitedNotBuyingTitle.
  ///
  /// In en, this message translates to:
  /// **'Visited, not buying ({n})'**
  String anVisitedNotBuyingTitle(int n);

  /// No description provided for @anVisitedNotBuyingHelp.
  ///
  /// In en, this message translates to:
  /// **'{n}+ visits in the period and no quotation or order.'**
  String anVisitedNotBuyingHelp(int n);

  /// No description provided for @anBuyingNotVisitedTitle.
  ///
  /// In en, this message translates to:
  /// **'Buying, not visited ({n})'**
  String anBuyingNotVisitedTitle(int n);

  /// No description provided for @anBuyingNotVisitedHelp.
  ///
  /// In en, this message translates to:
  /// **'Bought in the period, no visit or call in the last {days} days.'**
  String anBuyingNotVisitedHelp(int days);

  /// No description provided for @anNeverVisited.
  ///
  /// In en, this message translates to:
  /// **'never visited'**
  String get anNeverVisited;

  /// No description provided for @anLastVisit.
  ///
  /// In en, this message translates to:
  /// **'last visit {date}'**
  String anLastVisit(String date);

  /// No description provided for @anOpenQuotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open quotations ({n})'**
  String anOpenQuotesTitle(int n);

  /// No description provided for @anOpenQuotesHelp.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed or cancelled yet (last 12 months), biggest first.'**
  String get anOpenQuotesHelp;

  /// No description provided for @anDaysOld.
  ///
  /// In en, this message translates to:
  /// **'{n} days old'**
  String anDaysOld(int n);

  /// No description provided for @anBuyingClients.
  ///
  /// In en, this message translates to:
  /// **'Clients buying'**
  String get anBuyingClients;

  /// No description provided for @anVisitedClients.
  ///
  /// In en, this message translates to:
  /// **'Clients visited'**
  String get anVisitedClients;

  /// No description provided for @anBySalesperson.
  ///
  /// In en, this message translates to:
  /// **'By salesperson'**
  String get anBySalesperson;

  /// No description provided for @anByRegion.
  ///
  /// In en, this message translates to:
  /// **'By region'**
  String get anByRegion;

  /// No description provided for @anLateShort.
  ///
  /// In en, this message translates to:
  /// **'Late to order'**
  String get anLateShort;

  /// No description provided for @anPeopleNote.
  ///
  /// In en, this message translates to:
  /// **'Sales, visits and calls of each salesperson\'s current clients (by anyone). Tap a row to see only that person.'**
  String get anPeopleNote;

  /// No description provided for @anNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get anNoLocation;

  /// No description provided for @anRegionLine.
  ///
  /// In en, this message translates to:
  /// **'{orders} orders · {buying} of {clients} clients buying · {visits} visits + {calls} calls'**
  String anRegionLine(
    int orders,
    int buying,
    int clients,
    int visits,
    int calls,
  );

  /// No description provided for @anNothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here.'**
  String get anNothingHere;

  /// No description provided for @anShowFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get anShowFewer;

  /// No description provided for @anShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({n})'**
  String anShowAll(int n);

  /// No description provided for @odooAnalyticsTile.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get odooAnalyticsTile;

  /// No description provided for @searchGroupPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get searchGroupPages;

  /// No description provided for @searchGroupPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get searchGroupPeople;

  /// No description provided for @globalSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search pages, clients, people…'**
  String get globalSearchHint;

  /// No description provided for @globalSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search (Ctrl+K)'**
  String get globalSearchTooltip;

  /// No description provided for @workspaceFieldSales.
  ///
  /// In en, this message translates to:
  /// **'Field sales'**
  String get workspaceFieldSales;

  /// No description provided for @workspacePeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get workspacePeople;

  /// No description provided for @workspaceSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get workspaceSales;

  /// No description provided for @erpThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get erpThisMonth;

  /// No description provided for @erpColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get erpColumns;

  /// No description provided for @erpExportExcel.
  ///
  /// In en, this message translates to:
  /// **'Download as Excel'**
  String get erpExportExcel;

  /// No description provided for @erpRowCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 row} other{{n} rows}}'**
  String erpRowCount(int n);

  /// No description provided for @erpTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get erpTotal;

  /// No description provided for @erpShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show {n} more'**
  String erpShowMore(int n);

  /// No description provided for @erpTabLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get erpTabLines;

  /// No description provided for @erpTabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get erpTabDetails;

  /// No description provided for @erpColNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get erpColNumber;

  /// No description provided for @erpColSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Salesperson'**
  String get erpColSalesperson;

  /// No description provided for @erpColContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get erpColContact;

  /// No description provided for @erpColStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get erpColStatus;

  /// No description provided for @erpColValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get erpColValidUntil;

  /// No description provided for @erpFieldOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get erpFieldOrderDate;

  /// No description provided for @erpFieldCustomerRef.
  ///
  /// In en, this message translates to:
  /// **'Customer reference'**
  String get erpFieldCustomerRef;

  /// No description provided for @erpFieldInvoiceStatus.
  ///
  /// In en, this message translates to:
  /// **'Invoicing'**
  String get erpFieldInvoiceStatus;

  /// No description provided for @erpFieldDeliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get erpFieldDeliveryStatus;

  /// No description provided for @erpAllCompanies.
  ///
  /// In en, this message translates to:
  /// **'Both companies'**
  String get erpAllCompanies;

  /// No description provided for @erpArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get erpArchived;

  /// No description provided for @erpArchivedCount.
  ///
  /// In en, this message translates to:
  /// **'Archived ({n})'**
  String erpArchivedCount(int n);

  /// No description provided for @erpBuyerLine.
  ///
  /// In en, this message translates to:
  /// **'Bought in {months, plural, =1{1 month} other{{months} months}} · last {last}'**
  String erpBuyerLine(int months, String last);

  /// No description provided for @erpBuyers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get erpBuyers;

  /// No description provided for @erpByMonth.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get erpByMonth;

  /// No description provided for @erpColBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get erpColBarcode;

  /// No description provided for @erpColBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get erpColBrand;

  /// No description provided for @erpColCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get erpColCategory;

  /// No description provided for @erpColColor.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get erpColColor;

  /// No description provided for @erpColInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get erpColInStock;

  /// No description provided for @erpColProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get erpColProduct;

  /// No description provided for @erpColProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get erpColProducts;

  /// No description provided for @erpColRef.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get erpColRef;

  /// No description provided for @erpColUom.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get erpColUom;

  /// No description provided for @erpCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get erpCost;

  /// No description provided for @erpDecorLine.
  ///
  /// In en, this message translates to:
  /// **'{products} products · {inStock} in stock'**
  String erpDecorLine(int products, int inStock);

  /// No description provided for @erpForecast.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get erpForecast;

  /// No description provided for @erpFree.
  ///
  /// In en, this message translates to:
  /// **'Free to use'**
  String get erpFree;

  /// No description provided for @erpFreeOf.
  ///
  /// In en, this message translates to:
  /// **'Free to use: {qty} {uom}'**
  String erpFreeOf(String qty, String uom);

  /// No description provided for @erpInStockCount.
  ///
  /// In en, this message translates to:
  /// **'In stock ({n})'**
  String erpInStockCount(int n);

  /// No description provided for @erpIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get erpIncoming;

  /// No description provided for @erpIncomingCount.
  ///
  /// In en, this message translates to:
  /// **'Incoming ({n})'**
  String erpIncomingCount(int n);

  /// No description provided for @erpIncomingQty.
  ///
  /// In en, this message translates to:
  /// **'Incoming {qty}'**
  String erpIncomingQty(String qty);

  /// No description provided for @erpLoadingSales.
  ///
  /// In en, this message translates to:
  /// **'Loading sales…'**
  String get erpLoadingSales;

  /// No description provided for @erpNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products'**
  String get erpNoProducts;

  /// No description provided for @erpNoSales24.
  ///
  /// In en, this message translates to:
  /// **'No sales in the last 24 months'**
  String get erpNoSales24;

  /// No description provided for @erpNoStock.
  ///
  /// In en, this message translates to:
  /// **'No stock in any warehouse'**
  String get erpNoStock;

  /// No description provided for @erpNotForSale.
  ///
  /// In en, this message translates to:
  /// **'Not for sale'**
  String get erpNotForSale;

  /// No description provided for @erpNotForSaleCount.
  ///
  /// In en, this message translates to:
  /// **'Not for sale ({n})'**
  String erpNotForSaleCount(int n);

  /// No description provided for @erpOnHand.
  ///
  /// In en, this message translates to:
  /// **'On hand'**
  String get erpOnHand;

  /// No description provided for @erpOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get erpOutOfStock;

  /// No description provided for @erpOutOfStockCount.
  ///
  /// In en, this message translates to:
  /// **'Out of stock ({n})'**
  String erpOutOfStockCount(int n);

  /// No description provided for @erpOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get erpOutgoing;

  /// No description provided for @erpProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get erpProducts;

  /// No description provided for @erpQtySold.
  ///
  /// In en, this message translates to:
  /// **'Quantity sold'**
  String get erpQtySold;

  /// No description provided for @erpReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get erpReserved;

  /// No description provided for @erpSearchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search, e.g. 291 18mm · starwood · PVC 22mm'**
  String get erpSearchProducts;

  /// No description provided for @erpService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get erpService;

  /// No description provided for @erpServicesCount.
  ///
  /// In en, this message translates to:
  /// **'Services ({n})'**
  String erpServicesCount(int n);

  /// No description provided for @erpSold24.
  ///
  /// In en, this message translates to:
  /// **'Sales, 24 months (excl. VAT)'**
  String get erpSold24;

  /// No description provided for @erpSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced: {n, plural, =0{nothing changed} =1{1 product updated} other{{n} products updated}}'**
  String erpSyncDone(int n);

  /// No description provided for @erpSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Read Odoo now'**
  String get erpSyncNow;

  /// No description provided for @erpSyncRunning.
  ///
  /// In en, this message translates to:
  /// **'A sync is already running'**
  String get erpSyncRunning;

  /// No description provided for @erpSyncedAgo.
  ///
  /// In en, this message translates to:
  /// **'Synced {when}'**
  String erpSyncedAgo(String when);

  /// No description provided for @erpTabSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get erpTabSales;

  /// No description provided for @erpTabStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get erpTabStock;

  /// No description provided for @erpTopCustomers.
  ///
  /// In en, this message translates to:
  /// **'Top customers'**
  String get erpTopCustomers;

  /// No description provided for @erpVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get erpVendor;

  /// No description provided for @erpVendorPrice.
  ///
  /// In en, this message translates to:
  /// **'Vendor price'**
  String get erpVendorPrice;

  /// No description provided for @erpViewDecors.
  ///
  /// In en, this message translates to:
  /// **'Decors'**
  String get erpViewDecors;

  /// No description provided for @erpViewProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get erpViewProducts;

  /// No description provided for @erpWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get erpWarehouse;

  /// No description provided for @erpImportFromOdoo.
  ///
  /// In en, this message translates to:
  /// **'Update from Odoo'**
  String get erpImportFromOdoo;

  /// No description provided for @erpImportFromOdooHelp.
  ///
  /// In en, this message translates to:
  /// **'Uses the products synced from Odoo {when}: for sale, active, not services.'**
  String erpImportFromOdooHelp(String when);

  /// No description provided for @erpImportSourceOdoo.
  ///
  /// In en, this message translates to:
  /// **'Odoo (synced)'**
  String get erpImportSourceOdoo;

  /// No description provided for @workspaceProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get workspaceProducts;

  /// No description provided for @erpCatType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get erpCatType;

  /// No description provided for @erpCatThickness.
  ///
  /// In en, this message translates to:
  /// **'Thickness'**
  String get erpCatThickness;

  /// No description provided for @erpCatEdgeWidth.
  ///
  /// In en, this message translates to:
  /// **'Edge band width'**
  String get erpCatEdgeWidth;

  /// No description provided for @erpUnderstoodSize.
  ///
  /// In en, this message translates to:
  /// **'{size} mm thick (or edge band width)'**
  String erpUnderstoodSize(String size);

  /// No description provided for @erpUnderstoodDecor.
  ///
  /// In en, this message translates to:
  /// **'Decor {code}'**
  String erpUnderstoodDecor(String code);

  /// No description provided for @erpUnderstoodBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand {brand}'**
  String erpUnderstoodBrand(String brand);

  /// No description provided for @erpDeliveryDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get erpDeliveryDraft;

  /// No description provided for @erpDeliveryWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get erpDeliveryWaiting;

  /// No description provided for @erpDeliveryReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get erpDeliveryReady;

  /// No description provided for @erpDeliveryDone.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get erpDeliveryDone;

  /// No description provided for @erpLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get erpLate;

  /// No description provided for @erpUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get erpUrgent;

  /// No description provided for @erpShopSale.
  ///
  /// In en, this message translates to:
  /// **'Shop sale'**
  String get erpShopSale;

  /// No description provided for @erpSearchSales.
  ///
  /// In en, this message translates to:
  /// **'Search number, customer, salesperson, product…'**
  String get erpSearchSales;

  /// No description provided for @erpSearchDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Search number, order, customer, product…'**
  String get erpSearchDeliveries;

  /// No description provided for @erpExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get erpExpired;

  /// No description provided for @erpColCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get erpColCustomer;

  /// No description provided for @erpColToDeliver.
  ///
  /// In en, this message translates to:
  /// **'Left to deliver'**
  String get erpColToDeliver;

  /// No description provided for @erpSentCount.
  ///
  /// In en, this message translates to:
  /// **'Sent ({n})'**
  String erpSentCount(int n);

  /// No description provided for @erpExpiringCount.
  ///
  /// In en, this message translates to:
  /// **'Expiring in 7 days ({n})'**
  String erpExpiringCount(int n);

  /// No description provided for @erpExpiredCount.
  ///
  /// In en, this message translates to:
  /// **'Expired ({n})'**
  String erpExpiredCount(int n);

  /// No description provided for @erpWaitingDeliveryCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting delivery ({n})'**
  String erpWaitingDeliveryCount(int n);

  /// No description provided for @erpNoDeliveries.
  ///
  /// In en, this message translates to:
  /// **'No deliveries'**
  String get erpNoDeliveries;

  /// No description provided for @erpColDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get erpColDeliveryDate;

  /// No description provided for @erpColCarrier.
  ///
  /// In en, this message translates to:
  /// **'Carrier'**
  String get erpColCarrier;

  /// No description provided for @erpToDoCount.
  ///
  /// In en, this message translates to:
  /// **'To do ({n})'**
  String erpToDoCount(int n);

  /// No description provided for @erpReadyCount.
  ///
  /// In en, this message translates to:
  /// **'Ready ({n})'**
  String erpReadyCount(int n);

  /// No description provided for @erpWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting ({n})'**
  String erpWaitingCount(int n);

  /// No description provided for @erpLateCount.
  ///
  /// In en, this message translates to:
  /// **'Late ({n})'**
  String erpLateCount(int n);

  /// No description provided for @erpShopSalesCount.
  ///
  /// In en, this message translates to:
  /// **'Shop sales ({n})'**
  String erpShopSalesCount(int n);

  /// No description provided for @erpColDemand.
  ///
  /// In en, this message translates to:
  /// **'Demand'**
  String get erpColDemand;

  /// No description provided for @erpColReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get erpColReserved;

  /// No description provided for @erpSalesOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get erpSalesOverview;

  /// No description provided for @erpQuotations.
  ///
  /// In en, this message translates to:
  /// **'Quotations'**
  String get erpQuotations;

  /// No description provided for @erpOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get erpOrders;

  /// No description provided for @erpDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get erpDeliveries;

  /// No description provided for @erpQuotedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Quoted this month'**
  String get erpQuotedThisMonth;

  /// No description provided for @erpOrderedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Ordered this month'**
  String get erpOrderedThisMonth;

  /// No description provided for @erpOpenQuotations.
  ///
  /// In en, this message translates to:
  /// **'Open quotations'**
  String get erpOpenQuotations;

  /// No description provided for @erpExpiringQuotations.
  ///
  /// In en, this message translates to:
  /// **'Quotations expiring this week'**
  String get erpExpiringQuotations;

  /// No description provided for @erpWaitingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Waiting delivery'**
  String get erpWaitingDelivery;

  /// No description provided for @erpToInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'To invoice'**
  String get erpToInvoiceTitle;

  /// No description provided for @erpLateDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Late deliveries'**
  String get erpLateDeliveries;

  /// No description provided for @erpReadyDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Ready to deliver'**
  String get erpReadyDeliveries;

  /// No description provided for @erpViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all ({n})'**
  String erpViewAll(int n);

  /// No description provided for @erpNothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get erpNothingHere;

  /// No description provided for @erpExclVat.
  ///
  /// In en, this message translates to:
  /// **'excl. VAT'**
  String get erpExclVat;

  /// No description provided for @erpNOrders.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 order} other{{n} orders}}'**
  String erpNOrders(int n);

  /// No description provided for @erpNQuotations.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 quotation} other{{n} quotations}}'**
  String erpNQuotations(int n);

  /// No description provided for @erpNDeliveries.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 delivery} other{{n} deliveries}}'**
  String erpNDeliveries(int n);

  /// No description provided for @erpSyncDoneRecords.
  ///
  /// In en, this message translates to:
  /// **'Synced: {n, plural, =0{nothing changed} =1{1 record updated} other{{n} records updated}}'**
  String erpSyncDoneRecords(int n);

  /// No description provided for @erpOpenClient.
  ///
  /// In en, this message translates to:
  /// **'Open client'**
  String get erpOpenClient;

  /// No description provided for @erpFieldScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get erpFieldScheduled;

  /// No description provided for @erpFieldDoneAt.
  ///
  /// In en, this message translates to:
  /// **'Delivered on'**
  String get erpFieldDoneAt;

  /// No description provided for @erpFieldDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get erpFieldDeadline;

  /// No description provided for @erpFieldSource.
  ///
  /// In en, this message translates to:
  /// **'Source document'**
  String get erpFieldSource;

  /// No description provided for @erpFieldBackorderOf.
  ///
  /// In en, this message translates to:
  /// **'Backorder of'**
  String get erpFieldBackorderOf;

  /// No description provided for @erpFieldTracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking number'**
  String get erpFieldTracking;

  /// No description provided for @erpFieldResponsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get erpFieldResponsible;

  /// No description provided for @erpFieldLocation.
  ///
  /// In en, this message translates to:
  /// **'From location'**
  String get erpFieldLocation;

  /// No description provided for @erpFieldOperation.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get erpFieldOperation;

  /// No description provided for @erpFieldCommitment.
  ///
  /// In en, this message translates to:
  /// **'Delivery date promised'**
  String get erpFieldCommitment;

  /// No description provided for @erpTabDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get erpTabDeliveries;

  /// No description provided for @erpOpenLocation.
  ///
  /// In en, this message translates to:
  /// **'Open location'**
  String get erpOpenLocation;

  /// No description provided for @erpOpenOrder.
  ///
  /// In en, this message translates to:
  /// **'Open order {name}'**
  String erpOpenOrder(String name);

  /// No description provided for @erpFirstSync.
  ///
  /// In en, this message translates to:
  /// **'Odoo orders and deliveries are being read for the first time. Check again in a few minutes.'**
  String get erpFirstSync;

  /// No description provided for @erpNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found in the Odoo copy'**
  String get erpNotFound;

  /// No description provided for @erpGoneFromOdoo.
  ///
  /// In en, this message translates to:
  /// **'Deleted in Odoo'**
  String get erpGoneFromOdoo;

  /// No description provided for @erpPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get erpPeriod;

  /// No description provided for @erpSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get erpSortBy;

  /// No description provided for @erpAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get erpAllTime;

  /// No description provided for @erpColCustomerRef.
  ///
  /// In en, this message translates to:
  /// **'Customer reference'**
  String get erpColCustomerRef;

  /// No description provided for @erpAgingCurrent.
  ///
  /// In en, this message translates to:
  /// **'Not due'**
  String get erpAgingCurrent;

  /// No description provided for @erpCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get erpCreditNote;

  /// No description provided for @erpPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get erpPaid;

  /// No description provided for @erpInPayment.
  ///
  /// In en, this message translates to:
  /// **'In payment'**
  String get erpInPayment;

  /// No description provided for @erpPartlyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partly paid'**
  String get erpPartlyPaid;

  /// No description provided for @erpReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get erpReversed;

  /// No description provided for @erpNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get erpNotPaid;

  /// No description provided for @erpSearchInvoices.
  ///
  /// In en, this message translates to:
  /// **'Search number, order, customer, salesperson, product…'**
  String get erpSearchInvoices;

  /// No description provided for @erpNoInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices'**
  String get erpNoInvoices;

  /// No description provided for @erpColSource.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get erpColSource;

  /// No description provided for @erpColAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get erpColAmountDue;

  /// No description provided for @erpUnpaidCount.
  ///
  /// In en, this message translates to:
  /// **'Unpaid ({n})'**
  String erpUnpaidCount(int n);

  /// No description provided for @erpOverdueCount.
  ///
  /// In en, this message translates to:
  /// **'Overdue ({n})'**
  String erpOverdueCount(int n);

  /// No description provided for @erpCreditNotesCount.
  ///
  /// In en, this message translates to:
  /// **'Credit notes ({n})'**
  String erpCreditNotesCount(int n);

  /// No description provided for @erpDraftsCount.
  ///
  /// In en, this message translates to:
  /// **'Drafts ({n})'**
  String erpDraftsCount(int n);

  /// No description provided for @erpSearchPayments.
  ///
  /// In en, this message translates to:
  /// **'Search number, customer, invoice, journal…'**
  String get erpSearchPayments;

  /// No description provided for @erpNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments'**
  String get erpNoPayments;

  /// No description provided for @erpRefundToCustomer.
  ///
  /// In en, this message translates to:
  /// **'Refund to customer'**
  String get erpRefundToCustomer;

  /// No description provided for @erpNotMatched.
  ///
  /// In en, this message translates to:
  /// **'Not matched to an invoice'**
  String get erpNotMatched;

  /// No description provided for @erpColJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get erpColJournal;

  /// No description provided for @erpColInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get erpColInvoices;

  /// No description provided for @erpColMemo.
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get erpColMemo;

  /// No description provided for @erpColAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get erpColAmount;

  /// No description provided for @erpNotMatchedCount.
  ///
  /// In en, this message translates to:
  /// **'Not matched ({n})'**
  String erpNotMatchedCount(int n);

  /// No description provided for @erpRefundsCount.
  ///
  /// In en, this message translates to:
  /// **'Refunds ({n})'**
  String erpRefundsCount(int n);

  /// No description provided for @erpSearchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search customer, salesperson, invoice…'**
  String get erpSearchCustomers;

  /// No description provided for @erpNoCustomer.
  ///
  /// In en, this message translates to:
  /// **'No customer'**
  String get erpNoCustomer;

  /// No description provided for @erpOldestDue.
  ///
  /// In en, this message translates to:
  /// **'Oldest due {date}'**
  String erpOldestDue(String date);

  /// No description provided for @erpColTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get erpColTotalDue;

  /// No description provided for @erpOver90Count.
  ///
  /// In en, this message translates to:
  /// **'Over 90 days ({n})'**
  String erpOver90Count(int n);

  /// No description provided for @erpInCreditCount.
  ///
  /// In en, this message translates to:
  /// **'In credit ({n})'**
  String erpInCreditCount(int n);

  /// No description provided for @erpDaysLate.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day late} other{{n} days late}}'**
  String erpDaysLate(int n);

  /// No description provided for @erpCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get erpCredit;

  /// No description provided for @erpColDaysLate.
  ///
  /// In en, this message translates to:
  /// **'Days late'**
  String get erpColDaysLate;

  /// No description provided for @erpColOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get erpColOriginal;

  /// No description provided for @workspaceAccounting.
  ///
  /// In en, this message translates to:
  /// **'Accounting'**
  String get workspaceAccounting;

  /// No description provided for @erpInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get erpInvoices;

  /// No description provided for @erpPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get erpPayments;

  /// No description provided for @erpAging.
  ///
  /// In en, this message translates to:
  /// **'Aging'**
  String get erpAging;

  /// No description provided for @erpCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get erpCollections;

  /// No description provided for @erpReceivableTotal.
  ///
  /// In en, this message translates to:
  /// **'Receivable'**
  String get erpReceivableTotal;

  /// No description provided for @erpDueNext30.
  ///
  /// In en, this message translates to:
  /// **'Due in the next 30 days'**
  String get erpDueNext30;

  /// No description provided for @erpInvoicedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Invoiced this month'**
  String get erpInvoicedThisMonth;

  /// No description provided for @erpCollectedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Collected this month'**
  String get erpCollectedThisMonth;

  /// No description provided for @erpUnmatchedPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments not matched'**
  String get erpUnmatchedPayments;

  /// No description provided for @erpUnmatchedPaymentsSub.
  ///
  /// In en, this message translates to:
  /// **'on customer accounts, not yet matched to an invoice'**
  String get erpUnmatchedPaymentsSub;

  /// No description provided for @erpCreditNotesSub.
  ///
  /// In en, this message translates to:
  /// **'credit notes {amount}'**
  String erpCreditNotesSub(String amount);

  /// No description provided for @erpDraftInvoicesNote.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 draft invoice in Odoo (not counted)} other{{n} draft invoices in Odoo (not counted)}}'**
  String erpDraftInvoicesNote(int n);

  /// No description provided for @erpTopOverdue.
  ///
  /// In en, this message translates to:
  /// **'Most overdue customers'**
  String get erpTopOverdue;

  /// No description provided for @erpAgingTitle.
  ///
  /// In en, this message translates to:
  /// **'Receivables by age (days past due)'**
  String get erpAgingTitle;

  /// No description provided for @erpNInvoices.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 invoice} other{{n} invoices}}'**
  String erpNInvoices(int n);

  /// No description provided for @erpNPayments.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 payment} other{{n} payments}}'**
  String erpNPayments(int n);

  /// No description provided for @erpNCustomers.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 customer} other{{n} customers}}'**
  String erpNCustomers(int n);

  /// No description provided for @erpOpenItems.
  ///
  /// In en, this message translates to:
  /// **'Open items'**
  String get erpOpenItems;

  /// No description provided for @erpStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get erpStatement;

  /// No description provided for @erpPaidInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices paid'**
  String get erpPaidInvoices;

  /// No description provided for @erpFieldPaymentTerm.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get erpFieldPaymentTerm;

  /// No description provided for @erpFieldReversedOf.
  ///
  /// In en, this message translates to:
  /// **'Reverses'**
  String get erpFieldReversedOf;

  /// No description provided for @erpFieldMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get erpFieldMethod;

  /// No description provided for @erpFieldDue.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get erpFieldDue;

  /// No description provided for @erpCollectionsHint.
  ///
  /// In en, this message translates to:
  /// **'Overdue customers per salesperson (the client\'s salesperson in the CRM, else Odoo\'s). Tap a salesperson to see their customers.'**
  String get erpCollectionsHint;

  /// No description provided for @erpColCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get erpColCustomers;

  /// No description provided for @erpColOver90.
  ///
  /// In en, this message translates to:
  /// **'Over 90 days'**
  String get erpColOver90;

  /// No description provided for @erpNotLinkedClient.
  ///
  /// In en, this message translates to:
  /// **'Not linked to a CRM client'**
  String get erpNotLinkedClient;

  /// No description provided for @erpAccountingFirstSync.
  ///
  /// In en, this message translates to:
  /// **'Odoo invoices and payments are being read for the first time. Check again in a few minutes.'**
  String get erpAccountingFirstSync;

  /// No description provided for @erpPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get erpPosted;

  /// No description provided for @erpNothingToInvoice.
  ///
  /// In en, this message translates to:
  /// **'No orders waiting for an invoice'**
  String get erpNothingToInvoice;

  /// No description provided for @erpColDaysWaiting.
  ///
  /// In en, this message translates to:
  /// **'Days waiting'**
  String get erpColDaysWaiting;

  /// No description provided for @erpFullyDeliveredCount.
  ///
  /// In en, this message translates to:
  /// **'Fully delivered ({n})'**
  String erpFullyDeliveredCount(int n);

  /// No description provided for @erpPartlyDeliveredCount.
  ///
  /// In en, this message translates to:
  /// **'Partly delivered ({n})'**
  String erpPartlyDeliveredCount(int n);

  /// No description provided for @erpWaitingOver30Count.
  ///
  /// In en, this message translates to:
  /// **'Waiting over 30 days ({n})'**
  String erpWaitingOver30Count(int n);

  /// No description provided for @erpColCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get erpColCollected;

  /// No description provided for @erpColPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get erpColPayments;

  /// No description provided for @erpCollectionsPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Overdue amounts are as of today. Collected = customer payments in the chosen period (refunds subtracted), counted for the client\'s salesperson in the CRM, else the salesperson on the invoice paid. Tap a salesperson to see their overdue customers.'**
  String get erpCollectionsPeriodHint;

  /// No description provided for @erpToInvoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Confirmed orders Odoo can invoice now (delivered, or ordered for products invoiced on order), excl. VAT.'**
  String get erpToInvoiceHint;

  /// No description provided for @odooUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Odoo users'**
  String get odooUsersTitle;

  /// No description provided for @odooUsersHint.
  ///
  /// In en, this message translates to:
  /// **'Link each person in the app to their Odoo user. \"Mine\" in the Sales and Accounting lists then shows the orders and invoices where they are the salesperson. Each Odoo user can belong to one person.'**
  String get odooUsersHint;

  /// No description provided for @odooUsersByOdooName.
  ///
  /// In en, this message translates to:
  /// **'same Odoo name'**
  String get odooUsersByOdooName;

  /// No description provided for @odooUsersBySameName.
  ///
  /// In en, this message translates to:
  /// **'same name'**
  String get odooUsersBySameName;

  /// No description provided for @odooUsersByNameWords.
  ///
  /// In en, this message translates to:
  /// **'similar name'**
  String get odooUsersByNameWords;

  /// No description provided for @odooUsersNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get odooUsersNotLinked;

  /// No description provided for @odooUsersLinkedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'linked to another Odoo user'**
  String get odooUsersLinkedElsewhere;

  /// No description provided for @odooUsersLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get odooUsersLinked;

  /// No description provided for @odooUsersLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get odooUsersLink;

  /// No description provided for @odooUsersFirstSync.
  ///
  /// In en, this message translates to:
  /// **'Odoo users haven\'t been read yet. Tap the sync button (top right) or wait for the next sync (every 15 minutes).'**
  String get odooUsersFirstSync;

  /// No description provided for @odooUsersLinkAll.
  ///
  /// In en, this message translates to:
  /// **'Link all {n} suggested'**
  String odooUsersLinkAll(int n);

  /// No description provided for @odooUsersShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived Odoo users ({n})'**
  String odooUsersShowArchived(int n);

  /// No description provided for @odooUsersOdooUser.
  ///
  /// In en, this message translates to:
  /// **'Odoo user'**
  String get odooUsersOdooUser;

  /// No description provided for @odooUsersAppPerson.
  ///
  /// In en, this message translates to:
  /// **'Person in the app'**
  String get odooUsersAppPerson;

  /// No description provided for @odooUsersSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get odooUsersSuggestion;

  /// No description provided for @odooUsersArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get odooUsersArchived;

  /// No description provided for @odooUsersSalesWithout.
  ///
  /// In en, this message translates to:
  /// **'Sales people without an Odoo user ({n})'**
  String odooUsersSalesWithout(int n);

  /// No description provided for @erpMineCount.
  ///
  /// In en, this message translates to:
  /// **'Mine ({n})'**
  String erpMineCount(int n);

  /// No description provided for @workspacePurchasing.
  ///
  /// In en, this message translates to:
  /// **'Purchasing'**
  String get workspacePurchasing;

  /// No description provided for @erpPurchaseOrders.
  ///
  /// In en, this message translates to:
  /// **'Purchase orders'**
  String get erpPurchaseOrders;

  /// No description provided for @erpReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get erpReceipts;

  /// No description provided for @erpVendorBills.
  ///
  /// In en, this message translates to:
  /// **'Vendor bills'**
  String get erpVendorBills;

  /// No description provided for @erpLandedCosts.
  ///
  /// In en, this message translates to:
  /// **'Landed costs'**
  String get erpLandedCosts;

  /// No description provided for @erpVendors.
  ///
  /// In en, this message translates to:
  /// **'Vendors'**
  String get erpVendors;

  /// No description provided for @erpPurchaseFirstSync.
  ///
  /// In en, this message translates to:
  /// **'Nothing read from Odoo yet. Tap \"Read Odoo now\" at the top.'**
  String get erpPurchaseFirstSync;

  /// No description provided for @erpPurchasedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Purchased this month'**
  String get erpPurchasedThisMonth;

  /// No description provided for @erpToReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'To receive'**
  String get erpToReceiveTitle;

  /// No description provided for @erpLateReceipts.
  ///
  /// In en, this message translates to:
  /// **'Late receipts'**
  String get erpLateReceipts;

  /// No description provided for @erpReadyReceiptsSub.
  ///
  /// In en, this message translates to:
  /// **'{n} ready to receive'**
  String erpReadyReceiptsSub(int n);

  /// No description provided for @erpToBill.
  ///
  /// In en, this message translates to:
  /// **'To bill'**
  String get erpToBill;

  /// No description provided for @erpWeOwe.
  ///
  /// In en, this message translates to:
  /// **'We owe vendors'**
  String get erpWeOwe;

  /// No description provided for @erpWeOweSub.
  ///
  /// In en, this message translates to:
  /// **'Open vendor bills'**
  String get erpWeOweSub;

  /// No description provided for @erpNBills.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 bill} other{{n} bills}}'**
  String erpNBills(int n);

  /// No description provided for @erpLandedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Landed costs this month'**
  String get erpLandedThisMonth;

  /// No description provided for @erpPayablesTitle.
  ///
  /// In en, this message translates to:
  /// **'What we owe, by due date'**
  String get erpPayablesTitle;

  /// No description provided for @erpOverdueBills.
  ///
  /// In en, this message translates to:
  /// **'Overdue vendor bills'**
  String get erpOverdueBills;

  /// No description provided for @erpDueOn.
  ///
  /// In en, this message translates to:
  /// **'due {day}'**
  String erpDueOn(String day);

  /// No description provided for @erpRecentLandedCosts.
  ///
  /// In en, this message translates to:
  /// **'Recent landed costs'**
  String get erpRecentLandedCosts;

  /// No description provided for @erpOpenRfqs.
  ///
  /// In en, this message translates to:
  /// **'Open requests for quotation'**
  String get erpOpenRfqs;

  /// No description provided for @erpVendorsHint.
  ///
  /// In en, this message translates to:
  /// **'Purchased = confirmed purchase orders in the period, in SAR excl. VAT. To receive and owed are as of today.'**
  String get erpVendorsHint;

  /// No description provided for @erpPurchased12Months.
  ///
  /// In en, this message translates to:
  /// **'Purchased, last 12 months'**
  String get erpPurchased12Months;

  /// No description provided for @erpColToReceiveSar.
  ///
  /// In en, this message translates to:
  /// **'To receive (SAR)'**
  String get erpColToReceiveSar;

  /// No description provided for @erpColOwedSar.
  ///
  /// In en, this message translates to:
  /// **'Owed (SAR)'**
  String get erpColOwedSar;

  /// No description provided for @erpColLastOrder.
  ///
  /// In en, this message translates to:
  /// **'Last order'**
  String get erpColLastOrder;

  /// No description provided for @erpFileTooBig.
  ///
  /// In en, this message translates to:
  /// **'The file is too big to download here. Open it in Odoo.'**
  String get erpFileTooBig;

  /// No description provided for @erpNoFiles.
  ///
  /// In en, this message translates to:
  /// **'No files attached in Odoo.'**
  String get erpNoFiles;

  /// No description provided for @erpFilesHint.
  ///
  /// In en, this message translates to:
  /// **'Files attached in Odoo (read only). Tap to download.'**
  String get erpFilesHint;

  /// No description provided for @erpPoRfq.
  ///
  /// In en, this message translates to:
  /// **'RFQ'**
  String get erpPoRfq;

  /// No description provided for @erpPoRfqSent.
  ///
  /// In en, this message translates to:
  /// **'RFQ sent'**
  String get erpPoRfqSent;

  /// No description provided for @erpPoOrder.
  ///
  /// In en, this message translates to:
  /// **'Purchase order'**
  String get erpPoOrder;

  /// No description provided for @erpPoToApprove.
  ///
  /// In en, this message translates to:
  /// **'To approve'**
  String get erpPoToApprove;

  /// No description provided for @erpPoLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get erpPoLocked;

  /// No description provided for @erpColTotalSar.
  ///
  /// In en, this message translates to:
  /// **'Total (SAR)'**
  String get erpColTotalSar;

  /// No description provided for @erpColToBillSar.
  ///
  /// In en, this message translates to:
  /// **'To bill (SAR)'**
  String get erpColToBillSar;

  /// No description provided for @erpFieldArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get erpFieldArrived;

  /// No description provided for @erpColExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get erpColExpected;

  /// No description provided for @erpColBuyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get erpColBuyer;

  /// No description provided for @erpOpenVendor.
  ///
  /// In en, this message translates to:
  /// **'Open vendor'**
  String get erpOpenVendor;

  /// No description provided for @erpTabFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get erpTabFiles;

  /// No description provided for @erpColVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get erpColVendor;

  /// No description provided for @erpFieldVendorRef.
  ///
  /// In en, this message translates to:
  /// **'Vendor reference'**
  String get erpFieldVendorRef;

  /// No description provided for @erpFieldOrderDeadline.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get erpFieldOrderDeadline;

  /// No description provided for @erpFieldConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get erpFieldConfirmed;

  /// No description provided for @erpColDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get erpColDeliverTo;

  /// No description provided for @erpFieldIncoterm.
  ///
  /// In en, this message translates to:
  /// **'Incoterm'**
  String get erpFieldIncoterm;

  /// No description provided for @erpColCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get erpColCurrency;

  /// No description provided for @odooTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get odooTax;

  /// No description provided for @erpReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get erpReceived;

  /// No description provided for @erpColAmountDueSar.
  ///
  /// In en, this message translates to:
  /// **'Amount due (SAR)'**
  String get erpColAmountDueSar;

  /// No description provided for @erpColBillDate.
  ///
  /// In en, this message translates to:
  /// **'Bill date'**
  String get erpColBillDate;

  /// No description provided for @erpColDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get erpColDue;

  /// No description provided for @erpDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get erpDraft;

  /// No description provided for @erpFieldBillRef.
  ///
  /// In en, this message translates to:
  /// **'Bill reference'**
  String get erpFieldBillRef;

  /// No description provided for @erpFieldPaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get erpFieldPaymentTerms;

  /// No description provided for @erpFieldJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get erpFieldJournal;

  /// No description provided for @erpNoPurchaseOrder.
  ///
  /// In en, this message translates to:
  /// **'No purchase order'**
  String get erpNoPurchaseOrder;

  /// No description provided for @erpShipmentTotal.
  ///
  /// In en, this message translates to:
  /// **'Shipment total'**
  String get erpShipmentTotal;

  /// No description provided for @erpOpenBill.
  ///
  /// In en, this message translates to:
  /// **'Open bill'**
  String get erpOpenBill;

  /// No description provided for @erpTabCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get erpTabCosts;

  /// No description provided for @erpSplitBy.
  ///
  /// In en, this message translates to:
  /// **'Split by {how}'**
  String erpSplitBy(String how);

  /// No description provided for @erpSameShipment.
  ///
  /// In en, this message translates to:
  /// **'Same shipment'**
  String get erpSameShipment;

  /// No description provided for @erpColBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get erpColBill;

  /// No description provided for @erpFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get erpFieldDescription;

  /// No description provided for @erpBilled.
  ///
  /// In en, this message translates to:
  /// **'Billed'**
  String get erpBilled;

  /// No description provided for @erpColAmountSar.
  ///
  /// In en, this message translates to:
  /// **'Amount (SAR)'**
  String get erpColAmountSar;

  /// No description provided for @erpColCostType.
  ///
  /// In en, this message translates to:
  /// **'Cost type'**
  String get erpColCostType;

  /// No description provided for @erpColFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get erpColFiles;

  /// No description provided for @erpColPurchasedSar.
  ///
  /// In en, this message translates to:
  /// **'Purchased (SAR)'**
  String get erpColPurchasedSar;

  /// No description provided for @erpColReceiptDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get erpColReceiptDate;

  /// No description provided for @erpForeignCurrencyCount.
  ///
  /// In en, this message translates to:
  /// **'Foreign currency ({n})'**
  String erpForeignCurrencyCount(int n);

  /// No description provided for @erpNoBills.
  ///
  /// In en, this message translates to:
  /// **'No vendor bills.'**
  String get erpNoBills;

  /// No description provided for @erpNoPurchaseOrders.
  ///
  /// In en, this message translates to:
  /// **'No purchase orders.'**
  String get erpNoPurchaseOrders;

  /// No description provided for @erpNoReceipts.
  ///
  /// In en, this message translates to:
  /// **'No receipts.'**
  String get erpNoReceipts;

  /// No description provided for @erpNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Not received'**
  String get erpNotReceived;

  /// No description provided for @erpPartlyReceived.
  ///
  /// In en, this message translates to:
  /// **'Partly received'**
  String get erpPartlyReceived;

  /// No description provided for @erpRfqsCount.
  ///
  /// In en, this message translates to:
  /// **'RFQs ({n})'**
  String erpRfqsCount(int n);

  /// No description provided for @erpSearchBills.
  ///
  /// In en, this message translates to:
  /// **'Search bill number, vendor, reference, product'**
  String get erpSearchBills;

  /// No description provided for @erpSearchLandedCosts.
  ///
  /// In en, this message translates to:
  /// **'Search number, cost type, purchase order'**
  String get erpSearchLandedCosts;

  /// No description provided for @erpSearchPurchase.
  ///
  /// In en, this message translates to:
  /// **'Search PO number, vendor, reference, product'**
  String get erpSearchPurchase;

  /// No description provided for @erpSearchReceipts.
  ///
  /// In en, this message translates to:
  /// **'Search receipt, vendor, PO, product'**
  String get erpSearchReceipts;

  /// No description provided for @erpSearchVendors.
  ///
  /// In en, this message translates to:
  /// **'Search vendor'**
  String get erpSearchVendors;

  /// No description provided for @erpToBillCount.
  ///
  /// In en, this message translates to:
  /// **'To bill ({n})'**
  String erpToBillCount(int n);

  /// No description provided for @erpToReceiveCount.
  ///
  /// In en, this message translates to:
  /// **'To receive ({n})'**
  String erpToReceiveCount(int n);

  /// No description provided for @erpVendorRefund.
  ///
  /// In en, this message translates to:
  /// **'Vendor refund'**
  String get erpVendorRefund;

  /// No description provided for @erpVendorRefundsCount.
  ///
  /// In en, this message translates to:
  /// **'Vendor refunds ({n})'**
  String erpVendorRefundsCount(int n);

  /// No description provided for @erpWeOweCount.
  ///
  /// In en, this message translates to:
  /// **'We owe ({n})'**
  String erpWeOweCount(int n);

  /// No description provided for @erpWithFilesCount.
  ///
  /// In en, this message translates to:
  /// **'With files ({n})'**
  String erpWithFilesCount(int n);

  /// No description provided for @erpWithoutPoCount.
  ///
  /// In en, this message translates to:
  /// **'Without purchase order ({n})'**
  String erpWithoutPoCount(int n);

  /// No description provided for @erpStatements.
  ///
  /// In en, this message translates to:
  /// **'Statements'**
  String get erpStatements;

  /// No description provided for @erpCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get erpCustomers;

  /// No description provided for @erpSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get erpSuppliers;

  /// No description provided for @erpColLastActivity.
  ///
  /// In en, this message translates to:
  /// **'Last document'**
  String get erpColLastActivity;

  /// No description provided for @erpLastActivity.
  ///
  /// In en, this message translates to:
  /// **'last {day}'**
  String erpLastActivity(String day);

  /// No description provided for @erpColOpenBalance.
  ///
  /// In en, this message translates to:
  /// **'Open balance (SAR)'**
  String get erpColOpenBalance;

  /// No description provided for @erpOpenBalanceCount.
  ///
  /// In en, this message translates to:
  /// **'With open balance ({n})'**
  String erpOpenBalanceCount(int n);

  /// No description provided for @erpReadingStatement.
  ///
  /// In en, this message translates to:
  /// **'Reading the statement from Odoo…'**
  String get erpReadingStatement;

  /// No description provided for @erpWeOweThem.
  ///
  /// In en, this message translates to:
  /// **'We owe them'**
  String get erpWeOweThem;

  /// No description provided for @erpTheyOweUs.
  ///
  /// In en, this message translates to:
  /// **'They owe us'**
  String get erpTheyOweUs;

  /// No description provided for @erpVatNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT number'**
  String get erpVatNumber;

  /// No description provided for @erpReadOdooNow.
  ///
  /// In en, this message translates to:
  /// **'Read Odoo now'**
  String get erpReadOdooNow;

  /// No description provided for @srTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Report'**
  String get srTitle;

  /// No description provided for @srPivot.
  ///
  /// In en, this message translates to:
  /// **'Pivot'**
  String get srPivot;

  /// No description provided for @srGraph.
  ///
  /// In en, this message translates to:
  /// **'Graph'**
  String get srGraph;

  /// No description provided for @srMeasures.
  ///
  /// In en, this message translates to:
  /// **'Measures'**
  String get srMeasures;

  /// No description provided for @srMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get srMeasure;

  /// No description provided for @srRows.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get srRows;

  /// No description provided for @srColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get srColumns;

  /// No description provided for @srNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get srNone;

  /// No description provided for @srAddGroup.
  ///
  /// In en, this message translates to:
  /// **'Add a group'**
  String get srAddGroup;

  /// No description provided for @srSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap rows and columns'**
  String get srSwap;

  /// No description provided for @srExpandAll.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get srExpandAll;

  /// No description provided for @srCollapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get srCollapseAll;

  /// No description provided for @srTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get srTotal;

  /// No description provided for @srOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get srOthers;

  /// No description provided for @srBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get srBar;

  /// No description provided for @srLine.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get srLine;

  /// No description provided for @srPie.
  ///
  /// In en, this message translates to:
  /// **'Pie'**
  String get srPie;

  /// No description provided for @srStacked.
  ///
  /// In en, this message translates to:
  /// **'Stacked'**
  String get srStacked;

  /// No description provided for @srNoRows.
  ///
  /// In en, this message translates to:
  /// **'The order lines for this report are read with the next Odoo sync (every 15 minutes, or \"Read Odoo now\").'**
  String get srNoRows;

  /// No description provided for @srNothing.
  ///
  /// In en, this message translates to:
  /// **'No order lines match these filters.'**
  String get srNothing;

  /// No description provided for @srSalesOrders.
  ///
  /// In en, this message translates to:
  /// **'Sales orders'**
  String get srSalesOrders;

  /// No description provided for @srCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get srCancelled;

  /// No description provided for @srThisQuarter.
  ///
  /// In en, this message translates to:
  /// **'This quarter'**
  String get srThisQuarter;

  /// No description provided for @srLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get srLastYear;

  /// No description provided for @srUntaxed.
  ///
  /// In en, this message translates to:
  /// **'Untaxed total'**
  String get srUntaxed;

  /// No description provided for @srTotalInclVat.
  ///
  /// In en, this message translates to:
  /// **'Total incl. VAT'**
  String get srTotalInclVat;

  /// No description provided for @srQtyOrdered.
  ///
  /// In en, this message translates to:
  /// **'Qty ordered'**
  String get srQtyOrdered;

  /// No description provided for @srQtyDelivered.
  ///
  /// In en, this message translates to:
  /// **'Qty delivered'**
  String get srQtyDelivered;

  /// No description provided for @srQtyInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Qty invoiced'**
  String get srQtyInvoiced;

  /// No description provided for @srQtyToInvoice.
  ///
  /// In en, this message translates to:
  /// **'Qty to invoice'**
  String get srQtyToInvoice;

  /// No description provided for @srAmountToInvoice.
  ///
  /// In en, this message translates to:
  /// **'Untaxed amount to invoice'**
  String get srAmountToInvoice;

  /// No description provided for @srLineCount.
  ///
  /// In en, this message translates to:
  /// **'# of lines'**
  String get srLineCount;

  /// No description provided for @srOrderCount.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get srOrderCount;

  /// No description provided for @srOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get srOrderDate;

  /// No description provided for @srTeam.
  ///
  /// In en, this message translates to:
  /// **'Sales team'**
  String get srTeam;

  /// No description provided for @srCategory.
  ///
  /// In en, this message translates to:
  /// **'Product category'**
  String get srCategory;

  /// No description provided for @srBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get srBrand;

  /// No description provided for @srDecor.
  ///
  /// In en, this message translates to:
  /// **'Decor'**
  String get srDecor;

  /// No description provided for @srColor.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get srColor;

  /// No description provided for @srStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get srStatus;

  /// No description provided for @srCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get srCompany;

  /// No description provided for @srYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get srYear;

  /// No description provided for @srQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get srQuarter;

  /// No description provided for @srMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get srMonth;

  /// No description provided for @srWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get srWeek;

  /// No description provided for @srDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get srDay;

  /// No description provided for @srDownload.
  ///
  /// In en, this message translates to:
  /// **'Download Excel'**
  String get srDownload;

  /// No description provided for @srReadAgain.
  ///
  /// In en, this message translates to:
  /// **'Read the lines again'**
  String get srReadAgain;

  /// No description provided for @srSearch.
  ///
  /// In en, this message translates to:
  /// **'Search customer, salesperson, product, decor…'**
  String get srSearch;

  /// No description provided for @srSummary.
  ///
  /// In en, this message translates to:
  /// **'{lines} lines · {orders} orders'**
  String srSummary(String lines, String orders);

  /// No description provided for @srSortByGroup.
  ///
  /// In en, this message translates to:
  /// **'Sort by name'**
  String get srSortByGroup;

  /// No description provided for @srTopShown.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {n}'**
  String srTopShown(int n);

  /// No description provided for @srDiscountPct.
  ///
  /// In en, this message translates to:
  /// **'Discount %'**
  String get srDiscountPct;

  /// No description provided for @srDiscountAmount.
  ///
  /// In en, this message translates to:
  /// **'Discount amount'**
  String get srDiscountAmount;

  /// No description provided for @srWeight.
  ///
  /// In en, this message translates to:
  /// **'Gross weight'**
  String get srWeight;

  /// No description provided for @srQtyToDeliver.
  ///
  /// In en, this message translates to:
  /// **'Qty to deliver'**
  String get srQtyToDeliver;

  /// No description provided for @srUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get srUnitPrice;

  /// No description provided for @srAmountInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Untaxed amount invoiced'**
  String get srAmountInvoiced;

  /// No description provided for @srCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get srCount;

  /// No description provided for @srVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get srVolume;

  /// No description provided for @srUom.
  ///
  /// In en, this message translates to:
  /// **'Unit of measure'**
  String get srUom;

  /// No description provided for @srOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get srOrder;

  /// No description provided for @srList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get srList;

  /// No description provided for @srFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get srFavorites;

  /// No description provided for @srSaveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Save current view…'**
  String get srSaveFavorite;

  /// No description provided for @srFavoriteName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get srFavoriteName;

  /// No description provided for @srUseByDefault.
  ///
  /// In en, this message translates to:
  /// **'Use by default'**
  String get srUseByDefault;

  /// No description provided for @srNoFavorites.
  ///
  /// In en, this message translates to:
  /// **'No saved views yet'**
  String get srNoFavorites;

  /// No description provided for @srSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get srSave;

  /// No description provided for @srCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get srCancel;

  /// No description provided for @srGroupBy.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get srGroupBy;

  /// No description provided for @srDeleteFavorite.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get srDeleteFavorite;

  /// No description provided for @erpAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'ERP access'**
  String get erpAccessTitle;

  /// No description provided for @erpAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What each person sees in Products, Sales, Accounting and Purchasing'**
  String get erpAccessSubtitle;

  /// No description provided for @erpAccessHint.
  ///
  /// In en, this message translates to:
  /// **'Set here, in WPC, what each person may see of the Odoo data, area by area. Nobody sees anything until a level is set. Changes apply at once.'**
  String get erpAccessHint;

  /// No description provided for @erpLevelNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get erpLevelNone;

  /// No description provided for @erpLevelOwn.
  ///
  /// In en, this message translates to:
  /// **'Own'**
  String get erpLevelOwn;

  /// No description provided for @erpLevelTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get erpLevelTeam;

  /// No description provided for @erpLevelAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get erpLevelAll;

  /// No description provided for @erpLevelOwnHint.
  ///
  /// In en, this message translates to:
  /// **'documents of their own clients in WPC, and orders / invoices where they are the Odoo salesperson (needs their Odoo user linked).'**
  String get erpLevelOwnHint;

  /// No description provided for @erpLevelTeamHint.
  ///
  /// In en, this message translates to:
  /// **'their own, plus those of the sales executives whose KAM they are.'**
  String get erpLevelTeamHint;

  /// No description provided for @erpLevelAllHint.
  ///
  /// In en, this message translates to:
  /// **'every document of both companies.'**
  String get erpLevelAllHint;

  /// No description provided for @erpAccessAreasHint.
  ///
  /// In en, this message translates to:
  /// **'Sales = quotations, orders, their deliveries and the Sales Report; Analytics needs Sales: All. Deliveries & receipts = every delivery and receipt (warehouse), without orders or prices. Purchasing includes vendor prices. Costs = product costs on the product page.'**
  String get erpAccessAreasHint;

  /// No description provided for @erpAreaStock.
  ///
  /// In en, this message translates to:
  /// **'Deliveries & receipts'**
  String get erpAreaStock;

  /// No description provided for @erpAccessCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get erpAccessCosts;

  /// No description provided for @erpAccessCostsHint.
  ///
  /// In en, this message translates to:
  /// **'Product costs and vendor prices on the product pages (sensitive)'**
  String get erpAccessCostsHint;

  /// No description provided for @erpAccessPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get erpAccessPerson;

  /// No description provided for @erpAccessDeveloper.
  ///
  /// In en, this message translates to:
  /// **'developer: sees everything'**
  String get erpAccessDeveloper;

  /// No description provided for @erpAccessOdooUser.
  ///
  /// In en, this message translates to:
  /// **'Odoo user: {name}'**
  String erpAccessOdooUser(String name);

  /// No description provided for @erpAccessNoOdooUser.
  ///
  /// In en, this message translates to:
  /// **'No Odoo user linked'**
  String get erpAccessNoOdooUser;

  /// No description provided for @erpAccessSearch.
  ///
  /// In en, this message translates to:
  /// **'Search people'**
  String get erpAccessSearch;

  /// No description provided for @erpAccessShowAll.
  ///
  /// In en, this message translates to:
  /// **'Everyone ({n})'**
  String erpAccessShowAll(int n);

  /// No description provided for @erpAccessShowWith.
  ///
  /// In en, this message translates to:
  /// **'With access ({n})'**
  String erpAccessShowWith(int n);

  /// No description provided for @erpAccessShowWithout.
  ///
  /// In en, this message translates to:
  /// **'No access ({n})'**
  String erpAccessShowWithout(int n);

  /// No description provided for @erpAccessFillDefaults.
  ///
  /// In en, this message translates to:
  /// **'Fill from role defaults'**
  String get erpAccessFillDefaults;

  /// No description provided for @erpAccessFillDefaultsBody.
  ///
  /// In en, this message translates to:
  /// **'Role defaults: sales executive = Products, Sales own, Accounting own; KAM = the same for their team; sales manager / GM = everything incl. costs; accounting = Products, Sales, Accounting, Purchasing (no costs); procurement = Products, Deliveries & receipts, Purchasing, costs; logistics manager = Products, Deliveries & receipts. Other roles get nothing. You can change any person afterwards.'**
  String get erpAccessFillDefaultsBody;

  /// No description provided for @erpAccessFillWithout.
  ///
  /// In en, this message translates to:
  /// **'People with no access ({n})'**
  String erpAccessFillWithout(int n);

  /// No description provided for @erpAccessFillEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone, replacing changes ({n})'**
  String erpAccessFillEveryone(int n);

  /// No description provided for @erpAccessUseDefault.
  ///
  /// In en, this message translates to:
  /// **'Back to the role default'**
  String get erpAccessUseDefault;

  /// No description provided for @quoteTestBanner.
  ///
  /// In en, this message translates to:
  /// **'Odoo TEST database (wpc-test-data): quotations here never reach the live Odoo and send no emails.'**
  String get quoteTestBanner;

  /// No description provided for @quoteTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test quotations'**
  String get quoteTestTitle;

  /// No description provided for @quoteTestEmpty.
  ///
  /// In en, this message translates to:
  /// **'No quotations made from WPC yet. Tap \"New quotation\" to try one on the Odoo test database.'**
  String get quoteTestEmpty;

  /// No description provided for @quoteNew.
  ///
  /// In en, this message translates to:
  /// **'New quotation'**
  String get quoteNew;

  /// No description provided for @quoteCreate.
  ///
  /// In en, this message translates to:
  /// **'Create in Odoo'**
  String get quoteCreate;

  /// No description provided for @quoteSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save in Odoo'**
  String get quoteSaveChanges;

  /// No description provided for @quoteEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get quoteEdit;

  /// No description provided for @quoteEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String quoteEditTitle(String name);

  /// No description provided for @quoteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get quoteConfirm;

  /// No description provided for @quoteConfirmAsk.
  ///
  /// In en, this message translates to:
  /// **'Confirm {name} as a sales order? Odoo creates its delivery.'**
  String quoteConfirmAsk(String name);

  /// No description provided for @quoteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get quoteCancel;

  /// No description provided for @quoteCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel {name}? A confirmed order\'s delivery is cancelled too. No email is sent.'**
  String quoteCancelAsk(String name);

  /// No description provided for @quoteToDraft.
  ///
  /// In en, this message translates to:
  /// **'Back to quotation'**
  String get quoteToDraft;

  /// No description provided for @quoteYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get quoteYes;

  /// No description provided for @quoteNotFound.
  ///
  /// In en, this message translates to:
  /// **'Quotation not found'**
  String get quoteNotFound;

  /// No description provided for @demandColOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get demandColOrder;

  /// No description provided for @demandColQuotation.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get demandColQuotation;

  /// No description provided for @demandColValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get demandColValidUntil;

  /// No description provided for @demandTotalReserved.
  ///
  /// In en, this message translates to:
  /// **'Total reserved'**
  String get demandTotalReserved;

  /// No description provided for @demandTotalQuoted.
  ///
  /// In en, this message translates to:
  /// **'Total quoted'**
  String get demandTotalQuoted;

  /// No description provided for @demandColQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity ({uom})'**
  String demandColQty(String uom);

  /// No description provided for @demandReservedFor.
  ///
  /// In en, this message translates to:
  /// **'Reserved for'**
  String get demandReservedFor;

  /// No description provided for @demandNothingReserved.
  ///
  /// In en, this message translates to:
  /// **'Nothing is reserved right now.'**
  String get demandNothingReserved;

  /// No description provided for @demandActiveQuotes.
  ///
  /// In en, this message translates to:
  /// **'Active quotations ({count})'**
  String demandActiveQuotes(int count);

  /// No description provided for @demandQuotedTotal.
  ///
  /// In en, this message translates to:
  /// **'{qty} quoted in total'**
  String demandQuotedTotal(String qty);

  /// No description provided for @demandNoQuotes.
  ///
  /// In en, this message translates to:
  /// **'No active quotation has this product.'**
  String get demandNoQuotes;

  /// No description provided for @demandHiddenCustomer.
  ///
  /// In en, this message translates to:
  /// **'Another salesperson\'s customer'**
  String get demandHiddenCustomer;

  /// No description provided for @demandTransfer.
  ///
  /// In en, this message translates to:
  /// **'Internal transfer'**
  String get demandTransfer;

  /// No description provided for @demandProduction.
  ///
  /// In en, this message translates to:
  /// **'Manufacturing'**
  String get demandProduction;

  /// No description provided for @demandPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly reserved'**
  String get demandPartial;

  /// No description provided for @demandPartialOf.
  ///
  /// In en, this message translates to:
  /// **'Partly reserved – needs {qty}'**
  String demandPartialOf(String qty);

  /// No description provided for @demandValidUntil.
  ///
  /// In en, this message translates to:
  /// **'valid until {date}'**
  String demandValidUntil(String date);

  /// No description provided for @demandReading.
  ///
  /// In en, this message translates to:
  /// **'Reading Odoo…'**
  String get demandReading;

  /// No description provided for @demandReadAt.
  ///
  /// In en, this message translates to:
  /// **'From Odoo at {time}'**
  String demandReadAt(String time);

  /// No description provided for @quoteDocsChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking Odoo for deliveries and invoices…'**
  String get quoteDocsChecking;

  /// No description provided for @quoteDocsCheck.
  ///
  /// In en, this message translates to:
  /// **'Check Odoo for deliveries and invoices'**
  String get quoteDocsCheck;

  /// No description provided for @quoteDocsChecked.
  ///
  /// In en, this message translates to:
  /// **'Deliveries and invoices read from Odoo at {time}'**
  String quoteDocsChecked(String time);

  /// No description provided for @quoteInvoiceNoPdf.
  ///
  /// In en, this message translates to:
  /// **'Odoo makes the invoice PDF once the invoice is posted.'**
  String get quoteInvoiceNoPdf;

  /// No description provided for @quoteOpenQuotation.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String quoteOpenQuotation(String name);

  /// No description provided for @quoteNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You may not create quotations. Ask the sales manager (Settings → ERP access).'**
  String get quoteNotAllowed;

  /// No description provided for @quoteSending.
  ///
  /// In en, this message translates to:
  /// **'Sending to Odoo…'**
  String get quoteSending;

  /// No description provided for @quoteQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting for its turn…'**
  String get quoteQueued;

  /// No description provided for @quoteRunning.
  ///
  /// In en, this message translates to:
  /// **'Odoo is working on it…'**
  String get quoteRunning;

  /// No description provided for @quoteFailed.
  ///
  /// In en, this message translates to:
  /// **'Odoo didn\'t accept it'**
  String get quoteFailed;

  /// No description provided for @quoteConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Changed in Odoo'**
  String get quoteConflictTitle;

  /// No description provided for @quoteConflict.
  ///
  /// In en, this message translates to:
  /// **'Someone changed this order in Odoo after you opened it. The page now shows the latest version: check it and try again.'**
  String get quoteConflict;

  /// No description provided for @quoteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get quoteCustomer;

  /// No description provided for @quoteNotLinked.
  ///
  /// In en, this message translates to:
  /// **'This client isn\'t linked to an Odoo contact yet, so a quotation can\'t be made for it.'**
  String get quoteNotLinked;

  /// No description provided for @quoteOdooContact.
  ///
  /// In en, this message translates to:
  /// **'Odoo contact'**
  String get quoteOdooContact;

  /// No description provided for @quoteOdooContactIs.
  ///
  /// In en, this message translates to:
  /// **'Odoo contact: {name}'**
  String quoteOdooContactIs(String name);

  /// No description provided for @quoteCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get quoteCompany;

  /// No description provided for @quoteCompanyWpc.
  ///
  /// In en, this message translates to:
  /// **'Wood Panels Co'**
  String get quoteCompanyWpc;

  /// No description provided for @quoteCompanyServiceCenter.
  ///
  /// In en, this message translates to:
  /// **'WPC Service Center'**
  String get quoteCompanyServiceCenter;

  /// No description provided for @quoteOdooDefault.
  ///
  /// In en, this message translates to:
  /// **'Odoo\'s default'**
  String get quoteOdooDefault;

  /// No description provided for @quoteCustomerRef.
  ///
  /// In en, this message translates to:
  /// **'Customer reference'**
  String get quoteCustomerRef;

  /// No description provided for @quoteProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get quoteProduct;

  /// No description provided for @quoteQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quoteQty;

  /// No description provided for @quotePrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get quotePrice;

  /// No description provided for @quoteDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get quoteDiscount;

  /// No description provided for @quotePriceHint.
  ///
  /// In en, this message translates to:
  /// **'The price starts at the product\'s sales price; change it to give this customer another price.'**
  String get quotePriceHint;

  /// No description provided for @quoteAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get quoteAddLine;

  /// No description provided for @quoteRemoveLine.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get quoteRemoveLine;

  /// No description provided for @quoteAddSection.
  ///
  /// In en, this message translates to:
  /// **'Add a section'**
  String get quoteAddSection;

  /// No description provided for @quoteAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get quoteAddNote;

  /// No description provided for @quoteSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Section title, e.g. Kitchen'**
  String get quoteSectionHint;

  /// No description provided for @quoteNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note shown on the quotation'**
  String get quoteNoteHint;

  /// No description provided for @quoteDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (shown under the product)'**
  String get quoteDescription;

  /// No description provided for @quoteAddDescription.
  ///
  /// In en, this message translates to:
  /// **'Add description'**
  String get quoteAddDescription;

  /// No description provided for @quoteSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get quoteSubtotal;

  /// No description provided for @quoteNeedText.
  ///
  /// In en, this message translates to:
  /// **'A section or note needs a text'**
  String get quoteNeedText;

  /// No description provided for @quoteTabHint.
  ///
  /// In en, this message translates to:
  /// **'Tab on the last box of the last line adds a new product line. Drag ⋮⋮ to move a line or section.'**
  String get quoteTabHint;

  /// No description provided for @quoteDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move this line'**
  String get quoteDragHint;

  /// No description provided for @quotePdfSaved.
  ///
  /// In en, this message translates to:
  /// **'Odoo\'s PDF is saved in WPC ({when}) – Share PDF uses it without going back to Odoo'**
  String quotePdfSaved(String when);

  /// No description provided for @quotePdfPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the PDF – please wait. It opens by itself as soon as it\'s ready.'**
  String get quotePdfPreparing;

  /// No description provided for @quotePdfPreparingShort.
  ///
  /// In en, this message translates to:
  /// **'Preparing PDF…'**
  String get quotePdfPreparingShort;

  /// No description provided for @quoteLangIs.
  ///
  /// In en, this message translates to:
  /// **'Odoo makes this quotation in {lang}'**
  String quoteLangIs(String lang);

  /// No description provided for @quoteLangArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get quoteLangArabic;

  /// No description provided for @quoteLangEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get quoteLangEnglish;

  /// No description provided for @quoteLangNotSet.
  ///
  /// In en, this message translates to:
  /// **'The customer has no language set in Odoo'**
  String get quoteLangNotSet;

  /// No description provided for @quoteLangChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the quotation language…'**
  String get quoteLangChecking;

  /// No description provided for @quoteLangUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the customer\'s language from Odoo'**
  String get quoteLangUnknown;

  /// No description provided for @quoteLangHint.
  ///
  /// In en, this message translates to:
  /// **'to change it, change the customer\'s language on their contact in Odoo'**
  String get quoteLangHint;

  /// No description provided for @quoteStockShort.
  ///
  /// In en, this message translates to:
  /// **'Only {free} {uom} free in {warehouse} – {asked} on this quotation'**
  String quoteStockShort(
    String free,
    String uom,
    String warehouse,
    String asked,
  );

  /// No description provided for @quoteStockNone.
  ///
  /// In en, this message translates to:
  /// **'Not in stock in {warehouse} – {asked} {uom} on this quotation'**
  String quoteStockNone(String warehouse, String asked, String uom);

  /// No description provided for @quoteStockElsewhere.
  ///
  /// In en, this message translates to:
  /// **'enough in {list}'**
  String quoteStockElsewhere(String list);

  /// No description provided for @quoteStockFrom.
  ///
  /// In en, this message translates to:
  /// **'Stock is checked in {warehouse}'**
  String quoteStockFrom(String warehouse);

  /// No description provided for @quoteStockFromAt.
  ///
  /// In en, this message translates to:
  /// **'Stock is checked in {warehouse} (stock as of {when})'**
  String quoteStockFromAt(String warehouse, String when);

  /// No description provided for @quoteStockInfo.
  ///
  /// In en, this message translates to:
  /// **'Stock in every warehouse'**
  String get quoteStockInfo;

  /// No description provided for @quoteStockThisClient.
  ///
  /// In en, this message translates to:
  /// **'this client'**
  String get quoteStockThisClient;

  /// No description provided for @quoteStockTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get quoteStockTotal;

  /// No description provided for @quoteStockNotTracked.
  ///
  /// In en, this message translates to:
  /// **'Odoo doesn\'t track stock for this product.'**
  String get quoteStockNotTracked;

  /// No description provided for @quoteStockAsOf.
  ///
  /// In en, this message translates to:
  /// **'Stock as of {when}'**
  String quoteStockAsOf(String when);

  /// No description provided for @quoteTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get quoteTerms;

  /// No description provided for @quoteTemplate.
  ///
  /// In en, this message translates to:
  /// **'Quotation template'**
  String get quoteTemplate;

  /// No description provided for @quoteNoTemplate.
  ///
  /// In en, this message translates to:
  /// **'No template'**
  String get quoteNoTemplate;

  /// No description provided for @quoteEditTerms.
  ///
  /// In en, this message translates to:
  /// **'Change the terms for this quotation'**
  String get quoteEditTerms;

  /// No description provided for @quoteTermsFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'Odoo adds these terms from the template.'**
  String get quoteTermsFromTemplate;

  /// No description provided for @quoteTermsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading Odoo\'s templates… (they appear after the next product sync)'**
  String get quoteTermsLoading;

  /// No description provided for @quoteTermsTab.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get quoteTermsTab;

  /// No description provided for @quoteNoTerms.
  ///
  /// In en, this message translates to:
  /// **'No terms on this quotation.'**
  String get quoteNoTerms;

  /// No description provided for @quoteNote.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions / note'**
  String get quoteNote;

  /// No description provided for @quoteEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate before VAT: {amount} (Odoo sets the final prices)'**
  String quoteEstimate(String amount);

  /// No description provided for @quoteNeedCustomer.
  ///
  /// In en, this message translates to:
  /// **'Pick a customer linked to Odoo'**
  String get quoteNeedCustomer;

  /// No description provided for @quoteNeedCompany.
  ///
  /// In en, this message translates to:
  /// **'Pick the company'**
  String get quoteNeedCompany;

  /// No description provided for @quoteNeedLines.
  ///
  /// In en, this message translates to:
  /// **'Add at least one product'**
  String get quoteNeedLines;

  /// No description provided for @quoteNeedProduct.
  ///
  /// In en, this message translates to:
  /// **'Pick a product'**
  String get quoteNeedProduct;

  /// No description provided for @quoteBadQty.
  ///
  /// In en, this message translates to:
  /// **'Each quantity must be above 0'**
  String get quoteBadQty;

  /// No description provided for @quoteBadPrice.
  ///
  /// In en, this message translates to:
  /// **'A price can\'t be negative'**
  String get quoteBadPrice;

  /// No description provided for @quoteBadDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount must be 0–100 %'**
  String get quoteBadDiscount;

  /// No description provided for @erpAccessQuotes.
  ///
  /// In en, this message translates to:
  /// **'Quotations'**
  String get erpAccessQuotes;

  /// No description provided for @erpAccessQuotesHint.
  ///
  /// In en, this message translates to:
  /// **'May create, edit, confirm and cancel quotations from WPC for the customers their Sales level covers (Odoo test database for now)'**
  String get erpAccessQuotesHint;

  /// No description provided for @erpAccessPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchase orders'**
  String get erpAccessPurchases;

  /// No description provided for @erpAccessPurchasesHint.
  ///
  /// In en, this message translates to:
  /// **'May create, edit, confirm and cancel RFQs / purchase orders and write the calculated min / max to Odoo (Odoo test database for now). Needs Purchasing \"all\"'**
  String get erpAccessPurchasesHint;

  /// No description provided for @poTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test RFQs'**
  String get poTestTitle;

  /// No description provided for @poTestEmpty.
  ///
  /// In en, this message translates to:
  /// **'No RFQs made from WPC yet. Tap \"New RFQ\" – it is written to the Odoo test database, never the live one.'**
  String get poTestEmpty;

  /// No description provided for @poNew.
  ///
  /// In en, this message translates to:
  /// **'New RFQ'**
  String get poNew;

  /// No description provided for @poCreate.
  ///
  /// In en, this message translates to:
  /// **'Create RFQ'**
  String get poCreate;

  /// No description provided for @poDocsChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking Odoo for receipts and bills…'**
  String get poDocsChecking;

  /// No description provided for @poDocsCheck.
  ///
  /// In en, this message translates to:
  /// **'Check Odoo for receipts and bills'**
  String get poDocsCheck;

  /// No description provided for @poDocsChecked.
  ///
  /// In en, this message translates to:
  /// **'Receipts and bills read from Odoo at {time}'**
  String poDocsChecked(String time);

  /// No description provided for @poCreateOrder.
  ///
  /// In en, this message translates to:
  /// **'Create purchase order'**
  String get poCreateOrder;

  /// No description provided for @poCreateOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Creates the order in Odoo and confirms it at once, without the RFQ step (for products bought without asking the supplier first)'**
  String get poCreateOrderHint;

  /// No description provided for @poEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String poEditTitle(String name);

  /// No description provided for @poConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm order'**
  String get poConfirm;

  /// No description provided for @poConfirmAsk.
  ///
  /// In en, this message translates to:
  /// **'Confirm {name} as a purchase order?'**
  String poConfirmAsk(String name);

  /// No description provided for @poCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel {name}?'**
  String poCancelAsk(String name);

  /// No description provided for @poToDraft.
  ///
  /// In en, this message translates to:
  /// **'Back to RFQ'**
  String get poToDraft;

  /// No description provided for @poNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You may not create purchase orders. Ask the sales manager to turn on \"Purchase orders\" for you on ERP access.'**
  String get poNotAllowed;

  /// No description provided for @poNeedVendor.
  ///
  /// In en, this message translates to:
  /// **'Pick the vendor'**
  String get poNeedVendor;

  /// No description provided for @poTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get poTerms;

  /// No description provided for @poTermsHint.
  ///
  /// In en, this message translates to:
  /// **'Optional – shipping, packing, payment … (printed on the RFQ)'**
  String get poTermsHint;

  /// No description provided for @poPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Leave the price empty and Odoo uses the vendor\'s price list. Each line shows what is already on order and how many customers have the item on an open quotation.'**
  String get poPriceHint;

  /// No description provided for @poOdooPrice.
  ///
  /// In en, this message translates to:
  /// **'Odoo price'**
  String get poOdooPrice;

  /// No description provided for @poEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate (typed prices): {amount}'**
  String poEstimate(String amount);

  /// No description provided for @poProductInfo.
  ///
  /// In en, this message translates to:
  /// **'Stock, orders and min / max'**
  String get poProductInfo;

  /// No description provided for @poAlreadyOrdered.
  ///
  /// In en, this message translates to:
  /// **'Already ordered: {qty} {uom} still to arrive on {orders}'**
  String poAlreadyOrdered(String qty, String uom, String orders);

  /// No description provided for @poQuotedBy.
  ///
  /// In en, this message translates to:
  /// **'Quoted to {customers, plural, =1{1 customer} other{{customers} customers}} on {orders, plural, =1{1 open quotation} other{{orders} open quotations}} ({qty} {uom})'**
  String poQuotedBy(int customers, int orders, String qty, String uom);

  /// No description provided for @poQuotedShort.
  ///
  /// In en, this message translates to:
  /// **'{customers} customers · {qty}'**
  String poQuotedShort(int customers, String qty);

  /// No description provided for @poFreeStock.
  ///
  /// In en, this message translates to:
  /// **'Free {qty} {uom}'**
  String poFreeStock(String qty, String uom);

  /// No description provided for @poSoldMonth.
  ///
  /// In en, this message translates to:
  /// **'sells {qty} a month'**
  String poSoldMonth(String qty);

  /// No description provided for @poMinMax.
  ///
  /// In en, this message translates to:
  /// **'min / max {min} / {max}'**
  String poMinMax(String min, String max);

  /// No description provided for @poVendorPrice.
  ///
  /// In en, this message translates to:
  /// **'vendor price {price}'**
  String poVendorPrice(String price);

  /// No description provided for @poBelowMin.
  ///
  /// In en, this message translates to:
  /// **'Below min – order {qty} {uom} to reach max'**
  String poBelowMin(String qty, String uom);

  /// No description provided for @poCoversMax.
  ///
  /// In en, this message translates to:
  /// **'This RFQ brings the stock up to max'**
  String get poCoversMax;

  /// No description provided for @poOnRfqs.
  ///
  /// In en, this message translates to:
  /// **'On RFQs'**
  String get poOnRfqs;

  /// No description provided for @poOpenOrders.
  ///
  /// In en, this message translates to:
  /// **'Open RFQs and purchase orders'**
  String get poOpenOrders;

  /// No description provided for @poNoOpenOrders.
  ///
  /// In en, this message translates to:
  /// **'Nothing on order.'**
  String get poNoOpenOrders;

  /// No description provided for @poOpenQty.
  ///
  /// In en, this message translates to:
  /// **'Still to arrive'**
  String get poOpenQty;

  /// No description provided for @poTestTag.
  ///
  /// In en, this message translates to:
  /// **'test'**
  String get poTestTag;

  /// No description provided for @poVendorPrices.
  ///
  /// In en, this message translates to:
  /// **'Vendor prices (Odoo)'**
  String get poVendorPrices;

  /// No description provided for @poMinQty.
  ///
  /// In en, this message translates to:
  /// **'from {qty}'**
  String poMinQty(String qty);

  /// No description provided for @poStockPerWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Stock in each warehouse'**
  String get poStockPerWarehouse;

  /// No description provided for @reorderTitle.
  ///
  /// In en, this message translates to:
  /// **'Min / max'**
  String get reorderTitle;

  /// No description provided for @reorderEmpty.
  ///
  /// In en, this message translates to:
  /// **'No products match.'**
  String get reorderEmpty;

  /// No description provided for @reorderFirstSync.
  ///
  /// In en, this message translates to:
  /// **'The planning data is read from Odoo every 15 minutes – tap \"Read Odoo now\" for the first read.'**
  String get reorderFirstSync;

  /// No description provided for @reorderToOrderShort.
  ///
  /// In en, this message translates to:
  /// **'Order {qty} {uom}'**
  String reorderToOrderShort(String qty, String uom);

  /// No description provided for @reorderCardSold.
  ///
  /// In en, this message translates to:
  /// **'Sells {qty} {uom} a month · free {free}'**
  String reorderCardSold(String qty, String uom, String free);

  /// No description provided for @reorderCardMinMax.
  ///
  /// In en, this message translates to:
  /// **'Min / max {calc} · Odoo {odoo}'**
  String reorderCardMinMax(String calc, String odoo);

  /// No description provided for @reorderColAverage.
  ///
  /// In en, this message translates to:
  /// **'Sold a month'**
  String get reorderColAverage;

  /// No description provided for @reorderColOnOrder.
  ///
  /// In en, this message translates to:
  /// **'On order'**
  String get reorderColOnOrder;

  /// No description provided for @reorderColQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quoted to customers'**
  String get reorderColQuoted;

  /// No description provided for @reorderColLead.
  ///
  /// In en, this message translates to:
  /// **'Lead days'**
  String get reorderColLead;

  /// No description provided for @reorderColSuggested.
  ///
  /// In en, this message translates to:
  /// **'Min / max (calculated)'**
  String get reorderColSuggested;

  /// No description provided for @reorderColOdoo.
  ///
  /// In en, this message translates to:
  /// **'Min / max in Odoo'**
  String get reorderColOdoo;

  /// No description provided for @reorderColToOrder.
  ///
  /// In en, this message translates to:
  /// **'To order'**
  String get reorderColToOrder;

  /// No description provided for @reorderMonthsShort.
  ///
  /// In en, this message translates to:
  /// **'{months} months of stock'**
  String reorderMonthsShort(String months);

  /// No description provided for @reorderRfqShort.
  ///
  /// In en, this message translates to:
  /// **'+ {qty} on RFQs'**
  String reorderRfqShort(String qty);

  /// No description provided for @reorderCustomers.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 customer} other{{n} customers}}'**
  String reorderCustomers(int n);

  /// No description provided for @reorderNoSales.
  ///
  /// In en, this message translates to:
  /// **'no sales'**
  String get reorderNoSales;

  /// No description provided for @reorderTestApplied.
  ///
  /// In en, this message translates to:
  /// **'test DB: {minmax}'**
  String reorderTestApplied(String minmax);

  /// No description provided for @reorderBelowCount.
  ///
  /// In en, this message translates to:
  /// **'Below min ({n})'**
  String reorderBelowCount(int n);

  /// No description provided for @reorderDiffersCount.
  ///
  /// In en, this message translates to:
  /// **'Differs from Odoo ({n})'**
  String reorderDiffersCount(int n);

  /// No description provided for @reorderNoRuleCount.
  ///
  /// In en, this message translates to:
  /// **'No rule in Odoo ({n})'**
  String reorderNoRuleCount(int n);

  /// No description provided for @reorderOnOrderCount.
  ///
  /// In en, this message translates to:
  /// **'On order ({n})'**
  String reorderOnOrderCount(int n);

  /// No description provided for @reorderQuotedCount.
  ///
  /// In en, this message translates to:
  /// **'Quoted to customers ({n})'**
  String reorderQuotedCount(int n);

  /// No description provided for @reorderNoSalesCount.
  ///
  /// In en, this message translates to:
  /// **'No sales ({n})'**
  String reorderNoSalesCount(int n);

  /// No description provided for @reorderApplyButton.
  ///
  /// In en, this message translates to:
  /// **'Write min / max to Odoo ({n})'**
  String reorderApplyButton(int n);

  /// No description provided for @reorderRfqButton.
  ///
  /// In en, this message translates to:
  /// **'New RFQ with the {n} below min'**
  String reorderRfqButton(int n);

  /// No description provided for @reorderApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Write min / max to Odoo'**
  String get reorderApplyTitle;

  /// No description provided for @reorderApplyAsk.
  ///
  /// In en, this message translates to:
  /// **'Write the calculated min / max of {n, plural, =1{1 product} other{{n} products}} to the reordering rules of {warehouse} on the Odoo TEST database? Missing rules are created.'**
  String reorderApplyAsk(int n, String warehouse);

  /// No description provided for @reorderApplyLimit.
  ///
  /// In en, this message translates to:
  /// **'At most 300 at once – the first 300 shown are written.'**
  String get reorderApplyLimit;

  /// No description provided for @reorderApply.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get reorderApply;

  /// No description provided for @reorderApplied.
  ///
  /// In en, this message translates to:
  /// **'Odoo test database: {updated} changed, {created} added, {unchanged} already right, {failed} failed'**
  String reorderApplied(
    String updated,
    String created,
    String unchanged,
    String failed,
  );

  /// No description provided for @reorderSummaryHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a product for its orders, vendor prices and customers\' quotations. The buttons work on the products shown (use the filters).'**
  String get reorderSummaryHint;

  /// No description provided for @reorderSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Min / max settings'**
  String get reorderSettingsTitle;

  /// No description provided for @reorderSettingsLine.
  ///
  /// In en, this message translates to:
  /// **'Average of {months} months · keep {cover} months of stock · lead time {lead} days · {warehouse}'**
  String reorderSettingsLine(
    int months,
    String cover,
    int lead,
    String warehouse,
  );

  /// No description provided for @reorderFormula.
  ///
  /// In en, this message translates to:
  /// **'Min = average sold a month × months of stock to keep. Max = Min + what sells during the lead time. One number per product for the whole company, rounded up to the Odoo rule\'s order multiple, written to the replenishment warehouse\'s rule.'**
  String get reorderFormula;

  /// No description provided for @reorderSalesMonths.
  ///
  /// In en, this message translates to:
  /// **'Months of sales (average)'**
  String get reorderSalesMonths;

  /// No description provided for @reorderCoverMonths.
  ///
  /// In en, this message translates to:
  /// **'Months of stock to keep (min)'**
  String get reorderCoverMonths;

  /// No description provided for @reorderLeadDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Lead time (days)'**
  String get reorderLeadDaysLabel;

  /// No description provided for @reorderWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Replenishment warehouse (Odoo rule)'**
  String get reorderWarehouse;

  /// No description provided for @reorderVendorLead.
  ///
  /// In en, this message translates to:
  /// **'Lead time per vendor'**
  String get reorderVendorLead;

  /// No description provided for @reorderVendorLeadAdd.
  ///
  /// In en, this message translates to:
  /// **'Vendor lead time'**
  String get reorderVendorLeadAdd;

  /// No description provided for @reorderVendorLeadNone.
  ///
  /// In en, this message translates to:
  /// **'Same lead time for every vendor.'**
  String get reorderVendorLeadNone;

  /// No description provided for @reorderLeadDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String reorderLeadDays(int n);

  /// No description provided for @reorderSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Min / max settings saved'**
  String get reorderSettingsSaved;

  /// No description provided for @reorderMinMaxTitle.
  ///
  /// In en, this message translates to:
  /// **'Min / max'**
  String get reorderMinMaxTitle;

  /// No description provided for @reorderExplain.
  ///
  /// In en, this message translates to:
  /// **'Sells {avg} {uom} a month (average of {months} months). Min = {avg} × {cover} months = {min}. Max = Min + {lead} days of sales = {max}.'**
  String reorderExplain(
    String avg,
    String uom,
    int months,
    String cover,
    String min,
    int lead,
    String max,
  );

  /// No description provided for @reorderOdooNone.
  ///
  /// In en, this message translates to:
  /// **'Odoo has no reordering rule for it in the replenishment warehouse.'**
  String get reorderOdooNone;

  /// No description provided for @reorderOdooIs.
  ///
  /// In en, this message translates to:
  /// **'In Odoo now: min {min}, max {max}.'**
  String reorderOdooIs(String min, String max);

  /// No description provided for @poLastPaid.
  ///
  /// In en, this message translates to:
  /// **'Last paid {price} / {uom} to {vendor} · {order} · {date}'**
  String poLastPaid(
    String price,
    String uom,
    String vendor,
    String order,
    String date,
  );

  /// No description provided for @poLastPrices.
  ///
  /// In en, this message translates to:
  /// **'Last prices paid'**
  String get poLastPrices;

  /// No description provided for @receiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive goods'**
  String get receiveTitle;

  /// No description provided for @receiveCheck.
  ///
  /// In en, this message translates to:
  /// **'Read the open receipts from Odoo again'**
  String get receiveCheck;

  /// No description provided for @receiveChecking.
  ///
  /// In en, this message translates to:
  /// **'Reading the open receipts from Odoo…'**
  String get receiveChecking;

  /// No description provided for @receiveChecked.
  ///
  /// In en, this message translates to:
  /// **'Read from Odoo at {time}'**
  String receiveChecked(String time);

  /// No description provided for @receiveSearch.
  ///
  /// In en, this message translates to:
  /// **'Search receipt, vendor, order or product'**
  String get receiveSearch;

  /// No description provided for @receiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No receipts waiting to be received'**
  String get receiveEmpty;

  /// No description provided for @receiveLines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}}'**
  String receiveLines(int count);

  /// No description provided for @receiveOrdered.
  ///
  /// In en, this message translates to:
  /// **'Ordered {qty} {uom}'**
  String receiveOrdered(String qty, String uom);

  /// No description provided for @receiveReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get receiveReceived;

  /// No description provided for @receiveGot.
  ///
  /// In en, this message translates to:
  /// **'Received {qty} {uom}'**
  String receiveGot(String qty, String uom);

  /// No description provided for @receiveAllOfIt.
  ///
  /// In en, this message translates to:
  /// **'All of it arrived'**
  String get receiveAllOfIt;

  /// No description provided for @receiveFillAll.
  ///
  /// In en, this message translates to:
  /// **'Everything arrived'**
  String get receiveFillAll;

  /// No description provided for @receiveClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get receiveClearAll;

  /// No description provided for @receiveValidate.
  ///
  /// In en, this message translates to:
  /// **'Validate receipt'**
  String get receiveValidate;

  /// No description provided for @receiveExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected {day}'**
  String receiveExpected(String day);

  /// No description provided for @receiveViewOnly.
  ///
  /// In en, this message translates to:
  /// **'You can see this receipt but not validate it. Ask the sales manager (Settings → ERP access → Receive goods).'**
  String get receiveViewOnly;

  /// No description provided for @receiveNotOpen.
  ///
  /// In en, this message translates to:
  /// **'This receipt is {state} – nothing to receive.'**
  String receiveNotOpen(String state);

  /// No description provided for @receiveEnterQty.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one received quantity'**
  String get receiveEnterQty;

  /// No description provided for @receiveShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Not everything arrived'**
  String get receiveShortTitle;

  /// No description provided for @receiveShortBody.
  ///
  /// In en, this message translates to:
  /// **'Some products arrived short. Will the rest still come from the supplier?'**
  String get receiveShortBody;

  /// No description provided for @receiveBackorder.
  ///
  /// In en, this message translates to:
  /// **'Yes – keep the rest as a backorder'**
  String get receiveBackorder;

  /// No description provided for @receiveNoBackorder.
  ///
  /// In en, this message translates to:
  /// **'No – close it short'**
  String get receiveNoBackorder;

  /// No description provided for @receiveOverTitle.
  ///
  /// In en, this message translates to:
  /// **'More than ordered'**
  String get receiveOverTitle;

  /// No description provided for @receiveOverBody.
  ///
  /// In en, this message translates to:
  /// **'Some quantities are more than what was ordered. Receive them anyway?'**
  String get receiveOverBody;

  /// No description provided for @receiveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Receive anyway'**
  String get receiveAnyway;

  /// No description provided for @receiveDone.
  ///
  /// In en, this message translates to:
  /// **'{name} received'**
  String receiveDone(String name);

  /// No description provided for @receiveDoneBackorder.
  ///
  /// In en, this message translates to:
  /// **'{name} received – the rest is waiting in {backorder}'**
  String receiveDoneBackorder(String name, String backorder);

  /// No description provided for @erpAccessReceives.
  ///
  /// In en, this message translates to:
  /// **'Receive goods'**
  String get erpAccessReceives;

  /// No description provided for @erpAccessReceivesHint.
  ///
  /// In en, this message translates to:
  /// **'May enter received quantities and validate receipts (Odoo test database for now). Needs Deliveries & receipts \"all\"'**
  String get erpAccessReceivesHint;

  /// No description provided for @receiveToReceive.
  ///
  /// In en, this message translates to:
  /// **'To receive ({count})'**
  String receiveToReceive(int count);

  /// No description provided for @receiveReceivedTab.
  ///
  /// In en, this message translates to:
  /// **'Received ({count})'**
  String receiveReceivedTab(int count);

  /// No description provided for @receiveNoneReceived.
  ///
  /// In en, this message translates to:
  /// **'Nothing received in the last 30 days'**
  String get receiveNoneReceived;

  /// No description provided for @returnToVendor.
  ///
  /// In en, this message translates to:
  /// **'Return to supplier'**
  String get returnToVendor;

  /// No description provided for @returnTitle.
  ///
  /// In en, this message translates to:
  /// **'Return – {name}'**
  String returnTitle(String name);

  /// No description provided for @returnSent.
  ///
  /// In en, this message translates to:
  /// **'Sent back {qty} {uom}'**
  String returnSent(String qty, String uom);

  /// No description provided for @returnReturnedQty.
  ///
  /// In en, this message translates to:
  /// **'returned {qty} {uom}'**
  String returnReturnedQty(String qty, String uom);

  /// No description provided for @returnOfReceipt.
  ///
  /// In en, this message translates to:
  /// **'Return of {name}'**
  String returnOfReceipt(String name);

  /// No description provided for @returnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Returns to the supplier ({count})'**
  String returnsTitle(int count);

  /// No description provided for @returnHowMany.
  ///
  /// In en, this message translates to:
  /// **'How much goes back?'**
  String get returnHowMany;

  /// No description provided for @returnQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnQtyLabel;

  /// No description provided for @returnAllOfIt.
  ///
  /// In en, this message translates to:
  /// **'Return all of it'**
  String get returnAllOfIt;

  /// No description provided for @returnAtMost.
  ///
  /// In en, this message translates to:
  /// **'At most {qty}'**
  String returnAtMost(String qty);

  /// No description provided for @returnReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason *'**
  String get returnReasonTitle;

  /// No description provided for @returnReasonDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get returnReasonDamaged;

  /// No description provided for @returnReasonWrongItem.
  ///
  /// In en, this message translates to:
  /// **'Wrong item'**
  String get returnReasonWrongItem;

  /// No description provided for @returnReasonExtra.
  ///
  /// In en, this message translates to:
  /// **'More than ordered'**
  String get returnReasonExtra;

  /// No description provided for @returnReasonQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality problem'**
  String get returnReasonQuality;

  /// No description provided for @returnReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get returnReasonOther;

  /// No description provided for @returnNote.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get returnNote;

  /// No description provided for @returnNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Details *'**
  String get returnNoteRequired;

  /// No description provided for @returnProblemQty.
  ///
  /// In en, this message translates to:
  /// **'Enter how much goes back'**
  String get returnProblemQty;

  /// No description provided for @returnProblemTooMuch.
  ///
  /// In en, this message translates to:
  /// **'More than what can still go back on a line'**
  String get returnProblemTooMuch;

  /// No description provided for @returnProblemReason.
  ///
  /// In en, this message translates to:
  /// **'Pick a reason'**
  String get returnProblemReason;

  /// No description provided for @returnProblemNote.
  ///
  /// In en, this message translates to:
  /// **'Write why the goods go back'**
  String get returnProblemNote;

  /// No description provided for @returnLowersReceived.
  ///
  /// In en, this message translates to:
  /// **'The purchase order\'s received quantity goes down by what goes back, so accounting expects a credit note or a replacement from the supplier.'**
  String get returnLowersReceived;

  /// No description provided for @returnConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Return to {vendor}?'**
  String returnConfirmTitle(String vendor);

  /// No description provided for @returnConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The goods leave the stock now and Odoo records the return.'**
  String get returnConfirmBody;

  /// No description provided for @returnDone.
  ///
  /// In en, this message translates to:
  /// **'Returned – {name}'**
  String returnDone(String name);

  /// No description provided for @returnNothingLeft.
  ///
  /// In en, this message translates to:
  /// **'Everything of this receipt has gone back already.'**
  String get returnNothingLeft;

  /// No description provided for @returnPill.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnPill;

  /// No description provided for @erpAccessWarehouses.
  ///
  /// In en, this message translates to:
  /// **'Warehouses'**
  String get erpAccessWarehouses;

  /// No description provided for @erpAccessWarehousesHint.
  ///
  /// In en, this message translates to:
  /// **'Receiving and returns: only the receipts of these warehouses. None ticked = every warehouse.'**
  String get erpAccessWarehousesHint;

  /// No description provided for @erpAccessWarehousesOf.
  ///
  /// In en, this message translates to:
  /// **'Warehouses of {name}'**
  String erpAccessWarehousesOf(String name);

  /// No description provided for @erpAccessAllWarehouses.
  ///
  /// In en, this message translates to:
  /// **'All warehouses'**
  String get erpAccessAllWarehouses;

  /// No description provided for @receiveOtherWarehouse.
  ///
  /// In en, this message translates to:
  /// **'This receipt is for {warehouse}, not one of your warehouses – you can only look at it.'**
  String receiveOtherWarehouse(String warehouse);

  /// No description provided for @returnPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos of the goods going back (damage, labels)'**
  String get returnPhotosTitle;

  /// No description provided for @receivePhotosMax.
  ///
  /// In en, this message translates to:
  /// **'At most {count} files at a time'**
  String receivePhotosMax(int count);

  /// No description provided for @receivePhotosAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file added and attached in Odoo} other{{count} files added and attached in Odoo}}'**
  String receivePhotosAdded(int count);

  /// No description provided for @receivePhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Photos and delivery note} other{Photos and delivery note ({count})}}'**
  String receivePhotosTitle(int count);

  /// No description provided for @receiveAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get receiveAddPhoto;

  /// No description provided for @receivePhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the supplier\'s delivery note and of any damage. They are sent with the receipt and attached to it in Odoo.'**
  String get receivePhotosHint;

  /// No description provided for @receivePhotosHintLater.
  ///
  /// In en, this message translates to:
  /// **'Add the delivery note or photos now – they are attached to the receipt in Odoo at once.'**
  String get receivePhotosHintLater;

  /// No description provided for @receivePhotoInOdoo.
  ///
  /// In en, this message translates to:
  /// **'in Odoo'**
  String get receivePhotoInOdoo;

  /// No description provided for @receivePhotoWaiting.
  ///
  /// In en, this message translates to:
  /// **'Sent with the receipt'**
  String get receivePhotoWaiting;

  /// No description provided for @erpAccessBills.
  ///
  /// In en, this message translates to:
  /// **'Vendor bills'**
  String get erpAccessBills;

  /// No description provided for @erpAccessBillsHint.
  ///
  /// In en, this message translates to:
  /// **'May enter, confirm, reset and cancel vendor bills (Odoo test database for now). Needs Purchasing \"all\"'**
  String get erpAccessBillsHint;

  /// No description provided for @billTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test vendor bills'**
  String get billTestTitle;

  /// No description provided for @billTestEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vendor bills on the test database yet. Create one from a confirmed test purchase order (\"Create bill\"), or start a bill without an order.'**
  String get billTestEmpty;

  /// No description provided for @billCreateFromPo.
  ///
  /// In en, this message translates to:
  /// **'Create bill'**
  String get billCreateFromPo;

  /// No description provided for @billNoPo.
  ///
  /// In en, this message translates to:
  /// **'Bill without an order'**
  String get billNoPo;

  /// No description provided for @billForOrder.
  ///
  /// In en, this message translates to:
  /// **'Bill for {order}'**
  String billForOrder(String order);

  /// No description provided for @billEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String billEditTitle(String name);

  /// No description provided for @billDate.
  ///
  /// In en, this message translates to:
  /// **'Bill date'**
  String get billDate;

  /// No description provided for @billDue.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get billDue;

  /// No description provided for @billDueHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = from the payment terms'**
  String get billDueHint;

  /// No description provided for @billRef.
  ///
  /// In en, this message translates to:
  /// **'Bill reference'**
  String get billRef;

  /// No description provided for @billRefHint.
  ///
  /// In en, this message translates to:
  /// **'The vendor\'s invoice number'**
  String get billRefHint;

  /// No description provided for @billLinesFromPo.
  ///
  /// In en, this message translates to:
  /// **'Order lines – quantity to bill'**
  String get billLinesFromPo;

  /// No description provided for @billZeroLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Starts with what\'s received and not billed yet. Lines left at 0 aren\'t put on the bill.'**
  String get billZeroLeftOut;

  /// No description provided for @billLineFacts.
  ///
  /// In en, this message translates to:
  /// **'Ordered {ordered} · received {received} · billed {billed} {uom}'**
  String billLineFacts(
    String ordered,
    String received,
    String billed,
    String uom,
  );

  /// No description provided for @billTooMuch.
  ///
  /// In en, this message translates to:
  /// **'More than Odoo expects to bill (received / ordered − billed)'**
  String get billTooMuch;

  /// No description provided for @billTooMuchTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill more than expected?'**
  String get billTooMuchTitle;

  /// No description provided for @billTooMuchBody.
  ///
  /// In en, this message translates to:
  /// **'These lines bill more than received or ordered and not billed yet: {lines}. Odoo allows it.'**
  String billTooMuchBody(String lines);

  /// No description provided for @billLineProductOrText.
  ///
  /// In en, this message translates to:
  /// **'Product or description'**
  String get billLineProductOrText;

  /// No description provided for @billLineText.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get billLineText;

  /// No description provided for @billAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add a line'**
  String get billAddLine;

  /// No description provided for @billUntaxedTotal.
  ///
  /// In en, this message translates to:
  /// **'Untaxed total: {amount}'**
  String billUntaxedTotal(String amount);

  /// No description provided for @billTaxNote.
  ///
  /// In en, this message translates to:
  /// **'Odoo adds VAT from the order\'s / product\'s taxes'**
  String get billTaxNote;

  /// No description provided for @billSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get billSaveDraft;

  /// No description provided for @billSaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save and confirm'**
  String get billSaveConfirm;

  /// No description provided for @billConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm bill'**
  String get billConfirm;

  /// No description provided for @billConfirmAsk.
  ///
  /// In en, this message translates to:
  /// **'Confirm {name}? Odoo posts it to the accounts.'**
  String billConfirmAsk(String name);

  /// No description provided for @billToDraft.
  ///
  /// In en, this message translates to:
  /// **'Reset to draft'**
  String get billToDraft;

  /// No description provided for @billCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel bill'**
  String get billCancel;

  /// No description provided for @billCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel {name}?'**
  String billCancelAsk(String name);

  /// No description provided for @billNeedDate.
  ///
  /// In en, this message translates to:
  /// **'Pick the bill date'**
  String get billNeedDate;

  /// No description provided for @billDueBefore.
  ///
  /// In en, this message translates to:
  /// **'The due date is before the bill date'**
  String get billDueBefore;

  /// No description provided for @billNeedLines.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line with a quantity'**
  String get billNeedLines;

  /// No description provided for @billBadPrice.
  ///
  /// In en, this message translates to:
  /// **'Every line needs a price (0 or more)'**
  String get billBadPrice;

  /// No description provided for @billNeedProduct.
  ///
  /// In en, this message translates to:
  /// **'Pick a product or type a description on every line'**
  String get billNeedProduct;

  /// No description provided for @billNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can see vendor bills but not enter them. Ask the sales manager (Settings → ERP access → Vendor bills).'**
  String get billNotAllowed;

  /// No description provided for @billPostFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved as a draft, but Odoo didn\'t confirm it: {error}'**
  String billPostFailed(String error);

  /// No description provided for @vendorTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test vendors'**
  String get vendorTestTitle;

  /// No description provided for @vendorTestEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vendors added from WPC yet.'**
  String get vendorTestEmpty;

  /// No description provided for @vendorNew.
  ///
  /// In en, this message translates to:
  /// **'Add vendor'**
  String get vendorNew;

  /// No description provided for @vendorAddNew.
  ///
  /// In en, this message translates to:
  /// **'New vendor'**
  String get vendorAddNew;

  /// No description provided for @vendorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String vendorEditTitle(String name);

  /// No description provided for @vendorIsCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get vendorIsCompany;

  /// No description provided for @vendorIsPerson.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get vendorIsPerson;

  /// No description provided for @vendorName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get vendorName;

  /// No description provided for @vendorVat.
  ///
  /// In en, this message translates to:
  /// **'VAT number'**
  String get vendorVat;

  /// No description provided for @vendorCr.
  ///
  /// In en, this message translates to:
  /// **'CR number'**
  String get vendorCr;

  /// No description provided for @vendorPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get vendorPhone;

  /// No description provided for @vendorMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get vendorMobile;

  /// No description provided for @vendorEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get vendorEmail;

  /// No description provided for @vendorStreet.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get vendorStreet;

  /// No description provided for @vendorCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get vendorCity;

  /// No description provided for @vendorCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get vendorCountry;

  /// No description provided for @vendorNoCountry.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get vendorNoCountry;

  /// No description provided for @vendorCurrency.
  ///
  /// In en, this message translates to:
  /// **'Purchase currency'**
  String get vendorCurrency;

  /// No description provided for @vendorCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Odoo uses it for this vendor\'s RFQs'**
  String get vendorCurrencyHint;

  /// No description provided for @vendorCurrencyDefault.
  ///
  /// In en, this message translates to:
  /// **'Company currency (SAR)'**
  String get vendorCurrencyDefault;

  /// No description provided for @vendorNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get vendorNotes;

  /// No description provided for @vendorNeedName.
  ///
  /// In en, this message translates to:
  /// **'Type the vendor name'**
  String get vendorNeedName;

  /// No description provided for @vendorBadVat.
  ///
  /// In en, this message translates to:
  /// **'A Saudi VAT number has 15 digits and starts and ends with 3'**
  String get vendorBadVat;

  /// No description provided for @vendorBadEmail.
  ///
  /// In en, this message translates to:
  /// **'The email address doesn\'t look right'**
  String get vendorBadEmail;

  /// No description provided for @vendorDuplicateNote.
  ///
  /// In en, this message translates to:
  /// **'Odoo refuses a vendor with the same VAT, CR or name as an existing contact – use that one instead.'**
  String get vendorDuplicateNote;

  /// No description provided for @vendorSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved in Odoo'**
  String vendorSaved(String name);

  /// No description provided for @vendorBadVatForeign.
  ///
  /// In en, this message translates to:
  /// **'A VAT number has 5 to 20 letters and digits'**
  String get vendorBadVatForeign;

  /// No description provided for @vendorBadCr.
  ///
  /// In en, this message translates to:
  /// **'A Saudi CR number has 10 digits'**
  String get vendorBadCr;

  /// No description provided for @vendorBadCrForeign.
  ///
  /// In en, this message translates to:
  /// **'A registration number has 3 to 20 letters and digits'**
  String get vendorBadCrForeign;

  /// No description provided for @vendorPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'05X XXX XXXX, 011 XXX XXXX, or +country code'**
  String get vendorPhoneHint;

  /// No description provided for @vendorMobileHint.
  ///
  /// In en, this message translates to:
  /// **'05X XXX XXXX, or +country code'**
  String get vendorMobileHint;

  /// No description provided for @vendorPhoneHintForeign.
  ///
  /// In en, this message translates to:
  /// **'With the country code, e.g. +971 4 123 4567'**
  String get vendorPhoneHintForeign;

  /// No description provided for @vendorBadPhone.
  ///
  /// In en, this message translates to:
  /// **'The phone number doesn\'t look right'**
  String get vendorBadPhone;

  /// No description provided for @vendorBadMobile.
  ///
  /// In en, this message translates to:
  /// **'A Saudi mobile number is 05X XXX XXXX'**
  String get vendorBadMobile;

  /// No description provided for @vendorPhoneNeedsCode.
  ///
  /// In en, this message translates to:
  /// **'Start a foreign number with its country code, e.g. +971…'**
  String get vendorPhoneNeedsCode;

  /// No description provided for @vendorEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@company.com'**
  String get vendorEmailHint;

  /// No description provided for @vendorBank.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get vendorBank;

  /// No description provided for @vendorBankNote.
  ///
  /// In en, this message translates to:
  /// **'Optional. Odoo uses it to pay this vendor. An account that already belongs to another contact in Odoo is refused.'**
  String get vendorBankNote;

  /// No description provided for @vendorIban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get vendorIban;

  /// No description provided for @vendorIbanOrAccount.
  ///
  /// In en, this message translates to:
  /// **'IBAN or account number'**
  String get vendorIbanOrAccount;

  /// No description provided for @vendorBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get vendorBankName;

  /// No description provided for @vendorBic.
  ///
  /// In en, this message translates to:
  /// **'SWIFT / BIC'**
  String get vendorBic;

  /// No description provided for @vendorHolder.
  ///
  /// In en, this message translates to:
  /// **'Account holder'**
  String get vendorHolder;

  /// No description provided for @vendorHolderHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty = {name}'**
  String vendorHolderHint(String name);

  /// No description provided for @vendorBankFound.
  ///
  /// In en, this message translates to:
  /// **'{bank} · {bic}'**
  String vendorBankFound(String bank, String bic);

  /// No description provided for @vendorNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Type the IBAN or account number'**
  String get vendorNoAccount;

  /// No description provided for @vendorBadIban.
  ///
  /// In en, this message translates to:
  /// **'A Saudi IBAN is SA and 22 more characters (24 in all) – check the number'**
  String get vendorBadIban;

  /// No description provided for @vendorBadIbanForeign.
  ///
  /// In en, this message translates to:
  /// **'The IBAN doesn\'t look right – check the number'**
  String get vendorBadIbanForeign;

  /// No description provided for @vendorBadAccount.
  ///
  /// In en, this message translates to:
  /// **'The account number doesn\'t look right'**
  String get vendorBadAccount;

  /// No description provided for @vendorBadBic.
  ///
  /// In en, this message translates to:
  /// **'A SWIFT / BIC code has 8 or 11 letters and digits'**
  String get vendorBadBic;

  /// No description provided for @billCreditFor.
  ///
  /// In en, this message translates to:
  /// **'Credit note for {bill}'**
  String billCreditFor(String bill);

  /// No description provided for @billCreditForOrder.
  ///
  /// In en, this message translates to:
  /// **'Credit note for {order}'**
  String billCreditForOrder(String order);

  /// No description provided for @billCreditForReturn.
  ///
  /// In en, this message translates to:
  /// **'Record the vendor\'s credit note'**
  String get billCreditForReturn;

  /// No description provided for @billCreditFromPo.
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get billCreditFromPo;

  /// No description provided for @billCreditLineFacts.
  ///
  /// In en, this message translates to:
  /// **'On the bill: {billed} · left to credit: {left} {uom}'**
  String billCreditLineFacts(String billed, String left, String uom);

  /// No description provided for @billCreditLinesFromBill.
  ///
  /// In en, this message translates to:
  /// **'Bill lines – quantity to credit'**
  String get billCreditLinesFromBill;

  /// No description provided for @billCreditLinesFromPo.
  ///
  /// In en, this message translates to:
  /// **'Order lines – quantity to credit'**
  String get billCreditLinesFromPo;

  /// No description provided for @billCreditNoPo.
  ///
  /// In en, this message translates to:
  /// **'Credit note without a bill'**
  String get billCreditNoPo;

  /// No description provided for @billCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get billCreditNote;

  /// No description provided for @billCreditNotes.
  ///
  /// In en, this message translates to:
  /// **'Credit notes'**
  String get billCreditNotes;

  /// No description provided for @billCreditOver.
  ///
  /// In en, this message translates to:
  /// **'More than is left to credit on this line'**
  String get billCreditOver;

  /// No description provided for @billCreditPoHint.
  ///
  /// In en, this message translates to:
  /// **'Starts with what was billed but not received (e.g. goods returned to the vendor). Lines left at 0 aren\'t put on the credit note.'**
  String get billCreditPoHint;

  /// No description provided for @billCreditRef.
  ///
  /// In en, this message translates to:
  /// **'Vendor\'s credit note number'**
  String get billCreditRef;

  /// No description provided for @billCreditRefHint.
  ///
  /// In en, this message translates to:
  /// **'The number on the vendor\'s credit note'**
  String get billCreditRefHint;

  /// No description provided for @billCreditTooMuch.
  ///
  /// In en, this message translates to:
  /// **'More than is left to credit: {lines}'**
  String billCreditTooMuch(String lines);

  /// No description provided for @billCreditZeroLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Type the quantity to credit on each line. Lines left at 0 aren\'t put on the credit note.'**
  String get billCreditZeroLeftOut;

  /// No description provided for @billDueVendorHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = from the vendor\'s payment terms. When the vendor has terms for this company, Odoo uses them.'**
  String get billDueVendorHint;

  /// No description provided for @billFilesHint.
  ///
  /// In en, this message translates to:
  /// **'Add the vendor\'s invoice or credit note (PDF or photo). It is attached to it in Odoo when you save.'**
  String get billFilesHint;

  /// No description provided for @billFilesHintLater.
  ///
  /// In en, this message translates to:
  /// **'Add the vendor\'s invoice, credit note or other papers – they are attached in Odoo at once.'**
  String get billFilesHintLater;

  /// No description provided for @billFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Vendor\'s invoice and papers} other{Vendor\'s invoice and papers ({count})}}'**
  String billFilesTitle(int count);

  /// No description provided for @billOpenReversed.
  ///
  /// In en, this message translates to:
  /// **'Open bill {name}'**
  String billOpenReversed(String name);

  /// No description provided for @vendorNoPaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'None (due date typed on each bill)'**
  String get vendorNoPaymentTerms;

  /// No description provided for @vendorPaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get vendorPaymentTerms;

  /// No description provided for @vendorPaymentTermsNote.
  ///
  /// In en, this message translates to:
  /// **'Odoo keeps them per company. New purchase orders and bills for this vendor get them, and the due date follows.'**
  String get vendorPaymentTermsNote;

  /// No description provided for @vendorTermsFor.
  ///
  /// In en, this message translates to:
  /// **'Payment terms – {company}'**
  String vendorTermsFor(String company);

  /// No description provided for @odooTestClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Odoo customer (TEST database)'**
  String get odooTestClientTitle;

  /// No description provided for @odooTestClientNone.
  ///
  /// In en, this message translates to:
  /// **'Not on the Odoo test database yet.'**
  String get odooTestClientNone;

  /// No description provided for @odooTestClientFind.
  ///
  /// In en, this message translates to:
  /// **'Find or create in Odoo'**
  String get odooTestClientFind;

  /// No description provided for @odooTestClientLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked to #{id} {name}'**
  String odooTestClientLinked(int id, String name);

  /// No description provided for @odooTestClientViaLive.
  ///
  /// In en, this message translates to:
  /// **'same contact as on the live database'**
  String get odooTestClientViaLive;

  /// No description provided for @odooTestClientViaMatch.
  ///
  /// In en, this message translates to:
  /// **'found by matching'**
  String get odooTestClientViaMatch;

  /// No description provided for @odooTestClientViaCreated.
  ///
  /// In en, this message translates to:
  /// **'created from WPC'**
  String get odooTestClientViaCreated;

  /// No description provided for @odooTestClientViaManual.
  ///
  /// In en, this message translates to:
  /// **'picked by hand'**
  String get odooTestClientViaManual;

  /// No description provided for @odooTestClientPush.
  ///
  /// In en, this message translates to:
  /// **'Send CRM values'**
  String get odooTestClientPush;

  /// No description provided for @odooTestClientUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get odooTestClientUnlink;

  /// No description provided for @odooTestClientSeveral.
  ///
  /// In en, this message translates to:
  /// **'Several Odoo contacts could be this client – pick one:'**
  String get odooTestClientSeveral;

  /// No description provided for @odooTestClientLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get odooTestClientLink;

  /// No description provided for @odooTestClientTaken.
  ///
  /// In en, this message translates to:
  /// **'#{id} {name} is already linked to another client'**
  String odooTestClientTaken(int id, String name);

  /// No description provided for @odooTestClientDiffers.
  ///
  /// In en, this message translates to:
  /// **'Odoo has other values in: {fields}'**
  String odooTestClientDiffers(String fields);

  /// No description provided for @odooTestClientSent.
  ///
  /// In en, this message translates to:
  /// **'Sent: {fields}'**
  String odooTestClientSent(String fields);

  /// No description provided for @odooTestClientNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to send – Odoo has the same values.'**
  String get odooTestClientNothing;

  /// No description provided for @odooTestClientSkipped.
  ///
  /// In en, this message translates to:
  /// **'Not sent – {reason}'**
  String odooTestClientSkipped(String reason);

  /// No description provided for @odooTestClientError.
  ///
  /// In en, this message translates to:
  /// **'Last try failed: {error}'**
  String odooTestClientError(String error);

  /// No description provided for @odooTestClientAt.
  ///
  /// In en, this message translates to:
  /// **'Last change {time}'**
  String odooTestClientAt(String time);

  /// No description provided for @odooTestSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Clients to Odoo (TEST database)'**
  String get odooTestSyncTitle;

  /// No description provided for @odooTestSyncHelp.
  ///
  /// In en, this message translates to:
  /// **'When on, clients added in the app are created as customers on the Odoo test copy, or linked when they already exist there (never a duplicate), and edits of linked clients are sent. Imported clients are left out and nothing is deleted. Each client page shows its state.'**
  String get odooTestSyncHelp;

  /// No description provided for @odooClientAddedToOdoo.
  ///
  /// In en, this message translates to:
  /// **'{name} was added to Odoo (test database)'**
  String odooClientAddedToOdoo(String name);

  /// No description provided for @odooClientLinkedInOdoo.
  ///
  /// In en, this message translates to:
  /// **'{name} is linked to its contact in Odoo (test database)'**
  String odooClientLinkedInOdoo(String name);

  /// No description provided for @odooClientNeedsCheck.
  ///
  /// In en, this message translates to:
  /// **'{name} wasn\'t sent to Odoo – check it on the client page'**
  String odooClientNeedsCheck(String name);

  /// No description provided for @odooTestNightTitle.
  ///
  /// In en, this message translates to:
  /// **'Nightly check'**
  String get odooTestNightTitle;

  /// No description provided for @odooTestNightSummary.
  ///
  /// In en, this message translates to:
  /// **'{onOdoo} of {clients} clients are on Odoo'**
  String odooTestNightSummary(int onOdoo, int clients);

  /// No description provided for @odooTestNightDetails.
  ///
  /// In en, this message translates to:
  /// **'Created {created} · linked {linked} · {several} need a pick · {noName} without a name · {failed} failed'**
  String odooTestNightDetails(
    int created,
    int linked,
    int several,
    int noName,
    int failed,
  );

  /// No description provided for @odooTestNightWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} still to add – the next run goes on'**
  String odooTestNightWaiting(int count);

  /// No description provided for @odooTestNightLast.
  ///
  /// In en, this message translates to:
  /// **'Last check {time}'**
  String odooTestNightLast(String time);

  /// No description provided for @odooTestNightRun.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get odooTestNightRun;

  /// No description provided for @odooTestNightNone.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet – runs every night from 00:00 while the switch is on.'**
  String get odooTestNightNone;

  /// No description provided for @changeLogTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get changeLogTitle;

  /// No description provided for @changeLogShow.
  ///
  /// In en, this message translates to:
  /// **'Show history'**
  String get changeLogShow;

  /// No description provided for @changeLogHide.
  ///
  /// In en, this message translates to:
  /// **'Hide history'**
  String get changeLogHide;

  /// No description provided for @changeLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes recorded yet. Changes are recorded from 19/12/2026 on.'**
  String get changeLogEmpty;

  /// No description provided for @changeLogAutomatic.
  ///
  /// In en, this message translates to:
  /// **'WPC (automatic)'**
  String get changeLogAutomatic;

  /// No description provided for @changeLogUnknownPerson.
  ///
  /// In en, this message translates to:
  /// **'Unknown (older app version)'**
  String get changeLogUnknownPerson;

  /// No description provided for @changeLogEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get changeLogEmptyValue;

  /// No description provided for @changeLogVia.
  ///
  /// In en, this message translates to:
  /// **'via {name}'**
  String changeLogVia(String name);

  /// No description provided for @changeLogFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get changeLogFailed;

  /// No description provided for @changeLogConflict.
  ///
  /// In en, this message translates to:
  /// **'Changed in Odoo meanwhile'**
  String get changeLogConflict;

  /// No description provided for @changeLogTest.
  ///
  /// In en, this message translates to:
  /// **'Test database'**
  String get changeLogTest;

  /// No description provided for @changeLogLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get changeLogLess;

  /// No description provided for @changeLogMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String changeLogMore(int count);

  /// No description provided for @erpAccessLanded.
  ///
  /// In en, this message translates to:
  /// **'Landed costs'**
  String get erpAccessLanded;

  /// No description provided for @erpAccessLandedHint.
  ///
  /// In en, this message translates to:
  /// **'May create, change, validate and cancel landed costs from vendor bills (Odoo test database for now). Needs Purchasing \"all\"'**
  String get erpAccessLandedHint;

  /// No description provided for @erpAccessPayVendors.
  ///
  /// In en, this message translates to:
  /// **'Pay vendors'**
  String get erpAccessPayVendors;

  /// No description provided for @erpAccessPayVendorsHint.
  ///
  /// In en, this message translates to:
  /// **'May pay vendor bills and pay vendors without a bill (Odoo test database for now). A payment can\'t be taken back from WPC. Needs Purchasing \"all\"'**
  String get erpAccessPayVendorsHint;

  /// No description provided for @landedTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test landed costs'**
  String get landedTestTitle;

  /// No description provided for @landedHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'Like Odoo: a confirmed bill with landed-cost lines (customs, freight, clearance, Fasah, Mawani …) → Create landed cost → pick the received transfers of the shipment → Odoo spreads the cost over the products → Validate adds it to the stock value.'**
  String get landedHowItWorks;

  /// No description provided for @landedWaitingBills.
  ///
  /// In en, this message translates to:
  /// **'Bills waiting for a landed cost ({n})'**
  String landedWaitingBills(int n);

  /// No description provided for @landedWaitingFilter.
  ///
  /// In en, this message translates to:
  /// **'Waiting for landed cost ({n})'**
  String landedWaitingFilter(int n);

  /// No description provided for @landedOnBill.
  ///
  /// In en, this message translates to:
  /// **'Landed costs on the bill: {amount}'**
  String landedOnBill(String amount);

  /// No description provided for @landedCreate.
  ///
  /// In en, this message translates to:
  /// **'Create landed cost'**
  String get landedCreate;

  /// No description provided for @landedMade.
  ///
  /// In en, this message translates to:
  /// **'Landed costs ({n})'**
  String landedMade(int n);

  /// No description provided for @landedTestEmpty.
  ///
  /// In en, this message translates to:
  /// **'No landed costs made from WPC yet. Open a confirmed test bill that has landed-cost lines and tap \"Create landed cost\".'**
  String get landedTestEmpty;

  /// No description provided for @landedComputeFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved, but Odoo couldn\'t spread the cost: {error}'**
  String landedComputeFailed(String error);

  /// No description provided for @landedReceivedOn.
  ///
  /// In en, this message translates to:
  /// **'received {day}'**
  String landedReceivedOn(String day);

  /// No description provided for @landedEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String landedEditTitle(String name);

  /// No description provided for @landedNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Landed cost from {bill}'**
  String landedNewTitle(String bill);

  /// No description provided for @landedSplitLabel.
  ///
  /// In en, this message translates to:
  /// **'Split by'**
  String get landedSplitLabel;

  /// No description provided for @landedNeedAmounts.
  ///
  /// In en, this message translates to:
  /// **'Every cost needs an amount (0 or more).'**
  String get landedNeedAmounts;

  /// No description provided for @landedReceiptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfers the cost goes on ({n} picked)'**
  String landedReceiptsTitle(int n);

  /// No description provided for @landedReceiptsHint.
  ///
  /// In en, this message translates to:
  /// **'Received receipts of the bill\'s company; those of the bill\'s purchase orders first. Usually the At Sea receipt of the shipment.'**
  String get landedReceiptsHint;

  /// No description provided for @landedNeedReceipts.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one received transfer.'**
  String get landedNeedReceipts;

  /// No description provided for @landedReceiptSearch.
  ///
  /// In en, this message translates to:
  /// **'Search receipt, order, vendor or product'**
  String get landedReceiptSearch;

  /// No description provided for @landedNoReceipts.
  ///
  /// In en, this message translates to:
  /// **'No received receipts found.'**
  String get landedNoReceipts;

  /// No description provided for @landedMoreReceipts.
  ///
  /// In en, this message translates to:
  /// **'{n} more – search to narrow the list'**
  String landedMoreReceipts(int n);

  /// No description provided for @landedSaveCompute.
  ///
  /// In en, this message translates to:
  /// **'Save and compute'**
  String get landedSaveCompute;

  /// No description provided for @landedCreateCompute.
  ///
  /// In en, this message translates to:
  /// **'Create and compute'**
  String get landedCreateCompute;

  /// No description provided for @landedPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get landedPosted;

  /// No description provided for @landedNotComputed.
  ///
  /// In en, this message translates to:
  /// **'Not computed'**
  String get landedNotComputed;

  /// No description provided for @landedValidate.
  ///
  /// In en, this message translates to:
  /// **'Validate'**
  String get landedValidate;

  /// No description provided for @landedValidateAsk.
  ///
  /// In en, this message translates to:
  /// **'Validate this landed cost? Odoo adds it to the stock value of the products.'**
  String get landedValidateAsk;

  /// No description provided for @landedCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel this landed cost?'**
  String get landedCancelAsk;

  /// No description provided for @landedColCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get landedColCost;

  /// No description provided for @landedTabProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get landedTabProducts;

  /// No description provided for @landedNoSplitYet.
  ///
  /// In en, this message translates to:
  /// **'Odoo hasn\'t spread this cost over the products yet. Edit and save to compute again.'**
  String get landedNoSplitYet;

  /// No description provided for @landedColBefore.
  ///
  /// In en, this message translates to:
  /// **'Value before'**
  String get landedColBefore;

  /// No description provided for @landedColAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get landedColAdded;

  /// No description provided for @landedColAfter.
  ///
  /// In en, this message translates to:
  /// **'Value after'**
  String get landedColAfter;

  /// No description provided for @landedSplitEqual.
  ///
  /// In en, this message translates to:
  /// **'Equal'**
  String get landedSplitEqual;

  /// No description provided for @landedSplitQty.
  ///
  /// In en, this message translates to:
  /// **'By quantity'**
  String get landedSplitQty;

  /// No description provided for @landedSplitCost.
  ///
  /// In en, this message translates to:
  /// **'By current cost'**
  String get landedSplitCost;

  /// No description provided for @landedSplitWeight.
  ///
  /// In en, this message translates to:
  /// **'By weight'**
  String get landedSplitWeight;

  /// No description provided for @landedSplitVolume.
  ///
  /// In en, this message translates to:
  /// **'By volume'**
  String get landedSplitVolume;

  /// No description provided for @payJournalsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the bank and cash journals from Odoo.'**
  String get payJournalsFailed;

  /// No description provided for @payJournal.
  ///
  /// In en, this message translates to:
  /// **'Pay from (journal)'**
  String get payJournal;

  /// No description provided for @payNeedJournal.
  ///
  /// In en, this message translates to:
  /// **'Pick the bank or cash journal'**
  String get payNeedJournal;

  /// No description provided for @payPickCompanyFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick the company first'**
  String get payPickCompanyFirst;

  /// No description provided for @payDate.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get payDate;

  /// No description provided for @payAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get payAmount;

  /// No description provided for @payNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount'**
  String get payNeedAmount;

  /// No description provided for @payOverDue.
  ///
  /// In en, this message translates to:
  /// **'More than the amount due'**
  String get payOverDue;

  /// No description provided for @payDueHint.
  ///
  /// In en, this message translates to:
  /// **'Due: {amount}'**
  String payDueHint(String amount);

  /// No description provided for @payMemo.
  ///
  /// In en, this message translates to:
  /// **'Memo'**
  String get payMemo;

  /// No description provided for @payConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay the vendor?'**
  String get payConfirmTitle;

  /// No description provided for @payNoUndo.
  ///
  /// In en, this message translates to:
  /// **'Odoo keeps payments in its audit trail: WPC can\'t take this payment back. A mistake has to be fixed in Odoo.'**
  String get payNoUndo;

  /// No description provided for @payConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, pay'**
  String get payConfirm;

  /// No description provided for @payBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay {bill}'**
  String payBillTitle(String bill);

  /// No description provided for @payPartial.
  ///
  /// In en, this message translates to:
  /// **'{amount} stays open on the bill.'**
  String payPartial(String amount);

  /// No description provided for @payPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payPay;

  /// No description provided for @payAsk.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} to {vendor}?'**
  String payAsk(String amount, String vendor);

  /// No description provided for @payNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment without a bill'**
  String get payNewTitle;

  /// No description provided for @payOnAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Like Odoo\'s vendor payment: the amount stays \"on account\" with the vendor until it is matched to a bill in Odoo.'**
  String get payOnAccountHint;

  /// No description provided for @payTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test vendor payments'**
  String get payTestTitle;

  /// No description provided for @payWithoutBill.
  ///
  /// In en, this message translates to:
  /// **'Payment without a bill'**
  String get payWithoutBill;

  /// No description provided for @payTestEmpty.
  ///
  /// In en, this message translates to:
  /// **'No payments made from WPC yet. Open a confirmed test bill and tap \"Pay\", or pay a vendor without a bill.'**
  String get payTestEmpty;

  /// No description provided for @payOnAccount.
  ///
  /// In en, this message translates to:
  /// **'On account'**
  String get payOnAccount;

  /// No description provided for @payInProcess.
  ///
  /// In en, this message translates to:
  /// **'In process'**
  String get payInProcess;

  /// No description provided for @payPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get payPaid;

  /// No description provided for @payRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get payRejected;

  /// No description provided for @payMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get payMethod;

  /// No description provided for @payTabPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payTabPayments;

  /// No description provided for @atSeaTitle.
  ///
  /// In en, this message translates to:
  /// **'At sea'**
  String get atSeaTitle;

  /// No description provided for @atSeaHint.
  ///
  /// In en, this message translates to:
  /// **'Shipments on the way to Saudi Warehouse: Odoo\'s open \"At Sea - KSA\" receipts (ETA = the receipt\'s scheduled date), and per product the Saudi Warehouse\'s incoming quantity.'**
  String get atSeaHint;

  /// No description provided for @atSeaShipments.
  ///
  /// In en, this message translates to:
  /// **'Shipments ({n})'**
  String atSeaShipments(int n);

  /// No description provided for @atSeaProducts.
  ///
  /// In en, this message translates to:
  /// **'Products ({n})'**
  String atSeaProducts(int n);

  /// No description provided for @atSeaSearch.
  ///
  /// In en, this message translates to:
  /// **'Search shipment, order, vendor or product'**
  String get atSeaSearch;

  /// No description provided for @atSeaLateCount.
  ///
  /// In en, this message translates to:
  /// **'{n} past their ETA – update the date in Odoo or receive them'**
  String atSeaLateCount(int n);

  /// No description provided for @atSeaNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing at sea.'**
  String get atSeaNone;

  /// No description provided for @atSeaQty.
  ///
  /// In en, this message translates to:
  /// **'{qty} units'**
  String atSeaQty(String qty);

  /// No description provided for @atSeaEta.
  ///
  /// In en, this message translates to:
  /// **'ETA {day}'**
  String atSeaEta(String day);

  /// No description provided for @atSeaEtaPassed.
  ///
  /// In en, this message translates to:
  /// **'{n} days late'**
  String atSeaEtaPassed(int n);

  /// No description provided for @invPdfTab.
  ///
  /// In en, this message translates to:
  /// **'Invoices ({n})'**
  String invPdfTab(int n);

  /// No description provided for @invPdfTabPlain.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invPdfTabPlain;

  /// No description provided for @invPdfSearch.
  ///
  /// In en, this message translates to:
  /// **'Search invoice, order or product'**
  String get invPdfSearch;

  /// No description provided for @invPdfUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid only'**
  String get invPdfUnpaid;

  /// No description provided for @invPdfDownload.
  ///
  /// In en, this message translates to:
  /// **'Download PDFs ({n})'**
  String invPdfDownload(int n);

  /// No description provided for @invPdfHasPdf.
  ///
  /// In en, this message translates to:
  /// **'{a} of {b} have a PDF in Odoo (made when the invoice is printed or sent from Odoo)'**
  String invPdfHasPdf(int a, int b);

  /// No description provided for @invPdfTooMany.
  ///
  /// In en, this message translates to:
  /// **'Up to {n} at a time: the first {n} are downloaded'**
  String invPdfTooMany(int n);

  /// No description provided for @invPdfSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all ({n})'**
  String invPdfSelectAll(int n);

  /// No description provided for @invPdfNoPdf.
  ///
  /// In en, this message translates to:
  /// **'No PDF in Odoo yet'**
  String get invPdfNoPdf;

  /// No description provided for @invPdfOpen.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get invPdfOpen;

  /// No description provided for @invPdfEmpty.
  ///
  /// In en, this message translates to:
  /// **'No confirmed invoices.'**
  String get invPdfEmpty;

  /// No description provided for @invPdfReading.
  ///
  /// In en, this message translates to:
  /// **'Reading PDFs from Odoo… {done} of {total}'**
  String invPdfReading(int done, int total);

  /// No description provided for @invPdfNone.
  ///
  /// In en, this message translates to:
  /// **'No PDF downloaded'**
  String get invPdfNone;

  /// No description provided for @invPdfSome.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} PDFs downloaded'**
  String invPdfSome(int n, int total);

  /// No description provided for @invPdfMissing.
  ///
  /// In en, this message translates to:
  /// **'{n} have no PDF in Odoo yet. Odoo makes it when the invoice is printed or sent; print or send it from Odoo, then try again:'**
  String invPdfMissing(int n);

  /// No description provided for @invPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'{n} couldn\'t be read from Odoo (try again):'**
  String invPdfFailed(int n);

  /// No description provided for @notifKamTaskAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added a task: “{task}”'**
  String notifKamTaskAdded(String name, String task);

  /// No description provided for @notifKamTaskReopened.
  ///
  /// In en, this message translates to:
  /// **'{name} opened “{task}” again'**
  String notifKamTaskReopened(String name, String task);

  /// No description provided for @kamTaskAddedByKam.
  ///
  /// In en, this message translates to:
  /// **'Added by the KAM'**
  String get kamTaskAddedByKam;

  /// No description provided for @kamTaskAddedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String kamTaskAddedBy(String name);

  /// No description provided for @kamTaskNew.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get kamTaskNew;

  /// No description provided for @kamTaskMeetingLabel.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get kamTaskMeetingLabel;

  /// No description provided for @kamTaskTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get kamTaskTextLabel;

  /// No description provided for @kamTaskAddedSaved.
  ///
  /// In en, this message translates to:
  /// **'Task added'**
  String get kamTaskAddedSaved;

  /// No description provided for @kamTaskReopenedSaved.
  ///
  /// In en, this message translates to:
  /// **'Task opened again'**
  String get kamTaskReopenedSaved;

  /// No description provided for @kamTaskDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get kamTaskDeleteConfirm;

  /// No description provided for @kamTaskOpenMeeting.
  ///
  /// In en, this message translates to:
  /// **'Open meeting'**
  String get kamTaskOpenMeeting;

  /// No description provided for @kamTaskStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get kamTaskStatusOpen;

  /// No description provided for @kamTaskStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get kamTaskStatusDone;

  /// No description provided for @kamTaskNoMeeting.
  ///
  /// In en, this message translates to:
  /// **'No meeting – my own task'**
  String get kamTaskNoMeeting;

  /// No description provided for @kamTaskEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get kamTaskEdit;

  /// No description provided for @kamTaskSaved.
  ///
  /// In en, this message translates to:
  /// **'Task saved'**
  String get kamTaskSaved;

  /// No description provided for @waTitle.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get waTitle;

  /// No description provided for @waNoChats.
  ///
  /// In en, this message translates to:
  /// **'No chats yet. Messages sent to the connected WhatsApp numbers appear here.'**
  String get waNoChats;

  /// No description provided for @waPickChat.
  ///
  /// In en, this message translates to:
  /// **'Pick a chat on the left.'**
  String get waPickChat;

  /// No description provided for @waSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name, number or client'**
  String get waSearch;

  /// No description provided for @waTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get waTypeMessage;

  /// No description provided for @waSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get waSend;

  /// No description provided for @waWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s last message was more than 24 hours ago. WhatsApp now allows only an approved template message (coming in a later step).'**
  String get waWindowClosed;

  /// No description provided for @waWindowOpen.
  ///
  /// In en, this message translates to:
  /// **'You can reply freely until {time}'**
  String waWindowOpen(String time);

  /// No description provided for @waMediaSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving the {type}…'**
  String waMediaSaving(String type);

  /// No description provided for @waMediaNotKept.
  ///
  /// In en, this message translates to:
  /// **'{type} – file not kept'**
  String waMediaNotKept(String type);

  /// No description provided for @waMediaFailed.
  ///
  /// In en, this message translates to:
  /// **'{type} – couldn\'t be saved'**
  String waMediaFailed(String type);

  /// No description provided for @waMediaTooBig.
  ///
  /// In en, this message translates to:
  /// **'{type} – too big to keep'**
  String waMediaTooBig(String type);

  /// No description provided for @waVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get waVoiceMessage;

  /// No description provided for @waTypeImage.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get waTypeImage;

  /// No description provided for @waTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get waTypeVideo;

  /// No description provided for @waTypeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get waTypeAudio;

  /// No description provided for @waTypeSticker.
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get waTypeSticker;

  /// No description provided for @waTypeDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get waTypeDocument;

  /// No description provided for @waPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get waPlay;

  /// No description provided for @waStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get waStop;

  /// No description provided for @waOpenFull.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get waOpenFull;

  /// No description provided for @waPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get waPause;

  /// No description provided for @waReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get waReply;

  /// No description provided for @waForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get waForward;

  /// No description provided for @waCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get waCopy;

  /// No description provided for @waDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get waDownload;

  /// No description provided for @waDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get waDelete;

  /// No description provided for @waCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get waCopied;

  /// No description provided for @waYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get waYou;

  /// No description provided for @waSomeone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get waSomeone;

  /// No description provided for @waForwarded.
  ///
  /// In en, this message translates to:
  /// **'Forwarded'**
  String get waForwarded;

  /// No description provided for @waQuoteMissing.
  ///
  /// In en, this message translates to:
  /// **'Original message not shown'**
  String get waQuoteMissing;

  /// No description provided for @waDeletedShort.
  ///
  /// In en, this message translates to:
  /// **'Deleted message'**
  String get waDeletedShort;

  /// No description provided for @waDeletedBy.
  ///
  /// In en, this message translates to:
  /// **'Deleted in WPC by {name} · {time}'**
  String waDeletedBy(String name, String time);

  /// No description provided for @waDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get waDeleteTitle;

  /// No description provided for @waDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It is removed from WPC with its file, and a line \"deleted by you\" stays in the chat. The customer still has it on their phone: WhatsApp doesn\'t let businesses take back a message.'**
  String get waDeleteBody;

  /// No description provided for @waActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t work: {error}'**
  String waActionFailed(String error);

  /// No description provided for @waForwardTitle.
  ///
  /// In en, this message translates to:
  /// **'Forward to'**
  String get waForwardTitle;

  /// No description provided for @waSearchChats.
  ///
  /// In en, this message translates to:
  /// **'Search chats'**
  String get waSearchChats;

  /// No description provided for @waForwardHint.
  ///
  /// In en, this message translates to:
  /// **'Only chats where the customer wrote in the last 24 hours can get it (WhatsApp\'s rule).'**
  String get waForwardHint;

  /// No description provided for @waForwardWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'24 hours passed'**
  String get waForwardWindowClosed;

  /// No description provided for @waForwardTo.
  ///
  /// In en, this message translates to:
  /// **'Forward ({count})'**
  String waForwardTo(int count);

  /// No description provided for @waForwardSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {count} chats'**
  String waForwardSent(int count);

  /// No description provided for @waForwardClosed.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped: 24 hours passed'**
  String waForwardClosed(int count);

  /// No description provided for @waReplyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String waReplyingTo(String name);

  /// No description provided for @waZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in (+)'**
  String get waZoomIn;

  /// No description provided for @waZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out (−)'**
  String get waZoomOut;

  /// No description provided for @waSendOnWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get waSendOnWhatsapp;

  /// No description provided for @waSendDocTitle.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get waSendDocTitle;

  /// No description provided for @waNoNumbersYet.
  ///
  /// In en, this message translates to:
  /// **'No WhatsApp number is connected yet.'**
  String get waNoNumbersYet;

  /// No description provided for @waSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get waSendTo;

  /// No description provided for @waOtherNumber.
  ///
  /// In en, this message translates to:
  /// **'Other number'**
  String get waOtherNumber;

  /// No description provided for @waPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get waPhoneNumber;

  /// No description provided for @waPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'05… or with + and the country code'**
  String get waPhoneHint;

  /// No description provided for @waPhoneBad.
  ///
  /// In en, this message translates to:
  /// **'Not a WhatsApp number'**
  String get waPhoneBad;

  /// No description provided for @waSendFrom.
  ///
  /// In en, this message translates to:
  /// **'Send from'**
  String get waSendFrom;

  /// No description provided for @waGreetName.
  ///
  /// In en, this message translates to:
  /// **'Customer name (in the greeting)'**
  String get waGreetName;

  /// No description provided for @waGoesAsMessage.
  ///
  /// In en, this message translates to:
  /// **'The customer wrote in the last 24 hours: this goes as a normal message.'**
  String get waGoesAsMessage;

  /// No description provided for @waGoesAsTemplate.
  ///
  /// In en, this message translates to:
  /// **'No message from the customer in the last 24 hours: this goes as the approved template.'**
  String get waGoesAsTemplate;

  /// No description provided for @waParamNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get waParamNumber;

  /// No description provided for @waParamValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get waParamValidUntil;

  /// No description provided for @waParamDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get waParamDate;

  /// No description provided for @waParamAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get waParamAmount;

  /// No description provided for @waParamBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get waParamBalance;

  /// No description provided for @waParamMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get waParamMessage;

  /// No description provided for @waTplNotCreated.
  ///
  /// In en, this message translates to:
  /// **'Not created'**
  String get waTplNotCreated;

  /// No description provided for @waTplApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get waTplApproved;

  /// No description provided for @waTplPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Meta\'s review'**
  String get waTplPending;

  /// No description provided for @waTplRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get waTplRejected;

  /// No description provided for @waTemplateLabel.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get waTemplateLabel;

  /// No description provided for @waSentAsTemplate.
  ///
  /// In en, this message translates to:
  /// **'Sent as a template'**
  String get waSentAsTemplate;

  /// No description provided for @waSentAsMessage.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get waSentAsMessage;

  /// No description provided for @waOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get waOpenChat;

  /// No description provided for @waTemplateNotApprovedYet.
  ///
  /// In en, this message translates to:
  /// **'Meta hasn\'t approved this template yet, and the customer hasn\'t written in the last 24 hours.'**
  String get waTemplateNotApprovedYet;

  /// No description provided for @waRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get waRefresh;

  /// No description provided for @waTemplatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Message templates'**
  String get waTemplatesTitle;

  /// No description provided for @waTemplatesIntro.
  ///
  /// In en, this message translates to:
  /// **'Templates let you send quotations, invoices, statements and news to customers who haven\'t written in the last 24 hours. Meta reviews each template (minutes to a day). Quotation, invoice and statement are utility messages; news is marketing: it costs more and goes only to customers who haven\'t pressed \"Stop updates\".'**
  String get waTemplatesIntro;

  /// No description provided for @waCreateTemplates.
  ///
  /// In en, this message translates to:
  /// **'Create in Meta'**
  String get waCreateTemplates;

  /// No description provided for @waTemplatesSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to Meta for review'**
  String get waTemplatesSent;

  /// No description provided for @waTemplatesAllSent.
  ///
  /// In en, this message translates to:
  /// **'Every template has been sent to Meta.'**
  String get waTemplatesAllSent;

  /// No description provided for @waTemplateTexts.
  ///
  /// In en, this message translates to:
  /// **'Template texts'**
  String get waTemplateTexts;

  /// No description provided for @waTemplateCol.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get waTemplateCol;

  /// No description provided for @waTemplateKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get waTemplateKind;

  /// No description provided for @waTplQuotation.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get waTplQuotation;

  /// No description provided for @waTplInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get waTplInvoice;

  /// No description provided for @waTplStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get waTplStatement;

  /// No description provided for @waTplNews.
  ///
  /// In en, this message translates to:
  /// **'News and updates'**
  String get waTplNews;

  /// No description provided for @waTplUtility.
  ///
  /// In en, this message translates to:
  /// **'Utility'**
  String get waTplUtility;

  /// No description provided for @waTplMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing'**
  String get waTplMarketing;

  /// No description provided for @waTplPhotoOnTop.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get waTplPhotoOnTop;

  /// No description provided for @waTplPdfOnTop.
  ///
  /// In en, this message translates to:
  /// **'PDF file'**
  String get waTplPdfOnTop;

  /// No description provided for @waNewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Send news'**
  String get waNewsTitle;

  /// No description provided for @waNewsIntro.
  ///
  /// In en, this message translates to:
  /// **'A photo with a short text, sent to each customer in their language (English or Arabic) with the approved news template. Customers can press \"Stop updates\" and then get no more news.'**
  String get waNewsIntro;

  /// No description provided for @waNewsBadPhoto.
  ///
  /// In en, this message translates to:
  /// **'This photo can\'t be read'**
  String get waNewsBadPhoto;

  /// No description provided for @waNewsPickPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get waNewsPickPhoto;

  /// No description provided for @waNewsChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change the photo'**
  String get waNewsChangePhoto;

  /// No description provided for @waNewsTextEn.
  ///
  /// In en, this message translates to:
  /// **'Text in English'**
  String get waNewsTextEn;

  /// No description provided for @waNewsTextAr.
  ///
  /// In en, this message translates to:
  /// **'Text in Arabic'**
  String get waNewsTextAr;

  /// No description provided for @waNewsOneLine.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp templates take no line breaks: lines are joined with spaces.'**
  String get waNewsOneLine;

  /// No description provided for @waNewsPreview.
  ///
  /// In en, this message translates to:
  /// **'What customers get'**
  String get waNewsPreview;

  /// No description provided for @waNewsChatOnly.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp chat, not a client'**
  String get waNewsChatOnly;

  /// No description provided for @waNewsOptedOut.
  ///
  /// In en, this message translates to:
  /// **'Stopped updates'**
  String get waNewsOptedOut;

  /// No description provided for @waNewsMessageTab.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get waNewsMessageTab;

  /// No description provided for @waNewsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Each message is a paid marketing message from Meta. It can\'t be taken back once sent.'**
  String get waNewsConfirmBody;

  /// No description provided for @waTemplateNotReady.
  ///
  /// In en, this message translates to:
  /// **'The customer hasn\'t written in the last 24 hours, so this needs the {lang} template, which is: {status}.'**
  String waTemplateNotReady(String lang, String status);

  /// No description provided for @waNewsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Send the news to {count} people?'**
  String waNewsConfirmTitle(int count);

  /// No description provided for @waNewsProgress.
  ///
  /// In en, this message translates to:
  /// **'Sent {done} of {count}'**
  String waNewsProgress(int done, int count);

  /// No description provided for @waNewsSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {count}'**
  String waNewsSendTo(int count);

  /// No description provided for @waNewsSelectShown.
  ///
  /// In en, this message translates to:
  /// **'Select all shown ({count})'**
  String waNewsSelectShown(int count);

  /// No description provided for @waNewsPicked.
  ///
  /// In en, this message translates to:
  /// **'Recipients ({count})'**
  String waNewsPicked(int count);

  /// No description provided for @waNewsSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {count}'**
  String waNewsSent(int count);

  /// No description provided for @waNewsSkippedOptOut.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped: stopped updates'**
  String waNewsSkippedOptOut(int count);

  /// No description provided for @waNewsNotApproved.
  ///
  /// In en, this message translates to:
  /// **'{count} not sent: template not approved'**
  String waNewsNotApproved(int count);

  /// No description provided for @waNewsFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String waNewsFailed(int count);

  /// No description provided for @waPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Client records'**
  String get waPanelTitle;

  /// No description provided for @waPanelQuotations.
  ///
  /// In en, this message translates to:
  /// **'Quotations'**
  String get waPanelQuotations;

  /// No description provided for @waPanelOrders.
  ///
  /// In en, this message translates to:
  /// **'Sales orders'**
  String get waPanelOrders;

  /// No description provided for @waPanelInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get waPanelInvoices;

  /// No description provided for @waPanelVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits and calls'**
  String get waPanelVisits;

  /// No description provided for @waPanelStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get waPanelStatement;

  /// No description provided for @waPanelStatementRow.
  ///
  /// In en, this message translates to:
  /// **'Statement of account'**
  String get waPanelStatementRow;

  /// No description provided for @waPanelStatementHint.
  ///
  /// In en, this message translates to:
  /// **'Read from Odoo when you send it'**
  String get waPanelStatementHint;

  /// No description provided for @waPanelDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a document onto the chat to send it as a PDF'**
  String get waPanelDragHint;

  /// No description provided for @waPanelNoPdf.
  ///
  /// In en, this message translates to:
  /// **'Odoo has no PDF for this one yet: print or send it in Odoo first'**
  String get waPanelNoPdf;

  /// No description provided for @waDropHere.
  ///
  /// In en, this message translates to:
  /// **'Drop to send {name}'**
  String waDropHere(String name);

  /// No description provided for @waPreparingDoc.
  ///
  /// In en, this message translates to:
  /// **'Preparing {name}…'**
  String waPreparingDoc(String name);

  /// No description provided for @waMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get waMarkRead;

  /// No description provided for @waMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read ({n})'**
  String waMarkAllRead(int n);

  /// No description provided for @waPanelNone.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get waPanelNone;

  /// No description provided for @waPanelShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get waPanelShowLess;

  /// No description provided for @waLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get waLocation;

  /// No description provided for @waOpenInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get waOpenInMaps;

  /// No description provided for @waPanelShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({n})'**
  String waPanelShowAll(int n);

  /// No description provided for @waAllNumbers.
  ///
  /// In en, this message translates to:
  /// **'All numbers'**
  String get waAllNumbers;

  /// No description provided for @waOnNumber.
  ///
  /// In en, this message translates to:
  /// **'on {name} ({phone})'**
  String waOnNumber(String name, String phone);

  /// No description provided for @waNumberName.
  ///
  /// In en, this message translates to:
  /// **'Name of this number'**
  String get waNumberName;

  /// No description provided for @waNumberNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Showroom Riyadh, Wissam, Marketing'**
  String get waNumberNameHint;

  /// No description provided for @waBroadcastNumber.
  ///
  /// In en, this message translates to:
  /// **'Send news from this number'**
  String get waBroadcastNumber;

  /// No description provided for @waBroadcastNumberHelp.
  ///
  /// In en, this message translates to:
  /// **'Only one number sends news to customers; turning it on here turns it off on the others.'**
  String get waBroadcastNumberHelp;

  /// No description provided for @waBroadcastLocked.
  ///
  /// In en, this message translates to:
  /// **'News always goes from this number. Change it on the WhatsApp numbers page.'**
  String get waBroadcastLocked;

  /// No description provided for @waBroadcastPickHint.
  ///
  /// In en, this message translates to:
  /// **'Tip: choose one number for news on the WhatsApp numbers page.'**
  String get waBroadcastPickHint;

  /// No description provided for @reorderInTransfer.
  ///
  /// In en, this message translates to:
  /// **'In transfer between our warehouses'**
  String get reorderInTransfer;

  /// No description provided for @reorderInTransferNote.
  ///
  /// In en, this message translates to:
  /// **'Odoo holds this stock for transfers between our own locations (for example KSA/Input → KSA/Stock). It is promised to no customer, so it counts as free here.'**
  String get reorderInTransferNote;

  /// No description provided for @waFromPhone.
  ///
  /// In en, this message translates to:
  /// **'sent from the phone'**
  String get waFromPhone;

  /// No description provided for @waFromHistory.
  ///
  /// In en, this message translates to:
  /// **'chat history'**
  String get waFromHistory;

  /// No description provided for @waOpenClient.
  ///
  /// In en, this message translates to:
  /// **'Open client'**
  String get waOpenClient;

  /// No description provided for @waNotAClient.
  ///
  /// In en, this message translates to:
  /// **'No client with this number'**
  String get waNotAClient;

  /// No description provided for @waSeveralClients.
  ///
  /// In en, this message translates to:
  /// **'{n} clients have this number'**
  String waSeveralClients(int n);

  /// No description provided for @waSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent: {error}'**
  String waSendFailed(String error);

  /// No description provided for @waAttachment.
  ///
  /// In en, this message translates to:
  /// **'{type} – file not kept'**
  String waAttachment(String type);

  /// No description provided for @waToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get waToday;

  /// No description provided for @waYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get waYesterday;

  /// No description provided for @waNumbersTitle.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp numbers'**
  String get waNumbersTitle;

  /// No description provided for @waConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect WhatsApp'**
  String get waConnect;

  /// No description provided for @waConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get waConnecting;

  /// No description provided for @waConnectWebOnly.
  ///
  /// In en, this message translates to:
  /// **'Numbers are connected from the web dashboard.'**
  String get waConnectWebOnly;

  /// No description provided for @waLoadingSignup.
  ///
  /// In en, this message translates to:
  /// **'Loading Meta\'s sign-up…'**
  String get waLoadingSignup;

  /// No description provided for @waNoNumbers.
  ///
  /// In en, this message translates to:
  /// **'No WhatsApp number is connected yet.'**
  String get waNoNumbers;

  /// No description provided for @waChangeConfigId.
  ///
  /// In en, this message translates to:
  /// **'Change the Embedded Signup configuration ID'**
  String get waChangeConfigId;

  /// No description provided for @waConfigMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Embedded Signup isn\'t set up yet'**
  String get waConfigMissingTitle;

  /// No description provided for @waConfigMissingHelp.
  ///
  /// In en, this message translates to:
  /// **'In the Meta app: Facebook Login for Business → Configurations → Create configuration, login variation \"WhatsApp Embedded Signup\". Paste its configuration ID here.'**
  String get waConfigMissingHelp;

  /// No description provided for @waConfigIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Configuration ID'**
  String get waConfigIdLabel;

  /// No description provided for @waConfigIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1234567890123456'**
  String get waConfigIdHint;

  /// No description provided for @waConnectIntro.
  ///
  /// In en, this message translates to:
  /// **'Meta\'s sign-up opens in a pop-up. Sign in with the Facebook account that manages the company\'s WhatsApp, pick the business portfolio and the number, and finish every step.'**
  String get waConnectIntro;

  /// No description provided for @waModeCoexistence.
  ///
  /// In en, this message translates to:
  /// **'Keep using the WhatsApp Business app on the phone'**
  String get waModeCoexistence;

  /// No description provided for @waModeCoexistenceHelp.
  ///
  /// In en, this message translates to:
  /// **'Recommended. The salesperson keeps chatting on the phone; every message also comes to WPC, with the last 6 months of chats.'**
  String get waModeCoexistenceHelp;

  /// No description provided for @waModeApiOnly.
  ///
  /// In en, this message translates to:
  /// **'WPC only (new number)'**
  String get waModeApiOnly;

  /// No description provided for @waModeApiOnlyHelp.
  ///
  /// In en, this message translates to:
  /// **'For a number that isn\'t on WhatsApp yet. It can then be used only from WPC, not from a WhatsApp app.'**
  String get waModeApiOnlyHelp;

  /// No description provided for @waNumberUsedBy.
  ///
  /// In en, this message translates to:
  /// **'Used by'**
  String get waNumberUsedBy;

  /// No description provided for @waNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get waNobody;

  /// No description provided for @waConnectPopupNote.
  ///
  /// In en, this message translates to:
  /// **'Allow pop-ups for this site if the browser asks.'**
  String get waConnectPopupNote;

  /// No description provided for @waContinueWithMeta.
  ///
  /// In en, this message translates to:
  /// **'Continue with Meta'**
  String get waContinueWithMeta;

  /// No description provided for @waConnectCancelled.
  ///
  /// In en, this message translates to:
  /// **'The sign-up was closed before it finished. Nothing was connected.'**
  String get waConnectCancelled;

  /// No description provided for @waConnectMetaError.
  ///
  /// In en, this message translates to:
  /// **'Meta stopped the sign-up: {error}'**
  String waConnectMetaError(String error);

  /// No description provided for @waConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get waConnectFailed;

  /// No description provided for @waConnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Number connected'**
  String get waConnectedTitle;

  /// No description provided for @waConnectedWithProblems.
  ///
  /// In en, this message translates to:
  /// **'Connected, but some steps failed'**
  String get waConnectedWithProblems;

  /// No description provided for @waConnectedByHand.
  ///
  /// In en, this message translates to:
  /// **'Connected by hand in Meta (e.g. the test number)'**
  String get waConnectedByHand;

  /// No description provided for @waConnectedOn.
  ///
  /// In en, this message translates to:
  /// **'Connected {time}'**
  String waConnectedOn(String time);

  /// No description provided for @waLastMessageAt.
  ///
  /// In en, this message translates to:
  /// **'Last message event {time}'**
  String waLastMessageAt(String time);

  /// No description provided for @waStepSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Messages come to WPC'**
  String get waStepSubscribe;

  /// No description provided for @waStepContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts shared'**
  String get waStepContacts;

  /// No description provided for @waStepHistory.
  ///
  /// In en, this message translates to:
  /// **'Chat history requested'**
  String get waStepHistory;

  /// No description provided for @waStepRegister.
  ///
  /// In en, this message translates to:
  /// **'Number registered'**
  String get waStepRegister;

  /// No description provided for @poke.
  ///
  /// In en, this message translates to:
  /// **'Poke'**
  String get poke;

  /// No description provided for @pokeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Poke {name}: a loud alert on their phone'**
  String pokeTooltip(String name);

  /// No description provided for @pokeSent.
  ///
  /// In en, this message translates to:
  /// **'{name} was poked – their phone rings loudly now.'**
  String pokeSent(String name);

  /// No description provided for @pokeTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Poked a moment ago. You can poke again in {min} min.'**
  String pokeTooSoon(int min);

  /// No description provided for @pokeBanner.
  ///
  /// In en, this message translates to:
  /// **'{names} is waiting for you – please check in.'**
  String pokeBanner(String names);

  /// No description provided for @pokeYourManager.
  ///
  /// In en, this message translates to:
  /// **'Your manager'**
  String get pokeYourManager;

  /// No description provided for @pokeOnMyWay.
  ///
  /// In en, this message translates to:
  /// **'I\'m on my way'**
  String get pokeOnMyWay;

  /// No description provided for @notifPoke.
  ///
  /// In en, this message translates to:
  /// **'{name} is waiting for you – please check in now.'**
  String notifPoke(String name);

  /// No description provided for @notifPokeGeneral.
  ///
  /// In en, this message translates to:
  /// **'{name} is asking for you – please answer now.'**
  String notifPokeGeneral(String name);

  /// No description provided for @pokeBannerGeneral.
  ///
  /// In en, this message translates to:
  /// **'{names} is asking for you – please answer now.'**
  String pokeBannerGeneral(String names);

  /// No description provided for @notifPokeReply.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the way.'**
  String notifPokeReply(String name);

  /// No description provided for @pokedBy.
  ///
  /// In en, this message translates to:
  /// **'Poked by {name} at {time}'**
  String pokedBy(String name, String time);

  /// No description provided for @pokeNoteLate.
  ///
  /// In en, this message translates to:
  /// **'Poke rings their phone loudly (alarm volume on Android), once every 5 minutes.'**
  String get pokeNoteLate;

  /// No description provided for @pokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your manager poked you'**
  String get pokeTitle;

  /// No description provided for @srRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get srRules;

  /// No description provided for @srRulesCount.
  ///
  /// In en, this message translates to:
  /// **'Rules ({n})'**
  String srRulesCount(int n);

  /// No description provided for @srAddRule.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get srAddRule;

  /// No description provided for @srNoRules.
  ///
  /// In en, this message translates to:
  /// **'No rules yet. A rule keeps only some customers, countries, salespeople … or leaves them out of the report.'**
  String get srNoRules;

  /// No description provided for @srRuleKeepOnly.
  ///
  /// In en, this message translates to:
  /// **'Keep only'**
  String get srRuleKeepOnly;

  /// No description provided for @srRuleLeaveOut.
  ///
  /// In en, this message translates to:
  /// **'Leave out'**
  String get srRuleLeaveOut;

  /// No description provided for @srRuleOnly.
  ///
  /// In en, this message translates to:
  /// **'{field}: only {values}'**
  String srRuleOnly(String field, String values);

  /// No description provided for @srRuleWithout.
  ///
  /// In en, this message translates to:
  /// **'{field}: without {values}'**
  String srRuleWithout(String field, String values);

  /// No description provided for @srMoreValues.
  ///
  /// In en, this message translates to:
  /// **'+{n} more'**
  String srMoreValues(int n);

  /// No description provided for @srSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get srSelectAll;

  /// No description provided for @srClearValues.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get srClearValues;

  /// No description provided for @srOnlyThis.
  ///
  /// In en, this message translates to:
  /// **'Only'**
  String get srOnlyThis;

  /// No description provided for @srAllValues.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get srAllValues;

  /// No description provided for @srPickedOf.
  ///
  /// In en, this message translates to:
  /// **'{picked} of {total}'**
  String srPickedOf(int picked, int total);

  /// No description provided for @srSearchValues.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get srSearchValues;

  /// No description provided for @srApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get srApply;

  /// No description provided for @srDeleteRule.
  ///
  /// In en, this message translates to:
  /// **'Delete rule'**
  String get srDeleteRule;

  /// No description provided for @srEditRule.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get srEditRule;

  /// No description provided for @srRuleField.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get srRuleField;

  /// No description provided for @srPickValue.
  ///
  /// In en, this message translates to:
  /// **'Tick at least one value'**
  String get srPickValue;

  /// No description provided for @srSplitBy.
  ///
  /// In en, this message translates to:
  /// **'Split by'**
  String get srSplitBy;

  /// No description provided for @srCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get srCountry;

  /// No description provided for @srState.
  ///
  /// In en, this message translates to:
  /// **'State / region'**
  String get srState;

  /// No description provided for @srRuleOff.
  ///
  /// In en, this message translates to:
  /// **'Switched off'**
  String get srRuleOff;

  /// No description provided for @srRulesNote.
  ///
  /// In en, this message translates to:
  /// **'Rules apply to the pivot, the list and the graph, and are kept in favorites.'**
  String get srRulesNote;

  /// No description provided for @peopleMap.
  ///
  /// In en, this message translates to:
  /// **'People map'**
  String get peopleMap;

  /// No description provided for @pmLiveNow.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get pmLiveNow;

  /// No description provided for @pmNotLive.
  ///
  /// In en, this message translates to:
  /// **'Not live'**
  String get pmNotLive;

  /// No description provided for @pmPhoneProblem.
  ///
  /// In en, this message translates to:
  /// **'Phone problem'**
  String get pmPhoneProblem;

  /// No description provided for @pmAllDepartments.
  ///
  /// In en, this message translates to:
  /// **'All departments'**
  String get pmAllDepartments;

  /// No description provided for @pmPhoneAllGood.
  ///
  /// In en, this message translates to:
  /// **'Phone: all good'**
  String get pmPhoneAllGood;

  /// No description provided for @pmOpenGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Google Maps'**
  String get pmOpenGoogleMaps;

  /// No description provided for @waNoNumberForYou.
  ///
  /// In en, this message translates to:
  /// **'No company WhatsApp number is connected for you yet. Ask your manager to connect it.'**
  String get waNoNumberForYou;

  /// No description provided for @waViewOnly.
  ///
  /// In en, this message translates to:
  /// **'You can read this chat. Only {name} answers from this number.'**
  String waViewOnly(String name);

  /// No description provided for @scoreTime.
  ///
  /// In en, this message translates to:
  /// **'Time with clients'**
  String get scoreTime;

  /// No description provided for @scoreSalesValue.
  ///
  /// In en, this message translates to:
  /// **'Sales value'**
  String get scoreSalesValue;

  /// No description provided for @scoreOrders.
  ///
  /// In en, this message translates to:
  /// **'Sales orders'**
  String get scoreOrders;

  /// No description provided for @scoreVisitsHow.
  ///
  /// In en, this message translates to:
  /// **'Visits + calls ÷ target. A target on the person\'s user form wins.'**
  String get scoreVisitsHow;

  /// No description provided for @scoreTimeHow.
  ///
  /// In en, this message translates to:
  /// **'Hours at clients measured by GPS ÷ target.'**
  String get scoreTimeHow;

  /// No description provided for @scoreNewClientsHow.
  ///
  /// In en, this message translates to:
  /// **'Clients they added that have had a visit, a call or an order ÷ target.'**
  String get scoreNewClientsHow;

  /// No description provided for @scoreSalesValueHow.
  ///
  /// In en, this message translates to:
  /// **'Confirmed orders of their clients in SAR, before VAT ÷ target.'**
  String get scoreSalesValueHow;

  /// No description provided for @scoreOrdersHow.
  ///
  /// In en, this message translates to:
  /// **'Number of confirmed orders of their clients ÷ target.'**
  String get scoreOrdersHow;

  /// No description provided for @scoreTimeHours.
  ///
  /// In en, this message translates to:
  /// **'Time with clients (hours)'**
  String get scoreTimeHours;

  /// No description provided for @scoreSalesValueSar.
  ///
  /// In en, this message translates to:
  /// **'Sales value (SAR before VAT)'**
  String get scoreSalesValueSar;

  /// No description provided for @scoreSettings.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreSettings;

  /// No description provided for @scoreSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Points and monthly targets of the Reports score'**
  String get scoreSettingsSubtitle;

  /// No description provided for @scorePoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get scorePoints;

  /// No description provided for @scorePointsHelp.
  ///
  /// In en, this message translates to:
  /// **'The points of each part when its target is reached. They must add up to 100; 0 leaves a part out.'**
  String get scorePointsHelp;

  /// No description provided for @scorePointsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {n} of 100'**
  String scorePointsTotal(int n);

  /// No description provided for @scoreTargets.
  ///
  /// In en, this message translates to:
  /// **'Monthly targets'**
  String get scoreTargets;

  /// No description provided for @scoreTargetsHelp.
  ///
  /// In en, this message translates to:
  /// **'What a full month of work needs for all the points. Shorter periods, holidays and leave lower the targets.'**
  String get scoreTargetsHelp;

  /// No description provided for @scorePersonSales.
  ///
  /// In en, this message translates to:
  /// **'Sales target per person'**
  String get scorePersonSales;

  /// No description provided for @scorePersonSalesHelp.
  ///
  /// In en, this message translates to:
  /// **'SAR a month before VAT. Empty = the monthly target above.'**
  String get scorePersonSalesHelp;

  /// No description provided for @scoreDoneTarget.
  ///
  /// In en, this message translates to:
  /// **'Done / target'**
  String get scoreDoneTarget;

  /// No description provided for @scoreNoSales.
  ///
  /// In en, this message translates to:
  /// **'You have no access to sales orders, so the score is out of {max}.'**
  String scoreNoSales(int max);

  /// No description provided for @rsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales orders by salesperson'**
  String get rsTitle;

  /// No description provided for @rsHelp.
  ///
  /// In en, this message translates to:
  /// **'A sale counts for the client\'s salesperson in WPC CRM on the day of the order, whoever is on it in Odoo.'**
  String get rsHelp;

  /// No description provided for @rsCrmSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Salesperson in WPC'**
  String get rsCrmSalesperson;

  /// No description provided for @rsOdooSalesperson.
  ///
  /// In en, this message translates to:
  /// **'Salesperson in Odoo'**
  String get rsOdooSalesperson;

  /// No description provided for @rsNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get rsNobody;

  /// No description provided for @rsSame.
  ///
  /// In en, this message translates to:
  /// **'Same'**
  String get rsSame;

  /// No description provided for @rsDifferent.
  ///
  /// In en, this message translates to:
  /// **'Different in Odoo'**
  String get rsDifferent;

  /// No description provided for @rsNoOwner.
  ///
  /// In en, this message translates to:
  /// **'Client has no salesperson'**
  String get rsNoOwner;

  /// No description provided for @rsNoClient.
  ///
  /// In en, this message translates to:
  /// **'Not linked to a WPC client'**
  String get rsNoClient;

  /// No description provided for @rsIssuesCount.
  ///
  /// In en, this message translates to:
  /// **'To check ({n})'**
  String rsIssuesCount(int n);

  /// No description provided for @rsNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You have no access to sales orders.'**
  String get rsNoAccess;

  /// No description provided for @rsWarning.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 order is} other{{n} orders are}} under another name in Odoo (SAR {value})'**
  String rsWarning(int n, String value);

  /// No description provided for @rsUnassigned.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 order counts} other{{n} orders count}} for nobody (SAR {value})'**
  String rsUnassigned(int n, String value);

  /// No description provided for @rsOrdersShort.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 order} other{{n} orders}}'**
  String rsOrdersShort(int n);

  /// No description provided for @rsColumn.
  ///
  /// In en, this message translates to:
  /// **'Sales (SAR)'**
  String get rsColumn;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
