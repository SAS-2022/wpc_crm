// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'WPC CRM';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get signInFailed => 'Wrong email or password';

  @override
  String get language => 'Language';

  @override
  String get noAccessTitle => 'No access';

  @override
  String get noAccessBody =>
      'Your account is not set up or has been deactivated. Contact your sales manager.';

  @override
  String welcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get roleSalesExec => 'Sales executive';

  @override
  String get roleKam => 'Key account manager';

  @override
  String get roleSalesManager => 'Sales manager';

  @override
  String get roleGm => 'General manager';

  @override
  String get clients => 'Clients';

  @override
  String get map => 'Map';

  @override
  String get visits => 'Visits';

  @override
  String get liveTracking => 'Live tracking';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get users => 'Users';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get addUser => 'Add user';

  @override
  String get editUser => 'Edit user';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get role => 'Role';

  @override
  String get keyAccountManager => 'Key account manager';

  @override
  String get none => 'None';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get save => 'Save';

  @override
  String get required => 'Required';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get passwordTooShort => 'At least 6 characters';

  @override
  String get hrLimitedUserNote =>
      'HR can change the name, joining date, department, attendance, work sites, overtime and work schedule here. The other details are kept by the sales manager / GM.';

  @override
  String get saved => 'Saved';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get noUsers => 'No users yet';

  @override
  String clientsCount(int count, int green) {
    return '$count clients · $green visited recently';
  }

  @override
  String get allSalespeople => 'All sales executives';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get search => 'Search';

  @override
  String get noClients => 'No clients';

  @override
  String get importClients => 'Import clients';

  @override
  String get importPickFile => 'Choose Odoo export (.xlsx or .csv)';

  @override
  String get importReading => 'Reading file…';

  @override
  String importResolving(int done, int total) {
    return 'Reading locations $done/$total';
  }

  @override
  String get importNew => 'New clients';

  @override
  String get importUpdated => 'Updated clients';

  @override
  String get importUnchanged => 'Unchanged';

  @override
  String get importNoLocation => 'New clients without location';

  @override
  String get importUnresolved =>
      'New clients – location link unreadable (saved without location)';

  @override
  String get importDuplicates => 'Same VAT number, merged';

  @override
  String get importUnknownSalespeople =>
      'Odoo salespeople not linked to a user';

  @override
  String get importConfirm => 'Import';

  @override
  String importDone(int added, int updated) {
    return 'Import complete: $added added, $updated updated';
  }

  @override
  String get importResolverUnavailable =>
      'Short location links could not be read (server function not available). Those clients are saved without a location.';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get address => 'Address';

  @override
  String get city => 'City';

  @override
  String get mobile => 'Mobile';

  @override
  String get salesExecutive => 'Sales executive';

  @override
  String get openInMaps => 'Open in Google Maps';

  @override
  String get editClient => 'Edit client';

  @override
  String get lastVisit => 'Last visit';

  @override
  String get never => 'Never';

  @override
  String get tags => 'Tags';

  @override
  String get vat => 'VAT number';

  @override
  String get odooSalesperson => 'Odoo salesperson';

  @override
  String get odooSalespersonName => 'Odoo salesperson name';

  @override
  String get odooSalespersonHelp =>
      'Exactly as in the Odoo export, e.g. Sami Mansour @ Sales';

  @override
  String get details => 'Details';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String get mergedContacts => 'Merged contacts';

  @override
  String get noLocation => 'No location';

  @override
  String get statusAll => 'All';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get showAllClients => 'Show all clients';

  @override
  String get addVisit => 'Add visit';

  @override
  String get saveVisit => 'Save visit';

  @override
  String get visitNotes => 'What was done at the visit';

  @override
  String get visitNotesHint => 'Products discussed, orders, follow-ups…';

  @override
  String get visitNotesRequired => 'Write what was done at the visit';

  @override
  String get visitSaved => 'Visit saved';

  @override
  String get visitAlreadyTodayTitle => 'Already visited today';

  @override
  String visitAlreadyToday(String time) {
    return 'You already saved a visit to this client today at $time. Only one visit per client per day: open it to add photos or comments.';
  }

  @override
  String get openVisit => 'Open visit';

  @override
  String get gettingLocation => 'Getting your location…';

  @override
  String get locationUnavailable =>
      'Location unavailable. Turn on GPS and try again.';

  @override
  String get locationPermissionDenied =>
      'Location permission denied. Allow it in the phone settings.';

  @override
  String locationAccuracy(int meters) {
    return 'GPS accuracy ±$meters m';
  }

  @override
  String distanceFromClient(String distance) {
    return '$distance from the client';
  }

  @override
  String farFromClientWarning(String distance) {
    return 'You are $distance from this client. The visit will be flagged as far from the client. Save anyway?';
  }

  @override
  String get mockedLocationWarning =>
      'Fake GPS detected. This visit will be flagged.';

  @override
  String get setClientLocationHere =>
      'Set the client\'s location to my current position';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get myLocation => 'My location';

  @override
  String get visitHistory => 'Visits';

  @override
  String get noVisits => 'No visits yet';

  @override
  String farFlag(String distance) {
    return 'Far from client ($distance)';
  }

  @override
  String get fakeGpsFlag => 'Fake GPS';

  @override
  String get emailInUse =>
      'This email already has an account. Enter the password used the first time, or delete the account in Firebase Console → Authentication and try again.';

  @override
  String get delete => 'Delete';

  @override
  String deleteUserTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteUserBody =>
      'The user is deleted for good: their login account (the email can be used again), profile and location data. Their clients become unassigned and their team loses its KAM. Their visits, plans, attendance and leave are kept.';

  @override
  String get userDeleted => 'User deleted';

  @override
  String savedWithClients(int count) {
    return 'Saved · $count clients from Odoo assigned';
  }

  @override
  String get pickOnMap => 'Pick on map';

  @override
  String get pickOnMapHint =>
      'Move the map so the pin is on the client\'s location';

  @override
  String get useThisLocation => 'Use this location';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get importLocationsOnly =>
      'Import locations only (client name + location)';

  @override
  String get chooseFile => 'Choose file';

  @override
  String get locationSheetColumns =>
      'The sheet needs a header row with:\n• Client name (\"Name\" or \"Complete Name\") or \"Tax ID\"\n• A location: a Google Maps link (\"Location\" or \"Google Pin\"), \"24.71, 46.67\" text, or \"Latitude\" + \"Longitude\" columns';

  @override
  String get shortLinksUnavailable =>
      'Short Google Maps links can\'t be read until the server function is deployed. Use full links or coordinates for now.';

  @override
  String get locationsToSet => 'Clients getting a location';

  @override
  String get locationsToReplace => 'Clients whose location will change';

  @override
  String get clientNotFound => 'No matching client';

  @override
  String get sameNameSeveralClients =>
      'Name matches several clients (add Tax ID)';

  @override
  String get locationUnreadable => 'Location couldn\'t be read';

  @override
  String get replaceExistingLocations =>
      'Also replace locations that are already set';

  @override
  String updateLocationsButton(int count) {
    return 'Update $count locations';
  }

  @override
  String locationsUpdated(int count) {
    return '$count locations updated';
  }

  @override
  String get everyone => 'Everyone';

  @override
  String withKam(String name) {
    return 'With KAM $name';
  }

  @override
  String kamWasThere(String name) {
    return '$name (KAM) was at this visit';
  }

  @override
  String markedHoursLater(int hours) {
    return 'Marked $hours h after the visit';
  }

  @override
  String get iWasThere => 'I was at this visit';

  @override
  String get remove => 'Remove';

  @override
  String visitedBy(String name) {
    return 'Visited by $name';
  }

  @override
  String get openClient => 'Open';

  @override
  String get comments => 'Comments';

  @override
  String get noComments => 'No comments yet';

  @override
  String get writeComment => 'Write a comment…';

  @override
  String get send => 'Send';

  @override
  String get pasteMapsLink => 'Paste Google Maps link';

  @override
  String get pasteMapsLinkHint => 'https://maps.app.goo.gl/… or 24.63, 46.80';

  @override
  String get linkUnreadable =>
      'Couldn\'t read a location from this link. Open it in Google Maps, tap Share → Copy link, and paste that.';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int m) {
    return '$m min ago';
  }

  @override
  String hoursAgo(int h) {
    return '$h h ago';
  }

  @override
  String liveUpdated(String ago) {
    return 'Live · updated $ago';
  }

  @override
  String get liveGpsOff => 'Online, but GPS is turned off';

  @override
  String liveNoFix(String ago) {
    return 'Online, no new location since $ago';
  }

  @override
  String liveOffline(String ago) {
    return 'Offline · last seen $ago';
  }

  @override
  String get liveNotAlways =>
      'Location is not set to \"Allow all the time\" on this phone';

  @override
  String get noTrackedStaff => 'No sales staff to show';

  @override
  String get noLocationYet => 'No location received yet';

  @override
  String get showEveryone => 'Show everyone';

  @override
  String get callPhone => 'Call';

  @override
  String get sharingOn => 'Location sharing is on';

  @override
  String get sharingIncomplete => 'Location sharing is on, but needs attention';

  @override
  String get sharingOff => 'Location sharing is off';

  @override
  String get issueGpsOff => 'GPS is turned off';

  @override
  String get issueLocationDenied => 'Location permission is not allowed';

  @override
  String get issueNotAlways => 'Set location to \"Allow all the time\"';

  @override
  String get issueNotifications =>
      'Allow notifications (keeps sharing running)';

  @override
  String get issueBattery => 'Turn off battery optimization for this app';

  @override
  String get fix => 'Fix';

  @override
  String get xiaomiHint =>
      'On Xiaomi, Huawei or Oppo phones also open App settings → turn on Autostart and set Battery saver to \"No restrictions\".';

  @override
  String get appSettings => 'App settings';

  @override
  String get home => 'Home';

  @override
  String get more => 'More';

  @override
  String get myPlan => 'My plan';

  @override
  String planOf(String name) {
    return '$name\'s plan';
  }

  @override
  String get addToTodaysPlan => 'Add to today\'s plan';

  @override
  String get onTodaysPlan => 'On today\'s plan';

  @override
  String get moveToSalesperson => 'Move to another salesperson';

  @override
  String get clientType => 'Type';

  @override
  String get clientTypeCompany => 'Company';

  @override
  String get clientTypeIndividual => 'Individual';

  @override
  String get companyId => 'Company ID (CR)';

  @override
  String get notSet => 'Not set';

  @override
  String get importFillOnly => 'Only fill missing fields';

  @override
  String get importFillOnlyHint =>
      'Contact person, Company / Individual and Company ID of existing clients, only where empty. Nothing else changes and no clients are added.';

  @override
  String get filters => 'Filters';

  @override
  String get advancedFilters => 'Advanced filters';

  @override
  String get fewerFilters => 'Fewer filters';

  @override
  String get showMoreFilters => 'Show more';

  @override
  String get showLessFilters => 'Show less';

  @override
  String salespeopleInRegion(String region) {
    return 'Salespeople with clients in $region';
  }

  @override
  String get clearFilters => 'Clear all';

  @override
  String get clientTags => 'Client tags';

  @override
  String get tagFilterAny => 'Shows clients with any of the selected tags.';

  @override
  String tagClientsTitle(int count) {
    return 'Tags for $count clients';
  }

  @override
  String get tagClientsHelp =>
      'Tap a tag once to add it, twice to remove it. Other tags stay as they are.';

  @override
  String get tagWillAdd => 'Will be added';

  @override
  String get tagWillRemove => 'Will be removed';

  @override
  String tagsUpdatedCount(int count) {
    return 'Tags updated for $count clients';
  }

  @override
  String get addTag => 'Add tag';

  @override
  String get editTag => 'Edit tag';

  @override
  String get tagNameEn => 'Name (English)';

  @override
  String get tagNameAr => 'Name (Arabic)';

  @override
  String get tagDuplicate => 'A tag with this name already exists';

  @override
  String deleteTagTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String deleteTagBody(int count) {
    return 'It is removed from $count clients. This cannot be undone.';
  }

  @override
  String get clientTagsHelp =>
      'Tags describe the client\'s business (factory, showroom, …). Use them to filter the client list and map. Tag clients on their edit screen, or select several in the client list.';

  @override
  String clientsCountShort(int count) {
    return '$count clients';
  }

  @override
  String get addToPlan => 'Add to plan';

  @override
  String get today => 'Today';

  @override
  String get nothingPlanned => 'Nothing planned for this day';

  @override
  String planSummary(int done, int total, int pending) {
    return '$done of $total done · $pending waiting for approval';
  }

  @override
  String get waitingApproval => 'Waiting for approval';

  @override
  String get rejected => 'Rejected';

  @override
  String get done => 'Done';

  @override
  String get toDo => 'To do';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get chooseClient => 'Choose a client';

  @override
  String get clientVisit => 'Client visit';

  @override
  String get task => 'Task';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get taskDescription => 'What needs to be done';

  @override
  String get needsApprovalHint =>
      'Your KAM will approve this before it counts in your plan.';

  @override
  String get todaysPlan => 'Today\'s plan';

  @override
  String get openPlan => 'Open plan';

  @override
  String monthProgress(String month) {
    return 'Progress · $month';
  }

  @override
  String visitsOfTarget(int count, int target) {
    return '$count of $target visits';
  }

  @override
  String visitsThisMonth(int count) {
    return '$count visits this month';
  }

  @override
  String get planTasksDone => 'Planned tasks done';

  @override
  String get missedTasks => 'Missed tasks';

  @override
  String get rideAlongs => 'Visits with KAM';

  @override
  String get flaggedVisits => 'Flagged visits';

  @override
  String get coverage => 'Clients covered';

  @override
  String waitingForYourApproval(int count) {
    return 'Waiting for your approval ($count)';
  }

  @override
  String get myTeam => 'My team';

  @override
  String teamLine(int done, int total, String visits) {
    return 'Today $done/$total done · Month visits $visits';
  }

  @override
  String get noKamHint =>
      'You have no KAM assigned yet, so your sales manager approves your plan.';

  @override
  String get monthlyVisitTarget => 'Monthly visit target';

  @override
  String get monthlyVisitTargetHelp => 'Leave empty for no target';

  @override
  String get paceOnTrack => 'On track';

  @override
  String get paceSlightlyBehind => 'Slightly behind';

  @override
  String get paceBehind => 'Behind';

  @override
  String get completedVisits => 'Completed visits';

  @override
  String get target => 'Target';

  @override
  String get targetPace => 'Target pace';

  @override
  String barTooltip(String name, int done, int target, int expected) {
    return '$name: $done visits · target $target · expected by today $expected';
  }

  @override
  String get thisMonth => 'This month';

  @override
  String get lastMonth => 'Last month';

  @override
  String get customRange => 'Custom dates';

  @override
  String get noTargetSet => 'No target set';

  @override
  String coverageDetail(int green, int total) {
    return '$green of $total clients visited recently';
  }

  @override
  String get planCompletion => 'Plan completion';

  @override
  String tasksDetail(int done, int total) {
    return '$done of $total planned tasks';
  }

  @override
  String get flaggedDetail => 'Far from client or fake GPS';

  @override
  String get visitsVsTarget => 'Visits vs target';

  @override
  String get progressVsTarget => 'Progress vs target pace';

  @override
  String get statusRecent => 'Visited recently';

  @override
  String get statusDueSoon => 'Due soon';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get plannedToday => 'Planned today';

  @override
  String get category => 'Category';

  @override
  String categoryName(String c) {
    return 'Category $c';
  }

  @override
  String categoryRule(String c, int green, int yellow) {
    return '$c · green up to $green days, yellow up to $yellow days';
  }

  @override
  String get visitStatus => 'Visit status';

  @override
  String get visitFrequency => 'Visit frequency';

  @override
  String get visitFrequencyHelp =>
      'Days since the last visit before a client turns yellow, then red. Clients never visited are red.';

  @override
  String get greenUpTo => 'Green up to (days)';

  @override
  String get yellowUpTo => 'Yellow up to (days)';

  @override
  String get yellowAfterGreen => 'Must be more than green';

  @override
  String get redAfter => 'Red after that';

  @override
  String get importDefaultCategory =>
      'Category for new clients (when the sheet has no Category column)';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String notifPlanSubmitted(String name, int count, String day) {
    return '$name added $count items to their plan for $day – waiting for your approval';
  }

  @override
  String notifPlanApproved(String name, String day) {
    return '$name approved your plan for $day';
  }

  @override
  String notifPlanRejected(String name, String day) {
    return '$name rejected an item in your plan for $day';
  }

  @override
  String notifPlanChanged(String name, String day) {
    return '$name changed your plan for $day';
  }

  @override
  String planUpdated(int count) {
    return '$count added to the plan';
  }

  @override
  String planSentForApproval(int count) {
    return '$count added and sent for approval';
  }

  @override
  String saveCount(int count) {
    return 'Save ($count)';
  }

  @override
  String get showOnMap => 'Show on map';

  @override
  String get share => 'Share';

  @override
  String shareTitle(String name, String day) {
    return '$name – plan for $day';
  }

  @override
  String get tasks => 'Tasks';

  @override
  String get route => 'Route';

  @override
  String approveAll(int count) {
    return 'Approve all ($count)';
  }

  @override
  String get removeFromPlan => 'Remove from plan';

  @override
  String planClientsWithoutLocation(int count) {
    return '$count planned clients have no location and are not on the map';
  }

  @override
  String get clear => 'Clear';

  @override
  String get clearPlanTitle => 'Clear plan?';

  @override
  String clearPlanUnapproved(int count) {
    return 'Remove the $count items that are not approved yet?';
  }

  @override
  String clearPlanAll(int count) {
    return 'Remove all $count items from this day\'s plan? The sales executive will be notified.';
  }

  @override
  String get addClient => 'Add client';

  @override
  String get clientName => 'Client name';

  @override
  String get clientAdded => 'Client added';

  @override
  String get possibleDuplicate => 'Client may already exist';

  @override
  String possibleDuplicateBody(String name) {
    return '\"$name\" is already in the app with the same name or VAT number. Add a new client anyway?';
  }

  @override
  String get addAnyway => 'Add anyway';

  @override
  String get contact => 'Contact';

  @override
  String get addPhoneTitle => 'Add a contact number';

  @override
  String addPhoneMessage(String client) {
    return '$client has no phone number. Add one to save this visit.';
  }

  @override
  String addPhoneMessageCall(String client) {
    return '$client has no phone number. Add one to save this call.';
  }

  @override
  String get pickFromContacts => 'Choose from phone contacts';

  @override
  String get phoneNumberInvalid => 'Enter a phone number (7 to 15 digits)';

  @override
  String get saudiPhoneInvalid =>
      'Enter a Saudi mobile number: 05X XXX XXXX (10 digits)';

  @override
  String get phoneNumberSaved => 'Contact number saved';

  @override
  String get saveAndContinue => 'Save and continue';

  @override
  String get contactPerson => 'Contact person';

  @override
  String get addAnotherContact => 'Add another contact';

  @override
  String contactNumbered(int n) {
    return 'Contact $n';
  }

  @override
  String get locationSection => 'Location';

  @override
  String get salesSection => 'Sales';

  @override
  String get notes => 'Notes';

  @override
  String get directions => 'Directions';

  @override
  String get addedInApp => 'Added in app';

  @override
  String get noContactDetails => 'No contact details yet';

  @override
  String get coordinates => 'Coordinates';

  @override
  String daysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get importLinkedContacts => 'Contact people linked to a company';

  @override
  String get accountSection => 'Account';

  @override
  String get receivable => 'Receivable (owed to us)';

  @override
  String get payable => 'Payable (we owe)';

  @override
  String get street => 'Street';

  @override
  String get region => 'Region';

  @override
  String get country => 'Country';

  @override
  String get teamPlansToday => 'Team plans today';

  @override
  String get attachments => 'Photos & files';

  @override
  String get noAttachments => 'No photos or files yet';

  @override
  String get addAttachment => 'Add photo or file';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get uploading => 'Uploading…';

  @override
  String deleteAttachmentConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String fileTooLarge(String name) {
    return '$name is larger than 20 MB';
  }

  @override
  String visitPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos or files',
      one: '1 photo or file',
      zero: 'No photos',
    );
    return '$_temp0';
  }

  @override
  String addUnmatchedClients(int count) {
    return 'Add $count unmatched rows as new clients';
  }

  @override
  String newClientsAssignedTo(String name, int noLocation) {
    return 'Assigned to $name · $noLocation without location';
  }

  @override
  String importApplyButton(int added, int updated) {
    return 'Add $added clients · update $updated locations';
  }

  @override
  String importApplyDone(int added, int updated) {
    return '$added clients added · $updated locations updated';
  }

  @override
  String get newVisit => 'New visit';

  @override
  String get searchVisits => 'Search client or notes';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get thisWeek => 'This week';

  @override
  String get allTime => 'All';

  @override
  String get visitsTotal => 'Visits';

  @override
  String get withKamCount => 'With KAM';

  @override
  String get noVisitsHint => 'Tap \"New visit\" to check in at a client';

  @override
  String get noMatchingVisits => 'No visits match these filters';

  @override
  String get planProgress => 'Plan progress';

  @override
  String get missed => 'Missed';

  @override
  String get noPlanItems => 'No plan items in this period';

  @override
  String get clientVisitsCard => 'Client visits';

  @override
  String get visitedLabel => 'Visited';

  @override
  String get notVisitedYet => 'Not visited yet';

  @override
  String get noAssignedClients => 'No clients assigned';

  @override
  String ofTotal(int total) {
    return 'of $total';
  }

  @override
  String visitedOfClients(int visited, int total, int pending) {
    return '$visited of $total clients visited · $pending still pending';
  }

  @override
  String get reports => 'Reports';

  @override
  String get tripDetails => 'Trip details';

  @override
  String get routeHistory => 'Route history';

  @override
  String get person => 'Person';

  @override
  String get clientsVisitedColumn => 'Clients visited';

  @override
  String get ownClientsVisited => 'Own clients visited';

  @override
  String get onSchedule => 'On schedule';

  @override
  String unvisitedInPeriod(int count) {
    return 'Not visited in this period ($count)';
  }

  @override
  String get allClientsVisited => 'Every client was visited in this period';

  @override
  String showAllCount(int count) {
    return 'Show all ($count)';
  }

  @override
  String get importHistory => 'Imports';

  @override
  String get noImports => 'No imports yet';

  @override
  String importBatchLine(int added, int updated, int unchanged) {
    return '$added new · $updated updated · $unchanged unchanged';
  }

  @override
  String importedByName(String name) {
    return 'by $name';
  }

  @override
  String get distance => 'Distance';

  @override
  String get firstLocation => 'First location';

  @override
  String get lastLocation => 'Last location';

  @override
  String locationPointsCount(int count) {
    return '$count points';
  }

  @override
  String fakeGpsPoints(int count) {
    return '$count fake GPS points';
  }

  @override
  String get noRouteData => 'No locations recorded for this day';

  @override
  String get choosePerson => 'Choose a person';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String trackingGaps(int count) {
    return '$count gaps in tracking';
  }

  @override
  String get hiddenClients => 'Hidden clients';

  @override
  String get hideClient => 'Hide client';

  @override
  String get unhideClient => 'Show again';

  @override
  String get hideClientTitle => 'Hide this client?';

  @override
  String get hideClientBody =>
      'They will be left out of client lists, the map, plans, visits and all statistics, for everyone. Their visits and data are kept. To show them again, use the \"Hidden\" filter in Clients.';

  @override
  String get clientHiddenBanner => 'Hidden: left out of lists and statistics';

  @override
  String get clientHidden => 'Client hidden';

  @override
  String get clientUnhidden => 'Client shown again';

  @override
  String get selectClients => 'Select clients';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String hideClientsTitle(int count) {
    return 'Hide $count clients?';
  }

  @override
  String clientsHiddenCount(int count) {
    return '$count clients hidden';
  }

  @override
  String clientsUnhiddenCount(int count) {
    return '$count clients shown again';
  }

  @override
  String get liveOffDuty =>
      'Off duty · outside work hours, location not shared';

  @override
  String get workHours => 'Work hours';

  @override
  String get workHoursHelp =>
      'Field staff locations are shared only on these days and hours (Saudi time). Outside them nothing is sent and people show as off duty.';

  @override
  String get workDays => 'Work days';

  @override
  String get startTime => 'Start';

  @override
  String get endTime => 'End';

  @override
  String get endAfterStart => 'End time must be after start time';

  @override
  String get transferClients => 'Transfer';

  @override
  String transferClientsTitle(int count) {
    return 'Transfer $count clients to';
  }

  @override
  String get transferClientTitle => 'Transfer client to';

  @override
  String get transferPlanNote =>
      'Open plan items for these clients from today on are removed from the current salesperson\'s plan. Past plans and visits are kept.';

  @override
  String transferSkipped(int count) {
    return '$count selected clients are not in your team and will be skipped.';
  }

  @override
  String get transferNoneAllowed =>
      'None of the selected clients belong to your team.';

  @override
  String get noTransferTargets => 'No sales executives to transfer to';

  @override
  String clientsTransferredCount(int count, String name) {
    return '$count clients moved to $name';
  }

  @override
  String get transferHistory => 'Transfer history';

  @override
  String transferBy(String name, String when) {
    return 'by $name · $when';
  }

  @override
  String notifClientsTransferredIn(String name, int count) {
    return '$name moved $count clients to you';
  }

  @override
  String notifClientsTransferredOut(String name, int count, String other) {
    return '$name moved $count of your clients to $other';
  }

  @override
  String get teamPlans => 'Team plans';

  @override
  String get noTeamMembers => 'No team members yet';

  @override
  String get viewAll => 'View all';

  @override
  String notifGpsOff(String name) {
    return '$name turned off location (GPS)';
  }

  @override
  String notifLocationDenied(String name) {
    return '$name removed the app\'s location permission';
  }

  @override
  String notifLocationNotAlways(String name) {
    return '$name allowed location only while using the app – tracking stops in the background';
  }

  @override
  String get visitDetails => 'Visit details';

  @override
  String get otherPhoneTitle => 'Your location is shared from another phone';

  @override
  String get otherPhoneBody =>
      'Another phone signed in to your account shares your location, so this phone sends nothing. If this is the phone you work with, tap \"Use this phone\".';

  @override
  String get useThisPhone => 'Use this phone';

  @override
  String otherTrackIgnored(int count) {
    return '$count points from another phone ignored';
  }

  @override
  String reportNewClients(int count) {
    return 'New clients ($count)';
  }

  @override
  String get reportNoNewClients => 'No clients were added in this period.';

  @override
  String get reportAddedInApp => 'Added in the app';

  @override
  String get reportImported => 'Imported';

  @override
  String reportAddedBy(String name) {
    return 'added by $name';
  }

  @override
  String get reportRouting => 'Routing performance & efficiency';

  @override
  String get reportNoRoutingDays =>
      'No day with two or more visits in this period.';

  @override
  String get reportAvgEfficiency => 'Average efficiency';

  @override
  String get reportDaysCounted => 'Days';

  @override
  String get reportVisitsPerDay => 'Visits / day';

  @override
  String get reportShortestOrderDays => 'Shortest order';

  @override
  String get reportExtraDistance => 'Extra distance';

  @override
  String get reportNeededTook => 'Needed / took';

  @override
  String get reportLowestDays => 'Lowest days';

  @override
  String get reportRoutingHelp =>
      'Days with two or more visits. Each day\'s GPS is split into time at clients, driving, office, lunch (up to 60 min around midday), stopped elsewhere (15+ min) and no GPS data. The team benchmark is the median of the salespeople\'s own averages: time per visit, driving speed, and how much longer the roads are than a straight line. Efficiency = needed (visits × time per visit + shortest route at that speed) ÷ took (first client arrival to last client departure, without lunch and office), at most 100%. Days without GPS use the check-in times.';

  @override
  String get reportCatalogs => 'Catalog distribution';

  @override
  String get reportNoCatalogs =>
      'No catalogs or stands were handed over in this period.';

  @override
  String get reportTotal => 'Total';

  @override
  String get reportClientsReached => 'Clients';

  @override
  String get reportCatalogsDue => 'Clients due for a new one';

  @override
  String reportDueNever(String item, int due, int never) {
    return '$item: $due due · $never never given';
  }

  @override
  String get reportCatalogsHelp =>
      'From hand-overs at visits and recorded on client pages, counted for the person who gave them. Tap an item to see its due clients.';

  @override
  String get givenSwitchCatalog => 'Swatch catalog';

  @override
  String get givenBookletCatalog => 'Booklet catalog';

  @override
  String get givenDisplayStand => 'Display stand';

  @override
  String get givenA4Samples => 'A4 samples';

  @override
  String get itemsGiven => 'Catalogs & stands given';

  @override
  String get givenNever => 'Never given';

  @override
  String givenLast(int qty, String date) {
    return 'Last: $qty on $date';
  }

  @override
  String givenTotal(int count) {
    return '$count in all';
  }

  @override
  String givenDueOn(String date) {
    return 'new one due $date';
  }

  @override
  String get givenDue => 'Due';

  @override
  String get givenDueSoon => 'Due soon';

  @override
  String get givenItemsSettings => 'Catalogs & stands';

  @override
  String get givenItemsHelp =>
      'After how many days a client should get a new one. Clients past this show \"Due\" on their page, at check-in and in the filter.';

  @override
  String get givenEveryDaysSuffix => 'days';

  @override
  String get givenDueFilter => 'New catalog / stand due';

  @override
  String get givenHistory => 'History';

  @override
  String get givenRecord => 'Record catalog / stand given';

  @override
  String get givenRecordedByHand => 'recorded';

  @override
  String get givenAtVisit => 'at a visit';

  @override
  String get givenOn => 'Given on';

  @override
  String get quantity => 'Quantity';

  @override
  String get notAssignedTitle => 'Not assigned to a sales executive';

  @override
  String notAssignedBody(int count, String names) {
    return '$count of the selected clients have no sales executive, so they can\'t go on a plan: $names. Move them to someone first.';
  }

  @override
  String get moveThemFirst => 'Move them';

  @override
  String planTheOthers(int count) {
    return 'Plan the other $count';
  }

  @override
  String planNotAllowed(int count) {
    return '$count clients belong to people outside your team and are left out.';
  }

  @override
  String planSelectedTitle(int count) {
    return 'Add $count clients to plans';
  }

  @override
  String get planSelectedHint =>
      'Each client goes on the plan of the salesperson it belongs to, approved; they are notified.';

  @override
  String plannedFromSelection(int count, int plans) {
    return 'Added $count clients to $plans plans';
  }

  @override
  String alreadyOnPlanCount(int count) {
    return '$count already on the plan';
  }

  @override
  String get dupSameCompanyId => 'Same CR number';

  @override
  String get duplicatesFoundBody =>
      'These clients look like the one you are adding:';

  @override
  String get duplicateOverrideHint =>
      'If you checked and it is a different client, you can add it.';

  @override
  String get duplicateAskManager =>
      'If it is a different client, ask a sales manager to add it.';

  @override
  String get notDuplicateAdd => 'Not a duplicate – add';

  @override
  String get useThisClient => 'Use this client';

  @override
  String addNewClientNamed(String name) {
    return 'Add \"$name\" as a new client';
  }

  @override
  String get selectClientsToMove => 'Select clients to plan or move';

  @override
  String get tapPinsToSelect => 'Tap pins to select clients';

  @override
  String get selectSeveralToMove => 'Select several clients to plan or move';

  @override
  String get showRouteMap => 'Show on route map';

  @override
  String get shortestOrderHint => 'Numbers follow the shortest route';

  @override
  String get efficiency => 'Efficiency';

  @override
  String efficiencyDetail(String needed, String took) {
    return 'Needed about $needed at the team\'s pace (median visit length + shortest route at the median driving speed), took $took from arriving at the first client to leaving the last, without lunch and office time';
  }

  @override
  String get efficiencyBestOrder => 'Visits made in the shortest order';

  @override
  String efficiencyOtherOrder(String shortest, String taken) {
    return 'Shortest order: $shortest between visits instead of $taken';
  }

  @override
  String notifNotificationsOff(String name) {
    return '$name turned off notifications for WPC CRM';
  }

  @override
  String get logNotificationsOff => 'Notifications turned off';

  @override
  String get logNotificationsOn => 'Notifications turned on';

  @override
  String notifBatteryOptimized(String name) {
    return '$name turned on battery optimization for WPC CRM – tracking may stop';
  }

  @override
  String get close => 'Close';

  @override
  String get showLocation => 'Show location';

  @override
  String get deleteVisitTitle => 'Delete visit';

  @override
  String get deleteVisitBody =>
      'The visit, its comments, photos and files are deleted for everyone. Plan items it completed become open again. This can\'t be undone.';

  @override
  String get visitDeleted => 'Visit deleted';

  @override
  String get colourBy => 'Colour by';

  @override
  String get salesperson => 'Salesperson';

  @override
  String notifPlanItemsAdded(String name, int count, String day) {
    return '$name added $count item(s) to your plan for $day';
  }

  @override
  String notifTrackingOffline(String name) {
    return '$name has been offline for over 30 minutes during work hours';
  }

  @override
  String get trackingLog => 'Tracking log';

  @override
  String get trackingLogEmpty => 'No changes recorded for this day';

  @override
  String get logOffline => 'Lost connection';

  @override
  String get logQuiet => 'Phone stopped sending';

  @override
  String get logWoken => 'Woken by the wake-up check – sending again';

  @override
  String get logResumed => 'Sending again';

  @override
  String get logRestarted =>
      'The phone closed the app – started again automatically';

  @override
  String get logRestartedIos =>
      'App was closed – iPhone started it again after the phone moved';

  @override
  String get logNoAnswer => 'No answer to the wake-up check – managers told';

  @override
  String notifPhoneNoAnswer(String name, String time, int minutes) {
    return '$name\'s phone has sent nothing since $time ($minutes min) and didn\'t answer a wake-up check – the app may be closed, or the phone off or without signal';
  }

  @override
  String get logOnline => 'Back online';

  @override
  String get logGpsOff => 'GPS turned off';

  @override
  String get logGpsOn => 'GPS turned on';

  @override
  String get logOnDuty => 'Work hours started';

  @override
  String get logOffDuty => 'Work hours ended';

  @override
  String get logBatteryOn => 'Battery optimization turned on';

  @override
  String get logBatteryOff => 'Battery optimization turned off';

  @override
  String logPermission(String value) {
    return 'Location permission: $value';
  }

  @override
  String get permissionAlways => 'Allow all the time';

  @override
  String get permissionWhileInUse => 'Only while using the app';

  @override
  String get permissionDenied => 'Denied';

  @override
  String logLasted(String duration) {
    return 'for $duration';
  }

  @override
  String durationMinutes(int m) {
    return '$m min';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get addTask => 'Add task';

  @override
  String get commentOptional => 'Comment (optional)';

  @override
  String get markDone => 'Mark done';

  @override
  String get markNotDone => 'Not done';

  @override
  String get visitTasksLabel => 'Tasks at the client';

  @override
  String checklistProgress(int done, int total) {
    return '$done/$total tasks';
  }

  @override
  String get possibleDuplicates => 'Possible duplicates';

  @override
  String get dupSameVat => 'Same Tax ID';

  @override
  String get dupSameName => 'Same name';

  @override
  String get dupSamePhone => 'Same phone';

  @override
  String get dupSimilarName => 'Similar name';

  @override
  String get dupNearby => 'Same place';

  @override
  String get noDuplicates => 'No possible duplicates';

  @override
  String get notDuplicates => 'Not duplicates';

  @override
  String get markedNotDuplicates => 'Marked as different clients';

  @override
  String get mergeClients => 'Merge';

  @override
  String get mergeClientsTitle => 'Merge clients';

  @override
  String get mergeHint =>
      'Choose the client to keep. The others are deleted: their visits, plan items, files, contacts and names move to the kept client, and its empty details are filled from them. The kept client\'s name, category and salesperson stay. This can\'t be undone.';

  @override
  String get mergeKeep => 'Keep this client';

  @override
  String mergeCount(int count) {
    return 'Merge $count';
  }

  @override
  String clientsMerged(int count) {
    return '$count clients merged into one';
  }

  @override
  String get profile => 'Profile';

  @override
  String get personalInfo => 'Personal info';

  @override
  String get emailChangeByAdmin =>
      'To change your email or role, ask a sales manager.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get passwordsDontMatch => 'Passwords don\'t match';

  @override
  String get wrongCurrentPassword => 'Current password is wrong';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get resetPasswordByEmail => 'Reset password by email';

  @override
  String get resetPasswordInfo =>
      'Forgot your current password? We\'ll email you a link to set a new one.';

  @override
  String get sendResetLink => 'Send link';

  @override
  String resetEmailSent(String email) {
    return 'Reset link sent to $email';
  }

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetEmailSentIfExists =>
      'If this email has an account, a reset link was sent to it.';

  @override
  String get tooManyAttempts => 'Too many attempts. Try again later.';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredBody =>
      'A new version of WPC CRM is available. Please update the app to continue.';

  @override
  String get updateNow => 'Update now';

  @override
  String get exportClients => 'Export to Excel';

  @override
  String get exportClientsTitle => 'Export clients to Excel';

  @override
  String exportClientsBody(int count) {
    return '$count clients (the current list with its search and filters). Choose the columns:';
  }

  @override
  String exportColumnsCount(int selected, int total) {
    return '$selected of $total columns';
  }

  @override
  String get exportSelectNone => 'Clear';

  @override
  String get exportButton => 'Export';

  @override
  String get exportLegalName => 'Legal name';

  @override
  String get exportVisitStatus => 'Visit status';

  @override
  String get exportDaysSinceVisit => 'Days since last visit';

  @override
  String get exportOtherContacts => 'Other contacts';

  @override
  String get exportMapsLink => 'Google Maps link';

  @override
  String get exportGooglePin => 'Odoo Google Pin';

  @override
  String get exportOdooTags => 'Odoo tags';

  @override
  String get exportCurrency => 'Currency';

  @override
  String get exportSource => 'Source';

  @override
  String get exportSourceImport => 'Odoo import';

  @override
  String get exportHidden => 'Hidden';

  @override
  String get exportAddedOn => 'Added on';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get call => 'Call';

  @override
  String get calls => 'Calls';

  @override
  String get logCall => 'Log call';

  @override
  String get saveCall => 'Save call';

  @override
  String get callSaved => 'Call saved';

  @override
  String get callNotes => 'What was discussed on the call';

  @override
  String get callNotesHint => 'Orders, follow-ups, next visit…';

  @override
  String get callNotesRequired => 'Write what was discussed on the call';

  @override
  String get callFromApp => 'Called from the app';

  @override
  String get callLoggedByHand => 'Logged by hand';

  @override
  String callDuration(String duration) {
    return 'About $duration away from the app';
  }

  @override
  String get notThisCall => 'Not this call';

  @override
  String logThisCall(String duration) {
    return 'Back from a call ($duration). Log it?';
  }

  @override
  String calledBy(String name) {
    return 'Call by $name';
  }

  @override
  String get visitsAndCalls => 'Visits and calls';

  @override
  String get visitsPlusCalls => 'Visits + calls';

  @override
  String visitsAndCallsDetail(int visits, int calls) {
    return '$visits visits + $calls calls';
  }

  @override
  String barTooltipCalls(
    String name,
    int done,
    int calls,
    int target,
    int expected,
  ) {
    return '$name: $done visits + $calls calls · target $target · expected by today $expected';
  }

  @override
  String get roleHr => 'HR';

  @override
  String get roleAccounting => 'Accounting';

  @override
  String get roleProcurement => 'Procurement';

  @override
  String get roleUnknown => 'Unknown role';

  @override
  String get updateAppForRole =>
      'Your account uses a role this version of the app doesn\'t know yet. Please update the app (Google Play / TestFlight) or reload the web page.';

  @override
  String get backOfficeHomeBody =>
      'Your attendance and leave requests will appear here.';

  @override
  String get hrArea => 'HR';

  @override
  String get myLeave => 'My leave';

  @override
  String get myLeaveHint => 'Balances and requests';

  @override
  String get myRequests => 'My requests';

  @override
  String get myReportedAbsences => 'Reported absences';

  @override
  String get openAbsence => 'Open absence';

  @override
  String get newLeaveRequest => 'New request';

  @override
  String get noLeaveRequests => 'No requests';

  @override
  String get leaveRequests => 'Requests';

  @override
  String get leaveBalances => 'Balances';

  @override
  String get leaveTypesAndHolidays => 'Leave types & holidays';

  @override
  String leaveBalanceYear(int year) {
    return 'Leave balance $year';
  }

  @override
  String leavePendingDays(String days) {
    return '$days days waiting for approval';
  }

  @override
  String leaveRemainingOf(String left, String total) {
    return '$left of $total left';
  }

  @override
  String leaveDaysCount(String days) {
    return '$days days';
  }

  @override
  String leaveLeftAfter(String days) {
    return '$days left after this';
  }

  @override
  String get leaveOverBalance =>
      'This is more than the days left. HR decides whether it is allowed.';

  @override
  String waitingFor(String who) {
    return 'Waiting for $who';
  }

  @override
  String get waitingForMe => 'Waiting for me';

  @override
  String get pendingStatus => 'Pending';

  @override
  String get leaveApprovedStatus => 'Approved';

  @override
  String get leaveCancelledStatus => 'Cancelled';

  @override
  String leaveWaitingForYou(int count) {
    return 'Requests waiting for your approval ($count)';
  }

  @override
  String get requestType => 'Type';

  @override
  String get pickLeaveDates => 'Choose the dates';

  @override
  String get halfDay => 'Half day';

  @override
  String get countsCalendarDays => 'Counts every calendar day';

  @override
  String get countsWorkDays => 'Counts work days only';

  @override
  String get leaveReasonOptional => 'Reason (optional)';

  @override
  String get leaveRequestDetails => 'What do you need?';

  @override
  String get leaveReasonRequired => 'Write what you need';

  @override
  String leaveDocumentRequired(String document) {
    return 'Required: $document';
  }

  @override
  String get approvalOrder => 'Approval order';

  @override
  String get noApproverYet =>
      'Nobody can approve this request yet. Ask the GM to add an HR user.';

  @override
  String get leaveAcrossYears =>
      'A request can\'t cross the new year. Send one request per year.';

  @override
  String get leaveNoWorkDays => 'These dates have no work days.';

  @override
  String get sendRequest => 'Send request';

  @override
  String get leaveRequestSent => 'Request sent';

  @override
  String get approveRequest => 'Approve request';

  @override
  String get rejectRequest => 'Reject request';

  @override
  String get rejectReason => 'Reason';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get leaveAlreadyDecided => 'Someone already decided this step.';

  @override
  String get leaveTypesHint =>
      'Starting values follow Saudi labour law – HR should check them. Tap a type to edit it.';

  @override
  String get noYearlyLimit => 'No yearly limit';

  @override
  String daysPerYear(int days) {
    return '$days days a year';
  }

  @override
  String get unpaid => 'Unpaid';

  @override
  String get otherRequest => 'Request (no days)';

  @override
  String needsDocumentNamed(String document) {
    return 'Needs: $document';
  }

  @override
  String get addLeaveType => 'Add type';

  @override
  String get editLeaveType => 'Edit type';

  @override
  String get nameEnglish => 'Name (English)';

  @override
  String get nameArabic => 'Name (Arabic)';

  @override
  String get isLeaveType => 'Leave (has dates)';

  @override
  String get isLeaveTypeHint => 'Off for requests like a salary certificate';

  @override
  String get daysPerYearLabel => 'Days per year';

  @override
  String get daysPerYearHelper => 'Empty = no limit';

  @override
  String get paidLeave => 'Paid';

  @override
  String get needsDocument => 'Needs a document';

  @override
  String get documentNameEnglish => 'Document (English)';

  @override
  String get documentNameArabic => 'Document (Arabic)';

  @override
  String get publicHolidays => 'Public holidays';

  @override
  String get publicHolidaysHint => 'These days don\'t count as leave days.';

  @override
  String get addHoliday => 'Add holiday';

  @override
  String get tapTypeToEdit =>
      'Tap a type to set this person\'s days or add an adjustment.';

  @override
  String get daysThisYear => 'Days this year for this person';

  @override
  String daysThisYearHelper(int days) {
    return 'Empty = the type\'s $days days';
  }

  @override
  String get adjustDays => 'Add or remove days';

  @override
  String get adjustDaysHelper => 'e.g. 5 carried over, or -2';

  @override
  String get adjustNote => 'Note';

  @override
  String get adjustments => 'Adjustments';

  @override
  String notifLeaveRequested(String owner) {
    return 'Request from $owner – waiting for your approval';
  }

  @override
  String notifLeaveApproved(String name) {
    return '$name approved your request';
  }

  @override
  String notifLeaveStepApproved(String name) {
    return '$name approved your request – now waiting for the final approval';
  }

  @override
  String notifLeaveReminder(String owner, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Reminder: $owner\'s request has been waiting $_temp0 for your approval';
  }

  @override
  String notifLeaveUpdateSent(String owner) {
    return '$owner sent a leave request – for your information';
  }

  @override
  String notifLeaveUpdateStepApproved(String name, String owner) {
    return '$name approved $owner\'s request – now waiting for the final approval';
  }

  @override
  String notifLeaveUpdateApproved(String name, String owner) {
    return '$name gave the final approval to $owner\'s request';
  }

  @override
  String notifLeaveUpdateRejected(String name, String owner) {
    return '$name rejected $owner\'s request';
  }

  @override
  String notifLeaveUpdateCancelled(String owner) {
    return '$owner cancelled their request';
  }

  @override
  String notifLeaveRejected(String name) {
    return '$name rejected your request';
  }

  @override
  String get addLocation => 'Add location';

  @override
  String get editLocation => 'Edit location';

  @override
  String get locationType => 'Label';

  @override
  String get noLocationType => 'No label';

  @override
  String get mainLocationType => 'Main location label';

  @override
  String get moreLocationsOnClientPage =>
      'Add more locations (factory, showroom, …) on the client page';

  @override
  String get mainLocation => 'Main';

  @override
  String get makeMainLocation => 'Make main location';

  @override
  String locationNumber(int n) {
    return 'Location $n';
  }

  @override
  String deleteLocationTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get visitLocation => 'Visit location';

  @override
  String get nearestLocation => 'nearest';

  @override
  String get locationTypes => 'Location types';

  @override
  String get locationTypesHelp =>
      'Labels for a client\'s locations, e.g. Office, Factory, Showroom. Deleting one leaves those locations unlabelled.';

  @override
  String get otherLocations => 'Other locations';

  @override
  String get saveClientFirstForLocations =>
      'Save the client first, then add more locations here.';

  @override
  String get setMainLocationFirst =>
      'Set and save the main location first, then add more locations.';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '1 visit',
    );
    return '$_temp0';
  }

  @override
  String callsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calls',
      one: '1 call',
    );
    return '$_temp0';
  }

  @override
  String get deleteClient => 'Delete client';

  @override
  String deleteClientTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteClientBody =>
      'The client, its plan items and its photos / files will be deleted. This can\'t be undone.';

  @override
  String deleteClientWithVisits(int count) {
    return 'This client has $count visits. The visits stay in the visits list and reports; the client, its plan items and its photos / files are deleted. This can\'t be undone.\n\nEnter your password to confirm.';
  }

  @override
  String get yourPassword => 'Your password';

  @override
  String get wrongPassword => 'Wrong password';

  @override
  String clientDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get documents => 'Documents';

  @override
  String get docCr => 'Commercial Registration (CR)';

  @override
  String get docVat => 'VAT certificate';

  @override
  String get docNationalAddress => 'National Address';

  @override
  String get docsHelp =>
      'Upload the PDF from the portal (best) or a clear photo. The app reads the numbers and the address and offers to fill the fields.';

  @override
  String get docNotAdded => 'Not added';

  @override
  String docWillUpload(String name) {
    return '$name – uploaded when you save';
  }

  @override
  String get upload => 'Upload';

  @override
  String get replace => 'Replace';

  @override
  String get docUnreadable =>
      'The document was attached, but no text could be read from it. Fill the fields by hand.';

  @override
  String get docPhotoOnWeb =>
      'The document was attached. Photos are read only in the phone app; on the web upload the PDF to fill the fields.';

  @override
  String get docNothingFound =>
      'The document was attached, but no CR / VAT number or address was found in it.';

  @override
  String docFoundTitle(String document) {
    return 'Found in the $document';
  }

  @override
  String get docFoundHelp =>
      'Check the values before filling them in. Ticked fields replace what is in the form.';

  @override
  String docCurrentValue(String value) {
    return 'Now: $value';
  }

  @override
  String get docFill => 'Fill in';

  @override
  String get clientStatus => 'Client status';

  @override
  String get clientStatusActive => 'Active';

  @override
  String get clientStatusClosed => 'Closed';

  @override
  String get clientStatusNotWorking => 'Not working';

  @override
  String get changeClientStatus => 'Change client status';

  @override
  String get clientStatusReason => 'Reason (optional)';

  @override
  String get clientStatusNeedsApproval =>
      'Your KAM, the sales manager or the GM will approve the change.';

  @override
  String get sendForApproval => 'Send for approval';

  @override
  String get clientStatusChanged => 'Client status changed';

  @override
  String get clientStatusRequestSent => 'Sent for approval';

  @override
  String get clientStatusRequestCancelled => 'Request cancelled';

  @override
  String get clientStatusApproved => 'Approved';

  @override
  String get clientStatusRejected => 'Rejected';

  @override
  String clientStatusSince(String status, String date) {
    return '$status since $date';
  }

  @override
  String clientStatusWaiting(String status) {
    return 'Waiting for approval: $status';
  }

  @override
  String clientStatusAsked(String name, String status) {
    return '$name asked to mark this client as $status';
  }

  @override
  String clientStatusRejectedEntry(String status) {
    return '$status – rejected';
  }

  @override
  String clientStatusRequestedBy(String name) {
    return 'asked by $name';
  }

  @override
  String clientStatusDecidedBy(String name) {
    return 'by $name';
  }

  @override
  String get clientStatusHistory => 'Status history';

  @override
  String get clientStatusRequests => 'Status requests';

  @override
  String get clientStatusFilterHelp =>
      'Closed and not working clients show only when ticked here.';

  @override
  String notifClientStatusRequested(String name, String client, String status) {
    return '$name asked to mark $client as $status – waiting for your approval';
  }

  @override
  String notifClientStatusApproved(String name, String client, String status) {
    return '$name approved: $client is now $status';
  }

  @override
  String notifClientStatusRejected(String name, String client, String status) {
    return '$name rejected marking $client as $status';
  }

  @override
  String get transferredClients => 'Transferred clients';

  @override
  String get transfersHelp =>
      'Clients moved from one salesperson to another, and whether the new salesperson has visited or called them since.';

  @override
  String lastNDays(int n) {
    return 'Last $n days';
  }

  @override
  String get transfersNotVisitedOnly => 'Not visited yet';

  @override
  String transfersSummary(int total, int visited, int waiting) {
    return '$total moved · $visited visited · $waiting not yet';
  }

  @override
  String get transfersNone => 'No clients were moved in this period.';

  @override
  String transferMovedBy(String name, String date) {
    return 'Moved by $name · $date';
  }

  @override
  String transferVisitedAfter(String date, int days) {
    return 'Visited $date · $days days after the move';
  }

  @override
  String transferCalledAfter(String date, int days) {
    return 'Called $date · $days days after the move';
  }

  @override
  String transferNotVisited(int days) {
    return 'Not visited · $days days since the move';
  }

  @override
  String get transferMovedAgain => 'Moved again later';

  @override
  String get newSalesperson => 'New salesperson';

  @override
  String get movedBy => 'Moved by';

  @override
  String movedByName(String name) {
    return 'Moved by: $name';
  }

  @override
  String get motionDriving => 'Driving';

  @override
  String get motionWalking => 'Walking';

  @override
  String get motionStopped => 'Stopped';

  @override
  String motionIdleFor(String time) {
    return 'Idle for $time';
  }

  @override
  String get appVersion => 'App version';

  @override
  String get newerVersionAvailable => 'A newer version is available';

  @override
  String get updateApp => 'Update';

  @override
  String latestAppVersion(String version) {
    return 'Latest version: $version';
  }

  @override
  String get everyoneUpToDate => 'Everyone\'s phone is on the latest version';

  @override
  String peopleOnOlderVersion(int n) {
    return '$n people on an older version';
  }

  @override
  String remindAll(int n) {
    return 'Remind ($n)';
  }

  @override
  String get remindToUpdate => 'Remind to update';

  @override
  String remindedWait(int seconds) {
    return 'Reminded – wait $seconds s';
  }

  @override
  String get noAppVersion => 'App version not reported yet';

  @override
  String updateRemindersSent(int n) {
    return 'Reminder sent to $n';
  }

  @override
  String notifUpdateReminder(String name) {
    return '$name asks you to update WPC CRM to the latest version – tap to update';
  }

  @override
  String get linkedClients => 'Linked clients';

  @override
  String get mainCompany => 'Main company';

  @override
  String get branch => 'Branch';

  @override
  String get linkToMainCompany => 'Link to a main company';

  @override
  String get addBranch => 'Add branch';

  @override
  String get unlinkClient => 'Unlink';

  @override
  String moveBranchConfirm(String branch, String from, String to) {
    return '$branch is a branch of $from. Move it under $to?';
  }

  @override
  String get noLinkedClients =>
      'No linked clients. Link a branch from the client page.';

  @override
  String branchCount(int n) {
    return '$n branches';
  }

  @override
  String get addCompany => 'Add company';

  @override
  String get addWorkSite => 'Add work site';

  @override
  String get allow => 'Allow';

  @override
  String get allowAlwaysForAttendance =>
      'Allow location \"Always\" so you\'re checked in automatically when you arrive';

  @override
  String get atTheSite => 'At the work site';

  @override
  String get attendance => 'Attendance';

  @override
  String get autoCheckInHelp =>
      'You\'re checked in automatically when you arrive at your work site.';

  @override
  String get checkIn => 'Check in';

  @override
  String get checkInAgain => 'Check in again';

  @override
  String get checkOut => 'Check out';

  @override
  String get checkOutAuto => 'closed automatically (no exit seen)';

  @override
  String get checkOutConfirm => 'Check out now? Your day ends at this time.';

  @override
  String get checkOutEndOfDay => 'end of the work day';

  @override
  String get checkOutLeft => 'left the site';

  @override
  String get checkOutLeftEarly => 'left early';

  @override
  String get checkOutManual => 'checked out by hand';

  @override
  String get companies => 'Companies';

  @override
  String get company => 'Company';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get createAccount => 'Create account';

  @override
  String get editWorkSite => 'Edit work site';

  @override
  String get noCompanies =>
      'No companies yet. Add the companies people can choose when they register.';

  @override
  String get noOneAssignedToSites =>
      'Nobody is assigned to a work site yet. Assign people at More → Work sites or on their user page.';

  @override
  String get noWorkSiteAssigned => 'You\'re not assigned to a work site.';

  @override
  String get noWorkSites => 'No work sites yet.';

  @override
  String get notCheckedIn => 'Not checked in';

  @override
  String get overtimeAllowed => 'Overtime allowed';

  @override
  String get overtimeMax => 'Most overtime a day';

  @override
  String get overtimeMaxHelp =>
      'Overtime beyond this isn\'t counted (recorded as time stayed after hours). Standard: 3 hours.';

  @override
  String hoursCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String notifOvertimeStarted(String name, String site, String time) {
    return '$name is still at $site after the end of the shift ($time) – overtime is counting';
  }

  @override
  String notifOvertimeStartedSelf(String site, String time) {
    return 'Your shift ended at $time and you\'re still at $site – overtime is counting. Press Check out when you leave.';
  }

  @override
  String get overtimeAllowedHelp =>
      'Overtime counts once it\'s started: site staff are asked 10 min after the end of their work day; drivers still on the road then start it automatically. A manager approves it later.';

  @override
  String get attendanceRequired => 'Attendance required';

  @override
  String get attendanceRequiredHelp =>
      'Checks in and out at their work sites. Off: no attendance (usually the sales team).';

  @override
  String get position => 'Position';

  @override
  String get positionHint => 'e.g. Accountant, Driver, Site engineer';

  @override
  String get radiusHelp =>
      'How close counts as \"at the site\". Phones need at least 100 m to notice arriving and leaving reliably.';

  @override
  String get registerEmailInUse =>
      'This email already has an account. Sign in, or use \"Forgot password?\".';

  @override
  String get registerHelp =>
      'For people without a company account. After you register, the sales manager or GM approves your account.';

  @override
  String get registrationPendingBanner =>
      'Registered account – waiting for approval';

  @override
  String get registrationPendingHelp =>
      'Check the details, choose the role, company and work sites, then approve.';

  @override
  String get registrationRejected => 'Registration turned down';

  @override
  String get registrationRejectedBody =>
      'Your registration was not approved. Contact your manager if this is a mistake.';

  @override
  String get registrationRejectedShort => 'Not approved';

  @override
  String get registrationRejectedTitle => 'Registration not approved';

  @override
  String get renameCompany => 'Rename company';

  @override
  String get roleDriver => 'Driver';

  @override
  String get roleEngineer => 'Engineer';

  @override
  String get roleWorker => 'Worker';

  @override
  String get waitingForApprovalTitle => 'Waiting for approval';

  @override
  String get workSiteNameHint => 'e.g. Head office, Warehouse';

  @override
  String get workSiteNeedsNameAndPlace =>
      'Give the work site a name and pick its place on the map.';

  @override
  String get workSiteNoPlace => 'No place picked yet';

  @override
  String get workSites => 'Work sites';

  @override
  String attendanceAbsent(int n) {
    return 'Not in: $n';
  }

  @override
  String attendanceIn(int n) {
    return 'In: $n';
  }

  @override
  String attendanceOut(int n) {
    return 'Checked out: $n';
  }

  @override
  String checkedInAt(String site) {
    return 'Checked in at $site';
  }

  @override
  String checkedInSince(String time, String site) {
    return 'Checked in at $time · $site';
  }

  @override
  String checkedOutAt(String time) {
    return 'Checked out at $time';
  }

  @override
  String deleteWorkSiteConfirm(String name) {
    return 'Delete $name? People assigned to it are unassigned.';
  }

  @override
  String inSince(String time) {
    return 'In since $time';
  }

  @override
  String leftSiteAt(String time) {
    return 'Left the site at $time';
  }

  @override
  String notAtWorkSite(String distance) {
    return 'You\'re not at your work site ($distance away).';
  }

  @override
  String notifRegistrationRequested(String name) {
    return '$name registered an account – waiting for your approval';
  }

  @override
  String overtimeTime(String time) {
    return 'overtime $time';
  }

  @override
  String peopleAtSite(int n) {
    return 'People working here ($n)';
  }

  @override
  String peopleCount(int n) {
    return '$n people';
  }

  @override
  String radiusMeters(int m) {
    return 'Radius $m m';
  }

  @override
  String rejectRegistrationConfirm(String name) {
    return 'Turn down $name\'s registration? They can\'t use the app.';
  }

  @override
  String waitingForApprovalBody(String name) {
    return 'Thanks $name. Your account was created; the sales manager or GM will approve it. You\'ll be able to use the app then.';
  }

  @override
  String workedTime(String time) {
    return 'worked $time';
  }

  @override
  String get positions => 'Positions';

  @override
  String get positionsHelp =>
      'Job positions people choose when they register or that you set on their user page.';

  @override
  String get addPosition => 'Add position';

  @override
  String deletePositionBody(int count) {
    return '$count people have this position; it will show as removed. This cannot be undone.';
  }

  @override
  String get moreSectionSales => 'Field sales';

  @override
  String get moreSectionPeople => 'People & attendance';

  @override
  String get moreSectionSettings => 'Settings';

  @override
  String get searchUsers => 'Search name, email, phone, position';

  @override
  String get olderAppVersion => 'Older app';

  @override
  String usersShown(int shown, int total) {
    return '$shown of $total users';
  }

  @override
  String get noUsersMatch => 'No users match the search or filters.';

  @override
  String get dayMissed => 'Missed – no check-in';

  @override
  String get dayOnLeave => 'On leave';

  @override
  String get dayOff => 'Day off or holiday';

  @override
  String daysAttended(int n) {
    return 'Attended $n';
  }

  @override
  String daysMissed(int n) {
    return 'Missed $n';
  }

  @override
  String get leaveLegend => 'Leave';

  @override
  String monthHours(String time) {
    return '$time this month';
  }

  @override
  String checkedInFor(String time) {
    return '$time so far';
  }

  @override
  String get noWorkSiteYet =>
      'You\'re not assigned to a work site yet. Ask your manager to add you to one.';

  @override
  String sendGap(String from, String to) {
    return 'Your location wasn\'t sent from $from to $to today – your phone paused the app. Check the settings below.';
  }

  @override
  String get issueBackgroundRestricted =>
      'Battery use for WPC CRM is set to “Restricted”: set it to “Unrestricted”';

  @override
  String get issueAppSleeping =>
      'Android has put WPC CRM to sleep – allow it to run in the background';

  @override
  String get phoneSetupTitle => 'One more setting on this phone';

  @override
  String get phoneSetupXiaomi =>
      'Xiaomi / Redmi / POCO pause apps on their own. Turn on Autostart for WPC CRM, and set Battery saver to “No restrictions”.';

  @override
  String get phoneSetupSamsung =>
      'Samsung puts unused apps to sleep. In Settings → Battery → Background usage limits, remove WPC CRM from “Sleeping apps” and “Deep sleeping apps”, and add it to “Never sleeping apps”.';

  @override
  String get phoneSetupHuawei =>
      'Huawei / Honor stop apps in the background. In Settings → Battery → App launch, set WPC CRM to manage manually and turn on Auto-launch, Secondary launch and Run in background.';

  @override
  String get phoneSetupOppo =>
      'Oppo / Realme stop apps in the background. Allow Auto launch for WPC CRM, and in its Battery settings allow background activity.';

  @override
  String get phoneSetupVivo =>
      'Vivo stops apps in the background. Allow Auto start and “High background power consumption” for WPC CRM.';

  @override
  String get phoneSetupOneplus =>
      'OnePlus stops apps in the background. Set Battery optimization for WPC CRM to “Don\'t optimize” and allow Auto-launch.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get phoneSetupDone => 'I\'ve done this';

  @override
  String get pickWorkDays => 'Pick at least one work day';

  @override
  String get ownWorkSchedule => 'Own work schedule';

  @override
  String get ownWorkScheduleHelp =>
      'Attendance, lateness and the end of their day use these days and hours.';

  @override
  String companyWorkHoursNote(String hours) {
    return 'Off: company work hours ($hours)';
  }

  @override
  String stayedAfterTime(String time) {
    return 'stayed after hours $time (not counted)';
  }

  @override
  String lateBy(String time) {
    return 'late $time';
  }

  @override
  String lateDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n late days',
      one: '1 late day',
    );
    return '$_temp0';
  }

  @override
  String notifCheckedIn(String name, String time) {
    return '$name checked in at $time';
  }

  @override
  String notifCheckedInSelf(String time) {
    return 'You\'re checked in at $time';
  }

  @override
  String notifMinutesLate(int n) {
    return '$n min late';
  }

  @override
  String notifAttendanceLate(String time) {
    return 'You haven\'t checked in yet – your work day started at $time. Please be at work soon.';
  }

  @override
  String get attendanceReport => 'Monthly report';

  @override
  String get attendanceReportEmpty =>
      'No one needs attendance yet. Turn on \"Attendance required\" and pick a work site on the user form.';

  @override
  String get reportEmployee => 'Employee';

  @override
  String get reportSchedule => 'Schedule';

  @override
  String get reportWorkDays => 'Work days';

  @override
  String get reportMissed => 'Missed';

  @override
  String get reportLateDays => 'Late days';

  @override
  String get reportLateHours => 'Late (hours)';

  @override
  String get reportLateMinutes => 'Late (minutes)';

  @override
  String get reportWorkedHours => 'Hours worked';

  @override
  String get reportOvertimeApprovedHours => 'Overtime approved (hours)';

  @override
  String get reportOvertimeHours => 'Overtime (hours)';

  @override
  String get reportStayedAfterHours =>
      'Stayed after hours, no overtime (hours)';

  @override
  String get reportDate => 'Date';

  @override
  String get reportStatus => 'Status';

  @override
  String get reportSite => 'Work site';

  @override
  String get reportCheckOutType => 'How the day ended';

  @override
  String get dayAttended => 'Attended';

  @override
  String reportSummaryLine(int attended, int workDays, int missed, int leave) {
    return 'Attended $attended of $workDays · missed $missed · leave $leave';
  }

  @override
  String reportLateLine(int days, String time) {
    return 'late $days× ($time)';
  }

  @override
  String reportStayedLine(String time) {
    return 'stayed after $time';
  }

  @override
  String get noClientsFound => 'No clients found';

  @override
  String get searchContact => 'Contact';

  @override
  String get searchOtherName => 'Other name';

  @override
  String get salesTeam => 'Sales team';

  @override
  String get drivers => 'Drivers';

  @override
  String salesTeamCount(int n) {
    return 'Sales team ($n)';
  }

  @override
  String driversCount(int n) {
    return 'Drivers ($n)';
  }

  @override
  String get searchClientsHint =>
      'Search name, contact, phone, VAT, CR, salesperson';

  @override
  String searchResultsOnMap(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n clients',
      one: '1 client',
    );
    return '$_temp0';
  }

  @override
  String get noDriversYet =>
      'No drivers yet. Give a user the Driver role on the Users page; they appear here once their phone has the latest app.';

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String kmPerHour(int n) {
    return '$n km/h';
  }

  @override
  String get reportBenchmarkDefault =>
      'Team benchmark (fixed guesses until there are enough GPS days)';

  @override
  String reportBenchmarkTitle(int n) {
    return 'Team benchmark · median of $n salespeople';
  }

  @override
  String get reportBenchVisit => 'Time per visit';

  @override
  String get reportBenchSpeed => 'Driving speed';

  @override
  String get reportBenchRoad => 'Roads vs straight line';

  @override
  String reportBenchExample(String time) {
    return '10 visits with 30 km (straight line) between them ≈ $time';
  }

  @override
  String get reportBenchPartly =>
      'Some values are still the fixed guesses (30 min a visit, 40 km/h, roads 1.4×) until at least two salespeople have two GPS days each.';

  @override
  String get reportTimeSplit => 'Where the work day went';

  @override
  String get deliveries => 'Deliveries';

  @override
  String get deliveryStopsNote =>
      'Stops of 5 min or more within 200 m of a client\'s location. Times are from the driver\'s GPS: arrival to departure.';

  @override
  String deliveryFromPin(int meters) {
    return '$meters m from the pin';
  }

  @override
  String get noDeliveriesFound =>
      'No stops at a client\'s location found for this day.';

  @override
  String get deliveryLocationOther => 'other location';

  @override
  String get timeAtClients => 'At clients';

  @override
  String get timeDriving => 'Driving';

  @override
  String get timeOffice => 'Office';

  @override
  String get timeLunch => 'Lunch';

  @override
  String get timeStopped => 'Stopped elsewhere';

  @override
  String get timeNoData => 'No GPS data';

  @override
  String get reportNoGpsDay => 'no GPS – from check-in times';

  @override
  String efficiencyDetailNoGps(String needed, String took) {
    return 'Needed about $needed at the team\'s pace, took $took (no GPS timeline: first to last check-in plus one visit)';
  }

  @override
  String get roleLogisticsManager => 'Logistics manager';

  @override
  String get roleWarehouseSupervisor => 'Warehouse supervisor';

  @override
  String get roleFactoryManager => 'Factory manager';

  @override
  String get roleOperator => 'Operator';

  @override
  String get driversPage => 'Drivers';

  @override
  String get routeHistoryToday => 'Route history';

  @override
  String get checkInNeedsLocation => 'To check in, turn on:';

  @override
  String get checkInGpsOff => 'Location (GPS) on the phone';

  @override
  String get checkInNoPermission => 'Location permission for the app';

  @override
  String get checkInNotAlways =>
      'Location access set to \"Allow all the time\"';

  @override
  String get mapView => 'Map view';

  @override
  String get mapViewMap => 'Map';

  @override
  String get mapViewSatellite => 'Satellite';

  @override
  String get mapViewHybrid => 'Hybrid (satellite + labels)';

  @override
  String get settingsSectionTracking => 'Tracking & work hours';

  @override
  String get settingsSectionClients => 'Clients & visits';

  @override
  String get settingsSectionPeople => 'People & attendance';

  @override
  String get trackingSchedules => 'Tracking schedules';

  @override
  String trackingSchedulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people have their own schedule',
      one: '1 person has their own schedule',
      zero: 'Everyone follows the company work hours',
    );
    return '$_temp0';
  }

  @override
  String trackingSchedulesHelp(String hours) {
    return 'Whose location is shared live and when. By default the sales team follows the company work hours ($hours), drivers are tracked all day and other staff aren\'t tracked live. Tap a person to turn tracking on or off for them, or give them their own days and hours.';
  }

  @override
  String get noTrackedPeople => 'Nobody is tracked yet.';

  @override
  String get trackingAllDay => 'All day, every day';

  @override
  String get trackingAllDayDriver => 'All day (driver)';

  @override
  String get trackingCompanyHours => 'Company work hours';

  @override
  String trackingScheduleOf(String name) {
    return 'Tracking hours · $name';
  }

  @override
  String get trackingModeStandard => 'Default';

  @override
  String get trackingModeOwn => 'Own hours';

  @override
  String get trackingModeAllDay => 'All day';

  @override
  String get trackingStandardDriverHelp =>
      'Drivers keep the company car, so their location is shared all day.';

  @override
  String trackingStandardHelp(String hours) {
    return 'Location shared during the company work hours: $hours.';
  }

  @override
  String get trackingAllDayHelp =>
      'Location shared at all times, also on days off. Tracking alerts are still sent only during the company work hours.';

  @override
  String get trackingOwnHelp =>
      'Location shared only on these days and hours. Tracking and offline alerts follow them too.';

  @override
  String get trackingHours => 'Tracking hours';

  @override
  String get settingTrackingInterval => 'Location sending interval';

  @override
  String get settingTrackingIntervalHelp =>
      'How often a tracked phone sends its position. Shorter = more detailed routes, more battery use.';

  @override
  String get settingOfflineAlert => 'Offline alert after';

  @override
  String get settingOfflineAlertHelp =>
      'A tracked phone offline this long during work time is reported to the KAM or managers.';

  @override
  String get settingVisitRadius => 'Check-in distance limit';

  @override
  String get settingVisitRadiusHelp =>
      'Visits checked in farther than this from the client are flagged as far.';

  @override
  String get settingLateGrace => 'Late check-in grace';

  @override
  String get settingLateGraceHelp =>
      'Attendance check-ins up to this long after the start of the day count as on time.';

  @override
  String get settingGivenDueSoon => 'Catalog \"due soon\" warning';

  @override
  String get settingGivenDueSoonHelp =>
      'Catalogs and stands show \"due soon\" this many days before a new one is due.';

  @override
  String valueSeconds(int count) {
    return '$count s';
  }

  @override
  String valueMinutes(int count) {
    return '$count min';
  }

  @override
  String valueMeters(int count) {
    return '$count m';
  }

  @override
  String valueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String settingRange(String min, String max) {
    return 'Enter a value from $min to $max';
  }

  @override
  String settingDefault(String value) {
    return 'Default: $value';
  }

  @override
  String get resetToDefault => 'Reset to default';

  @override
  String get deleteUser => 'Delete user';

  @override
  String get checkInBatteryOptimized =>
      'Let WPC CRM run in the background (battery optimization off)';

  @override
  String get checkInAutostartOff => 'Autostart is off for WPC CRM';

  @override
  String get allowBackgroundForAttendance =>
      'Let the app run in the background, so arriving at your site checks you in';

  @override
  String get openAutostart => 'Autostart';

  @override
  String get openBatterySaver => 'Battery saver';

  @override
  String get locationDisclosureTitle => 'Location use in the background';

  @override
  String get locationDisclosureTracking =>
      'WPC CRM collects location data to show your position to your managers on the live team map, to save your daily route history and to confirm that client visits happen at the client, during your work hours, even when the app is closed or not in use.';

  @override
  String get locationDisclosureAttendance =>
      'WPC CRM collects location data to check you in automatically when you arrive at your work site and to record when you leave it, even when the app is closed or not in use. For office staff the app also records your location from 08:00 to 18:00 on your work days, so your arrival and check-in times are correct; it is not shown on any live map.';

  @override
  String get locationDisclosureNext =>
      'Your location is used only for your work with the company and is not used for advertising. On the next screen, choose \"Allow all the time\".';

  @override
  String get locationDisclosureNo => 'No thanks';

  @override
  String get locationDisclosureContinue => 'Continue';

  @override
  String get addToWhosePlan => 'Add to whose plan today?';

  @override
  String personsPlan(String name) {
    return '$name\'s plan';
  }

  @override
  String addToPersonsPlanToday(String name) {
    return 'Add to $name\'s plan today';
  }

  @override
  String onPersonsPlanToday(String name) {
    return 'On $name\'s plan today';
  }

  @override
  String addedToPersonsPlan(String name) {
    return 'Added to $name\'s plan for today';
  }

  @override
  String get dayView => 'Day';

  @override
  String get weekView => 'Week';

  @override
  String get monthView => 'Month';

  @override
  String get clearAllFilters => 'Clear all filters';

  @override
  String workedOf(String worked, String scheduled) {
    return '$worked of $scheduled';
  }

  @override
  String get stillIn => 'still in';

  @override
  String startAt(String time) {
    return 'Start $time';
  }

  @override
  String get notInYet => 'Not in yet';

  @override
  String checkedInAtTime(String time) {
    return 'Checked in $time';
  }

  @override
  String get onSite => 'On site';

  @override
  String get notOnSite => 'Not on site';

  @override
  String get leftTheSite => 'Left the site';

  @override
  String get checkedOutTitle => 'Checked out';

  @override
  String get workedSoFar => 'Worked so far';

  @override
  String delaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late',
      one: '1 late',
      zero: 'Delays',
    );
    return '$_temp0';
  }

  @override
  String get noDelays => 'No one was late';

  @override
  String get searchByName => 'Search name';

  @override
  String get viewStatus => 'Status';

  @override
  String get viewWorkedHours => 'Hours';

  @override
  String get viewDelays => 'Delays';

  @override
  String get noOneMatches => 'No one matches';

  @override
  String get mrScore => 'Score';

  @override
  String get mrHowScored =>
      'Score out of 100: each part gives its points × the share of the target reached, up to 100%.';

  @override
  String get mrTargetAchieved => 'Target achieved';

  @override
  String get mrTargetMissed => 'Target not reached';

  @override
  String get mrNoTarget => 'No target set';

  @override
  String get mrWorkDays => 'Days in the field';

  @override
  String get mrVisitsPerDay => 'Visits a day';

  @override
  String get mrClientsVisited => 'Clients visited';

  @override
  String get mrFirstVisits => 'First visits';

  @override
  String get mrRevisited => 'Re-visited';

  @override
  String get mrNewClients => 'New clients';

  @override
  String mrEfficiencyHint(int days) {
    return 'Time the visits should take at the team\'s pace ÷ time they took, average of $days days with 2+ visits';
  }

  @override
  String get mrDrivingKmColumn => 'Km driven a day';

  @override
  String get mrClientType => 'Client type';

  @override
  String get mrClient => 'Client';

  @override
  String get mrNoVisits => 'No visits in this period';

  @override
  String get mrClientTypes => 'Client types visited';

  @override
  String get mrTypesHint => 'clients · visits';

  @override
  String get mrNoTag => 'No type';

  @override
  String get mrAverageDay => 'Average day';

  @override
  String mrAverageDayHint(int days) {
    return 'From $days days with a GPS timeline';
  }

  @override
  String get mrNoGps => 'No GPS day timelines in this period';

  @override
  String get mrTimePerClient => 'Time at each client';

  @override
  String get mrAtClientsDay => 'At clients a day';

  @override
  String get mrDrivingDay => 'Driving a day';

  @override
  String mrDayStartEnd(String start, String end) {
    return '$start – $end';
  }

  @override
  String get mrFirstToLast => 'First to last client';

  @override
  String mrKm(String km) {
    return '$km km';
  }

  @override
  String get mrDistance => 'Distance travelled';

  @override
  String mrGpsDays(int days) {
    return '$days days with GPS';
  }

  @override
  String get transfersShowMap => 'Show on a map';

  @override
  String get transfersShowList => 'Show as a list';

  @override
  String transfersNoLocation(int count) {
    return '$count of these clients have no location and are not on the map';
  }

  @override
  String get transferLegendVisited => 'Visited';

  @override
  String get transferLegendCalled => 'Called';

  @override
  String get transferLegendWaiting => 'Not visited yet';

  @override
  String get transferLegendLate => 'Not visited, 14+ days';

  @override
  String get transferPinHelp =>
      'Pins: the new salesperson\'s colour and initials; the ring shows whether they visited.';

  @override
  String mrFirstVisitList(int count) {
    return 'Visited for the first time ($count)';
  }

  @override
  String mrRevisitedList(int count) {
    return 'Re-visited ($count)';
  }

  @override
  String get mrFirstVisitsHint =>
      'First visit = nobody had visited the client before in the app. Re-visited = visited before this period, or by a colleague earlier in it.';

  @override
  String mrPoints(String points) {
    return '$points / 100';
  }

  @override
  String get reportPdfTitle => 'Sales report';

  @override
  String rankOfTeam(int rank, int count) {
    return 'Rank $rank of $count';
  }

  @override
  String get keyNumbers => 'Key numbers';

  @override
  String get scoreBreakdown => 'Score breakdown';

  @override
  String pdfCreated(String date) {
    return 'Created $date';
  }

  @override
  String pdfPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get downloadPdfs => 'Download PDF reports';

  @override
  String get pdfChoosePeople => 'One PDF file per salesperson';

  @override
  String pdfDownloadCount(int count) {
    return 'Download ($count)';
  }

  @override
  String get pdfOne => 'PDF report';

  @override
  String get mrFirstAndRevisited => 'First visits and re-visits';

  @override
  String get scoreInfoTitle => 'How the score is calculated';

  @override
  String get scoreInfoIntro =>
      'Up to 100 points. Each part gives its points × done ÷ target, up to its maximum. Targets are monthly and shrink with shorter periods, holidays and leave. Equal scores share a rank; KAMs are ranked among themselves with their own targets.';

  @override
  String get scoreInfoPart => 'Part';

  @override
  String get scoreInfoMax => 'Max';

  @override
  String get scoreInfoHow => 'How it is measured';

  @override
  String get scoreInfoPoints => 'Points';

  @override
  String get scoreInfoExample =>
      'Example: 216 visits + calls with a target of 240 = 90%, so 0.9 × 30 = 27 points. The points and targets are set in App settings → Score.';

  @override
  String scoreFor(String name, String points) {
    return 'Score of $name: $points / 100';
  }

  @override
  String get salesExecutivesSection => 'Sales executives';

  @override
  String get kamSection => 'Key account managers';

  @override
  String get kamSectionNote =>
      'Ranked among the KAMs with the same score as the sales executives (their own visits, calls and sales) and their own targets. Visits with their team and Team (their sales executives\' visits + calls) are shown but not scored.';

  @override
  String get kamVisitsWithTeam => 'Visits with their team';

  @override
  String get kamTeamSize => 'Team members';

  @override
  String get kamTeamVisits => 'Team visits + calls';

  @override
  String firstAndRevisitedShort(int first, int revisited) {
    return '$first first · $revisited re-visited';
  }

  @override
  String onScheduleShort(String value) {
    return 'On schedule $value';
  }

  @override
  String get moreActions => 'More';

  @override
  String get settingAwayGrace => 'Away from the site before check-out';

  @override
  String get settingAwayGraceHelp =>
      'People not allowed to leave their work site who stay away longer than this are checked out at the time they left. Coming back checks them in again.';

  @override
  String get leaveSiteAllowed => 'Allowed to leave the site';

  @override
  String get leaveSiteAllowedHelp =>
      'Leaving the site during the work day doesn\'t check them out (usually the sales team and drivers).';

  @override
  String leaveSiteNotAllowedHelp(int minutes) {
    return 'Away from the site for more than $minutes min → checked out at the time they left. Coming back checks them in again; the time away doesn\'t count.';
  }

  @override
  String get checkOutLeftSite => 'left the site';

  @override
  String get absenceSick => 'Sick';

  @override
  String get absenceTired => 'Tired';

  @override
  String get absenceCantCome => 'Can\'t come';

  @override
  String get absencePickReason => 'Pick a reason';

  @override
  String get absenceWriteReason => 'Write the reason';

  @override
  String get absenceSent => 'Sent. HR and your manager have been told.';

  @override
  String get absenceTitle => 'Not coming to work';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get absenceReasonField => 'Reason';

  @override
  String get absenceSickHelp =>
      'Attach your medical report (now or later). HR accepts the day as sick leave only with the report.';

  @override
  String get absenceSend => 'Send';

  @override
  String absentToday(String reason) {
    return 'Not coming today · $reason';
  }

  @override
  String absentOn(String date, String reason) {
    return 'Not coming on $date · $reason';
  }

  @override
  String get absenceUndoConfirm => 'Take back this absence?';

  @override
  String get absenceUndo => 'Undo';

  @override
  String get sickReportMissing =>
      'Medical report not attached yet – needed to approve the sick leave';

  @override
  String get attachSickReport => 'Attach medical report';

  @override
  String get openRequest => 'Open request';

  @override
  String get absenceButton => 'Not coming to work?';

  @override
  String dayReportedAbsent(String reason) {
    return 'Reported absent: $reason';
  }

  @override
  String daysReportedAbsent(int count) {
    return '$count reported absent';
  }

  @override
  String get reportedAbsent => 'Reported absent';

  @override
  String leaveDocumentMissingMine(String document) {
    return 'Attach the $document – the request can be approved only with it.';
  }

  @override
  String leaveDocumentMissing(String document) {
    return 'Waiting for the $document – it can be approved once it is attached.';
  }

  @override
  String notifAbsenceReported(String name, String day, String reason) {
    return '$name won\'t be at work on $day – $reason';
  }

  @override
  String get asSickLeave => 'sick leave';

  @override
  String get asAnnualLeave => 'annual leave';

  @override
  String get absenceWaiting => 'Waiting for HR';

  @override
  String absenceAcceptedAs(String leave) {
    return 'Accepted as $leave';
  }

  @override
  String get absenceRejectedText => 'Not accepted – counts as an absence day';

  @override
  String get absenceWaitingManager => 'Waiting for the manager\'s approval';

  @override
  String get absenceWaitingChip => 'Waiting';

  @override
  String absenceWaitingForManager(String who) {
    return 'Waiting for $who (direct manager)';
  }

  @override
  String get absenceRejectedByManager =>
      'Not accepted by the manager – counts as an absence day (HR can still change it)';

  @override
  String get absenceManagerDecide => 'Your approval';

  @override
  String get absenceManagerHelp =>
      'Approve to send it on to HR, who decide whether it counts as sick or annual leave. Rejected, it counts as an absence day; HR can still change that.';

  @override
  String get absenceHrMayChange =>
      'The manager didn\'t accept it. You can still accept it as leave, or confirm the rejection.';

  @override
  String get absenceApproveTitle => 'Approve this absence?';

  @override
  String get absenceRejectTitle => 'Reject this absence?';

  @override
  String get attachDocument => 'Attach document';

  @override
  String documentsCount(int count) {
    return '$count document(s)';
  }

  @override
  String get rejectAbsence => 'Reject';

  @override
  String acceptAbsenceAs(String leave) {
    return 'Accept as $leave';
  }

  @override
  String get rejectAbsenceHelp => 'The day counts as an absence day.';

  @override
  String get acceptAbsenceHelp =>
      'An approved leave request is saved for this day and taken from their balance. Their direct manager is told.';

  @override
  String get absenceNotFound => 'This absence was taken back.';

  @override
  String get sickReportMissingMine =>
      'Attach your medical report – the day can be accepted as sick leave only with it.';

  @override
  String get decideAbsence => 'Decision';

  @override
  String get sickNeedsDocument =>
      'Sick leave needs a document (medical report) attached.';

  @override
  String annualLeaveLeft(String days) {
    return 'Annual leave left: $days days';
  }

  @override
  String absencesWaiting(int count) {
    return 'Absences to decide ($count)';
  }

  @override
  String notifAbsenceAccepted(String name, String day, String leave) {
    return '$name accepted your absence on $day as $leave';
  }

  @override
  String notifAbsenceRejected(String name, String day) {
    return '$name didn\'t accept your absence on $day – it counts as an absence day';
  }

  @override
  String notifTeamOnLeave(String name, String dates) {
    return '$name is on leave: $dates';
  }

  @override
  String get corrected => 'Corrected';

  @override
  String get checkOutInFuture =>
      'This check-out time hasn\'t come yet. Leave it empty: the phone records when they leave.';

  @override
  String overtimeEndUnknown(String time) {
    return 'Overtime end not confirmed · last seen $time';
  }

  @override
  String get overtimeEndUnknownHelp =>
      'No exit or arrival was seen and the phone didn\'t confirm where they were after that, so overtime stops there. If they worked longer, correct this day.';

  @override
  String awayTime(String time) {
    return 'Away $time (not counted)';
  }

  @override
  String correctedBy(String name) {
    return 'Corrected by $name';
  }

  @override
  String get correctDay => 'Correct this day';

  @override
  String get removeCorrection => 'Remove correction';

  @override
  String get openUser => 'Open user';

  @override
  String get correctionNoteNeeded => 'Write why the day is corrected';

  @override
  String correctDayOf(String name) {
    return 'Correct $name\'s day';
  }

  @override
  String get correctDayHelp =>
      'Replaces what the phone recorded. Without a check-out, the phone\'s later events still count.';

  @override
  String get checkOutFromPhone => 'From the phone';

  @override
  String get add => 'Add';

  @override
  String get correctionNote => 'Reason for the correction';

  @override
  String get identityReason => 'Confirm it\'s you to check in or out';

  @override
  String get identityLocked =>
      'Too many tries – unlock the phone with your PIN and try again.';

  @override
  String get absencesTab => 'Absences';

  @override
  String get absenceAcceptedFilter => 'Accepted';

  @override
  String get absenceRejectedFilter => 'Not accepted';

  @override
  String get noAbsences => 'No absences here.';

  @override
  String transfersWaiting(int count) {
    return 'Not visited yet ($count)';
  }

  @override
  String transfersArchived(int count) {
    return 'Archived ($count)';
  }

  @override
  String get transfersAllVisited =>
      'Every moved client has been visited – see Archived.';

  @override
  String get transfersNoneArchived =>
      'Nothing archived yet. Clients go here once the new salesperson visits or calls them, or when they\'re moved again.';

  @override
  String get deletedUser => 'Deleted user';

  @override
  String get emailOrUsername => 'Email or username';

  @override
  String get username => 'Username';

  @override
  String get signInWith => 'Signs in with';

  @override
  String get usernameHelp =>
      'Letters, numbers, . _ - (3–30). They sign in with this; no email is needed.';

  @override
  String get invalidUsername => '3–30 letters (a–z), numbers, . _ or -';

  @override
  String get usernameInUse => 'This username is taken. Choose another one.';

  @override
  String get setPassword => 'Set password';

  @override
  String setPasswordFor(String name) {
    return 'New password for $name';
  }

  @override
  String passwordSetFor(String name) {
    return 'Password changed for $name. Tell them the new one.';
  }

  @override
  String get usernameResetByManager =>
      'Accounts with a username can\'t get a reset email. Ask your manager to set a new password.';

  @override
  String get usernameAccountInfo =>
      'Forgot your password? Ask your manager to set a new one.';

  @override
  String get reservedEmail =>
      'This address can\'t be used. Enter your own email.';

  @override
  String get selectRole => 'Select a role';

  @override
  String get usernameAvailable => 'Available';

  @override
  String get usernameTaken => 'Already used by another account';

  @override
  String get isManager => 'Is a manager';

  @override
  String get isManagerHelp =>
      'Can be chosen as someone\'s direct manager, e.g. the accounting manager.';

  @override
  String isManagerByRole(String role) {
    return 'Already a manager by the role ($role): approves their team\'s leave and overtime.';
  }

  @override
  String get directManager => 'Direct manager';

  @override
  String directManagerAuto(String names) {
    return 'Automatic ($names)';
  }

  @override
  String get directManagerHelp =>
      'Approves leaving early and is told when they\'re on leave or absent.';

  @override
  String get askLeaveEarly => 'Ask to leave early';

  @override
  String askLeaveEarlyHelp(String time, String names) {
    return 'Your work day ends at $time. $names must approve before you can check out.';
  }

  @override
  String earlyRequestSent(String names) {
    return 'Request sent to $names';
  }

  @override
  String earlyWaiting(String names) {
    return 'Asked to leave early – waiting for $names';
  }

  @override
  String earlyApproved(String name) {
    return '$name approved – you can check out';
  }

  @override
  String earlyRejected(String name) {
    return '$name didn\'t approve leaving early';
  }

  @override
  String get earlyAskAgain => 'Ask again';

  @override
  String earlyRequestsWaiting(int count) {
    return 'Asking to leave early ($count)';
  }

  @override
  String notifEarlyCheckoutRequested(String name) {
    return '$name asks to leave early today';
  }

  @override
  String notifEarlyCheckoutApproved(String name) {
    return '$name approved your early check-out – you can check out now';
  }

  @override
  String notifEarlyCheckoutRejected(String name) {
    return '$name didn\'t approve your early check-out';
  }

  @override
  String get balanceColType => 'Leave';

  @override
  String get balanceColEntitled => 'Entitled';

  @override
  String get balanceColUsed => 'Used';

  @override
  String get balanceColWaiting => 'Waiting';

  @override
  String get balanceColLeft => 'Remaining';

  @override
  String get pageAccess => 'Page access';

  @override
  String get pageAccessSubtitle => 'Which roles may open each page';

  @override
  String get pageAccessHelp =>
      'Highlighted pages are open to the role; tap a page to allow or remove it (saved right away). Greyed pages with a lock can\'t be given to that role, because the data they show is protected for it (e.g. drivers can\'t see clients).';

  @override
  String get pageAccessLocked =>
      'Always on for sales managers and GMs, so nobody is locked out of the settings.';

  @override
  String get pageAccessMarkedManagers =>
      'People marked \"Is a manager\" always see their team\'s attendance.';

  @override
  String get settingsSectionAccess => 'Access';

  @override
  String get pageNotForRole =>
      'Not available for this role: the data this page shows is protected for it.';

  @override
  String get showSalespeople => 'Show salespeople';

  @override
  String get hideSalespeople => 'Hide salespeople';

  @override
  String get searchAreaHint => 'Area, e.g. Riyadh, Al Salam';

  @override
  String get searchAreaHelp => 'Press Enter to go there';

  @override
  String get searchAreaGo => 'Go';

  @override
  String areaNotFound(String query) {
    return 'No place found for \"$query\"';
  }

  @override
  String get areaSearchFailed =>
      'Couldn\'t search the place. Check the internet and try again.';

  @override
  String get searchArea => 'Area';

  @override
  String searchAsArea(String text) {
    return 'Search \"$text\" as an area';
  }

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get vehicles => 'Vehicles';

  @override
  String get addVehicle => 'Add vehicle';

  @override
  String get editVehicle => 'Edit vehicle';

  @override
  String get noVehicles =>
      'No vehicles yet. Add the company\'s vehicles with their drivers and renewal dates.';

  @override
  String get vehiclePlate => 'Plate number';

  @override
  String get vehiclePlateRequired => 'Enter the plate number';

  @override
  String get vehicleMake => 'Make';

  @override
  String get vehicleModel => 'Model';

  @override
  String get vehicleYear => 'Year';

  @override
  String get vehicleColor => 'Colour';

  @override
  String get vehicleVin => 'Chassis number (VIN)';

  @override
  String get vehicleFirstReading => 'Odometer now (km, optional)';

  @override
  String get renewals => 'Renewals';

  @override
  String get renewalRegistration => 'Registration (Istimara)';

  @override
  String get renewalInsurance => 'Insurance';

  @override
  String get renewalInspection => 'Periodic inspection (Fahas)';

  @override
  String get renewalNotSet => 'Not set';

  @override
  String renewalDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String get renewalExpiresToday => 'Expires today';

  @override
  String renewalExpiredAgo(int days) {
    return 'Expired $days days ago';
  }

  @override
  String renewalUntil(String date) {
    return 'Until $date';
  }

  @override
  String get renewalExpiry => 'Expiry date';

  @override
  String get markRenewed => 'Renewed';

  @override
  String renewDialogTitle(String item) {
    return 'Renew $item';
  }

  @override
  String get renewDialogHint => 'New expiry date';

  @override
  String get changeDate => 'Change date';

  @override
  String get setDate => 'Set date';

  @override
  String get renewalHistory => 'Renewal history';

  @override
  String renewalHistoryRow(String item, String date) {
    return '$item renewed until $date';
  }

  @override
  String needsRenewalFilter(int count) {
    return 'Renewal or oil due ($count)';
  }

  @override
  String get showInactiveVehicles => 'Show inactive';

  @override
  String get mileage => 'Mileage';

  @override
  String kmValue(String km) {
    return '$km km';
  }

  @override
  String odometerEstimate(String km) {
    return '≈ $km km now';
  }

  @override
  String lastReading(String km, String date) {
    return 'Last reading $km km on $date';
  }

  @override
  String gpsKmSince(String km) {
    return '+ $km km driven since then (drivers\' GPS)';
  }

  @override
  String gpsKmNoReading(String km) {
    return '$km km driven by its drivers (GPS) since they were assigned';
  }

  @override
  String get noReadingYet =>
      'No odometer reading yet – record one so the app can estimate the mileage.';

  @override
  String get gpsKmHelp =>
      'GPS km are straight lines between the drivers\' location fixes, counted from the day after the last reading, so they read a little under the odometer. Record a reading now and then to correct it.';

  @override
  String get recordReading => 'Record reading';

  @override
  String get odometerKm => 'Odometer (km)';

  @override
  String get readingNote => 'Note (optional)';

  @override
  String readingLower(String km) {
    return 'This is lower than the reading before it ($km km). Save anyway?';
  }

  @override
  String get readings => 'Readings';

  @override
  String deleteReadingConfirm(String km) {
    return 'Delete the reading $km km?';
  }

  @override
  String get noDriverAssigned => 'No driver';

  @override
  String get changeDrivers => 'Change drivers';

  @override
  String driverOnOtherVehicle(String plate) {
    return 'Now on $plate – moves to this vehicle';
  }

  @override
  String get noDriverUsers =>
      'No drivers yet – add users with the Driver role.';

  @override
  String deleteVehicleConfirm(String plate) {
    return 'Delete the vehicle $plate? Its readings and renewal history are deleted too.';
  }

  @override
  String vehicleRenewalsDue(int count) {
    return 'Vehicle renewals and oil changes due ($count)';
  }

  @override
  String notifVehicleRenewalDue(
    String vehicle,
    String item,
    int days,
    String date,
  ) {
    return '$vehicle: $item expires in $days days ($date)';
  }

  @override
  String notifVehicleRenewalExpired(String vehicle, String item, String date) {
    return '$vehicle: $item has expired ($date)';
  }

  @override
  String get settingVehicleRenewal => 'Vehicle renewal reminder';

  @override
  String get settingVehicleRenewalHelp =>
      'The GM, sales manager and logistics manager are reminded this many days before a vehicle\'s registration, insurance, periodic inspection or operating card expires; it stays on their Home until the new date is entered.';

  @override
  String get settingsSectionHr => 'HR';

  @override
  String get department => 'Department';

  @override
  String get departments => 'Departments';

  @override
  String departmentAutomatic(String name) {
    return 'Automatic ($name)';
  }

  @override
  String get noDepartment => 'No department';

  @override
  String get addDepartment => 'Add department';

  @override
  String get departmentsHelp =>
      'Departments people belong to. HR filters employees by them; until one is chosen, people get the department of their role.';

  @override
  String deleteDepartmentBody(int count) {
    return '$count people are in this department; it will show as removed. This cannot be undone.';
  }

  @override
  String get joiningDate => 'Joining date';

  @override
  String get joiningDateNotSet => 'Joining date not set';

  @override
  String joinedOn(String date) {
    return 'Joined $date';
  }

  @override
  String get leaveYearCalendarHint =>
      'No joining date: leave balances run by calendar year (1 January – 31 December).';

  @override
  String get leaveYearJoiningHint =>
      'Leave balances start again every year on the joining date. Annual days overdrawn are taken from the next year; days left carry over only if HR allows it.';

  @override
  String leaveBalancePeriod(String period) {
    return 'Leave balance $period';
  }

  @override
  String get balanceColCarried => 'Carried';

  @override
  String leaveCarriedDays(String days) {
    return '$days from last year';
  }

  @override
  String get pastLeaveYears => 'Past leave years';

  @override
  String annualTaken(String used, String of) {
    return 'Annual: $used of $of days taken';
  }

  @override
  String carriedToNextYear(String days) {
    return '$days to the next year';
  }

  @override
  String pastYearRow(String used, String of, String left) {
    return '$used of $of · $left left';
  }

  @override
  String get annualCarryOver => 'Annual leave carries over';

  @override
  String get annualCarryOverOn =>
      'Days left at the end of a leave year move to the next year. Overdrawn days are always taken from the next year.';

  @override
  String get annualCarryOverOff =>
      'Days left at the end of a leave year are lost (the balance resets). Overdrawn days are always taken from the next year.';

  @override
  String overtimeQuestion(String time) {
    return 'Your shift ended at $time. Working overtime?';
  }

  @override
  String overtimeQuestionHelp(String time) {
    return 'Overtime counts from $time once you start it, while you\'re at the work site.';
  }

  @override
  String get overtimeDeclinedText => 'No overtime today – changed your mind?';

  @override
  String get startOvertime => 'Start overtime';

  @override
  String get notToday => 'Not today';

  @override
  String get later => 'Later';

  @override
  String get overtimeNotAtSite =>
      'You\'re not at the work site – overtime can only be started there.';

  @override
  String overtimeStartedToast(String time) {
    return 'Overtime started – it counts from $time';
  }

  @override
  String overtimeSince(String time, String duration) {
    return 'Overtime since $time · $duration';
  }

  @override
  String get driveOvertimeTitle => 'Overtime started';

  @override
  String driveOvertimeRunning(String time) {
    return 'Overtime since $time – it ends when you arrive home or at the work site.';
  }

  @override
  String overtimeWaiting(String duration) {
    return 'Overtime $duration · waiting for approval';
  }

  @override
  String overtimeApprovedText(String duration) {
    return 'Overtime approved: $duration';
  }

  @override
  String overtimeApprovedBy(String duration, String name) {
    return 'Approved $duration by $name';
  }

  @override
  String get approveOvertime => 'Approve overtime';

  @override
  String overtimeRecorded(String duration, String from, String to) {
    return 'Recorded: $duration ($from – $to)';
  }

  @override
  String overtimeToApprove(int count) {
    return 'Overtime to approve ($count)';
  }

  @override
  String get overtimeApprovedMinutes => 'Approved overtime';

  @override
  String get rejectOvertime => 'Reject';

  @override
  String get overtimeRejectedText => 'Overtime not approved';

  @override
  String overtimeRejectedBy(String name) {
    return 'Not approved by $name';
  }

  @override
  String get overtimeRejectHelp =>
      'Rejecting counts none of this overtime. To count part of it, change the time and approve instead.';

  @override
  String get settingDriveHomeGrace => 'Drive home after work (drivers)';

  @override
  String get settingDriveHomeGraceHelp =>
      'A driver still driving when the work day ends who gets home within this time is driving home: no overtime. At a work site or home at the end: no overtime. Arriving at a work site after the end, or home later than this, counts as overtime from the end.';

  @override
  String get setHomeLocationTitle => 'Set your home location';

  @override
  String get setHomeLocationText =>
      'Needed for your overtime: the drive home after work isn\'t overtime. At home, tap \"Use my location\", or pick it on the map. Once saved, only your manager can change it.';

  @override
  String get homeLocationSaved => 'Home location saved';

  @override
  String get checkOutArrivedHome => 'arrived home (driving overtime)';

  @override
  String get checkOutArrivedSite =>
      'arrived at the work site (driving overtime)';

  @override
  String get checkOutOvertimeCap => 'overtime limit reached';

  @override
  String get homeLocation => 'Home location';

  @override
  String get homeLocationHelp =>
      'A driver\'s overtime ends when they arrive here or at a work site; getting home soon after the end of the work day is the drive home, not overtime.';

  @override
  String get homeLocationNotSet => 'Not set';

  @override
  String notifOvertimeAsk(String time, String site) {
    return 'Your shift ended at $time and you\'re still at $site. Working overtime? Tap to start it.';
  }

  @override
  String notifOvertimeAskReminder(String time) {
    return 'Reminder: your shift ended at $time. Working overtime? Tap to start it.';
  }

  @override
  String notifOvertimeConfirmed(String name, String site, String time) {
    return '$name started overtime$site (from $time) – approve it on the Attendance page';
  }

  @override
  String notifDriveOvertime(String name, String time) {
    return '$name is still driving after the end of the shift ($time) – overtime started';
  }

  @override
  String notifDriveOvertimeSelf(String time) {
    return 'Your shift ended at $time while you\'re on the road – overtime started. It ends when you arrive home or at the work site.';
  }

  @override
  String get renewalOperatingCard => 'Operating card (work permit)';

  @override
  String get oilChange => 'Oil change';

  @override
  String get oilIntervalKm => 'Oil change every (km, optional)';

  @override
  String oilEvery(String km) {
    return 'Every $km km';
  }

  @override
  String oilNextAt(String km) {
    return 'Next at $km km';
  }

  @override
  String oilLastChange(String km, String date) {
    return 'Last changed at $km km on $date';
  }

  @override
  String oilKmLeft(String km) {
    return '$km km left';
  }

  @override
  String oilOverdue(String km) {
    return 'Due – $km km over';
  }

  @override
  String get oilNoChangeYet => 'No oil change recorded';

  @override
  String get oilNotTracked =>
      'Set how often the oil is changed (in km) and the GM, sales manager and logistics manager are reminded before it\'s due.';

  @override
  String get setOilInterval => 'Set interval';

  @override
  String get recordOilChange => 'Oil changed';

  @override
  String get recordOilChangeTitle => 'Record oil change';

  @override
  String deleteOilChangeConfirm(String km) {
    return 'Remove the oil change at $km km? Its odometer reading stays.';
  }

  @override
  String notifVehicleOilDueSoon(String vehicle, int km, String at) {
    return '$vehicle: oil change due in $km km (at $at km)';
  }

  @override
  String notifVehicleOilDue(String vehicle, String at) {
    return '$vehicle: oil change is due (was due at $at km)';
  }

  @override
  String get settingOilDueSoon => 'Oil change reminder';

  @override
  String get settingOilDueSoonHelp =>
      'The GM, sales manager and logistics manager are reminded this many km before a vehicle\'s oil change is due (estimated from the last reading and its drivers\' GPS km), and again when it\'s due; it stays on their Home until the change is recorded.';

  @override
  String get lastOilChangeKm => 'Last oil change at (km, optional)';

  @override
  String get lastOilChangeDay => 'Day of the last oil change';

  @override
  String oilOdometerHelp(String km) {
    return 'The app estimates ≈ $km km now. Enter what the odometer shows: if it\'s different, your number becomes the car\'s km.';
  }

  @override
  String get oilOdometerHelpNoEstimate =>
      'Enter what the odometer shows; it also becomes the car\'s km.';

  @override
  String oilMileageCorrected(String km, String estimate) {
    return 'Mileage corrected to $km km (the estimate was $estimate km)';
  }

  @override
  String arrivedByGps(String time) {
    return 'Counted from the arrival at the site (GPS) · Check in pressed at $time';
  }

  @override
  String get atSiteNotCheckedInTitle => 'You\'re at the work site';

  @override
  String atSiteNotCheckedIn(String site) {
    return 'You\'re at $site but not checked in. Check in now.';
  }

  @override
  String notifAtSite(String site, String time) {
    return 'You\'re at $site since $time but not checked in – check in';
  }

  @override
  String get earlyCheckoutsTab => 'Leaving early';

  @override
  String get noEarlyCheckouts => 'No requests to leave early';

  @override
  String approvedByName(String name) {
    return 'Approved by $name';
  }

  @override
  String rejectedByName(String name) {
    return 'Rejected by $name';
  }

  @override
  String get yourTurn => 'Your turn';

  @override
  String get calIn => 'In';

  @override
  String get calOut => 'Out';

  @override
  String get calWorked => 'Worked';

  @override
  String get calAway => 'Away';

  @override
  String get calLate => 'Late';

  @override
  String get calOvertime => 'Overtime';

  @override
  String get calAfterHours => 'After hours';

  @override
  String calMore(int n) {
    return '+$n more';
  }

  @override
  String get calOvertimeWaiting => 'waiting';

  @override
  String calOvertimeApproved(String time) {
    return 'approved $time';
  }

  @override
  String get personMonthEmpty => 'No attendance for this person in this month.';

  @override
  String leaveDocumentLater(String document) {
    return '$document – attach it now or later';
  }

  @override
  String leaveTicketMissingMine(String document) {
    return 'Attach your $document when you have it.';
  }

  @override
  String leaveTicketMissing(String document) {
    return '$document not attached yet.';
  }

  @override
  String get documentCanComeLater =>
      'Can be attached later (not needed to send or approve)';

  @override
  String departureTimeOn(String day) {
    return 'Departure time on $day';
  }

  @override
  String get setTime => 'Set time';

  @override
  String departureHelp(String end, String day) {
    return 'Leaving after work ($end) on $day? That day isn\'t counted.';
  }

  @override
  String departureAfterWork(String start) {
    return 'After working hours – the leave counts from $start';
  }

  @override
  String departureDuringWork(String day) {
    return 'During working hours – $day counts as a leave day';
  }

  @override
  String travelAfterWorkOn(String day, String time) {
    return 'Departs $day at $time';
  }

  @override
  String get companyDocs => 'Company documents';

  @override
  String get moreSectionCompany => 'Company';

  @override
  String get moreOptions => 'More options';

  @override
  String get docSectionOfficial => 'Official documents';

  @override
  String get docSectionOfficialHint =>
      'CR, VAT, National Address … of each company';

  @override
  String get docSectionExpiring => 'Services that expire';

  @override
  String get docSectionExpiringHint =>
      'Health insurance, Moqeem … with renewal reminders (management only)';

  @override
  String get docSectionProduct => 'Product documents';

  @override
  String get docSectionProductHint =>
      'Company profile, datasheets, certificates';

  @override
  String docFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
      zero: 'No files',
    );
    return '$_temp0';
  }

  @override
  String get docEmpty => 'Nothing here yet.';

  @override
  String get docEmptyEditable =>
      'Nothing here yet. Tap + to add files or a folder.';

  @override
  String get docNoResults => 'No document matches.';

  @override
  String get docNotFound =>
      'This document doesn\'t exist or you can\'t open it.';

  @override
  String get docSearchHint => 'Search documents';

  @override
  String get docUploadFiles => 'Upload files';

  @override
  String get docNewFolder => 'New folder';

  @override
  String get docEditFolder => 'Edit folder';

  @override
  String get docFolderName => 'Folder name';

  @override
  String get docAddFile => 'Add document';

  @override
  String get docEditDetails => 'Edit details';

  @override
  String get docName => 'Document name';

  @override
  String get docNoCompany => 'No company';

  @override
  String get docEmployee => 'Employee';

  @override
  String get docForCompany => 'The company (no employee)';

  @override
  String get docNumber => 'Document number';

  @override
  String get docIssueDate => 'Issue date';

  @override
  String get docExpiryDate => 'Expiry date';

  @override
  String get docExpiryRequired => 'Choose the expiry date';

  @override
  String get docUpload => 'Upload';

  @override
  String get docManagementOnly => 'Management only';

  @override
  String get docManagementOnlyHint => 'Hidden from the sales team';

  @override
  String get docSalesCanSee => 'The sales team can see and share it';

  @override
  String get docNoExpiry => 'No expiry date';

  @override
  String docValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String docExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expires in $days days',
      one: 'Expires tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get docExpiresToday => 'Expires today';

  @override
  String docExpiredAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Expired $days days ago',
      one: 'Expired yesterday',
    );
    return '$_temp0';
  }

  @override
  String get docShare => 'Share';

  @override
  String get docSelectToShare => 'Select files to share';

  @override
  String get docOpen => 'Open';

  @override
  String docRenewTitle(String name) {
    return 'Renew $name';
  }

  @override
  String get docNewExpiry => 'New expiry date';

  @override
  String get docNewFileOptional => 'New document file (optional)';

  @override
  String get docOldFileKept => 'The current file is kept in the history';

  @override
  String get docReplaceFile => 'Replace file';

  @override
  String get docFileReplaced => 'File replaced – the old one is in the history';

  @override
  String get docMove => 'Move';

  @override
  String docMoveTo(String name) {
    return 'Move $name to';
  }

  @override
  String docDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get docDeleteFileText =>
      'The file and its earlier versions are deleted for everyone.';

  @override
  String docDeleteFolderText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The folder and the $count files in it are deleted for everyone.',
      one: 'The folder and the 1 file in it are deleted for everyone.',
      zero: 'The folder is deleted for everyone.',
    );
    return '$_temp0';
  }

  @override
  String get docLocation => 'Folder';

  @override
  String get docLastChange => 'Last change';

  @override
  String get docHistory => 'History';

  @override
  String docRenewedTo(String date) {
    return 'Renewed – valid until $date';
  }

  @override
  String docWasUntil(String date) {
    return 'was until $date';
  }

  @override
  String docReplacedOn(String date) {
    return 'Replaced $date';
  }

  @override
  String docRenewalsDue(int count) {
    return 'Documents to renew ($count)';
  }

  @override
  String notifCompanyDocDue(String name, int days, String date) {
    return '$name expires in $days days ($date)';
  }

  @override
  String notifCompanyDocExpired(String name, String date) {
    return '$name has expired ($date)';
  }

  @override
  String get settingDocRenewal => 'Document renewal reminder';

  @override
  String get settingDocRenewalHelp =>
      'HR, the GM and the sales manager are reminded this many days before a service or subscription expires, again 15 days before and every day after it has expired; it stays on their Home until it\'s renewed.';

  @override
  String get docShareFailed =>
      'Couldn\'t prepare the file to share. Check the connection and try again.';

  @override
  String productionLogisticsCount(int n) {
    return 'Production & logistics ($n)';
  }

  @override
  String get productionLogisticsNote =>
      'Position recorded for attendance, 08:00–18:00 on work days, every 30 seconds.';

  @override
  String get noProductionLogisticsStaff =>
      'No production or logistics staff with a work site yet. They appear here once they record attendance at a work site.';

  @override
  String get noPositionRecordedToday => 'No position recorded today';

  @override
  String lastPositionRecorded(String ago) {
    return 'Last position $ago';
  }

  @override
  String get productionLogistics => 'Production & logistics';

  @override
  String get catalogsPage => 'Catalogs & stands';

  @override
  String get catalogsGivenInPeriod => 'Given in a period';

  @override
  String get catalogsClientsHelp =>
      'One row per client who got a catalogue, stand or samples. Item columns: how many in all and the last date (red = a new one is due). Tap a column title to sort, a row to open the client.';

  @override
  String get catalogsUpToDate => 'Up to date';

  @override
  String catalogsClientsShown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n clients',
      one: '1 client',
    );
    return '$_temp0';
  }

  @override
  String get catalogsNoClients => 'No clients to show.';

  @override
  String get catalogsNeverVisited => 'Never visited';

  @override
  String get catalogsPeriodHelp =>
      'Every catalog, stand and sample handed over in the period, at visits and recorded on client pages, counted for the person who gave it. Tap a salesperson to see only theirs.';

  @override
  String get catalogsBySalesperson => 'By salesperson';

  @override
  String catalogsHandovers(int n) {
    return 'Hand-overs ($n)';
  }

  @override
  String catalogsShowAll(int n) {
    return 'Show all ($n)';
  }

  @override
  String get catalogsType => 'Catalogue type';

  @override
  String get catalogsAllTypes => 'All types';

  @override
  String get catalogsStatus => 'Status';

  @override
  String get catalogsAnyStatusShort => 'Any status';

  @override
  String get catalogsAllCities => 'All cities';

  @override
  String get catalogsItemColumnHelp =>
      'How many in all, and the last date given. Red = a new one is due.';

  @override
  String get catalogsCalls => 'Calls';

  @override
  String get catalogsDate => 'Date';

  @override
  String get catalogsHow => 'How';

  @override
  String get allCompanies => 'All companies';

  @override
  String otherEmployeesCount(int n) {
    return 'Other employees ($n)';
  }

  @override
  String get noOtherEmployees =>
      'No other employees with a work site yet. They appear here once they record attendance at a work site.';

  @override
  String get mapPeople => 'People on the map';

  @override
  String get mapPeopleSales => 'Salespeople';

  @override
  String get mapPeopleDrivers => 'Drivers';

  @override
  String get mapPeopleStaff => 'Other employees';

  @override
  String get phoneStatus => 'Phone status';

  @override
  String get phoneStatusShowMap => 'Show on the map';

  @override
  String get phoneStatusProblemsOnly => 'Problems only';

  @override
  String get phoneStatusNoReport =>
      'Phone settings not reported – needs the latest app version';

  @override
  String phoneStatusUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String phoneStatusStale(String time) {
    return 'Last report $time';
  }

  @override
  String get phoneStatusAllGood => 'All good';

  @override
  String phoneStatusProblems(int n) {
    return '$n to fix';
  }

  @override
  String get phoneStatusSearch => 'Search name';

  @override
  String get phoneStatusNoPeople => 'Nobody to show';

  @override
  String get phoneStatusNote =>
      'Phones report when the app is opened, every 5 minutes while it is open, and every 2 minutes while sharing the location. “Stopped reporting” = a phone that should share its location now has sent nothing for 15 minutes. On Wi-Fi a phone can\'t tell whether mobile data is also switched on.';

  @override
  String phoneStatusApp(String version) {
    return 'App $version';
  }

  @override
  String get checkGps => 'GPS';

  @override
  String get checkLocation => 'Location permission';

  @override
  String get checkPrecise => 'Precise location';

  @override
  String get checkNetwork => 'Internet';

  @override
  String get checkNotifications => 'Notifications';

  @override
  String get checkBattery => 'Battery optimization';

  @override
  String get checkBackground => 'Background use';

  @override
  String get checkCamera => 'Camera';

  @override
  String get valueOn => 'On';

  @override
  String get valueOff => 'Off';

  @override
  String get valueAllowed => 'Allowed';

  @override
  String get valueNotAllowed => 'Not allowed';

  @override
  String get valueNotReported => 'Not reported';

  @override
  String get locationAlways => 'Always';

  @override
  String get locationWhileInUse => 'Only while using the app';

  @override
  String get locationDenied => 'Denied';

  @override
  String get precisePrecise => 'Precise';

  @override
  String get preciseApproximate => 'Approximate';

  @override
  String get networkWifi => 'Wi-Fi';

  @override
  String get networkMobile => 'Mobile data';

  @override
  String get networkNone => 'No internet';

  @override
  String get networkOther => 'Other';

  @override
  String get batteryOptimizedValue => 'On – may pause the app';

  @override
  String get batteryUnrestricted => 'Off (unrestricted)';

  @override
  String get backgroundRestrictedValue => 'Restricted';

  @override
  String get backgroundSleeping => 'Put to sleep by Android';

  @override
  String get phoneStatusNoPhone => 'Never signed in on a phone';

  @override
  String phoneStatusLastHeard(String time) {
    return 'Last heard from the phone $time';
  }

  @override
  String phoneStatusStopped(String time) {
    return 'Stopped reporting · last heard $time';
  }

  @override
  String get phoneStatusStoppedNever => 'Stopped reporting · nothing received';

  @override
  String phoneStatusStoppedCount(int n) {
    return '$n stopped reporting';
  }

  @override
  String get phoneStatusOldApp =>
      'Older app version: only GPS, location permission, notifications and battery are known';

  @override
  String fromPhoneStatus(int n) {
    return 'From Phone status ($n)';
  }

  @override
  String get filterGpsOff => 'GPS off';

  @override
  String get filterNoInternet => 'No internet';

  @override
  String get filterBatteryOptimized => 'Battery optimization on';

  @override
  String get filterAppClosed => 'App closed by the phone';

  @override
  String get filterNotRecording => 'Not sending location';

  @override
  String get filterNoPermission => 'Location not \"all the time\"';

  @override
  String get filterApproximate => 'Approximate location';

  @override
  String get filterBackground => 'Background restricted';

  @override
  String get filterNotificationsOff => 'Notifications off';

  @override
  String get filterNeverSignedIn => 'Never signed in';

  @override
  String get docSectionSubscription => 'Subscriptions';

  @override
  String get docSectionSubscriptionHint =>
      'Website logins with renewal reminders (management only)';

  @override
  String get docAddSubscription => 'Add subscription';

  @override
  String get docAddService => 'Add service';

  @override
  String get docHealthInsurance => 'Health insurance';

  @override
  String get docHealthInsuranceHint =>
      'Covers every employee; each person\'s class can be changed';

  @override
  String get docUsualClass => 'Usual class';

  @override
  String get docUsualClassHint => 'The class most employees have';

  @override
  String get docLoginUrl => 'Login page (URL)';

  @override
  String get docLoginSteps => 'How to log in';

  @override
  String get docUsername => 'User name';

  @override
  String get docPassword => 'Password';

  @override
  String get docPolicyNumber => 'Policy number';

  @override
  String docClassValue(String cls) {
    return 'Class $cls';
  }

  @override
  String get docNoFile => 'No file attached';

  @override
  String get docAttachFile => 'Attach file';

  @override
  String docInsuredEmployees(int count) {
    return 'Employees covered ($count)';
  }

  @override
  String get docInsuredHint =>
      'Every active employee is covered unless their HR record says otherwise.';

  @override
  String get docInsuredHintEdit =>
      'Every active employee is covered unless their HR record says otherwise. Tap a person to change their class (bold = their own class).';

  @override
  String docClassOf(String name) {
    return 'Insurance class – $name';
  }

  @override
  String get docInsuranceClass => 'Insurance class';

  @override
  String docClassEmptyHint(String cls) {
    return 'Empty = the usual class ($cls)';
  }

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get optional => 'Optional';

  @override
  String get edit => 'Edit';

  @override
  String get idTypeIqama => 'Iqama';

  @override
  String get idTypeNationalId => 'National ID';

  @override
  String get idNumber => 'ID number';

  @override
  String get idExpiryDate => 'ID expiry date';

  @override
  String get idExpiryNotSet => 'No expiry date';

  @override
  String get idNotEntered => 'Not entered';

  @override
  String get idReminderHint =>
      'HR, the GM and the sales manager are reminded 30 and 15 days before it expires, and every day after it has expired.';

  @override
  String get employeeRecordTitle => 'ID, nationality and insurance';

  @override
  String get nationality => 'Nationality';

  @override
  String get insuranceNotCovered => 'Not covered';

  @override
  String get insuranceNoPolicy =>
      'No health insurance entered (Company documents → Services that expire)';

  @override
  String insuranceUsual(String name) {
    return 'Company policy ($name)';
  }

  @override
  String idRenewalsDue(int count) {
    return 'Iqamas / IDs to renew ($count)';
  }

  @override
  String notifIdDue(String name, String idType, int days, String date) {
    return '$name\'s $idType expires in $days days ($date)';
  }

  @override
  String notifIdExpired(String name, String idType, String date) {
    return '$name\'s $idType has expired ($date)';
  }

  @override
  String get regionEastern => 'Eastern';

  @override
  String get regionCentral => 'Central';

  @override
  String get regionWestern => 'Western';

  @override
  String get employeesMap => 'Employee Map';

  @override
  String get allSites => 'All sites';

  @override
  String get onTime => 'On time';

  @override
  String lateByLong(String time) {
    return 'Late by $time';
  }

  @override
  String get notOnAttendance => 'Attendance not recorded';

  @override
  String get locationNotShared => 'Location not shared';

  @override
  String get attendanceToday => 'Attendance today';

  @override
  String get locationTitle => 'Location';

  @override
  String siteName(String name) {
    return 'Site: $name';
  }

  @override
  String employeesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n employees',
      one: '1 employee',
    );
    return '$_temp0';
  }

  @override
  String get employeesMapNote =>
      'Positions of everyone on the attendance page whose phone shares or records its location. Tap a person for their phone and attendance.';

  @override
  String get clientMap => 'Client Map';

  @override
  String get supervisesTitle => 'Supervises';

  @override
  String get supervisesNone => 'Nobody yet';

  @override
  String get supervisesChoose => 'Choose people';

  @override
  String get supervisesNote =>
      'Drivers and workers this warehouse supervisor follows: they see their attendance, phones and places on the employee map.';

  @override
  String get editMenu => 'Edit menu';

  @override
  String get editMenuHint => 'Drag the entries into the order you want.';

  @override
  String get menuOrderSaved => 'Menu order saved';

  @override
  String get quietGpsOff => 'GPS is off on the phone';

  @override
  String get quietNoPermission => 'Location isn\'t allowed all the time';

  @override
  String get quietNotRecording =>
      'Phone is on, but the app isn\'t sending its location';

  @override
  String get quietNoInternet => 'No internet on the phone';

  @override
  String get quietAppClosed =>
      'App closed by the phone (battery saving / autostart)';

  @override
  String quietAsOf(String reason, String ago) {
    return '$reason (phone\'s last report $ago)';
  }

  @override
  String focusZoomLevel(int n) {
    return 'Level $n';
  }

  @override
  String get settingMapFocusZoom => 'Map zoom when clicking';

  @override
  String get settingMapFocusZoomHelp =>
      'How close the Employee Map, Live tracking and Route history zoom when you click a person or a work site: 12 = a wide area, 16 = streets (default), 20 = one building.';

  @override
  String quietLine(String reason, String ago) {
    return '$reason · last location $ago';
  }

  @override
  String quietLineNone(String reason) {
    return '$reason · no location today';
  }

  @override
  String phoneSetupGuideTitle(String brand) {
    return 'Phone setup – $brand';
  }

  @override
  String get phoneSetupGuideNote =>
      'Do these once so the phone doesn\'t stop WPC CRM in the background. Menu names can differ a little between phone versions.';

  @override
  String get openAppInfo => 'App settings';

  @override
  String get phoneSetupShowSteps => 'Setup steps';

  @override
  String get phoneSetupMotorola =>
      'Motorola stops apps in the background. Set WPC CRM\'s battery usage to “Unrestricted” and lock it in recent apps.';

  @override
  String get phoneSetupTranssion =>
      'Tecno / Infinix / itel stop apps in the background. Turn on Auto-start for WPC CRM and set its battery usage to “Unrestricted”.';

  @override
  String siteTripsSummary(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return 'Left and came back $_temp0 ($time)';
  }

  @override
  String get siteTripsTitle => 'Left the site and came back';

  @override
  String siteTripLine(String left, String back, String time) {
    return 'Out $left – back $back · $time';
  }

  @override
  String get requestBreak => 'Request a break';

  @override
  String breakDialogHelp(String names) {
    return '$names must approve your break before you leave the site. Leaving without an approved break is recorded as left without permission.';
  }

  @override
  String get breakLength => 'Break length';

  @override
  String breakMinutes(int count) {
    return '$count min';
  }

  @override
  String get breakReasonOptional => 'Reason (optional)';

  @override
  String breakRequestSent(String names) {
    return 'Break request sent to $names';
  }

  @override
  String breakWaiting(int minutes, String names) {
    return 'Break ($minutes min) – waiting for $names';
  }

  @override
  String breakApprovedLine(String name, int minutes) {
    return '$name approved your $minutes min break – you may leave the site';
  }

  @override
  String breakRejectedLine(String name) {
    return '$name didn\'t approve your break';
  }

  @override
  String breakRequestsWaiting(int count) {
    return 'Break requests ($count)';
  }

  @override
  String get breakNoApprover =>
      'No supervisor to approve breaks yet – ask HR to set one.';

  @override
  String get breakAfterCheckIn => 'Check in to request a break.';

  @override
  String breakOnlyWorkHours(String time) {
    return 'Breaks can be requested on work days until $time.';
  }

  @override
  String get breaksTitle => 'Breaks and leaving the site';

  @override
  String breakAskedLine(String time, int minutes) {
    return 'Asked at $time · $minutes min';
  }

  @override
  String get breakStatusPending => 'Waiting for approval';

  @override
  String breakStatusApproved(String name) {
    return 'Approved by $name';
  }

  @override
  String breakStatusRejected(String name) {
    return 'Not approved by $name';
  }

  @override
  String get breakStatusExpired => 'Not answered that day';

  @override
  String get leftWithoutPermission => 'Left without permission';

  @override
  String leftWithoutPermissionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return 'Left without permission $_temp0';
  }

  @override
  String exitOnBreak(int minutes) {
    return 'On break ($minutes min approved)';
  }

  @override
  String exitBreakOver(String time) {
    return '$time longer than the break';
  }

  @override
  String get exitBreakWaiting => 'Break not approved yet';

  @override
  String get exitBreakRefused => 'Break not approved – left without permission';

  @override
  String exitStillOut(String time) {
    return 'Out since $time';
  }

  @override
  String notifBreakRequested(String name, int minutes) {
    return '$name asks for a $minutes min break';
  }

  @override
  String notifBreakApproved(String name, int minutes) {
    return '$name approved your $minutes min break – you may leave the site';
  }

  @override
  String notifBreakRejected(String name) {
    return '$name didn\'t approve your break';
  }

  @override
  String get overtimePermission => 'Overtime permission';

  @override
  String get overtimePermissionHelp =>
      'Only the people switched on here earn overtime. For the others, time after the end of the work day isn\'t counted, even when they stay.';

  @override
  String get overtimePermissionNone =>
      'No employees under you to set overtime for.';

  @override
  String overtimeUpTo(String time) {
    return 'Up to $time a day';
  }

  @override
  String get settingBreakAllowance => 'Break time a day';

  @override
  String get settingBreakAllowanceHelp =>
      'Workers, operators and warehouse supervisors: up to this much time out of the site a day in total (approved breaks) is part of the work day – no deduction, no warning. Time beyond it comes off the counted hours and shows as a warning. Each break still needs approval.';

  @override
  String breakTimeLine(String time, String allowance) {
    return 'Breaks today: $time of $allowance';
  }

  @override
  String breakOverWarning(String time) {
    return 'Break over by $time – deducted';
  }

  @override
  String breakLeftToday(String time) {
    return '$time of today\'s break left';
  }

  @override
  String get breakNoneLeftToday =>
      'Today\'s break time is used up – more time out comes off your hours.';

  @override
  String reportBreakOverLine(int count, String time) {
    return 'Break over on $count days ($time deducted)';
  }

  @override
  String get reportBreakOverDays => 'Break over (days)';

  @override
  String get reportBreakOverHours => 'Break over, deducted (hours)';

  @override
  String get reportBreakMinutes => 'Breaks (min)';

  @override
  String get reportBreakOverMinutes => 'Break over, deducted (min)';

  @override
  String get calBreakOver => 'Break over';

  @override
  String notifVisitComment(String name, String client, String comment) {
    return '$name commented on your visit to $client: “$comment”';
  }

  @override
  String notifVisitReply(String name, String client, String comment) {
    return '$name replied on the visit to $client: “$comment”';
  }

  @override
  String get all => 'All';

  @override
  String get date => 'Date';

  @override
  String get notFound => 'Not found';

  @override
  String get reasonOptional => 'Reason (optional)';

  @override
  String get employee => 'Employee';

  @override
  String get payroll => 'Payroll';

  @override
  String annualEarnedLine(String earned, String yearly, String monthly) {
    return 'Earned $earned of $yearly so far ($monthly a month)';
  }

  @override
  String annualDaysHelper(int base, int senior, int years) {
    return 'Empty = $base days a year ($senior after $years years of service). Earned month by month from the joining date.';
  }

  @override
  String deleteLeaveTypeTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteLeaveTypeBody =>
      'Employees won\'t be able to ask for this type any more. Requests already made keep their type name.';

  @override
  String get hrActionsTitle => 'Warnings & deductions';

  @override
  String get hrKindWarning => 'Warning';

  @override
  String get hrKindDeduction => 'Deduction';

  @override
  String get hrKindReward => 'Reward';

  @override
  String get hrKindNote => 'Note';

  @override
  String get warningVerbal => 'Verbal warning';

  @override
  String get warningFirst => 'First written warning';

  @override
  String get warningSecond => 'Second written warning';

  @override
  String get warningLast => 'Final warning';

  @override
  String get warningLevel => 'Warning level';

  @override
  String warningLevelSuggested(int days) {
    return 'Suggested from the warnings of the last $days days';
  }

  @override
  String warningsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0 on record';
  }

  @override
  String amountSar(String amount) {
    return '$amount SAR';
  }

  @override
  String daysOfSalary(String days) {
    return '$days days of salary';
  }

  @override
  String get amountSarLabel => 'Amount (SAR)';

  @override
  String get daysOfSalaryLabel => 'Or days of salary';

  @override
  String get deductionAmount => 'Deducted';

  @override
  String get rewardAmount => 'Reward';

  @override
  String get payrollMonth => 'Payroll month';

  @override
  String payrollMonthOf(String month) {
    return 'Payroll $month';
  }

  @override
  String get payrollMonthHelper =>
      'Payroll isn\'t active yet; it will use this month';

  @override
  String get hrActionCancelled => 'Cancelled';

  @override
  String get cancelHrAction => 'Cancel it';

  @override
  String get cancelHrActionTitle => 'Cancel this record?';

  @override
  String get restoreHrAction => 'Restore';

  @override
  String get deleteHrActionTitle => 'Delete this record?';

  @override
  String get deleteHrActionBody =>
      'It and its documents are removed for good. To keep it on record without counting it, cancel it instead.';

  @override
  String get recordedBy => 'Recorded by';

  @override
  String get showCancelled => 'Show cancelled';

  @override
  String get noHrActions => 'Nothing recorded';

  @override
  String get searchEmployeeOrTitle => 'Search employee or title';

  @override
  String get newHrAction => 'New record';

  @override
  String get editHrAction => 'Edit record';

  @override
  String get chooseEmployee => 'Choose the employee';

  @override
  String get hrTitleRequired => 'Enter a title';

  @override
  String get amountOrDaysRequired => 'Enter an amount or days of salary';

  @override
  String get hrActionTitleLabel => 'Title / reason';

  @override
  String get hrActionTitleHint => 'e.g. Late 3 times this week';

  @override
  String get hrAttachAfterSave =>
      'Documents (signed warning, proof) can be attached after saving.';

  @override
  String get payrollNotActive => 'Payroll is not active yet';

  @override
  String get payrollNotActiveBody =>
      'This section is prepared and will be turned on later. Deductions and rewards recorded under Warnings & deductions already carry their payroll month, so they will be included.';

  @override
  String get payrollPlanSalary =>
      'Salary per employee: basic, housing, transport and other allowances';

  @override
  String get payrollPlanDeductions =>
      'Deductions and rewards of the month (amount or days of salary, a day = monthly salary ÷ 30)';

  @override
  String get payrollPlanPayslips => 'Monthly payslips';

  @override
  String get noAccess => 'You don\'t have access to this';

  @override
  String get searchEmployee => 'Search employee';

  @override
  String get payrollEmployees => 'Salaries set';

  @override
  String get payrollGross => 'Gross';

  @override
  String get payrollDeductions => 'Deductions';

  @override
  String get payrollRewards => 'Rewards';

  @override
  String get payrollNet => 'Net';

  @override
  String get payrollHint =>
      'Tap an employee to set their salary. Deductions and rewards come from Warnings & deductions for this payroll month (a day of salary = monthly ÷ 30). Visible to you only.';

  @override
  String get salaryBasic => 'Basic';

  @override
  String get salaryHousing => 'Home allowance';

  @override
  String get salaryTransport => 'Transportation';

  @override
  String get salaryOther => 'Other allowances';

  @override
  String get salaryNotSet => 'Salary not set';

  @override
  String get salary => 'Salary';

  @override
  String salaryOf(String name) {
    return 'Salary · $name';
  }

  @override
  String get allowanceName => 'Allowance name';

  @override
  String get addAllowance => 'Add allowance';

  @override
  String get sar => 'SAR';

  @override
  String get total => 'Total';

  @override
  String get hrGateTitle => 'From HR';

  @override
  String hrGateMore(int count) {
    return '$count records to read, one at a time';
  }

  @override
  String get hrGateBody =>
      'Please read the above. By pressing \"Agreed and Accepted\" you confirm you have read and accept it; this is saved in your HR record and HR is informed. The app opens after that.';

  @override
  String get hrAgreedAccepted => 'Agreed and Accepted';

  @override
  String hrAcceptedOn(String date) {
    return 'Accepted by the employee $date';
  }

  @override
  String get hrAccepted => 'Accepted';

  @override
  String get hrAwaitingAcceptance => 'Waiting for the employee to accept';

  @override
  String get hrInternalOnly => 'Internal (not sent to the employee)';

  @override
  String get hrEmployeeAcceptance => 'Employee\'s acceptance';

  @override
  String get hrSendNote => 'Send to the employee';

  @override
  String get hrSendNoteHint =>
      'They must read it and press \"Agreed and Accepted\" before using the app';

  @override
  String get hrWillBeSent =>
      'The employee is notified and must press \"Agreed and Accepted\" before using the app; HR is told when they do.';

  @override
  String get hrWillAskAgain =>
      'The employee already accepted this. If you change what it says, they will be asked to accept it again.';

  @override
  String notifHrActionIssued(String kind, String title) {
    return 'HR sent you a $kind: “$title” – open the app to read and accept it';
  }

  @override
  String notifHrActionAccepted(String name, String kind, String title) {
    return '$name accepted the $kind: “$title”';
  }

  @override
  String phoneChecksFromLastReport(String ago) {
    return 'Last report $ago – the settings below are from then, not now';
  }

  @override
  String get addPastLeave => 'Record leave';

  @override
  String get pastLeaveHelp =>
      'Leave the employee didn\'t request in the app: already taken, going on now or booked ahead. It is saved as approved and counts in the balance of its leave year.';

  @override
  String get pastLeaveType => 'Leave type';

  @override
  String get pastLeavePickDates => 'Choose dates';

  @override
  String get pastLeaveDaysUsed => 'Days used';

  @override
  String get pastLeaveDaysHint =>
      'Counted from the person\'s work days and public holidays; change it if needed.';

  @override
  String get pastLeaveOneYear =>
      'The dates must be in one leave year. Enter each leave year separately.';

  @override
  String get pastLeaveRecorded => 'Recorded by HR (no request)';

  @override
  String get deletePastLeave => 'Delete this past record?';

  @override
  String deleteHolidayQ(String name) {
    return 'Delete $name?';
  }

  @override
  String get publicHolidaysByYearHint =>
      'Holidays by name, one year at a time. Eid dates change every year: add each year\'s dates under the same name. Holiday days don\'t count as leave or as missed days.';

  @override
  String noHolidaysThisYear(int year) {
    return 'No holidays entered for $year';
  }

  @override
  String get holidayNoName => 'No name';

  @override
  String holidayDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String holidaysFromOtherYears(int year) {
    return 'From other years — add with the dates for $year:';
  }

  @override
  String get editHoliday => 'Edit holiday';

  @override
  String get holidayName => 'Holiday name';

  @override
  String holidayLastTime(int year, String dates) {
    return 'In $year: $dates';
  }

  @override
  String get overtimeDays => 'Overtime on a day';

  @override
  String get overtimeDaysArchived => 'Archived';

  @override
  String get overtimeDaysArchivedHelp =>
      'Overtime days move here by themselves one day after the day has passed.';

  @override
  String get overtimeDaysArchivedNone => 'Nothing archived yet.';

  @override
  String get overtimeDaysOlder => 'Show older';

  @override
  String get overtimeDaysHelp =>
      'Allow overtime on one date, e.g. a Friday, without making it a work day. On a day off or a holiday everything from arrival until leaving counts as overtime; on a work day the time after the end counts without \"Start overtime\". It still waits for approval.';

  @override
  String get allowOvertimeDay => 'Allow overtime on a day';

  @override
  String get pickDay => 'Choose the day';

  @override
  String allowedBy(String name) {
    return 'Allowed by $name';
  }

  @override
  String removeOvertimeDayQ(String name, String date) {
    return 'Remove overtime for $name on $date?';
  }

  @override
  String allowForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Allow for $count people',
      one: 'Allow for 1 person',
      zero: 'Allow',
    );
    return '$_temp0';
  }

  @override
  String overtimeDayToday(String name) {
    return '$name allowed overtime for you today – your time at the site counts as overtime';
  }

  @override
  String notifOvertimeDayAllowed(String name, String date) {
    return '$name allowed you overtime on $date – your time at the site counts as overtime';
  }

  @override
  String get userLogTitle => 'User history';

  @override
  String userLogTitleFor(String name) {
    return 'History: $name';
  }

  @override
  String get userLogSearch => 'Search by user or by who made the change';

  @override
  String get userLogNote =>
      'Every user added, registered, approved, changed, given a new password or deleted, and who did it. Recorded from 8 Nov 2026; changes from older app versions show \"Unknown\".';

  @override
  String get userLogEmpty => 'No changes recorded yet';

  @override
  String get userLogUnknownActor => 'Unknown (older app version)';

  @override
  String userLogRegistered(String target) {
    return '$target registered themselves (Create account)';
  }

  @override
  String userLogCreated(String actor, String target) {
    return '$actor added $target';
  }

  @override
  String userLogApproved(String actor, String target) {
    return '$actor approved $target';
  }

  @override
  String userLogRejected(String actor, String target) {
    return '$actor turned down $target';
  }

  @override
  String userLogUpdated(String actor, String target) {
    return '$actor changed $target';
  }

  @override
  String userLogDeleted(String actor, String target) {
    return '$actor deleted $target';
  }

  @override
  String userLogPasswordSet(String actor, String target) {
    return '$actor set a new password for $target';
  }

  @override
  String userLogHours(String h) {
    return '$h h';
  }

  @override
  String get userLogHistory => 'History';

  @override
  String get userLogFieldName => 'Name';

  @override
  String get userLogFieldEmail => 'Email';

  @override
  String get userLogFieldPhone => 'Phone';

  @override
  String get userLogFieldRole => 'Role';

  @override
  String get userLogFieldPosition => 'Job asked for';

  @override
  String get userLogFieldActive => 'Active';

  @override
  String get userLogFieldApproval => 'Approval';

  @override
  String get userLogFieldKam => 'KAM';

  @override
  String get userLogFieldManager => 'Direct manager';

  @override
  String get userLogFieldIsManager => 'Is a manager';

  @override
  String get userLogFieldSupervisor => 'Warehouse supervisor';

  @override
  String get userLogFieldOdooName => 'Odoo name';

  @override
  String get userLogFieldTarget => 'Monthly target';

  @override
  String get userLogFieldCompany => 'Company';

  @override
  String get userLogFieldSites => 'Work sites';

  @override
  String get userLogFieldOvertime => 'Overtime allowed';

  @override
  String get userLogFieldOvertimeMax => 'Most overtime a day';

  @override
  String get userLogFieldAttendance => 'Attendance required';

  @override
  String get userLogFieldLeaveSite => 'Allowed to leave the site';

  @override
  String get userLogFieldSchedule => 'Own work schedule';

  @override
  String get userLogFieldHome => 'Home location';

  @override
  String get userLogFieldJoining => 'Joining date';

  @override
  String get userLogFieldDepartment => 'Department';

  @override
  String get otFilterEveryone => 'Everyone';

  @override
  String otFilterAll(int n) {
    return 'Overtime ($n)';
  }

  @override
  String otFilterApproved(int n) {
    return 'Approved ($n)';
  }

  @override
  String otFilterPending(int n) {
    return 'Waiting for approval ($n)';
  }

  @override
  String otFilterRejected(int n) {
    return 'Not approved ($n)';
  }

  @override
  String get otSectionApproved => 'Overtime approved';

  @override
  String get otSectionPending => 'Overtime waiting for approval';

  @override
  String get otSectionRejected => 'Overtime not approved';

  @override
  String otSectionTotal(int n, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people',
      one: '1 person',
    );
    return '$_temp0 · $time';
  }

  @override
  String get otSectionEmpty => 'Nobody this month';

  @override
  String otDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get otStateApproved => 'Approved';

  @override
  String get otStatePending => 'Waiting for approval';

  @override
  String get otStateRejected => 'Not approved';

  @override
  String get reportOvertimePendingHours => 'Overtime waiting (hours)';

  @override
  String get reportOvertimeRejectedHours => 'Overtime not approved (hours)';

  @override
  String get reportOvertimeStatus => 'Overtime status';

  @override
  String get bottomTabs => 'Bottom tabs';

  @override
  String get bottomTabsHint =>
      'Choose up to 4 tabs for the bar at the bottom of the screen on phones. More is always the last tab. Drag to change the order.';

  @override
  String get bottomTabsYours => 'Your tabs';

  @override
  String get bottomTabsAdd => 'Add a tab';

  @override
  String get bottomTabsFull => '5 tabs is the most. Remove one to add another.';

  @override
  String get bottomTabsSaved => 'Bottom tabs saved';

  @override
  String get bottomTabsMoreFixed => 'Always the last tab';

  @override
  String get bottomTabsKeepOne => 'Keep at least one tab besides More.';

  @override
  String get bottomTabsPhonesOnly =>
      'Used on phones. On the web the side menu is used instead (Edit menu at its bottom).';

  @override
  String get clientTypeTags => 'Type';

  @override
  String get clientTypeTagsHelp => 'What the client is – pick at least one';

  @override
  String get pickClientType => 'Pick at least one type';

  @override
  String get phoneOrMobileRequired => 'Enter a phone or mobile number';

  @override
  String get clientLocationRequired =>
      'Set the location: Use my location, Pick on map or Paste Maps link';

  @override
  String get fillRequiredFields => 'Fill in the required fields marked *';

  @override
  String get settingMinOvertime => 'Shortest overtime';

  @override
  String get settingMinOvertimeHelp =>
      'Overtime shorter than this isn\'t counted or shown for approval; the time is kept as after hours';

  @override
  String get shortName => 'Short name';

  @override
  String shortNameHelp(String auto) {
    return 'Shown on the map filters. Leave empty to use $auto';
  }

  @override
  String get siteCompanyHelp =>
      'Picking this company on the maps shows only its sites';

  @override
  String get editCompany => 'Edit company';

  @override
  String get routeHistoryPickPerson =>
      'Tap a person to see their route history';

  @override
  String get routeHistoryAllPeople => 'Everyone';

  @override
  String get orgChart => 'Employee chart';

  @override
  String get orgChartTree => 'Show as a tree';

  @override
  String get orgChartList => 'Show as a list';

  @override
  String get orgChartReset => 'Back to the start';

  @override
  String get orgChartFoldAll => 'Fold all teams';

  @override
  String get orgChartUnfoldAll => 'Open all teams';

  @override
  String orgChartTeam(int direct, int total) {
    return '$direct report directly · $total in the team';
  }

  @override
  String orgChartAlsoUnder(String names) {
    return 'Also reports to: $names';
  }

  @override
  String get orgChartOpenUser => 'Open user';

  @override
  String get teamAlerts => 'Team follow-ups';

  @override
  String teamAlertsWaiting(int count) {
    return 'Waiting ($count)';
  }

  @override
  String teamAlertsHandled(int count) {
    return 'Handled ($count)';
  }

  @override
  String teamAlertsCardTitle(int count) {
    return 'Waiting for your action ($count)';
  }

  @override
  String get teamAlertsViewAll => 'View all';

  @override
  String alertLate(String time) {
    return 'Not checked in – work day started at $time';
  }

  @override
  String alertBreak(int minutes) {
    return 'Asked for a $minutes min break';
  }

  @override
  String get alertBreakAsked => 'asked for a break';

  @override
  String get alertEarlyCheckout => 'Asked to leave early';

  @override
  String get alertAbsence => 'Reported they won\'t come to work';

  @override
  String get alertWaitingForYou => 'Waiting for you';

  @override
  String alertSentUp(String names) {
    return 'Sent up to $names';
  }

  @override
  String get alertHandled => 'Handled';

  @override
  String get alertNoActionTaken => 'No action taken';

  @override
  String alertLevel(int level) {
    return 'Level $level';
  }

  @override
  String get alertActionTitle => 'Action taken';

  @override
  String get alertNotFound => 'This follow-up was not found';

  @override
  String get alertOpenRequest => 'Open the request';

  @override
  String get alertStepsTitle => 'Who was told';

  @override
  String get alertTopReached =>
      'Reached the top – there is nobody above to tell';

  @override
  String get alertDayOver => 'The day is over – no more reminders';

  @override
  String alertNextLevelAt(String time) {
    return 'If no action is recorded, the next level is told at $time';
  }

  @override
  String get alertOnlyTold =>
      'Only the people who were told can record the action.';

  @override
  String get alertWhatDone => 'What did you do?';

  @override
  String get alertTaken => 'Action taken';

  @override
  String get alertPickAction => 'Pick the action taken';

  @override
  String get alertNoteRequired => 'Write what was done';

  @override
  String get alertNoteLabel => 'Details (optional)';

  @override
  String get alertNoteNoAction => 'Why no action (optional)';

  @override
  String get alertSaved => 'Saved';

  @override
  String get alertDecideOnHome =>
      'To approve or reject the request itself, use its card on Home – that closes this follow-up too.';

  @override
  String get alertAutoApproved => 'The request was approved';

  @override
  String get alertAutoRejected => 'The request was rejected';

  @override
  String get alertAutoCancelled =>
      'The employee took the request back – nothing to do';

  @override
  String get presetCalled => 'Called the employee';

  @override
  String get presetToldInAdvance => 'They told me in advance';

  @override
  String get presetReminded => 'Reminded them';

  @override
  String get presetTalked => 'Talked to them';

  @override
  String get presetAskedDocument =>
      'Asked for a document (e.g. medical report)';

  @override
  String get presetToHr => 'Passed it to HR';

  @override
  String get presetApproved => 'Approved it';

  @override
  String get presetRejected => 'Rejected it';

  @override
  String get presetOther => 'Other';

  @override
  String notifTeamAlertFirst(String name, String time) {
    return '$name hasn\'t checked in yet – their work day started at $time. Tap to record the action taken.';
  }

  @override
  String notifTeamAlertEscalated(
    int minutes,
    String name,
    String what,
    String first,
  ) {
    return 'No action yet ($minutes min): $name – $what. $first was told first. Tap to take action.';
  }

  @override
  String get settingAlertEscalate => 'Follow-up escalation';

  @override
  String get settingAlertEscalateHelp =>
      'When an employee is late, asks for a break, asks to leave early or reports an absence, the people they report to are told. If none of them records an action within this time, the people above them are told, and so on up to the top.';

  @override
  String get alertNothingWaiting => 'Nothing here';

  @override
  String get alertAutoCheckedIn =>
      'Checked in – HR follows it up through attendance';

  @override
  String get alertLateClosesOnCheckIn =>
      'If they check in, this closes by itself and nobody above is told – HR follows up the late arrival through attendance.';

  @override
  String alertWaitingFor(String names) {
    return 'Waiting for $names';
  }

  @override
  String get extraRoles => 'Also has these roles';

  @override
  String get extraRolesHelp =>
      'Each extra role adds its pages, permissions and notices. The main role above decides Home, location tracking, attendance and who they report to.';

  @override
  String get siteKind => 'Type of place';

  @override
  String get siteKindOffice => 'Office';

  @override
  String get siteKindWarehouse => 'Warehouse';

  @override
  String get siteKindShowroom => 'Showroom';

  @override
  String get siteKindFactory => 'Factory';

  @override
  String get radiusSmallNote =>
      'Under 100 m the phone notices arriving at about 100 m; check-in still needs GPS within the radius.';

  @override
  String get registeredFrom => 'Registered from';

  @override
  String get registeredFromUnknown =>
      'Not recorded: registered before 12 Nov 2026 or from an older app version.';

  @override
  String registeredFromIp(String ip) {
    return 'IP address $ip';
  }

  @override
  String get registeredFromEmulator => 'Emulator / simulator, not a real phone';

  @override
  String registeredFromApp(String version) {
    return 'App $version';
  }

  @override
  String get registeredFromWeb => 'Web browser';

  @override
  String get employmentContract => 'Employment contract';

  @override
  String get contractNone => 'No contract uploaded yet.';

  @override
  String get contractUpload => 'Upload contract';

  @override
  String get contractReplace => 'Replace';

  @override
  String get contractOpen => 'Open';

  @override
  String contractUploadedOn(String date) {
    return 'Uploaded $date';
  }

  @override
  String get contractCardHint =>
      'Uploading a contract reads its salary and allowances into the payroll and locks them: only a new contract can change them.';

  @override
  String get contractReading => 'Reading the contract…';

  @override
  String contractReviewTitle(String name) {
    return 'Salary from the contract · $name';
  }

  @override
  String get contractReviewHint =>
      'Ticked amounts update the salary. Check them against the contract before saving.';

  @override
  String get contractNothingFound =>
      'No amounts could be read from this contract. Enter them below, or save just the file.';

  @override
  String get contractUnreadable =>
      'No text could be read from this file (photos and scanned pages are read only in the phone app). Enter the amounts below, or save just the file.';

  @override
  String contractTotalMismatch(String total, String parts) {
    return 'The contract\'s total ($total) doesn\'t match the amounts found ($parts).';
  }

  @override
  String get contractYearly => 'Written as a yearly amount, divided by 12';

  @override
  String get contractPercent => 'Percentage of the basic salary';

  @override
  String contractNow(String amount) {
    return 'Now $amount';
  }

  @override
  String get contractOthersReplace =>
      'Ticked other allowances replace the current ones.';

  @override
  String get contractAddOther => 'Add allowance';

  @override
  String get contractSaved => 'Contract saved and salary updated';

  @override
  String get contractSavedFileOnly => 'Contract saved';

  @override
  String get salaryFromContract => 'From the employment contract';

  @override
  String get salaryLockedHint =>
      'Locked amounts come from the employment contract. Upload a new contract to change them.';

  @override
  String get roleForkliftDriver => 'Forklift driver';

  @override
  String atTheSiteCount(int n) {
    return 'At the site ($n)';
  }

  @override
  String outsideTheSiteCount(int n) {
    return 'Outside the site ($n)';
  }

  @override
  String issueIdExpired(int n) {
    return 'ID expired ($n)';
  }

  @override
  String issueIdExpiring(int n) {
    return 'ID expiring soon ($n)';
  }

  @override
  String issueMissingDetails(int n) {
    return 'Details missing ($n)';
  }

  @override
  String issueNoSalary(int n) {
    return 'No salary ($n)';
  }

  @override
  String issueNoContract(int n) {
    return 'No contract ($n)';
  }

  @override
  String issueNoInsurance(int n) {
    return 'No health insurance ($n)';
  }

  @override
  String missingDetailsList(String items) {
    return 'Missing: $items';
  }

  @override
  String get contractColumn => 'Contract';

  @override
  String get idColumn => 'Iqama / ID';

  @override
  String get projects => 'Projects';

  @override
  String get addProject => 'Add project';

  @override
  String get editProject => 'Edit project';

  @override
  String get searchProjects => 'Search projects';

  @override
  String get ledByMe => 'Led by me';

  @override
  String get noProjectsYet => 'No projects yet.';

  @override
  String get noMatches => 'Nothing matches.';

  @override
  String get projectNotFound => 'This project no longer exists.';

  @override
  String get projectStageInitiated => 'Initiated';

  @override
  String get projectStageSamples => 'Samples submitted';

  @override
  String get projectStageApproved => 'Approved';

  @override
  String get projectStageRejected => 'Rejected';

  @override
  String get projectStage => 'Stage';

  @override
  String get projectDetails => 'Project';

  @override
  String get projectName => 'Project name';

  @override
  String get contractingCompany => 'Contracting company';

  @override
  String get projectLead => 'Project lead';

  @override
  String get change => 'Change';

  @override
  String get addedBy => 'Added by';

  @override
  String get projectLocation => 'Location';

  @override
  String get projectNoLocation => 'No location yet';

  @override
  String get projectLocationLater => 'Not set – it can be added later.';

  @override
  String get clearLocationButton => 'Remove location';

  @override
  String get designerAndContact => 'Designer and contact';

  @override
  String get designerAndContactOptional => 'Designer and contact (optional)';

  @override
  String get designerName => 'Designer name';

  @override
  String get designerPhone => 'Designer phone';

  @override
  String get designerEmail => 'Designer email';

  @override
  String get contactPhone => 'Contact phone';

  @override
  String get linkClients => 'Link clients';

  @override
  String get searchClients => 'Search clients';

  @override
  String get typeToSearchClients => 'Type a client\'s name to find it.';

  @override
  String get noClientsLinked => 'No clients linked yet.';

  @override
  String get clientNotYours => 'Another salesperson\'s client';

  @override
  String get materialsFromCollection => 'Materials from our collection';

  @override
  String get material => 'Material';

  @override
  String get addMaterial => 'Add material';

  @override
  String get materialProposed => 'Proposed';

  @override
  String get materialApproved => 'Approved';

  @override
  String get markApproved => 'Approve';

  @override
  String get markProposed => 'Back to proposed';

  @override
  String get noMaterialsYet => 'No materials yet.';

  @override
  String get materialsEmpty =>
      'No products yet – ask the sales manager to import them from Odoo.';

  @override
  String get materialsEmptyAdmin =>
      'No products yet – import them at Settings → Import → Products.';

  @override
  String get removedMaterial => 'Removed material';

  @override
  String get samplesSubmitted => 'Samples submitted';

  @override
  String get recordSamples => 'Record samples';

  @override
  String get otherSample => 'Other (describe)';

  @override
  String get sampleDescription => 'What was submitted';

  @override
  String get noSamplesYet => 'No samples submitted yet.';

  @override
  String get projectHistory => 'History';

  @override
  String get changeProjectLead => 'Change project lead';

  @override
  String get deleteProject => 'Delete project';

  @override
  String get deleteProjectBody =>
      'The project, its materials and samples are deleted. The clients stay.';

  @override
  String get chooseProjects => 'Choose projects';

  @override
  String get projectFilterHelp =>
      'Shows the clients linked to the chosen projects / stages.';

  @override
  String get noProjectsForClient => 'Not linked to any project.';

  @override
  String projectLeadIs(String name) {
    return 'Lead: $name';
  }

  @override
  String materialsCount(int count) {
    return '$count materials';
  }

  @override
  String samplesCount(int count) {
    return '$count samples';
  }

  @override
  String moveProjectToStage(String stage) {
    return 'Move to \"$stage\"?';
  }

  @override
  String projectMovedTo(String stage) {
    return 'Stage changed to $stage';
  }

  @override
  String deleteProjectQ(String name) {
    return 'Delete $name?';
  }

  @override
  String linkedClientsCount(int count) {
    return 'Clients ($count)';
  }

  @override
  String leadChanged(String from, String to) {
    return 'Lead: $from → $to';
  }

  @override
  String get importData => 'Import';

  @override
  String get importDataSubtitle =>
      'Clients, client locations and more from Odoo / Excel';

  @override
  String get importHubHelp =>
      'Pick what to import. Each import shows a preview of the changes before anything is saved.';

  @override
  String get importClientsSubtitle =>
      'Odoo contacts export (Excel / CSV): adds new clients and updates existing ones';

  @override
  String get importLocationsTitle => 'Client locations';

  @override
  String get importLocationsSubtitle =>
      'Client name (or Tax ID) + location: updates the locations of existing clients';

  @override
  String get importProducts => 'Products';

  @override
  String get designerOffice => 'Designer office';

  @override
  String get designerOffices => 'Designer offices';

  @override
  String get consultant => 'Consultant';

  @override
  String get consultants => 'Consultants';

  @override
  String get contractors => 'Contracting companies';

  @override
  String get addContractor => 'Add contracting company';

  @override
  String get addDesignerOffice => 'Add designer office';

  @override
  String get addConsultant => 'Add consultant';

  @override
  String get noContactsYet => 'No contacts yet';

  @override
  String get addContact => 'Add contact';

  @override
  String get editContact => 'Edit contact';

  @override
  String get contactName => 'Name';

  @override
  String get contactTitle => 'Job title / role';

  @override
  String get products => 'Products';

  @override
  String get searchProducts => 'Search products, colour codes, colours';

  @override
  String get noProductsYet =>
      'No products yet – the sales manager imports them from Odoo (Settings → Import → Products).';

  @override
  String get productsWithoutDecor => 'Accessories and other products';

  @override
  String get productPanels => 'Panels';

  @override
  String get productEdgeBands => 'Edge bands';

  @override
  String get productLaminates => 'Laminates';

  @override
  String get productSamples => 'Samples';

  @override
  String get productAccessories => 'Accessories';

  @override
  String get chooseDecor => 'Choose a decor';

  @override
  String get searchDecors => 'Colour code, colour or product';

  @override
  String get anyProductOfDecor => 'The decor (no specific product)';

  @override
  String get otherDecor => 'Other decor';

  @override
  String get importProductsSubtitle =>
      'Odoo \"Product Variant\" export (CSV / Excel): our collection by decor, with prices';

  @override
  String get productImportHelp =>
      'In Odoo: Sales → Products → Product Variants, select all, Export (CSV or Excel). Name is required; Color Code (= decor), Color, Sales Price and Unit of Measure are used; stock and Total Value are ignored. Add \"Internal Reference\" to the export so renamed products stay matched. Machines and test items are left out. Nothing is deleted.';

  @override
  String get productImportNoRef =>
      'This file has no Internal Reference column, so products are matched by name: a product renamed in Odoo will come in as a new one.';

  @override
  String get productImportNewList => 'New products';

  @override
  String get productImportUpdatedList => 'Changed products';

  @override
  String get productImportExcluded => 'Left out (machines, test items)';

  @override
  String get productImportDuplicates => 'Repeated rows (imported once)';

  @override
  String get productImportNotInFile => 'In the app but not in this file (kept)';

  @override
  String productImportNew(int count) {
    return '$count new';
  }

  @override
  String productImportUpdated(int count) {
    return '$count changed';
  }

  @override
  String productImportUnchanged(int count) {
    return '$count unchanged';
  }

  @override
  String decorsCount(int count) {
    return '$count decors';
  }

  @override
  String productsCount(int count) {
    return '$count products';
  }

  @override
  String productImportSave(int count) {
    return 'Save $count products';
  }

  @override
  String productImportDone(int added, int updated) {
    return 'Products imported: $added new, $updated changed';
  }

  @override
  String get selectClientsToPlan =>
      'Select several clients to add to your plan';

  @override
  String get planSelectedOwnHint =>
      'They go on your plan for that day and wait for your KAM\'s approval.';

  @override
  String get recentProjects => 'Latest projects';

  @override
  String viewAllCount(int count) {
    return 'View all ($count)';
  }

  @override
  String get kamTeamColumn => 'Team visits + calls';

  @override
  String kamTeamMembers(int count) {
    return '$count members';
  }

  @override
  String get trackedLive => 'Tracked live';

  @override
  String get notTrackedLive => 'Not tracked';

  @override
  String get notTrackedLiveRecorded =>
      'Not tracked live · GPS recorded for attendance';

  @override
  String get trackingSetForPerson =>
      'Set for this person (not the role\'s default)';

  @override
  String get trackLiveLocation => 'Track live location';

  @override
  String get trackingRoleDefaultOn => 'On, like everyone with this role';

  @override
  String get trackingRoleDefaultOff => 'Off, like everyone with this role';

  @override
  String get trackingTurnedOnForPerson =>
      'Turned on for this person (their role isn\'t tracked)';

  @override
  String get trackingTurnedOffForPerson =>
      'Turned off for this person (their role is tracked)';

  @override
  String get notTrackedHelp =>
      'Their location isn\'t shared. Their phone needs the app open once after this change.';

  @override
  String get notTrackedRecordedHelp =>
      'Not shared live. If they check attendance, their GPS is still recorded 08:00–18:00 for the attendance checks.';

  @override
  String get trackingOnForPersonHelp =>
      'Shown on Live tracking and Route history like the sales team; their phone asks for location \"all the time\" and shares it in the hours below. Tracking problems and unanswered phones are reported to the sales managers.';

  @override
  String get trackingBackToRole => 'Back to the role\'s default';

  @override
  String get liveLocationTracking => 'Live location tracking';

  @override
  String clientBreakdownTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$_temp0 · by type and tag';
  }

  @override
  String get noTag => 'No tag';

  @override
  String get leaveNotesLabel => 'Notes (optional)';

  @override
  String get leaveNotesHelp =>
      'The employee, the next approvers (e.g. HR) and the people informed will see this note.';

  @override
  String get leaveEarlierNotes => 'Notes from earlier approvals';

  @override
  String leaveNoteFrom(String name, String note) {
    return 'Note from $name: “$note”';
  }

  @override
  String get clientBreakdownShow => 'Types & tags';

  @override
  String get clientBreakdownHide => 'Hide the legend';

  @override
  String get alsoVisitedBy => 'Also visited by';

  @override
  String get addVisitor => 'Ask someone to visit';

  @override
  String get allLocations => 'All locations';

  @override
  String get visitorLocationsGone => 'Its locations were removed';

  @override
  String visitingForOwner(String owner) {
    return 'You visit this client for $owner';
  }

  @override
  String get visitorHelp =>
      'They see only the ticked locations of this client, can check in, log calls and record catalogs there. The visits count for them, and the client\'s salesperson is told. The client stays with its salesperson.';

  @override
  String addToPlanOfToday(String name) {
    return 'Add to $name\'s plan today';
  }

  @override
  String addedToPlanOf(String name) {
    return 'Added to $name\'s plan for today';
  }

  @override
  String notifClientVisitAssigned(String name, String client, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count locations',
      one: '1 location',
    );
    return '$name asked you to visit $client ($_temp0)';
  }

  @override
  String notifClientVisitAssignedAll(String name, String client) {
    return '$name asked you to visit $client';
  }

  @override
  String notifClientVisitedByOther(String name, String client) {
    return '$name visited your client $client';
  }

  @override
  String notifClientCalledByOther(String name, String client) {
    return '$name called your client $client';
  }

  @override
  String get visitorLinkedClients => 'Linked companies and showrooms';

  @override
  String locationsCount(int count) {
    return '$count locations';
  }

  @override
  String get locationName => 'Name (optional)';

  @override
  String get locationNameHelp =>
      'To tell places apart, e.g. \"Olaya showroom\"';

  @override
  String visitedByPeople(String names) {
    return 'Visited by $names';
  }

  @override
  String get askToVisit => 'Ask to visit';

  @override
  String askToVisitSummary(int clients, int locations) {
    String _temp0 = intl.Intl.pluralLogic(
      clients,
      locale: localeName,
      other: '$clients clients',
      one: '1 client',
    );
    String _temp1 = intl.Intl.pluralLogic(
      locations,
      locale: localeName,
      other: '$locations locations',
      one: '1 location',
    );
    return '$_temp0 · $_temp1 picked';
  }

  @override
  String askToVisitSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$_temp0 left out: you can\'t assign visitors for them';
  }

  @override
  String askToVisitOwnSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of them are',
      one: '1 of them is',
    );
    return '$_temp0 already theirs and stay as they are';
  }

  @override
  String get askToVisitNotAllowed =>
      'You can\'t assign visitors for these clients';

  @override
  String askToVisitDone(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$name now visits $_temp0';
  }

  @override
  String get endOvertime => 'End overtime';

  @override
  String get checkOutLastJob =>
      'left the last job (overtime away from the site)';

  @override
  String fieldOvertimeQuestion(String time) {
    return 'Your shift ended at $time – still working?';
  }

  @override
  String fieldOvertimeConfirmHelp(String time) {
    return 'You\'re not at home, so your overtime from $time is being recorded. Confirm you\'re working, and tap \"End overtime\" when you finish. The drive home doesn\'t count.';
  }

  @override
  String fieldOvertimeStartHelp(String time) {
    return 'Working away from the site? Start overtime – it counts from $time until you tap \"End overtime\". Set your home location so the app can end it when you get home.';
  }

  @override
  String get imWorking => 'Yes, I\'m working';

  @override
  String get notWorking => 'I\'m not working';

  @override
  String fieldOvertimeRunning(String time) {
    return 'Overtime away from the site since $time – tap \"End overtime\" when you finish';
  }

  @override
  String notifFieldOvertime(String name, String time) {
    return '$name is still working away from the site after the end of the shift ($time) – overtime is recorded';
  }

  @override
  String notifFieldOvertimeAsk(String time) {
    return 'Your shift ended at $time and you\'re not at home – your overtime is being recorded. Confirm you\'re working.';
  }

  @override
  String notifFieldOvertimeStartAsk(String time) {
    return 'Your shift ended at $time. Still working? Start overtime in the app.';
  }

  @override
  String get fieldOvertimeNotConfirmed =>
      'Away from the site · not confirmed by them – check Route history before approving';

  @override
  String get fieldOvertimeConfirmed => 'Away from the site · confirmed by them';

  @override
  String get workFromHome => 'Work from home';

  @override
  String wfhCounts(String ratio) {
    return 'Every $ratio work days from home use 1 day of annual leave';
  }

  @override
  String get wfhNote =>
      'Employees working from home must be available on Microsoft Teams from 8:00 AM to 5:00 PM every day and have an internet connection at all times.';

  @override
  String wfhDaysCount(String workDays, String days) {
    return '$workDays work days from home = $days days of annual leave';
  }

  @override
  String get wfhRatioTitle => 'Work from home';

  @override
  String wfhRatioValue(String ratio) {
    return '$ratio work days from home = 1 day of annual leave';
  }

  @override
  String get wfhRatioLabel => 'Work days from home per annual leave day';

  @override
  String get wfhRatioHelp =>
      'E.g. 2: two days working from home use one day of annual leave. Applies to requests sent after the change.';

  @override
  String get wfhRatioRange => 'Between 1 and 10';

  @override
  String get dayWorkingFromHome => 'Working from home · On leave';

  @override
  String get wfhLegend => 'Working from home';

  @override
  String wfhDaysInMonth(int count) {
    return '$count of them from home';
  }

  @override
  String get clientBreakdownHeading => 'Clients by type and tag';

  @override
  String clientBreakdownWho(int count, String who) {
    return '$count clients · $who';
  }

  @override
  String get askToVisitAddToPlan => 'Also add to their plan';

  @override
  String askToVisitPlanned(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count added',
      one: '1 added',
    );
    return '$_temp0 to $name\'s plan';
  }

  @override
  String get visitsCalendar => 'Visits calendar';

  @override
  String get visitKind => 'Visit';

  @override
  String calVisitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '1 visit',
    );
    return '$_temp0';
  }

  @override
  String calCallsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calls',
      one: '1 call',
    );
    return '$_temp0';
  }

  @override
  String calTargetLine(int done, int target) {
    return '$done of $target target';
  }

  @override
  String calFieldDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in the field',
      one: '1 day in the field',
    );
    return '$_temp0';
  }

  @override
  String calClientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clients',
      one: '1 client',
    );
    return '$_temp0';
  }

  @override
  String get kamMeetings => 'KAM meetings';

  @override
  String get kamMeeting => 'Meeting';

  @override
  String get kamMeetingsTab => 'Meetings';

  @override
  String get kamTasksTab => 'Tasks';

  @override
  String get kamMyTasksTab => 'My tasks';

  @override
  String get kamNewMeeting => 'New meeting';

  @override
  String get kamEditMeeting => 'Edit meeting';

  @override
  String get kamAllKams => 'All KAMs';

  @override
  String get kamLabel => 'Key account manager';

  @override
  String get kamPickKam => 'Choose the KAM';

  @override
  String get kamMeetingTime => 'Meeting time';

  @override
  String get kamConclusion => 'Meeting conclusion';

  @override
  String get kamConclusionHelp =>
      'What was discussed and agreed. Can be added after the meeting.';

  @override
  String get kamNoConclusion => 'No conclusion written yet.';

  @override
  String get kamTaskHint => 'Task for the KAM';

  @override
  String get kamTaskAddDue => 'Due date (optional)';

  @override
  String get kamTaskNoDue => 'No due date';

  @override
  String get kamTaskAlreadyDone => 'Done already';

  @override
  String get kamTaskRemove => 'Remove task';

  @override
  String get kamAddTask => 'Add task';

  @override
  String get kamTaskMarkDone => 'Mark as done';

  @override
  String get kamTaskComment => 'Comment';

  @override
  String get kamTaskCommentHelp => 'Required: what was done and the result.';

  @override
  String get kamTaskCommentRequired => 'Write a comment to mark it done';

  @override
  String get kamTaskDoneSaved => 'Task marked as done';

  @override
  String get kamTaskReopen => 'Open again';

  @override
  String get kamMeetingUpcoming => 'Upcoming meeting';

  @override
  String get kamUpcoming => 'Upcoming';

  @override
  String get kamNoMeetings => 'No meetings yet.';

  @override
  String get kamNoMeetingsManager =>
      'No meetings yet. Tap \"New meeting\" to set one.';

  @override
  String get kamNoTasks => 'No tasks.';

  @override
  String get kamNoOpenTasks => 'No open tasks.';

  @override
  String get kamMeetingNotFound =>
      'This meeting was deleted or you can\'t open it.';

  @override
  String get kamDeleteMeeting => 'Delete meeting?';

  @override
  String kamTaskOverdue(String date) {
    return 'Overdue since $date';
  }

  @override
  String kamTaskDue(String date) {
    return 'Due $date';
  }

  @override
  String kamTaskDoneOn(String date) {
    return 'Done $date';
  }

  @override
  String kamMeetingBy(String name) {
    return 'Set by $name';
  }

  @override
  String kamTasksDoneOf(int done, int total) {
    return '$done of $total done';
  }

  @override
  String kamOpenTasks(int count) {
    return 'Open tasks ($count)';
  }

  @override
  String kamAllTasks(int count) {
    return 'All ($count)';
  }

  @override
  String kamUpcomingMeetings(int count) {
    return 'Upcoming ($count)';
  }

  @override
  String kamPastMeetings(int count) {
    return 'Past meetings ($count)';
  }

  @override
  String kamDeleteMeetingConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: 'task',
    );
    return 'The meeting and its $_temp0 will be deleted.';
  }

  @override
  String notifKamMeeting(String name, String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' with $count tasks',
      one: ' with 1 task',
      zero: '',
    );
    return '$name set a meeting with you on $day$_temp0';
  }

  @override
  String notifKamTasksAdded(String name, int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: 'a task',
    );
    return '$name added $_temp0 to your meeting of $day';
  }

  @override
  String notifKamTaskDone(String name, String task, String comment) {
    return '$name finished “$task”: “$comment”';
  }

  @override
  String get overtimeRecordedKind => 'Record staying late';

  @override
  String get overtimeAssignedKind => 'Assign hours (drivers)';

  @override
  String get overtimeRecordedHelp =>
      'The time they stay after the end of the day is recorded as overtime and waits for approval.';

  @override
  String get overtimeAssignedHelp =>
      'Only drivers. The hours you give are their overtime for that day, approved at once and counted even without a check-in. Staying late that day is not recorded as overtime.';

  @override
  String get overtimeAssignedHoursLabel => 'Overtime hours';

  @override
  String overtimeAssignedHours(String hours) {
    return 'Assigned: $hours';
  }

  @override
  String overtimeAssignedToday(String name, String hours) {
    return '$name gave you $hours of overtime today – staying late isn\'t recorded as overtime';
  }

  @override
  String notifOvertimeAssigned(String name, String date, String hours) {
    return '$name gave you $hours of overtime on $date – staying late that day isn\'t recorded as overtime';
  }

  @override
  String get announcements => 'Announcements';

  @override
  String get announcement => 'Announcement';

  @override
  String get announcementNew => 'New announcement';

  @override
  String get announcementTitle => 'Title';

  @override
  String get announcementMessage => 'Message';

  @override
  String get announcementMustRead => 'Must be read';

  @override
  String get announcementMustReadHelp =>
      'Covers the app until the person scrolls to the end and presses \"I have read this\"';

  @override
  String get announcementOptionalHelp =>
      'Shown once as a pop-up; the person can close it';

  @override
  String get announcementPhonesNote =>
      'Phones get a push notification now; the pop-up appears on phones once they have the next app update. On the website it appears right away.';

  @override
  String announcementSendTo(int count) {
    return 'To everyone ($count people)';
  }

  @override
  String announcementConfirm(int count) {
    return 'Send this announcement to $count people? It can\'t be changed after it\'s sent.';
  }

  @override
  String announcementSent(int count) {
    return 'Sent to $count people';
  }

  @override
  String announcementReadBy(int read, int total) {
    return 'Read by $read of $total';
  }

  @override
  String get announcementRead => 'Read';

  @override
  String get announcementNotRead => 'Not read yet';

  @override
  String get announcementNone => 'No announcements sent yet';

  @override
  String announcementFrom(String name) {
    return 'Announcement from $name';
  }

  @override
  String get announcementIHaveRead => 'I have read this';

  @override
  String get announcementScrollHint => 'Scroll to the end to continue';

  @override
  String announcementsWaiting(int count) {
    return '$count to read';
  }

  @override
  String get announcementDeleteTitle => 'Delete announcement?';

  @override
  String get announcementDeleteBody =>
      'People who haven\'t read it yet won\'t see it any more.';

  @override
  String get announcementSendToLabel => 'Send to';

  @override
  String get announcementPeople => 'People';

  @override
  String announcementRecipientCount(int count) {
    return '$count people will get it';
  }

  @override
  String announcementToEveryone(int count) {
    return 'Everyone ($count people)';
  }

  @override
  String announcementToDepartments(String departments, int count) {
    return '$departments ($count people)';
  }

  @override
  String announcementToPeople(String names) {
    return '$names';
  }

  @override
  String get announcementEnglish => 'English';

  @override
  String get announcementArabic => 'Arabic';

  @override
  String get announcementLanguageHelp =>
      'Write it in English, Arabic or both. Each person gets the language their phone / app is set to; if you write only one language, everyone gets that one.';

  @override
  String get announcementNoText =>
      'Write the title and message in at least one language';

  @override
  String announcementPushed(int sent, int people) {
    return 'Push delivered to $sent phones of $people people';
  }

  @override
  String announcementNoPhone(int count) {
    return '$count not reached by push – they see it when they open the app';
  }

  @override
  String get announcementNoPhoneTag => 'No phone reached';

  @override
  String get announcementPushPending => 'Sending the push…';

  @override
  String announcementRemind(int count) {
    return 'Remind the $count who haven\'t read';
  }

  @override
  String announcementRemindConfirm(int count) {
    return 'Send the announcement again to the $count people who haven\'t read it?';
  }

  @override
  String get announcementReminderSent => 'Reminder sent';

  @override
  String announcementReminders(int count, String date) {
    return 'Reminders sent: $count · last $date';
  }

  @override
  String get changeLeave => 'Change leave';

  @override
  String get changeLeaveHelp =>
      'Correct this approved leave. The balance is worked out again from the new type, dates and days. The employee is told.';

  @override
  String get changeLeaveReason => 'Reason for the change (required)';

  @override
  String get cancelApprovedLeave => 'Cancel this leave';

  @override
  String get cancelApprovedLeaveHelp =>
      'The leave stops counting: its days go back to the balance and it no longer shows as leave on attendance. It stays on record as cancelled, and the employee is told.';

  @override
  String get leaveChangesTitle => 'Changes after approval';

  @override
  String leaveChangedBy(String name) {
    return 'Changed by $name';
  }

  @override
  String leaveCancelledBy(String name) {
    return 'Cancelled by $name';
  }

  @override
  String leaveWasBefore(String before) {
    return 'Was: $before';
  }

  @override
  String get absenceLeaveChangeThere =>
      'This leave was made from a reported absence – change it on the absence page.';

  @override
  String notifLeaveChangedByHr(String name) {
    return '$name changed your approved leave';
  }

  @override
  String notifLeaveCancelledByHr(String name) {
    return '$name cancelled your approved leave';
  }

  @override
  String get changeAbsenceDecision => 'Change the decision';

  @override
  String get absenceChangeWarning =>
      'This replaces the earlier decision (and the leave made from it). The employee is told.';

  @override
  String get absenceEarlierDecisions => 'Earlier decisions';

  @override
  String absenceChangedBy(String name, String time) {
    return 'Changed by $name $time';
  }

  @override
  String get absenceWeather => 'Weather / roads';

  @override
  String get asExcusedLeave => 'excused (not deducted)';

  @override
  String get loansTab => 'Advances & loans';

  @override
  String get loanKindAdvance => 'Salary advance';

  @override
  String get loanKindLoan => 'Loan';

  @override
  String get loanKindOther => 'Other payment';

  @override
  String get loanStatusPending => 'Waiting for GM approval';

  @override
  String get loanStatusRejected => 'Rejected by the GM';

  @override
  String get loanStatusCancelled => 'Cancelled';

  @override
  String get loanPaidOff => 'Paid off';

  @override
  String get loanFilterActive => 'Being repaid';

  @override
  String get loanFilterClosed => 'Rejected / cancelled';

  @override
  String loanRemaining(String amount) {
    return 'Remaining $amount SAR';
  }

  @override
  String loanRepaid(String amount) {
    return 'Repaid $amount SAR';
  }

  @override
  String loanPaymentsRange(int count, String from, String to) {
    return '$count payments · $from – $to';
  }

  @override
  String loanDueInMonth(String month, String amount) {
    return 'Deducted in $month: $amount SAR';
  }

  @override
  String loanOutstanding(String amount) {
    return 'Still to repay: $amount SAR';
  }

  @override
  String get noLoans => 'No advances or loans';

  @override
  String loansWaitingForYou(int count) {
    return 'Advances & loans to approve ($count)';
  }

  @override
  String get loanApproveTitle => 'Approve this advance / loan?';

  @override
  String get loanRejectTitle => 'Reject this advance / loan?';

  @override
  String get loanCancelTitle => 'Cancel this advance / loan?';

  @override
  String get loanCancelBody =>
      'Nothing more will be deducted; it stays on record.';

  @override
  String get loanCancel => 'Cancel advance / loan';

  @override
  String get loanDeleteTitle => 'Delete this advance / loan?';

  @override
  String get loanNothingDeducted =>
      'Nothing is deducted until a GM approves it.';

  @override
  String get loanNotOwnApproval =>
      'Another GM approves your own advance / loan.';

  @override
  String get loanReason => 'Reason';

  @override
  String get loanReasonHint => 'e.g. Rent, car repair (optional)';

  @override
  String get loanDateGiven => 'Date given';

  @override
  String get loanProgress => 'Repayment';

  @override
  String get loanSchedule => 'Repayment schedule';

  @override
  String get loanDeducted => 'Deducted';

  @override
  String get loanThisMonth => 'This month\'s payroll';

  @override
  String get loanUpcoming => 'Upcoming';

  @override
  String loanScheduleTotal(String total, String amount) {
    return 'Payments total $total of $amount SAR';
  }

  @override
  String loanScheduleOff(String diff) {
    return '$diff SAR off';
  }

  @override
  String get loanHistory => 'History';

  @override
  String loanLogCreated(String name) {
    return 'Recorded by $name';
  }

  @override
  String loanLogChanged(String name) {
    return 'Changed by $name';
  }

  @override
  String loanLogApproved(String name) {
    return 'Approved by $name';
  }

  @override
  String loanLogRejected(String name) {
    return 'Rejected by $name';
  }

  @override
  String loanLogCancelled(String name) {
    return 'Cancelled by $name';
  }

  @override
  String get newLoan => 'New advance / loan';

  @override
  String get editLoan => 'Edit advance / loan';

  @override
  String loanMonthlySalary(String amount) {
    return 'Monthly salary $amount SAR';
  }

  @override
  String loanOtherOpen(String amount) {
    return 'Other advances / loans still open: $amount SAR';
  }

  @override
  String get loanAmountLabel => 'Amount given (SAR)';

  @override
  String get loanStartMonth => 'First deduction';

  @override
  String get loanPaymentsCount => 'Number of payments';

  @override
  String get loanSplitEqually => 'Split equally';

  @override
  String get loanAddPayment => 'Add a payment';

  @override
  String get loanProblemNoAmount => 'Enter the amount';

  @override
  String get loanProblemNoInstallments => 'Add at least one payment';

  @override
  String get loanProblemZero => 'Every payment needs an amount';

  @override
  String get loanProblemSameMonth => 'Two payments in the same month';

  @override
  String get loanProblemTotal => 'The payments must add up to the amount';

  @override
  String get loanNeedsApproval =>
      'A GM must approve it before anything is deducted from the salary.';

  @override
  String get loanChangeNeedsApproval =>
      'Saving a change sends it back to a GM for approval; deductions stop until then.';

  @override
  String notifLoanRequested(
    String name,
    String employee,
    String kind,
    String amount,
  ) {
    return '$name asks you to approve $employee\'s $kind of $amount SAR';
  }

  @override
  String notifLoanApproved(
    String name,
    String employee,
    String kind,
    String amount,
  ) {
    return '$name approved $employee\'s $kind of $amount SAR';
  }

  @override
  String notifLoanRejected(
    String name,
    String employee,
    String kind,
    String amount,
  ) {
    return '$name rejected $employee\'s $kind of $amount SAR';
  }

  @override
  String get archivedUsers => 'Archived';

  @override
  String get archivedUser => 'Archived';

  @override
  String get archiveUser => 'Archive user';

  @override
  String get restoreUser => 'Restore from archive';

  @override
  String archiveUserTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get archiveUserBody =>
      'For someone who left the company. The account is deactivated (they can\'t sign in) and they no longer show anywhere in the app, the Users list included — only under its \"Archived\" chip. Their visits, attendance, leave and other records stay in the history. You can restore them later.';

  @override
  String restoreUserTitle(String name) {
    return 'Restore $name?';
  }

  @override
  String get restoreUserBody =>
      'They come back to the Users list, still inactive. Switch Active on and save if they should use the app again.';

  @override
  String get userArchived => 'User archived';

  @override
  String get userRestored => 'User restored – still inactive';

  @override
  String archivedOn(String date) {
    return 'Archived on $date';
  }

  @override
  String archivedByName(String name) {
    return 'by $name';
  }

  @override
  String get archivedUserNote => 'Restore to change Active';

  @override
  String userLogArchived(String actor, String target) {
    return '$actor archived $target';
  }

  @override
  String userLogRestored(String actor, String target) {
    return '$actor restored $target from the archive';
  }

  @override
  String get odooPage => 'Odoo';

  @override
  String get odooReadOnlyNote =>
      'Read only: nothing is changed in Odoo or in the CRM';

  @override
  String get odooMatchRules =>
      'Matched in this order: Name → Tax ID → CR → Phone. When a step finds several clients, the next step chooses among them.';

  @override
  String get odooCheckNow => 'Check matches';

  @override
  String get odooChecking => 'Reading Odoo and the CRM clients…';

  @override
  String get odooNoReport =>
      'No check yet. Read the Odoo contacts and match them with the CRM clients.';

  @override
  String odooLastChecked(String when) {
    return 'Last checked $when';
  }

  @override
  String odooFailed(String error) {
    return 'Couldn\'t read Odoo: $error';
  }

  @override
  String get odooContacts => 'Odoo contacts';

  @override
  String get odooCrmClients => 'CRM clients';

  @override
  String odooCompared(int total) {
    return 'Compared (of $total in Odoo)';
  }

  @override
  String get odooAllClients => 'All clients';

  @override
  String get odooMatched => 'Matched';

  @override
  String get odooSeveral => 'Several possible';

  @override
  String get odooNotMatched => 'Not matched';

  @override
  String get odooCustomers => 'of them customers';

  @override
  String get odooMatchedBySeveral => 'matched by more than one Odoo contact';

  @override
  String odooLeftOut(int archived, int oldCompany, int children) {
    return 'Left out: $archived archived, $oldCompany of \"DONT USE - SC\", $children child contacts';
  }

  @override
  String get odooStepName => 'Name';

  @override
  String get odooStepVat => 'Tax ID';

  @override
  String get odooStepCr => 'CR';

  @override
  String get odooStepPhone => 'Phone';

  @override
  String get odooFilterDifferences => 'Different Tax ID / CR';

  @override
  String odooTabMatched(int n) {
    return 'Matched ($n)';
  }

  @override
  String odooTabSeveral(int n) {
    return 'Several possible ($n)';
  }

  @override
  String odooTabOdooOnly(int n) {
    return 'In Odoo, not in the CRM ($n)';
  }

  @override
  String odooTabCrmOnly(int n) {
    return 'In the CRM, not in Odoo ($n)';
  }

  @override
  String odooMatchedBy(String steps) {
    return 'Matched by $steps';
  }

  @override
  String odooDiffers(String what) {
    return '$what differs';
  }

  @override
  String odooSharedWith(int n) {
    return '+$n other Odoo contacts on this client';
  }

  @override
  String odooPossible(int n) {
    return '$n possible clients';
  }

  @override
  String get odooNotCustomer => 'Not a customer in Odoo';

  @override
  String odooShowingFirst(int shown, int total) {
    return 'Showing $shown of $total. Search to narrow.';
  }

  @override
  String get odooSearch => 'Search name, Tax ID, CR, phone';

  @override
  String get odooSourceManual => 'Added in the app';

  @override
  String get odooSourceImport => 'Imported';

  @override
  String get odooHidden => 'Hidden';

  @override
  String odooBalanceAfter(String amount) {
    return 'Balance $amount';
  }

  @override
  String get odooByDecor => 'By decor';

  @override
  String get odooByMonth => 'By month';

  @override
  String get odooByProduct => 'By product';

  @override
  String get odooClientTile => 'Odoo: quotations, orders, statement';

  @override
  String get odooClientTileSubtitle => 'Visible only to you for now';

  @override
  String odooClosingBalance(String amount) {
    return 'Closing balance $amount';
  }

  @override
  String get odooColBalance => 'Balance';

  @override
  String get odooColCredit => 'Credit';

  @override
  String get odooColDate => 'Date';

  @override
  String get odooColDebit => 'Debit';

  @override
  String get odooColDue => 'Due';

  @override
  String get odooColEntry => 'Entry';

  @override
  String get odooColLabel => 'Description';

  @override
  String get odooColOpen => 'Open';

  @override
  String get odooCompany => 'Company';

  @override
  String odooContactsLinked(String names) {
    return 'Odoo contact: $names';
  }

  @override
  String get odooCopied => 'Copied';

  @override
  String get odooCopy => 'Copy';

  @override
  String get odooCreditLimit => 'Credit limit';

  @override
  String odooCreditTotal(String amount) {
    return 'Credit $amount';
  }

  @override
  String get odooCustomDates => 'Choose dates';

  @override
  String odooCustomerRef(String ref) {
    return 'Customer reference: $ref';
  }

  @override
  String odooDebitTotal(String amount) {
    return 'Debit $amount';
  }

  @override
  String get odooDecor => 'Decor';

  @override
  String get odooDelivered => 'Delivered';

  @override
  String odooDeliveredQty(String qty) {
    return '$qty delivered';
  }

  @override
  String odooDiscount(String pct) {
    return '$pct% discount';
  }

  @override
  String get odooDue => 'Due';

  @override
  String odooDueOn(String date) {
    return 'due $date';
  }

  @override
  String get odooEmptyQuotation => 'Empty';

  @override
  String get odooInvoiced => 'Invoiced';

  @override
  String get odooLast12Months => 'Last 12 months';

  @override
  String get odooLastOrder => 'Last order';

  @override
  String odooLastSold(String date) {
    return 'last $date';
  }

  @override
  String get odooLines => 'Lines';

  @override
  String get odooLinksNotSaved =>
      'Not saved yet. Saving links each matched CRM client to its Odoo contact(s); nothing changes in Odoo or on the clients.';

  @override
  String odooLinksSaved(int n) {
    return 'Odoo ids saved for $n clients';
  }

  @override
  String odooLinksSavedAt(int n, String when) {
    return '$n clients linked $when';
  }

  @override
  String get odooLinksTitle => 'Odoo ids of the matched clients';

  @override
  String get odooNoDecor => 'No decor (accessories)';

  @override
  String get odooNoEntries => 'No entries';

  @override
  String get odooNoOrders => 'No sales orders';

  @override
  String get odooNoQuotations => 'No quotations';

  @override
  String get odooNoSales => 'No sales';

  @override
  String get odooNotDelivered => 'Not delivered';

  @override
  String get odooNotLinked =>
      'This client isn\'t linked to Odoo yet. Check the matches on the Odoo page and save the Odoo ids.';

  @override
  String odooOpenAmount(String amount) {
    return 'open $amount';
  }

  @override
  String get odooOpenItemsOnly => 'Open items only';

  @override
  String odooOpenTotal(String amount) {
    return 'Open $amount';
  }

  @override
  String odooOpeningBalance(String amount) {
    return 'Opening balance $amount';
  }

  @override
  String odooOrdersCount(int n) {
    return '$n orders';
  }

  @override
  String get odooOverdue => 'Overdue';

  @override
  String get odooPartlyDelivered => 'Partly delivered';

  @override
  String get odooPaymentTerms => 'Payment terms';

  @override
  String odooProductsCount(int n) {
    return '$n products';
  }

  @override
  String get odooReadAgain => 'Read again from Odoo';

  @override
  String odooReadAt(String when) {
    return 'Read from Odoo $when';
  }

  @override
  String get odooReadingClient => 'Reading this client from Odoo…';

  @override
  String odooSalesTotal(String amount) {
    return 'Sales $amount (excl. VAT)';
  }

  @override
  String get odooSalesUntaxed => 'Sales (excl. VAT)';

  @override
  String get odooSaveLinks => 'Save Odoo ids';

  @override
  String odooSaveLinksConfirm(int n) {
    return 'Link $n CRM clients to their Odoo contacts? Nothing changes in Odoo or on the clients; you can run it again after a new check.';
  }

  @override
  String get odooSearchOrders => 'Search order number, product';

  @override
  String get odooSearchProducts => 'Search product, code, colour';

  @override
  String odooShowCancelled(int n) {
    return 'Cancelled ($n)';
  }

  @override
  String odooShowEmptyQuotations(int n) {
    return 'Empty quotations ($n)';
  }

  @override
  String get odooStateCancelled => 'Cancelled';

  @override
  String get odooStateOrder => 'Sales order';

  @override
  String get odooStateQuotation => 'Quotation';

  @override
  String get odooStateSent => 'Quotation sent';

  @override
  String odooTabOrders(int n) {
    return 'Sales orders ($n)';
  }

  @override
  String odooTabQuotations(int n) {
    return 'Quotations ($n)';
  }

  @override
  String get odooTabSalesHistory => 'Sales history';

  @override
  String get odooTabStatement => 'Statement';

  @override
  String get odooThisYear => 'This year';

  @override
  String get odooToInvoice => 'To invoice';

  @override
  String odooToInvoiceCount(int n) {
    return 'To invoice ($n)';
  }

  @override
  String get odooTotal => 'Total';

  @override
  String get odooUntaxed => 'Untaxed';

  @override
  String get odooUpselling => 'Upselling';

  @override
  String odooValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get odooVat => 'VAT';

  @override
  String get odooWebhookHelp =>
      'In Odoo, an automation rule on sales orders, invoices and payments (on create and update) with the action \"Send Webhook Notification\" to this address tells the CRM which client changed. Keep the address secret.';

  @override
  String get odooWebhookNone => 'Nothing received yet';

  @override
  String odooWebhookReceived(String model, int n, String when) {
    return '$n received, last $when ($model)';
  }

  @override
  String get odooWebhookShow => 'Show address';

  @override
  String get odooWebhookTitle => 'Updates from Odoo (webhook)';

  @override
  String get odooColItem => 'Item description';

  @override
  String get odooColQty => 'Quantity';

  @override
  String get odooColPrice => 'Price';

  @override
  String get odooColDiscount => 'Discount';

  @override
  String get odooColTotalValue => 'Total value';

  @override
  String get odooSharePdf => 'Share PDF';

  @override
  String get odooNoPdfYet =>
      'Odoo has no PDF link for this one yet: it appears once it\'s shared or sent from Odoo.';

  @override
  String get odooStatementPdf => 'Statement PDF';

  @override
  String get odooStJournal => 'Journal';

  @override
  String get odooStDueDate => 'Due date';

  @override
  String get odooStMatching => 'Matching';

  @override
  String get odooStTaxId => 'VAT No.';

  @override
  String get odooStPartner => 'Partner';

  @override
  String get odooStPeriod => 'Period';

  @override
  String get odooStCurrency => 'Currency';

  @override
  String get odooStatementTitle => 'Statement of account';

  @override
  String get odooStatementAllEntries => 'All entries';

  @override
  String odooStatementPeriod(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String odooPrintedOn(String date) {
    return 'Printed on $date';
  }

  @override
  String get odooOpeningBalanceLabel => 'Opening balance';

  @override
  String get odooClosingBalanceLabel => 'Closing balance';

  @override
  String get odooTabAnalytics => 'Analytics';

  @override
  String get anMonthly => 'Month by month';

  @override
  String get anFunnel => 'From visit to order';

  @override
  String get anRhythm => 'Ordering rhythm vs visits';

  @override
  String get anVisitors => 'Visits by salesperson';

  @override
  String get anTopSold => 'Top sold';

  @override
  String get anProducts => 'Products';

  @override
  String get anColours => 'Colours';

  @override
  String anPeriodNote(String period, int days) {
    return '$period · a visit is productive when a quotation or order follows within $days days · amounts excl. VAT';
  }

  @override
  String anDays(int n) {
    return '$n days';
  }

  @override
  String get anOrders => 'Orders';

  @override
  String get anQuotations => 'Quotations';

  @override
  String anQuotesValue(int n, String value) {
    return 'from $n quotations ($value)';
  }

  @override
  String get anQuoteToOrder => 'Quotation → order';

  @override
  String get anVisitsCalls => 'Visits + calls';

  @override
  String get anProductiveVisits => 'Productive visits';

  @override
  String anOfVisits(int n, int total) {
    return '$n of $total visits';
  }

  @override
  String get anSalesPerVisit => 'Sales per visit';

  @override
  String anHintLate(int gap, int days) {
    return 'Usually orders every $gap days, but the last order was $days days ago — worth a visit or a call.';
  }

  @override
  String anHintVisitLess(int visit, int order) {
    return 'Visited about every $visit days, while they order about every $order days.';
  }

  @override
  String anHintLowProductive(int n) {
    return '$n visits in this period, but few were followed by a quotation or order.';
  }

  @override
  String anHintNoVisits(int n) {
    return '$n orders in this period without any visit.';
  }

  @override
  String anHintOpenQuotes(int n) {
    return '$n quotations still open — follow them up.';
  }

  @override
  String anQuoted(int n) {
    return 'Quoted ($n)';
  }

  @override
  String anSold(int n) {
    return 'Sold ($n)';
  }

  @override
  String anVisitsN(int n) {
    return '$n visits';
  }

  @override
  String anCallsN(int n) {
    return '$n calls';
  }

  @override
  String get anLegendQuoted => 'Quoted';

  @override
  String get anLegendSold => 'Sold (confirmed orders)';

  @override
  String get anLegendVisits => 'Visits';

  @override
  String get anLegendCalls => 'Calls';

  @override
  String anCancelled(int n) {
    return '$n cancelled';
  }

  @override
  String anOpenQuotes(int n) {
    return '$n still open';
  }

  @override
  String anVisitsPerOrder(String n) {
    return '$n visits per order';
  }

  @override
  String get anOrdersEvery => 'Orders every';

  @override
  String get anVisitedEvery => 'Visited every';

  @override
  String anVisitToOrder(String days) {
    return 'From a visit to the next order: $days';
  }

  @override
  String anLastOrderAgo(String date, int days) {
    return 'Last order $date ($days days ago)';
  }

  @override
  String get anRhythmNote =>
      'Typical (median) gaps over all time; visit → order within the period.';

  @override
  String get anUnknownPerson => 'Unknown';

  @override
  String anVisitorLine(int visits, int productive, String pct) {
    return '$visits visits · $productive productive ($pct)';
  }

  @override
  String anMoreRows(int n) {
    return '+$n more';
  }

  @override
  String get anChangeNote =>
      'Arrows compare with the same length of time just before.';

  @override
  String get anNew => 'new';

  @override
  String get anDashboardTitle => 'Analytics';

  @override
  String get anReadOdooAgain => 'Read Odoo again (about 1 minute)';

  @override
  String get anReadingOdoo =>
      'Reading sales from Odoo… the first time takes about a minute.';

  @override
  String get anNoSalesperson => 'No salesperson';

  @override
  String get anThisMonth => 'This month';

  @override
  String get anLast3Months => 'Last 3 months';

  @override
  String anPeoplePicked(int n) {
    return '$n salespeople';
  }

  @override
  String anDashboardNote(int days) {
    return 'sales counted for the client\'s current salesperson and main location · a visit is productive when a quotation or order follows within $days days · amounts excl. VAT';
  }

  @override
  String get anUnlinkedLeftOut =>
      'Odoo customers not linked to a CRM client are left out';

  @override
  String anUnlinkedIncluded(String amount) {
    return 'includes $amount from Odoo customers not linked to a CRM client';
  }

  @override
  String anProductsFrom(String date) {
    return 'Product sums are kept for 24 months: shown from $date.';
  }

  @override
  String anLateTitle(int n) {
    return 'Late to order ($n)';
  }

  @override
  String get anLateHelp =>
      'Ordered 3+ times; the last order is now well past their usual gap. Most valuable first.';

  @override
  String anLateLine(int gap, int days, String amount) {
    return 'usually every $gap days · last order $days days ago · $amount in 12 months';
  }

  @override
  String anVisitedNotBuyingTitle(int n) {
    return 'Visited, not buying ($n)';
  }

  @override
  String anVisitedNotBuyingHelp(int n) {
    return '$n+ visits in the period and no quotation or order.';
  }

  @override
  String anBuyingNotVisitedTitle(int n) {
    return 'Buying, not visited ($n)';
  }

  @override
  String anBuyingNotVisitedHelp(int days) {
    return 'Bought in the period, no visit or call in the last $days days.';
  }

  @override
  String get anNeverVisited => 'never visited';

  @override
  String anLastVisit(String date) {
    return 'last visit $date';
  }

  @override
  String anOpenQuotesTitle(int n) {
    return 'Open quotations ($n)';
  }

  @override
  String get anOpenQuotesHelp =>
      'Not confirmed or cancelled yet (last 12 months), biggest first.';

  @override
  String anDaysOld(int n) {
    return '$n days old';
  }

  @override
  String get anBuyingClients => 'Clients buying';

  @override
  String get anVisitedClients => 'Clients visited';

  @override
  String get anBySalesperson => 'By salesperson';

  @override
  String get anByRegion => 'By region';

  @override
  String get anLateShort => 'Late to order';

  @override
  String get anPeopleNote =>
      'Sales, visits and calls of each salesperson\'s current clients (by anyone). Tap a row to see only that person.';

  @override
  String get anNoLocation => 'No location';

  @override
  String anRegionLine(
    int orders,
    int buying,
    int clients,
    int visits,
    int calls,
  ) {
    return '$orders orders · $buying of $clients clients buying · $visits visits + $calls calls';
  }

  @override
  String get anNothingHere => 'Nothing here.';

  @override
  String get anShowFewer => 'Show fewer';

  @override
  String anShowAll(int n) {
    return 'Show all ($n)';
  }

  @override
  String get odooAnalyticsTile => 'Analytics';

  @override
  String get searchGroupPages => 'Pages';

  @override
  String get searchGroupPeople => 'People';

  @override
  String get globalSearchHint => 'Search pages, clients, people…';

  @override
  String get globalSearchTooltip => 'Search (Ctrl+K)';

  @override
  String get workspaceFieldSales => 'Field sales';

  @override
  String get workspacePeople => 'People';

  @override
  String get workspaceSales => 'Sales';

  @override
  String get erpThisMonth => 'This month';

  @override
  String get erpColumns => 'Columns';

  @override
  String get erpExportExcel => 'Download as Excel';

  @override
  String erpRowCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rows',
      one: '1 row',
    );
    return '$_temp0';
  }

  @override
  String get erpTotal => 'Total';

  @override
  String erpShowMore(int n) {
    return 'Show $n more';
  }

  @override
  String get erpTabLines => 'Lines';

  @override
  String get erpTabDetails => 'Details';

  @override
  String get erpColNumber => 'Number';

  @override
  String get erpColSalesperson => 'Salesperson';

  @override
  String get erpColContact => 'Contact';

  @override
  String get erpColStatus => 'Status';

  @override
  String get erpColValidUntil => 'Valid until';

  @override
  String get erpFieldOrderDate => 'Order date';

  @override
  String get erpFieldCustomerRef => 'Customer reference';

  @override
  String get erpFieldInvoiceStatus => 'Invoicing';

  @override
  String get erpFieldDeliveryStatus => 'Delivery';

  @override
  String get erpAllCompanies => 'Both companies';

  @override
  String get erpArchived => 'Archived';

  @override
  String erpArchivedCount(int n) {
    return 'Archived ($n)';
  }

  @override
  String erpBuyerLine(int months, String last) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return 'Bought in $_temp0 · last $last';
  }

  @override
  String get erpBuyers => 'Customers';

  @override
  String get erpByMonth => 'By month';

  @override
  String get erpColBarcode => 'Barcode';

  @override
  String get erpColBrand => 'Brand';

  @override
  String get erpColCategory => 'Category';

  @override
  String get erpColColor => 'Colour';

  @override
  String get erpColInStock => 'In stock';

  @override
  String get erpColProduct => 'Product';

  @override
  String get erpColProducts => 'Products';

  @override
  String get erpColRef => 'Reference';

  @override
  String get erpColUom => 'Unit';

  @override
  String get erpCost => 'Cost';

  @override
  String erpDecorLine(int products, int inStock) {
    return '$products products · $inStock in stock';
  }

  @override
  String get erpForecast => 'Forecast';

  @override
  String get erpFree => 'Free to use';

  @override
  String erpFreeOf(String qty, String uom) {
    return 'Free to use: $qty $uom';
  }

  @override
  String erpInStockCount(int n) {
    return 'In stock ($n)';
  }

  @override
  String get erpIncoming => 'Incoming';

  @override
  String erpIncomingCount(int n) {
    return 'Incoming ($n)';
  }

  @override
  String erpIncomingQty(String qty) {
    return 'Incoming $qty';
  }

  @override
  String get erpLoadingSales => 'Loading sales…';

  @override
  String get erpNoProducts => 'No products';

  @override
  String get erpNoSales24 => 'No sales in the last 24 months';

  @override
  String get erpNoStock => 'No stock in any warehouse';

  @override
  String get erpNotForSale => 'Not for sale';

  @override
  String erpNotForSaleCount(int n) {
    return 'Not for sale ($n)';
  }

  @override
  String get erpOnHand => 'On hand';

  @override
  String get erpOutOfStock => 'Out of stock';

  @override
  String erpOutOfStockCount(int n) {
    return 'Out of stock ($n)';
  }

  @override
  String get erpOutgoing => 'Outgoing';

  @override
  String get erpProducts => 'Products';

  @override
  String get erpQtySold => 'Quantity sold';

  @override
  String get erpReserved => 'Reserved';

  @override
  String get erpSearchProducts => 'Search, e.g. 291 18mm · starwood · PVC 22mm';

  @override
  String get erpService => 'Service';

  @override
  String erpServicesCount(int n) {
    return 'Services ($n)';
  }

  @override
  String get erpSold24 => 'Sales, 24 months (excl. VAT)';

  @override
  String erpSyncDone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n products updated',
      one: '1 product updated',
      zero: 'nothing changed',
    );
    return 'Synced: $_temp0';
  }

  @override
  String get erpSyncNow => 'Read Odoo now';

  @override
  String get erpSyncRunning => 'A sync is already running';

  @override
  String erpSyncedAgo(String when) {
    return 'Synced $when';
  }

  @override
  String get erpTabSales => 'Sales';

  @override
  String get erpTabStock => 'Stock';

  @override
  String get erpTopCustomers => 'Top customers';

  @override
  String get erpVendor => 'Vendor';

  @override
  String get erpVendorPrice => 'Vendor price';

  @override
  String get erpViewDecors => 'Decors';

  @override
  String get erpViewProducts => 'Products';

  @override
  String get erpWarehouse => 'Warehouse';

  @override
  String get erpImportFromOdoo => 'Update from Odoo';

  @override
  String erpImportFromOdooHelp(String when) {
    return 'Uses the products synced from Odoo $when: for sale, active, not services.';
  }

  @override
  String get erpImportSourceOdoo => 'Odoo (synced)';

  @override
  String get workspaceProducts => 'Products';

  @override
  String get erpCatType => 'Type';

  @override
  String get erpCatThickness => 'Thickness';

  @override
  String get erpCatEdgeWidth => 'Edge band width';

  @override
  String erpUnderstoodSize(String size) {
    return '$size mm thick (or edge band width)';
  }

  @override
  String erpUnderstoodDecor(String code) {
    return 'Decor $code';
  }

  @override
  String erpUnderstoodBrand(String brand) {
    return 'Brand $brand';
  }

  @override
  String get erpDeliveryDraft => 'Draft';

  @override
  String get erpDeliveryWaiting => 'Waiting';

  @override
  String get erpDeliveryReady => 'Ready';

  @override
  String get erpDeliveryDone => 'Delivered';

  @override
  String get erpLate => 'Late';

  @override
  String get erpUrgent => 'Urgent';

  @override
  String get erpShopSale => 'Shop sale';

  @override
  String get erpSearchSales => 'Search number, customer, salesperson, product…';

  @override
  String get erpSearchDeliveries => 'Search number, order, customer, product…';

  @override
  String get erpExpired => 'Expired';

  @override
  String get erpColCustomer => 'Customer';

  @override
  String get erpColToDeliver => 'Left to deliver';

  @override
  String erpSentCount(int n) {
    return 'Sent ($n)';
  }

  @override
  String erpExpiringCount(int n) {
    return 'Expiring in 7 days ($n)';
  }

  @override
  String erpExpiredCount(int n) {
    return 'Expired ($n)';
  }

  @override
  String erpWaitingDeliveryCount(int n) {
    return 'Waiting delivery ($n)';
  }

  @override
  String get erpNoDeliveries => 'No deliveries';

  @override
  String get erpColDeliveryDate => 'Date';

  @override
  String get erpColCarrier => 'Carrier';

  @override
  String erpToDoCount(int n) {
    return 'To do ($n)';
  }

  @override
  String erpReadyCount(int n) {
    return 'Ready ($n)';
  }

  @override
  String erpWaitingCount(int n) {
    return 'Waiting ($n)';
  }

  @override
  String erpLateCount(int n) {
    return 'Late ($n)';
  }

  @override
  String erpShopSalesCount(int n) {
    return 'Shop sales ($n)';
  }

  @override
  String get erpColDemand => 'Demand';

  @override
  String get erpColReserved => 'Reserved';

  @override
  String get erpSalesOverview => 'Overview';

  @override
  String get erpQuotations => 'Quotations';

  @override
  String get erpOrders => 'Orders';

  @override
  String get erpDeliveries => 'Deliveries';

  @override
  String get erpQuotedThisMonth => 'Quoted this month';

  @override
  String get erpOrderedThisMonth => 'Ordered this month';

  @override
  String get erpOpenQuotations => 'Open quotations';

  @override
  String get erpExpiringQuotations => 'Quotations expiring this week';

  @override
  String get erpWaitingDelivery => 'Waiting delivery';

  @override
  String get erpToInvoiceTitle => 'To invoice';

  @override
  String get erpLateDeliveries => 'Late deliveries';

  @override
  String get erpReadyDeliveries => 'Ready to deliver';

  @override
  String erpViewAll(int n) {
    return 'View all ($n)';
  }

  @override
  String get erpNothingHere => 'Nothing here';

  @override
  String get erpExclVat => 'excl. VAT';

  @override
  String erpNOrders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n orders',
      one: '1 order',
    );
    return '$_temp0';
  }

  @override
  String erpNQuotations(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n quotations',
      one: '1 quotation',
    );
    return '$_temp0';
  }

  @override
  String erpNDeliveries(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n deliveries',
      one: '1 delivery',
    );
    return '$_temp0';
  }

  @override
  String erpSyncDoneRecords(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n records updated',
      one: '1 record updated',
      zero: 'nothing changed',
    );
    return 'Synced: $_temp0';
  }

  @override
  String get erpOpenClient => 'Open client';

  @override
  String get erpFieldScheduled => 'Scheduled';

  @override
  String get erpFieldDoneAt => 'Delivered on';

  @override
  String get erpFieldDeadline => 'Deadline';

  @override
  String get erpFieldSource => 'Source document';

  @override
  String get erpFieldBackorderOf => 'Backorder of';

  @override
  String get erpFieldTracking => 'Tracking number';

  @override
  String get erpFieldResponsible => 'Responsible';

  @override
  String get erpFieldLocation => 'From location';

  @override
  String get erpFieldOperation => 'Operation';

  @override
  String get erpFieldCommitment => 'Delivery date promised';

  @override
  String get erpTabDeliveries => 'Deliveries';

  @override
  String get erpOpenLocation => 'Open location';

  @override
  String erpOpenOrder(String name) {
    return 'Open order $name';
  }

  @override
  String get erpFirstSync =>
      'Odoo orders and deliveries are being read for the first time. Check again in a few minutes.';

  @override
  String get erpNotFound => 'Not found in the Odoo copy';

  @override
  String get erpGoneFromOdoo => 'Deleted in Odoo';

  @override
  String get erpPeriod => 'Period';

  @override
  String get erpSortBy => 'Sort by';

  @override
  String get erpAllTime => 'All time';

  @override
  String get erpColCustomerRef => 'Customer reference';

  @override
  String get erpAgingCurrent => 'Not due';

  @override
  String get erpCreditNote => 'Credit note';

  @override
  String get erpPaid => 'Paid';

  @override
  String get erpInPayment => 'In payment';

  @override
  String get erpPartlyPaid => 'Partly paid';

  @override
  String get erpReversed => 'Reversed';

  @override
  String get erpNotPaid => 'Not paid';

  @override
  String get erpSearchInvoices =>
      'Search number, order, customer, salesperson, product…';

  @override
  String get erpNoInvoices => 'No invoices';

  @override
  String get erpColSource => 'Order';

  @override
  String get erpColAmountDue => 'Amount due';

  @override
  String erpUnpaidCount(int n) {
    return 'Unpaid ($n)';
  }

  @override
  String erpOverdueCount(int n) {
    return 'Overdue ($n)';
  }

  @override
  String erpCreditNotesCount(int n) {
    return 'Credit notes ($n)';
  }

  @override
  String erpDraftsCount(int n) {
    return 'Drafts ($n)';
  }

  @override
  String get erpSearchPayments => 'Search number, customer, invoice, journal…';

  @override
  String get erpNoPayments => 'No payments';

  @override
  String get erpRefundToCustomer => 'Refund to customer';

  @override
  String get erpNotMatched => 'Not matched to an invoice';

  @override
  String get erpColJournal => 'Journal';

  @override
  String get erpColInvoices => 'Invoices';

  @override
  String get erpColMemo => 'Memo';

  @override
  String get erpColAmount => 'Amount';

  @override
  String erpNotMatchedCount(int n) {
    return 'Not matched ($n)';
  }

  @override
  String erpRefundsCount(int n) {
    return 'Refunds ($n)';
  }

  @override
  String get erpSearchCustomers => 'Search customer, salesperson, invoice…';

  @override
  String get erpNoCustomer => 'No customer';

  @override
  String erpOldestDue(String date) {
    return 'Oldest due $date';
  }

  @override
  String get erpColTotalDue => 'Total due';

  @override
  String erpOver90Count(int n) {
    return 'Over 90 days ($n)';
  }

  @override
  String erpInCreditCount(int n) {
    return 'In credit ($n)';
  }

  @override
  String erpDaysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get erpCredit => 'Credit';

  @override
  String get erpColDaysLate => 'Days late';

  @override
  String get erpColOriginal => 'Original';

  @override
  String get workspaceAccounting => 'Accounting';

  @override
  String get erpInvoices => 'Invoices';

  @override
  String get erpPayments => 'Payments';

  @override
  String get erpAging => 'Aging';

  @override
  String get erpCollections => 'Collections';

  @override
  String get erpReceivableTotal => 'Receivable';

  @override
  String get erpDueNext30 => 'Due in the next 30 days';

  @override
  String get erpInvoicedThisMonth => 'Invoiced this month';

  @override
  String get erpCollectedThisMonth => 'Collected this month';

  @override
  String get erpUnmatchedPayments => 'Payments not matched';

  @override
  String get erpUnmatchedPaymentsSub =>
      'on customer accounts, not yet matched to an invoice';

  @override
  String erpCreditNotesSub(String amount) {
    return 'credit notes $amount';
  }

  @override
  String erpDraftInvoicesNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n draft invoices in Odoo (not counted)',
      one: '1 draft invoice in Odoo (not counted)',
    );
    return '$_temp0';
  }

  @override
  String get erpTopOverdue => 'Most overdue customers';

  @override
  String get erpAgingTitle => 'Receivables by age (days past due)';

  @override
  String erpNInvoices(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n invoices',
      one: '1 invoice',
    );
    return '$_temp0';
  }

  @override
  String erpNPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String erpNCustomers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n customers',
      one: '1 customer',
    );
    return '$_temp0';
  }

  @override
  String get erpOpenItems => 'Open items';

  @override
  String get erpStatement => 'Statement';

  @override
  String get erpPaidInvoices => 'Invoices paid';

  @override
  String get erpFieldPaymentTerm => 'Payment terms';

  @override
  String get erpFieldReversedOf => 'Reverses';

  @override
  String get erpFieldMethod => 'Method';

  @override
  String get erpFieldDue => 'Due date';

  @override
  String get erpCollectionsHint =>
      'Overdue customers per salesperson (the client\'s salesperson in the CRM, else Odoo\'s). Tap a salesperson to see their customers.';

  @override
  String get erpColCustomers => 'Customers';

  @override
  String get erpColOver90 => 'Over 90 days';

  @override
  String get erpNotLinkedClient => 'Not linked to a CRM client';

  @override
  String get erpAccountingFirstSync =>
      'Odoo invoices and payments are being read for the first time. Check again in a few minutes.';

  @override
  String get erpPosted => 'Posted';

  @override
  String get erpNothingToInvoice => 'No orders waiting for an invoice';

  @override
  String get erpColDaysWaiting => 'Days waiting';

  @override
  String erpFullyDeliveredCount(int n) {
    return 'Fully delivered ($n)';
  }

  @override
  String erpPartlyDeliveredCount(int n) {
    return 'Partly delivered ($n)';
  }

  @override
  String erpWaitingOver30Count(int n) {
    return 'Waiting over 30 days ($n)';
  }

  @override
  String get erpColCollected => 'Collected';

  @override
  String get erpColPayments => 'Payments';

  @override
  String get erpCollectionsPeriodHint =>
      'Overdue amounts are as of today. Collected = customer payments in the chosen period (refunds subtracted), counted for the client\'s salesperson in the CRM, else the salesperson on the invoice paid. Tap a salesperson to see their overdue customers.';

  @override
  String get erpToInvoiceHint =>
      'Confirmed orders Odoo can invoice now (delivered, or ordered for products invoiced on order), excl. VAT.';

  @override
  String get odooUsersTitle => 'Odoo users';

  @override
  String get odooUsersHint =>
      'Link each person in the app to their Odoo user. \"Mine\" in the Sales and Accounting lists then shows the orders and invoices where they are the salesperson. Each Odoo user can belong to one person.';

  @override
  String get odooUsersByOdooName => 'same Odoo name';

  @override
  String get odooUsersBySameName => 'same name';

  @override
  String get odooUsersByNameWords => 'similar name';

  @override
  String get odooUsersNotLinked => 'Not linked';

  @override
  String get odooUsersLinkedElsewhere => 'linked to another Odoo user';

  @override
  String get odooUsersLinked => 'Linked';

  @override
  String get odooUsersLink => 'Link';

  @override
  String get odooUsersFirstSync =>
      'Odoo users haven\'t been read yet. Tap the sync button (top right) or wait for the next sync (every 15 minutes).';

  @override
  String odooUsersLinkAll(int n) {
    return 'Link all $n suggested';
  }

  @override
  String odooUsersShowArchived(int n) {
    return 'Archived Odoo users ($n)';
  }

  @override
  String get odooUsersOdooUser => 'Odoo user';

  @override
  String get odooUsersAppPerson => 'Person in the app';

  @override
  String get odooUsersSuggestion => 'Suggestion';

  @override
  String get odooUsersArchived => 'Archived';

  @override
  String odooUsersSalesWithout(int n) {
    return 'Sales people without an Odoo user ($n)';
  }

  @override
  String erpMineCount(int n) {
    return 'Mine ($n)';
  }

  @override
  String get workspacePurchasing => 'Purchasing';

  @override
  String get erpPurchaseOrders => 'Purchase orders';

  @override
  String get erpReceipts => 'Receipts';

  @override
  String get erpVendorBills => 'Vendor bills';

  @override
  String get erpLandedCosts => 'Landed costs';

  @override
  String get erpVendors => 'Vendors';

  @override
  String get erpPurchaseFirstSync =>
      'Nothing read from Odoo yet. Tap \"Read Odoo now\" at the top.';

  @override
  String get erpPurchasedThisMonth => 'Purchased this month';

  @override
  String get erpToReceiveTitle => 'To receive';

  @override
  String get erpLateReceipts => 'Late receipts';

  @override
  String erpReadyReceiptsSub(int n) {
    return '$n ready to receive';
  }

  @override
  String get erpToBill => 'To bill';

  @override
  String get erpWeOwe => 'We owe vendors';

  @override
  String get erpWeOweSub => 'Open vendor bills';

  @override
  String erpNBills(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String get erpLandedThisMonth => 'Landed costs this month';

  @override
  String get erpPayablesTitle => 'What we owe, by due date';

  @override
  String get erpOverdueBills => 'Overdue vendor bills';

  @override
  String erpDueOn(String day) {
    return 'due $day';
  }

  @override
  String get erpRecentLandedCosts => 'Recent landed costs';

  @override
  String get erpOpenRfqs => 'Open requests for quotation';

  @override
  String get erpVendorsHint =>
      'Purchased = confirmed purchase orders in the period, in SAR excl. VAT. To receive and owed are as of today.';

  @override
  String get erpPurchased12Months => 'Purchased, last 12 months';

  @override
  String get erpColToReceiveSar => 'To receive (SAR)';

  @override
  String get erpColOwedSar => 'Owed (SAR)';

  @override
  String get erpColLastOrder => 'Last order';

  @override
  String get erpFileTooBig =>
      'The file is too big to download here. Open it in Odoo.';

  @override
  String get erpNoFiles => 'No files attached in Odoo.';

  @override
  String get erpFilesHint =>
      'Files attached in Odoo (read only). Tap to download.';

  @override
  String get erpPoRfq => 'RFQ';

  @override
  String get erpPoRfqSent => 'RFQ sent';

  @override
  String get erpPoOrder => 'Purchase order';

  @override
  String get erpPoToApprove => 'To approve';

  @override
  String get erpPoLocked => 'Locked';

  @override
  String get erpColTotalSar => 'Total (SAR)';

  @override
  String get erpColToBillSar => 'To bill (SAR)';

  @override
  String get erpFieldArrived => 'Arrived';

  @override
  String get erpColExpected => 'Expected';

  @override
  String get erpColBuyer => 'Buyer';

  @override
  String get erpOpenVendor => 'Open vendor';

  @override
  String get erpTabFiles => 'Files';

  @override
  String get erpColVendor => 'Vendor';

  @override
  String get erpFieldVendorRef => 'Vendor reference';

  @override
  String get erpFieldOrderDeadline => 'Order date';

  @override
  String get erpFieldConfirmed => 'Confirmed';

  @override
  String get erpColDeliverTo => 'Deliver to';

  @override
  String get erpFieldIncoterm => 'Incoterm';

  @override
  String get erpColCurrency => 'Currency';

  @override
  String get odooTax => 'Tax';

  @override
  String get erpReceived => 'Received';

  @override
  String get erpColAmountDueSar => 'Amount due (SAR)';

  @override
  String get erpColBillDate => 'Bill date';

  @override
  String get erpColDue => 'Due';

  @override
  String get erpDraft => 'Draft';

  @override
  String get erpFieldBillRef => 'Bill reference';

  @override
  String get erpFieldPaymentTerms => 'Payment terms';

  @override
  String get erpFieldJournal => 'Journal';

  @override
  String get erpNoPurchaseOrder => 'No purchase order';

  @override
  String get erpShipmentTotal => 'Shipment total';

  @override
  String get erpOpenBill => 'Open bill';

  @override
  String get erpTabCosts => 'Costs';

  @override
  String erpSplitBy(String how) {
    return 'Split by $how';
  }

  @override
  String get erpSameShipment => 'Same shipment';

  @override
  String get erpColBill => 'Bill';

  @override
  String get erpFieldDescription => 'Description';

  @override
  String get erpBilled => 'Billed';

  @override
  String get erpColAmountSar => 'Amount (SAR)';

  @override
  String get erpColCostType => 'Cost type';

  @override
  String get erpColFiles => 'Files';

  @override
  String get erpColPurchasedSar => 'Purchased (SAR)';

  @override
  String get erpColReceiptDate => 'Date';

  @override
  String erpForeignCurrencyCount(int n) {
    return 'Foreign currency ($n)';
  }

  @override
  String get erpNoBills => 'No vendor bills.';

  @override
  String get erpNoPurchaseOrders => 'No purchase orders.';

  @override
  String get erpNoReceipts => 'No receipts.';

  @override
  String get erpNotReceived => 'Not received';

  @override
  String get erpPartlyReceived => 'Partly received';

  @override
  String erpRfqsCount(int n) {
    return 'RFQs ($n)';
  }

  @override
  String get erpSearchBills => 'Search bill number, vendor, reference, product';

  @override
  String get erpSearchLandedCosts => 'Search number, cost type, purchase order';

  @override
  String get erpSearchPurchase =>
      'Search PO number, vendor, reference, product';

  @override
  String get erpSearchReceipts => 'Search receipt, vendor, PO, product';

  @override
  String get erpSearchVendors => 'Search vendor';

  @override
  String erpToBillCount(int n) {
    return 'To bill ($n)';
  }

  @override
  String erpToReceiveCount(int n) {
    return 'To receive ($n)';
  }

  @override
  String get erpVendorRefund => 'Vendor refund';

  @override
  String erpVendorRefundsCount(int n) {
    return 'Vendor refunds ($n)';
  }

  @override
  String erpWeOweCount(int n) {
    return 'We owe ($n)';
  }

  @override
  String erpWithFilesCount(int n) {
    return 'With files ($n)';
  }

  @override
  String erpWithoutPoCount(int n) {
    return 'Without purchase order ($n)';
  }

  @override
  String get erpStatements => 'Statements';

  @override
  String get erpCustomers => 'Customers';

  @override
  String get erpSuppliers => 'Suppliers';

  @override
  String get erpColLastActivity => 'Last document';

  @override
  String erpLastActivity(String day) {
    return 'last $day';
  }

  @override
  String get erpColOpenBalance => 'Open balance (SAR)';

  @override
  String erpOpenBalanceCount(int n) {
    return 'With open balance ($n)';
  }

  @override
  String get erpReadingStatement => 'Reading the statement from Odoo…';

  @override
  String get erpWeOweThem => 'We owe them';

  @override
  String get erpTheyOweUs => 'They owe us';

  @override
  String get erpVatNumber => 'VAT number';

  @override
  String get erpReadOdooNow => 'Read Odoo now';

  @override
  String get srTitle => 'Sales Report';

  @override
  String get srPivot => 'Pivot';

  @override
  String get srGraph => 'Graph';

  @override
  String get srMeasures => 'Measures';

  @override
  String get srMeasure => 'Measure';

  @override
  String get srRows => 'Rows';

  @override
  String get srColumns => 'Columns';

  @override
  String get srNone => 'None';

  @override
  String get srAddGroup => 'Add a group';

  @override
  String get srSwap => 'Swap rows and columns';

  @override
  String get srExpandAll => 'Expand all';

  @override
  String get srCollapseAll => 'Collapse all';

  @override
  String get srTotal => 'Total';

  @override
  String get srOthers => 'Others';

  @override
  String get srBar => 'Bar';

  @override
  String get srLine => 'Line';

  @override
  String get srPie => 'Pie';

  @override
  String get srStacked => 'Stacked';

  @override
  String get srNoRows =>
      'The order lines for this report are read with the next Odoo sync (every 15 minutes, or \"Read Odoo now\").';

  @override
  String get srNothing => 'No order lines match these filters.';

  @override
  String get srSalesOrders => 'Sales orders';

  @override
  String get srCancelled => 'Cancelled';

  @override
  String get srThisQuarter => 'This quarter';

  @override
  String get srLastYear => 'Last year';

  @override
  String get srUntaxed => 'Untaxed total';

  @override
  String get srTotalInclVat => 'Total incl. VAT';

  @override
  String get srQtyOrdered => 'Qty ordered';

  @override
  String get srQtyDelivered => 'Qty delivered';

  @override
  String get srQtyInvoiced => 'Qty invoiced';

  @override
  String get srQtyToInvoice => 'Qty to invoice';

  @override
  String get srAmountToInvoice => 'Untaxed amount to invoice';

  @override
  String get srLineCount => '# of lines';

  @override
  String get srOrderCount => 'Orders';

  @override
  String get srOrderDate => 'Order date';

  @override
  String get srTeam => 'Sales team';

  @override
  String get srCategory => 'Product category';

  @override
  String get srBrand => 'Brand';

  @override
  String get srDecor => 'Decor';

  @override
  String get srColor => 'Colour';

  @override
  String get srStatus => 'Status';

  @override
  String get srCompany => 'Company';

  @override
  String get srYear => 'Year';

  @override
  String get srQuarter => 'Quarter';

  @override
  String get srMonth => 'Month';

  @override
  String get srWeek => 'Week';

  @override
  String get srDay => 'Day';

  @override
  String get srDownload => 'Download Excel';

  @override
  String get srReadAgain => 'Read the lines again';

  @override
  String get srSearch => 'Search customer, salesperson, product, decor…';

  @override
  String srSummary(String lines, String orders) {
    return '$lines lines · $orders orders';
  }

  @override
  String get srSortByGroup => 'Sort by name';

  @override
  String srTopShown(int n) {
    return 'Showing the first $n';
  }

  @override
  String get srDiscountPct => 'Discount %';

  @override
  String get srDiscountAmount => 'Discount amount';

  @override
  String get srWeight => 'Gross weight';

  @override
  String get srQtyToDeliver => 'Qty to deliver';

  @override
  String get srUnitPrice => 'Unit price';

  @override
  String get srAmountInvoiced => 'Untaxed amount invoiced';

  @override
  String get srCount => 'Count';

  @override
  String get srVolume => 'Volume';

  @override
  String get srUom => 'Unit of measure';

  @override
  String get srOrder => 'Order';

  @override
  String get srList => 'List';

  @override
  String get srFavorites => 'Favorites';

  @override
  String get srSaveFavorite => 'Save current view…';

  @override
  String get srFavoriteName => 'Name';

  @override
  String get srUseByDefault => 'Use by default';

  @override
  String get srNoFavorites => 'No saved views yet';

  @override
  String get srSave => 'Save';

  @override
  String get srCancel => 'Cancel';

  @override
  String get srGroupBy => 'Group by';

  @override
  String get srDeleteFavorite => 'Delete';

  @override
  String get erpAccessTitle => 'ERP access';

  @override
  String get erpAccessSubtitle =>
      'What each person sees in Products, Sales, Accounting and Purchasing';

  @override
  String get erpAccessHint =>
      'Set here, in WPC, what each person may see of the Odoo data, area by area. Nobody sees anything until a level is set. Changes apply at once.';

  @override
  String get erpLevelNone => 'None';

  @override
  String get erpLevelOwn => 'Own';

  @override
  String get erpLevelTeam => 'Team';

  @override
  String get erpLevelAll => 'All';

  @override
  String get erpLevelOwnHint =>
      'documents of their own clients in WPC, and orders / invoices where they are the Odoo salesperson (needs their Odoo user linked).';

  @override
  String get erpLevelTeamHint =>
      'their own, plus those of the sales executives whose KAM they are.';

  @override
  String get erpLevelAllHint => 'every document of both companies.';

  @override
  String get erpAccessAreasHint =>
      'Sales = quotations, orders, their deliveries and the Sales Report; Analytics needs Sales: All. Deliveries & receipts = every delivery and receipt (warehouse), without orders or prices. Purchasing includes vendor prices. Costs = product costs on the product page.';

  @override
  String get erpAreaStock => 'Deliveries & receipts';

  @override
  String get erpAccessCosts => 'Costs';

  @override
  String get erpAccessCostsHint =>
      'Product costs and vendor prices on the product pages (sensitive)';

  @override
  String get erpAccessPerson => 'Person';

  @override
  String get erpAccessDeveloper => 'developer: sees everything';

  @override
  String erpAccessOdooUser(String name) {
    return 'Odoo user: $name';
  }

  @override
  String get erpAccessNoOdooUser => 'No Odoo user linked';

  @override
  String get erpAccessSearch => 'Search people';

  @override
  String erpAccessShowAll(int n) {
    return 'Everyone ($n)';
  }

  @override
  String erpAccessShowWith(int n) {
    return 'With access ($n)';
  }

  @override
  String erpAccessShowWithout(int n) {
    return 'No access ($n)';
  }

  @override
  String get erpAccessFillDefaults => 'Fill from role defaults';

  @override
  String get erpAccessFillDefaultsBody =>
      'Role defaults: sales executive = Products, Sales own, Accounting own; KAM = the same for their team; sales manager / GM = everything incl. costs; accounting = Products, Sales, Accounting, Purchasing (no costs); procurement = Products, Deliveries & receipts, Purchasing, costs; logistics manager = Products, Deliveries & receipts. Other roles get nothing. You can change any person afterwards.';

  @override
  String erpAccessFillWithout(int n) {
    return 'People with no access ($n)';
  }

  @override
  String erpAccessFillEveryone(int n) {
    return 'Everyone, replacing changes ($n)';
  }

  @override
  String get erpAccessUseDefault => 'Back to the role default';

  @override
  String get quoteTestBanner =>
      'Odoo TEST database (wpc-test-data): quotations here never reach the live Odoo and send no emails.';

  @override
  String get quoteTestTitle => 'Test quotations';

  @override
  String get quoteTestEmpty =>
      'No quotations made from WPC yet. Tap \"New quotation\" to try one on the Odoo test database.';

  @override
  String get quoteNew => 'New quotation';

  @override
  String get quoteCreate => 'Create in Odoo';

  @override
  String get quoteSaveChanges => 'Save in Odoo';

  @override
  String get quoteEdit => 'Edit';

  @override
  String quoteEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get quoteConfirm => 'Confirm order';

  @override
  String quoteConfirmAsk(String name) {
    return 'Confirm $name as a sales order? Odoo creates its delivery.';
  }

  @override
  String get quoteCancel => 'Cancel';

  @override
  String quoteCancelAsk(String name) {
    return 'Cancel $name? A confirmed order\'s delivery is cancelled too. No email is sent.';
  }

  @override
  String get quoteToDraft => 'Back to quotation';

  @override
  String get quoteYes => 'Yes';

  @override
  String get quoteNotFound => 'Quotation not found';

  @override
  String get demandColOrder => 'Order';

  @override
  String get demandColQuotation => 'Quotation';

  @override
  String get demandColValidUntil => 'Valid until';

  @override
  String get demandTotalReserved => 'Total reserved';

  @override
  String get demandTotalQuoted => 'Total quoted';

  @override
  String demandColQty(String uom) {
    return 'Quantity ($uom)';
  }

  @override
  String get demandReservedFor => 'Reserved for';

  @override
  String get demandNothingReserved => 'Nothing is reserved right now.';

  @override
  String demandActiveQuotes(int count) {
    return 'Active quotations ($count)';
  }

  @override
  String demandQuotedTotal(String qty) {
    return '$qty quoted in total';
  }

  @override
  String get demandNoQuotes => 'No active quotation has this product.';

  @override
  String get demandHiddenCustomer => 'Another salesperson\'s customer';

  @override
  String get demandTransfer => 'Internal transfer';

  @override
  String get demandProduction => 'Manufacturing';

  @override
  String get demandPartial => 'Partly reserved';

  @override
  String demandPartialOf(String qty) {
    return 'Partly reserved – needs $qty';
  }

  @override
  String demandValidUntil(String date) {
    return 'valid until $date';
  }

  @override
  String get demandReading => 'Reading Odoo…';

  @override
  String demandReadAt(String time) {
    return 'From Odoo at $time';
  }

  @override
  String get quoteDocsChecking => 'Checking Odoo for deliveries and invoices…';

  @override
  String get quoteDocsCheck => 'Check Odoo for deliveries and invoices';

  @override
  String quoteDocsChecked(String time) {
    return 'Deliveries and invoices read from Odoo at $time';
  }

  @override
  String get quoteInvoiceNoPdf =>
      'Odoo makes the invoice PDF once the invoice is posted.';

  @override
  String quoteOpenQuotation(String name) {
    return 'Open $name';
  }

  @override
  String get quoteNotAllowed =>
      'You may not create quotations. Ask the sales manager (Settings → ERP access).';

  @override
  String get quoteSending => 'Sending to Odoo…';

  @override
  String get quoteQueued => 'Waiting for its turn…';

  @override
  String get quoteRunning => 'Odoo is working on it…';

  @override
  String get quoteFailed => 'Odoo didn\'t accept it';

  @override
  String get quoteConflictTitle => 'Changed in Odoo';

  @override
  String get quoteConflict =>
      'Someone changed this order in Odoo after you opened it. The page now shows the latest version: check it and try again.';

  @override
  String get quoteCustomer => 'Customer';

  @override
  String get quoteNotLinked =>
      'This client isn\'t linked to an Odoo contact yet, so a quotation can\'t be made for it.';

  @override
  String get quoteOdooContact => 'Odoo contact';

  @override
  String quoteOdooContactIs(String name) {
    return 'Odoo contact: $name';
  }

  @override
  String get quoteCompany => 'Company';

  @override
  String get quoteCompanyWpc => 'Wood Panels Co';

  @override
  String get quoteCompanyServiceCenter => 'WPC Service Center';

  @override
  String get quoteOdooDefault => 'Odoo\'s default';

  @override
  String get quoteCustomerRef => 'Customer reference';

  @override
  String get quoteProduct => 'Product';

  @override
  String get quoteQty => 'Quantity';

  @override
  String get quotePrice => 'Unit price';

  @override
  String get quoteDiscount => 'Discount';

  @override
  String get quotePriceHint =>
      'The price starts at the product\'s sales price; change it to give this customer another price.';

  @override
  String get quoteAddLine => 'Add product';

  @override
  String get quoteRemoveLine => 'Remove line';

  @override
  String get quoteAddSection => 'Add a section';

  @override
  String get quoteAddNote => 'Add a note';

  @override
  String get quoteSectionHint => 'Section title, e.g. Kitchen';

  @override
  String get quoteNoteHint => 'Note shown on the quotation';

  @override
  String get quoteDescription => 'Description (shown under the product)';

  @override
  String get quoteAddDescription => 'Add description';

  @override
  String get quoteSubtotal => 'Subtotal';

  @override
  String get quoteNeedText => 'A section or note needs a text';

  @override
  String get quoteTabHint =>
      'Tab on the last box of the last line adds a new product line. Drag ⋮⋮ to move a line or section.';

  @override
  String get quoteDragHint => 'Drag to move this line';

  @override
  String quotePdfSaved(String when) {
    return 'Odoo\'s PDF is saved in WPC ($when) – Share PDF uses it without going back to Odoo';
  }

  @override
  String get quotePdfPreparing =>
      'Preparing the PDF – please wait. It opens by itself as soon as it\'s ready.';

  @override
  String get quotePdfPreparingShort => 'Preparing PDF…';

  @override
  String quoteLangIs(String lang) {
    return 'Odoo makes this quotation in $lang';
  }

  @override
  String get quoteLangArabic => 'Arabic';

  @override
  String get quoteLangEnglish => 'English';

  @override
  String get quoteLangNotSet => 'The customer has no language set in Odoo';

  @override
  String get quoteLangChecking => 'Checking the quotation language…';

  @override
  String get quoteLangUnknown =>
      'Couldn\'t read the customer\'s language from Odoo';

  @override
  String get quoteLangHint =>
      'to change it, change the customer\'s language on their contact in Odoo';

  @override
  String quoteStockShort(
    String free,
    String uom,
    String warehouse,
    String asked,
  ) {
    return 'Only $free $uom free in $warehouse – $asked on this quotation';
  }

  @override
  String quoteStockNone(String warehouse, String asked, String uom) {
    return 'Not in stock in $warehouse – $asked $uom on this quotation';
  }

  @override
  String quoteStockElsewhere(String list) {
    return 'enough in $list';
  }

  @override
  String quoteStockFrom(String warehouse) {
    return 'Stock is checked in $warehouse';
  }

  @override
  String quoteStockFromAt(String warehouse, String when) {
    return 'Stock is checked in $warehouse (stock as of $when)';
  }

  @override
  String get quoteStockInfo => 'Stock in every warehouse';

  @override
  String get quoteStockThisClient => 'this client';

  @override
  String get quoteStockTotal => 'Total';

  @override
  String get quoteStockNotTracked =>
      'Odoo doesn\'t track stock for this product.';

  @override
  String quoteStockAsOf(String when) {
    return 'Stock as of $when';
  }

  @override
  String get quoteTerms => 'Terms and conditions';

  @override
  String get quoteTemplate => 'Quotation template';

  @override
  String get quoteNoTemplate => 'No template';

  @override
  String get quoteEditTerms => 'Change the terms for this quotation';

  @override
  String get quoteTermsFromTemplate =>
      'Odoo adds these terms from the template.';

  @override
  String get quoteTermsLoading =>
      'Loading Odoo\'s templates… (they appear after the next product sync)';

  @override
  String get quoteTermsTab => 'Terms';

  @override
  String get quoteNoTerms => 'No terms on this quotation.';

  @override
  String get quoteNote => 'Terms and conditions / note';

  @override
  String quoteEstimate(String amount) {
    return 'Estimate before VAT: $amount (Odoo sets the final prices)';
  }

  @override
  String get quoteNeedCustomer => 'Pick a customer linked to Odoo';

  @override
  String get quoteNeedCompany => 'Pick the company';

  @override
  String get quoteNeedLines => 'Add at least one product';

  @override
  String get quoteNeedProduct => 'Pick a product';

  @override
  String get quoteBadQty => 'Each quantity must be above 0';

  @override
  String get quoteBadPrice => 'A price can\'t be negative';

  @override
  String get quoteBadDiscount => 'Discount must be 0–100 %';

  @override
  String get erpAccessQuotes => 'Quotations';

  @override
  String get erpAccessQuotesHint =>
      'May create, edit, confirm and cancel quotations from WPC for the customers their Sales level covers (Odoo test database for now)';

  @override
  String get erpAccessPurchases => 'Purchase orders';

  @override
  String get erpAccessPurchasesHint =>
      'May create, edit, confirm and cancel RFQs / purchase orders and write the calculated min / max to Odoo (Odoo test database for now). Needs Purchasing \"all\"';

  @override
  String get poTestTitle => 'Test RFQs';

  @override
  String get poTestEmpty =>
      'No RFQs made from WPC yet. Tap \"New RFQ\" – it is written to the Odoo test database, never the live one.';

  @override
  String get poNew => 'New RFQ';

  @override
  String get poCreate => 'Create RFQ';

  @override
  String get poDocsChecking => 'Checking Odoo for receipts and bills…';

  @override
  String get poDocsCheck => 'Check Odoo for receipts and bills';

  @override
  String poDocsChecked(String time) {
    return 'Receipts and bills read from Odoo at $time';
  }

  @override
  String get poCreateOrder => 'Create purchase order';

  @override
  String get poCreateOrderHint =>
      'Creates the order in Odoo and confirms it at once, without the RFQ step (for products bought without asking the supplier first)';

  @override
  String poEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get poConfirm => 'Confirm order';

  @override
  String poConfirmAsk(String name) {
    return 'Confirm $name as a purchase order?';
  }

  @override
  String poCancelAsk(String name) {
    return 'Cancel $name?';
  }

  @override
  String get poToDraft => 'Back to RFQ';

  @override
  String get poNotAllowed =>
      'You may not create purchase orders. Ask the sales manager to turn on \"Purchase orders\" for you on ERP access.';

  @override
  String get poNeedVendor => 'Pick the vendor';

  @override
  String get poTerms => 'Terms and conditions';

  @override
  String get poTermsHint =>
      'Optional – shipping, packing, payment … (printed on the RFQ)';

  @override
  String get poPriceHint =>
      'Leave the price empty and Odoo uses the vendor\'s price list. Each line shows what is already on order and how many customers have the item on an open quotation.';

  @override
  String get poOdooPrice => 'Odoo price';

  @override
  String poEstimate(String amount) {
    return 'Estimate (typed prices): $amount';
  }

  @override
  String get poProductInfo => 'Stock, orders and min / max';

  @override
  String poAlreadyOrdered(String qty, String uom, String orders) {
    return 'Already ordered: $qty $uom still to arrive on $orders';
  }

  @override
  String poQuotedBy(int customers, int orders, String qty, String uom) {
    String _temp0 = intl.Intl.pluralLogic(
      customers,
      locale: localeName,
      other: '$customers customers',
      one: '1 customer',
    );
    String _temp1 = intl.Intl.pluralLogic(
      orders,
      locale: localeName,
      other: '$orders open quotations',
      one: '1 open quotation',
    );
    return 'Quoted to $_temp0 on $_temp1 ($qty $uom)';
  }

  @override
  String poQuotedShort(int customers, String qty) {
    return '$customers customers · $qty';
  }

  @override
  String poFreeStock(String qty, String uom) {
    return 'Free $qty $uom';
  }

  @override
  String poSoldMonth(String qty) {
    return 'sells $qty a month';
  }

  @override
  String poMinMax(String min, String max) {
    return 'min / max $min / $max';
  }

  @override
  String poVendorPrice(String price) {
    return 'vendor price $price';
  }

  @override
  String poBelowMin(String qty, String uom) {
    return 'Below min – order $qty $uom to reach max';
  }

  @override
  String get poCoversMax => 'This RFQ brings the stock up to max';

  @override
  String get poOnRfqs => 'On RFQs';

  @override
  String get poOpenOrders => 'Open RFQs and purchase orders';

  @override
  String get poNoOpenOrders => 'Nothing on order.';

  @override
  String get poOpenQty => 'Still to arrive';

  @override
  String get poTestTag => 'test';

  @override
  String get poVendorPrices => 'Vendor prices (Odoo)';

  @override
  String poMinQty(String qty) {
    return 'from $qty';
  }

  @override
  String get poStockPerWarehouse => 'Stock in each warehouse';

  @override
  String get reorderTitle => 'Min / max';

  @override
  String get reorderEmpty => 'No products match.';

  @override
  String get reorderFirstSync =>
      'The planning data is read from Odoo every 15 minutes – tap \"Read Odoo now\" for the first read.';

  @override
  String reorderToOrderShort(String qty, String uom) {
    return 'Order $qty $uom';
  }

  @override
  String reorderCardSold(String qty, String uom, String free) {
    return 'Sells $qty $uom a month · free $free';
  }

  @override
  String reorderCardMinMax(String calc, String odoo) {
    return 'Min / max $calc · Odoo $odoo';
  }

  @override
  String get reorderColAverage => 'Sold a month';

  @override
  String get reorderColOnOrder => 'On order';

  @override
  String get reorderColQuoted => 'Quoted to customers';

  @override
  String get reorderColLead => 'Lead days';

  @override
  String get reorderColSuggested => 'Min / max (calculated)';

  @override
  String get reorderColOdoo => 'Min / max in Odoo';

  @override
  String get reorderColToOrder => 'To order';

  @override
  String reorderMonthsShort(String months) {
    return '$months months of stock';
  }

  @override
  String reorderRfqShort(String qty) {
    return '+ $qty on RFQs';
  }

  @override
  String reorderCustomers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n customers',
      one: '1 customer',
    );
    return '$_temp0';
  }

  @override
  String get reorderNoSales => 'no sales';

  @override
  String reorderTestApplied(String minmax) {
    return 'test DB: $minmax';
  }

  @override
  String reorderBelowCount(int n) {
    return 'Below min ($n)';
  }

  @override
  String reorderDiffersCount(int n) {
    return 'Differs from Odoo ($n)';
  }

  @override
  String reorderNoRuleCount(int n) {
    return 'No rule in Odoo ($n)';
  }

  @override
  String reorderOnOrderCount(int n) {
    return 'On order ($n)';
  }

  @override
  String reorderQuotedCount(int n) {
    return 'Quoted to customers ($n)';
  }

  @override
  String reorderNoSalesCount(int n) {
    return 'No sales ($n)';
  }

  @override
  String reorderApplyButton(int n) {
    return 'Write min / max to Odoo ($n)';
  }

  @override
  String reorderRfqButton(int n) {
    return 'New RFQ with the $n below min';
  }

  @override
  String get reorderApplyTitle => 'Write min / max to Odoo';

  @override
  String reorderApplyAsk(int n, String warehouse) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n products',
      one: '1 product',
    );
    return 'Write the calculated min / max of $_temp0 to the reordering rules of $warehouse on the Odoo TEST database? Missing rules are created.';
  }

  @override
  String get reorderApplyLimit =>
      'At most 300 at once – the first 300 shown are written.';

  @override
  String get reorderApply => 'Write';

  @override
  String reorderApplied(
    String updated,
    String created,
    String unchanged,
    String failed,
  ) {
    return 'Odoo test database: $updated changed, $created added, $unchanged already right, $failed failed';
  }

  @override
  String get reorderSummaryHint =>
      'Tap a product for its orders, vendor prices and customers\' quotations. The buttons work on the products shown (use the filters).';

  @override
  String get reorderSettingsTitle => 'Min / max settings';

  @override
  String reorderSettingsLine(
    int months,
    String cover,
    int lead,
    String warehouse,
  ) {
    return 'Average of $months months · keep $cover months of stock · lead time $lead days · $warehouse';
  }

  @override
  String get reorderFormula =>
      'Min = average sold a month × months of stock to keep. Max = Min + what sells during the lead time. One number per product for the whole company, rounded up to the Odoo rule\'s order multiple, written to the replenishment warehouse\'s rule.';

  @override
  String get reorderSalesMonths => 'Months of sales (average)';

  @override
  String get reorderCoverMonths => 'Months of stock to keep (min)';

  @override
  String get reorderLeadDaysLabel => 'Lead time (days)';

  @override
  String get reorderWarehouse => 'Replenishment warehouse (Odoo rule)';

  @override
  String get reorderVendorLead => 'Lead time per vendor';

  @override
  String get reorderVendorLeadAdd => 'Vendor lead time';

  @override
  String get reorderVendorLeadNone => 'Same lead time for every vendor.';

  @override
  String reorderLeadDays(int n) {
    return '$n days';
  }

  @override
  String get reorderSettingsSaved => 'Min / max settings saved';

  @override
  String get reorderMinMaxTitle => 'Min / max';

  @override
  String reorderExplain(
    String avg,
    String uom,
    int months,
    String cover,
    String min,
    int lead,
    String max,
  ) {
    return 'Sells $avg $uom a month (average of $months months). Min = $avg × $cover months = $min. Max = Min + $lead days of sales = $max.';
  }

  @override
  String get reorderOdooNone =>
      'Odoo has no reordering rule for it in the replenishment warehouse.';

  @override
  String reorderOdooIs(String min, String max) {
    return 'In Odoo now: min $min, max $max.';
  }

  @override
  String poLastPaid(
    String price,
    String uom,
    String vendor,
    String order,
    String date,
  ) {
    return 'Last paid $price / $uom to $vendor · $order · $date';
  }

  @override
  String get poLastPrices => 'Last prices paid';

  @override
  String get receiveTitle => 'Receive goods';

  @override
  String get receiveCheck => 'Read the open receipts from Odoo again';

  @override
  String get receiveChecking => 'Reading the open receipts from Odoo…';

  @override
  String receiveChecked(String time) {
    return 'Read from Odoo at $time';
  }

  @override
  String get receiveSearch => 'Search receipt, vendor, order or product';

  @override
  String get receiveEmpty => 'No receipts waiting to be received';

  @override
  String receiveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String receiveOrdered(String qty, String uom) {
    return 'Ordered $qty $uom';
  }

  @override
  String get receiveReceived => 'Received';

  @override
  String receiveGot(String qty, String uom) {
    return 'Received $qty $uom';
  }

  @override
  String get receiveAllOfIt => 'All of it arrived';

  @override
  String get receiveFillAll => 'Everything arrived';

  @override
  String get receiveClearAll => 'Clear all';

  @override
  String get receiveValidate => 'Validate receipt';

  @override
  String receiveExpected(String day) {
    return 'Expected $day';
  }

  @override
  String get receiveViewOnly =>
      'You can see this receipt but not validate it. Ask the sales manager (Settings → ERP access → Receive goods).';

  @override
  String receiveNotOpen(String state) {
    return 'This receipt is $state – nothing to receive.';
  }

  @override
  String get receiveEnterQty => 'Enter at least one received quantity';

  @override
  String get receiveShortTitle => 'Not everything arrived';

  @override
  String get receiveShortBody =>
      'Some products arrived short. Will the rest still come from the supplier?';

  @override
  String get receiveBackorder => 'Yes – keep the rest as a backorder';

  @override
  String get receiveNoBackorder => 'No – close it short';

  @override
  String get receiveOverTitle => 'More than ordered';

  @override
  String get receiveOverBody =>
      'Some quantities are more than what was ordered. Receive them anyway?';

  @override
  String get receiveAnyway => 'Receive anyway';

  @override
  String receiveDone(String name) {
    return '$name received';
  }

  @override
  String receiveDoneBackorder(String name, String backorder) {
    return '$name received – the rest is waiting in $backorder';
  }

  @override
  String get erpAccessReceives => 'Receive goods';

  @override
  String get erpAccessReceivesHint =>
      'May enter received quantities and validate receipts (Odoo test database for now). Needs Deliveries & receipts \"all\"';

  @override
  String receiveToReceive(int count) {
    return 'To receive ($count)';
  }

  @override
  String receiveReceivedTab(int count) {
    return 'Received ($count)';
  }

  @override
  String get receiveNoneReceived => 'Nothing received in the last 30 days';

  @override
  String get returnToVendor => 'Return to supplier';

  @override
  String returnTitle(String name) {
    return 'Return – $name';
  }

  @override
  String returnSent(String qty, String uom) {
    return 'Sent back $qty $uom';
  }

  @override
  String returnReturnedQty(String qty, String uom) {
    return 'returned $qty $uom';
  }

  @override
  String returnOfReceipt(String name) {
    return 'Return of $name';
  }

  @override
  String returnsTitle(int count) {
    return 'Returns to the supplier ($count)';
  }

  @override
  String get returnHowMany => 'How much goes back?';

  @override
  String get returnQtyLabel => 'Return';

  @override
  String get returnAllOfIt => 'Return all of it';

  @override
  String returnAtMost(String qty) {
    return 'At most $qty';
  }

  @override
  String get returnReasonTitle => 'Reason *';

  @override
  String get returnReasonDamaged => 'Damaged';

  @override
  String get returnReasonWrongItem => 'Wrong item';

  @override
  String get returnReasonExtra => 'More than ordered';

  @override
  String get returnReasonQuality => 'Quality problem';

  @override
  String get returnReasonOther => 'Other';

  @override
  String get returnNote => 'Details (optional)';

  @override
  String get returnNoteRequired => 'Details *';

  @override
  String get returnProblemQty => 'Enter how much goes back';

  @override
  String get returnProblemTooMuch =>
      'More than what can still go back on a line';

  @override
  String get returnProblemReason => 'Pick a reason';

  @override
  String get returnProblemNote => 'Write why the goods go back';

  @override
  String get returnLowersReceived =>
      'The purchase order\'s received quantity goes down by what goes back, so accounting expects a credit note or a replacement from the supplier.';

  @override
  String returnConfirmTitle(String vendor) {
    return 'Return to $vendor?';
  }

  @override
  String get returnConfirmBody =>
      'The goods leave the stock now and Odoo records the return.';

  @override
  String returnDone(String name) {
    return 'Returned – $name';
  }

  @override
  String get returnNothingLeft =>
      'Everything of this receipt has gone back already.';

  @override
  String get returnPill => 'Return';

  @override
  String get erpAccessWarehouses => 'Warehouses';

  @override
  String get erpAccessWarehousesHint =>
      'Receiving and returns: only the receipts of these warehouses. None ticked = every warehouse.';

  @override
  String erpAccessWarehousesOf(String name) {
    return 'Warehouses of $name';
  }

  @override
  String get erpAccessAllWarehouses => 'All warehouses';

  @override
  String receiveOtherWarehouse(String warehouse) {
    return 'This receipt is for $warehouse, not one of your warehouses – you can only look at it.';
  }

  @override
  String get returnPhotosTitle =>
      'Photos of the goods going back (damage, labels)';

  @override
  String receivePhotosMax(int count) {
    return 'At most $count files at a time';
  }

  @override
  String receivePhotosAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files added and attached in Odoo',
      one: '1 file added and attached in Odoo',
    );
    return '$_temp0';
  }

  @override
  String receivePhotosTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Photos and delivery note ($count)',
      zero: 'Photos and delivery note',
    );
    return '$_temp0';
  }

  @override
  String get receiveAddPhoto => 'Add photo';

  @override
  String get receivePhotosHint =>
      'Take a photo of the supplier\'s delivery note and of any damage. They are sent with the receipt and attached to it in Odoo.';

  @override
  String get receivePhotosHintLater =>
      'Add the delivery note or photos now – they are attached to the receipt in Odoo at once.';

  @override
  String get receivePhotoInOdoo => 'in Odoo';

  @override
  String get receivePhotoWaiting => 'Sent with the receipt';

  @override
  String get erpAccessBills => 'Vendor bills';

  @override
  String get erpAccessBillsHint =>
      'May enter, confirm, reset and cancel vendor bills (Odoo test database for now). Needs Purchasing \"all\"';

  @override
  String get billTestTitle => 'Test vendor bills';

  @override
  String get billTestEmpty =>
      'No vendor bills on the test database yet. Create one from a confirmed test purchase order (\"Create bill\"), or start a bill without an order.';

  @override
  String get billCreateFromPo => 'Create bill';

  @override
  String get billNoPo => 'Bill without an order';

  @override
  String billForOrder(String order) {
    return 'Bill for $order';
  }

  @override
  String billEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get billDate => 'Bill date';

  @override
  String get billDue => 'Due date';

  @override
  String get billDueHint => 'Empty = from the payment terms';

  @override
  String get billRef => 'Bill reference';

  @override
  String get billRefHint => 'The vendor\'s invoice number';

  @override
  String get billLinesFromPo => 'Order lines – quantity to bill';

  @override
  String get billZeroLeftOut =>
      'Starts with what\'s received and not billed yet. Lines left at 0 aren\'t put on the bill.';

  @override
  String billLineFacts(
    String ordered,
    String received,
    String billed,
    String uom,
  ) {
    return 'Ordered $ordered · received $received · billed $billed $uom';
  }

  @override
  String get billTooMuch =>
      'More than Odoo expects to bill (received / ordered − billed)';

  @override
  String get billTooMuchTitle => 'Bill more than expected?';

  @override
  String billTooMuchBody(String lines) {
    return 'These lines bill more than received or ordered and not billed yet: $lines. Odoo allows it.';
  }

  @override
  String get billLineProductOrText => 'Product or description';

  @override
  String get billLineText => 'Description';

  @override
  String get billAddLine => 'Add a line';

  @override
  String billUntaxedTotal(String amount) {
    return 'Untaxed total: $amount';
  }

  @override
  String get billTaxNote =>
      'Odoo adds VAT from the order\'s / product\'s taxes';

  @override
  String get billSaveDraft => 'Save as draft';

  @override
  String get billSaveConfirm => 'Save and confirm';

  @override
  String get billConfirm => 'Confirm bill';

  @override
  String billConfirmAsk(String name) {
    return 'Confirm $name? Odoo posts it to the accounts.';
  }

  @override
  String get billToDraft => 'Reset to draft';

  @override
  String get billCancel => 'Cancel bill';

  @override
  String billCancelAsk(String name) {
    return 'Cancel $name?';
  }

  @override
  String get billNeedDate => 'Pick the bill date';

  @override
  String get billDueBefore => 'The due date is before the bill date';

  @override
  String get billNeedLines => 'Add at least one line with a quantity';

  @override
  String get billBadPrice => 'Every line needs a price (0 or more)';

  @override
  String get billNeedProduct =>
      'Pick a product or type a description on every line';

  @override
  String get billNotAllowed =>
      'You can see vendor bills but not enter them. Ask the sales manager (Settings → ERP access → Vendor bills).';

  @override
  String billPostFailed(String error) {
    return 'Saved as a draft, but Odoo didn\'t confirm it: $error';
  }

  @override
  String get vendorTestTitle => 'Test vendors';

  @override
  String get vendorTestEmpty => 'No vendors added from WPC yet.';

  @override
  String get vendorNew => 'Add vendor';

  @override
  String get vendorAddNew => 'New vendor';

  @override
  String vendorEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get vendorIsCompany => 'Company';

  @override
  String get vendorIsPerson => 'Individual';

  @override
  String get vendorName => 'Name';

  @override
  String get vendorVat => 'VAT number';

  @override
  String get vendorCr => 'CR number';

  @override
  String get vendorPhone => 'Phone';

  @override
  String get vendorMobile => 'Mobile';

  @override
  String get vendorEmail => 'Email';

  @override
  String get vendorStreet => 'Street';

  @override
  String get vendorCity => 'City';

  @override
  String get vendorCountry => 'Country';

  @override
  String get vendorNoCountry => 'Not set';

  @override
  String get vendorCurrency => 'Purchase currency';

  @override
  String get vendorCurrencyHint => 'Odoo uses it for this vendor\'s RFQs';

  @override
  String get vendorCurrencyDefault => 'Company currency (SAR)';

  @override
  String get vendorNotes => 'Notes';

  @override
  String get vendorNeedName => 'Type the vendor name';

  @override
  String get vendorBadVat =>
      'A Saudi VAT number has 15 digits and starts and ends with 3';

  @override
  String get vendorBadEmail => 'The email address doesn\'t look right';

  @override
  String get vendorDuplicateNote =>
      'Odoo refuses a vendor with the same VAT, CR or name as an existing contact – use that one instead.';

  @override
  String vendorSaved(String name) {
    return '$name saved in Odoo';
  }

  @override
  String get vendorBadVatForeign =>
      'A VAT number has 5 to 20 letters and digits';

  @override
  String get vendorBadCr => 'A Saudi CR number has 10 digits';

  @override
  String get vendorBadCrForeign =>
      'A registration number has 3 to 20 letters and digits';

  @override
  String get vendorPhoneHint => '05X XXX XXXX, 011 XXX XXXX, or +country code';

  @override
  String get vendorMobileHint => '05X XXX XXXX, or +country code';

  @override
  String get vendorPhoneHintForeign =>
      'With the country code, e.g. +971 4 123 4567';

  @override
  String get vendorBadPhone => 'The phone number doesn\'t look right';

  @override
  String get vendorBadMobile => 'A Saudi mobile number is 05X XXX XXXX';

  @override
  String get vendorPhoneNeedsCode =>
      'Start a foreign number with its country code, e.g. +971…';

  @override
  String get vendorEmailHint => 'name@company.com';

  @override
  String get vendorBank => 'Bank account';

  @override
  String get vendorBankNote =>
      'Optional. Odoo uses it to pay this vendor. An account that already belongs to another contact in Odoo is refused.';

  @override
  String get vendorIban => 'IBAN';

  @override
  String get vendorIbanOrAccount => 'IBAN or account number';

  @override
  String get vendorBankName => 'Bank';

  @override
  String get vendorBic => 'SWIFT / BIC';

  @override
  String get vendorHolder => 'Account holder';

  @override
  String vendorHolderHint(String name) {
    return 'Leave empty = $name';
  }

  @override
  String vendorBankFound(String bank, String bic) {
    return '$bank · $bic';
  }

  @override
  String get vendorNoAccount => 'Type the IBAN or account number';

  @override
  String get vendorBadIban =>
      'A Saudi IBAN is SA and 22 more characters (24 in all) – check the number';

  @override
  String get vendorBadIbanForeign =>
      'The IBAN doesn\'t look right – check the number';

  @override
  String get vendorBadAccount => 'The account number doesn\'t look right';

  @override
  String get vendorBadBic =>
      'A SWIFT / BIC code has 8 or 11 letters and digits';

  @override
  String billCreditFor(String bill) {
    return 'Credit note for $bill';
  }

  @override
  String billCreditForOrder(String order) {
    return 'Credit note for $order';
  }

  @override
  String get billCreditForReturn => 'Record the vendor\'s credit note';

  @override
  String get billCreditFromPo => 'Credit note';

  @override
  String billCreditLineFacts(String billed, String left, String uom) {
    return 'On the bill: $billed · left to credit: $left $uom';
  }

  @override
  String get billCreditLinesFromBill => 'Bill lines – quantity to credit';

  @override
  String get billCreditLinesFromPo => 'Order lines – quantity to credit';

  @override
  String get billCreditNoPo => 'Credit note without a bill';

  @override
  String get billCreditNote => 'Credit note';

  @override
  String get billCreditNotes => 'Credit notes';

  @override
  String get billCreditOver => 'More than is left to credit on this line';

  @override
  String get billCreditPoHint =>
      'Starts with what was billed but not received (e.g. goods returned to the vendor). Lines left at 0 aren\'t put on the credit note.';

  @override
  String get billCreditRef => 'Vendor\'s credit note number';

  @override
  String get billCreditRefHint => 'The number on the vendor\'s credit note';

  @override
  String billCreditTooMuch(String lines) {
    return 'More than is left to credit: $lines';
  }

  @override
  String get billCreditZeroLeftOut =>
      'Type the quantity to credit on each line. Lines left at 0 aren\'t put on the credit note.';

  @override
  String get billDueVendorHint =>
      'Empty = from the vendor\'s payment terms. When the vendor has terms for this company, Odoo uses them.';

  @override
  String get billFilesHint =>
      'Add the vendor\'s invoice or credit note (PDF or photo). It is attached to it in Odoo when you save.';

  @override
  String get billFilesHintLater =>
      'Add the vendor\'s invoice, credit note or other papers – they are attached in Odoo at once.';

  @override
  String billFilesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vendor\'s invoice and papers ($count)',
      zero: 'Vendor\'s invoice and papers',
    );
    return '$_temp0';
  }

  @override
  String billOpenReversed(String name) {
    return 'Open bill $name';
  }

  @override
  String get vendorNoPaymentTerms => 'None (due date typed on each bill)';

  @override
  String get vendorPaymentTerms => 'Payment terms';

  @override
  String get vendorPaymentTermsNote =>
      'Odoo keeps them per company. New purchase orders and bills for this vendor get them, and the due date follows.';

  @override
  String vendorTermsFor(String company) {
    return 'Payment terms – $company';
  }

  @override
  String get odooTestClientTitle => 'Odoo customer (TEST database)';

  @override
  String get odooTestClientNone => 'Not on the Odoo test database yet.';

  @override
  String get odooTestClientFind => 'Find or create in Odoo';

  @override
  String odooTestClientLinked(int id, String name) {
    return 'Linked to #$id $name';
  }

  @override
  String get odooTestClientViaLive => 'same contact as on the live database';

  @override
  String get odooTestClientViaMatch => 'found by matching';

  @override
  String get odooTestClientViaCreated => 'created from WPC';

  @override
  String get odooTestClientViaManual => 'picked by hand';

  @override
  String get odooTestClientPush => 'Send CRM values';

  @override
  String get odooTestClientUnlink => 'Unlink';

  @override
  String get odooTestClientSeveral =>
      'Several Odoo contacts could be this client – pick one:';

  @override
  String get odooTestClientLink => 'Link';

  @override
  String odooTestClientTaken(int id, String name) {
    return '#$id $name is already linked to another client';
  }

  @override
  String odooTestClientDiffers(String fields) {
    return 'Odoo has other values in: $fields';
  }

  @override
  String odooTestClientSent(String fields) {
    return 'Sent: $fields';
  }

  @override
  String get odooTestClientNothing =>
      'Nothing to send – Odoo has the same values.';

  @override
  String odooTestClientSkipped(String reason) {
    return 'Not sent – $reason';
  }

  @override
  String odooTestClientError(String error) {
    return 'Last try failed: $error';
  }

  @override
  String odooTestClientAt(String time) {
    return 'Last change $time';
  }

  @override
  String get odooTestSyncTitle => 'Clients to Odoo (TEST database)';

  @override
  String get odooTestSyncHelp =>
      'When on, clients added in the app are created as customers on the Odoo test copy, or linked when they already exist there (never a duplicate), and edits of linked clients are sent. Imported clients are left out and nothing is deleted. Each client page shows its state.';

  @override
  String odooClientAddedToOdoo(String name) {
    return '$name was added to Odoo (test database)';
  }

  @override
  String odooClientLinkedInOdoo(String name) {
    return '$name is linked to its contact in Odoo (test database)';
  }

  @override
  String odooClientNeedsCheck(String name) {
    return '$name wasn\'t sent to Odoo – check it on the client page';
  }

  @override
  String get odooTestNightTitle => 'Nightly check';

  @override
  String odooTestNightSummary(int onOdoo, int clients) {
    return '$onOdoo of $clients clients are on Odoo';
  }

  @override
  String odooTestNightDetails(
    int created,
    int linked,
    int several,
    int noName,
    int failed,
  ) {
    return 'Created $created · linked $linked · $several need a pick · $noName without a name · $failed failed';
  }

  @override
  String odooTestNightWaiting(int count) {
    return '$count still to add – the next run goes on';
  }

  @override
  String odooTestNightLast(String time) {
    return 'Last check $time';
  }

  @override
  String get odooTestNightRun => 'Check now';

  @override
  String get odooTestNightNone =>
      'Not checked yet – runs every night from 00:00 while the switch is on.';

  @override
  String get changeLogTitle => 'History';

  @override
  String get changeLogShow => 'Show history';

  @override
  String get changeLogHide => 'Hide history';

  @override
  String get changeLogEmpty =>
      'No changes recorded yet. Changes are recorded from 19/12/2026 on.';

  @override
  String get changeLogAutomatic => 'WPC (automatic)';

  @override
  String get changeLogUnknownPerson => 'Unknown (older app version)';

  @override
  String get changeLogEmptyValue => 'empty';

  @override
  String changeLogVia(String name) {
    return 'via $name';
  }

  @override
  String get changeLogFailed => 'Failed';

  @override
  String get changeLogConflict => 'Changed in Odoo meanwhile';

  @override
  String get changeLogTest => 'Test database';

  @override
  String get changeLogLess => 'Show less';

  @override
  String changeLogMore(int count) {
    return 'Show $count more';
  }

  @override
  String get erpAccessLanded => 'Landed costs';

  @override
  String get erpAccessLandedHint =>
      'May create, change, validate and cancel landed costs from vendor bills (Odoo test database for now). Needs Purchasing \"all\"';

  @override
  String get erpAccessPayVendors => 'Pay vendors';

  @override
  String get erpAccessPayVendorsHint =>
      'May pay vendor bills and pay vendors without a bill (Odoo test database for now). A payment can\'t be taken back from WPC. Needs Purchasing \"all\"';

  @override
  String get landedTestTitle => 'Test landed costs';

  @override
  String get landedHowItWorks =>
      'Like Odoo: a confirmed bill with landed-cost lines (customs, freight, clearance, Fasah, Mawani …) → Create landed cost → pick the received transfers of the shipment → Odoo spreads the cost over the products → Validate adds it to the stock value.';

  @override
  String landedWaitingBills(int n) {
    return 'Bills waiting for a landed cost ($n)';
  }

  @override
  String landedWaitingFilter(int n) {
    return 'Waiting for landed cost ($n)';
  }

  @override
  String landedOnBill(String amount) {
    return 'Landed costs on the bill: $amount';
  }

  @override
  String get landedCreate => 'Create landed cost';

  @override
  String landedMade(int n) {
    return 'Landed costs ($n)';
  }

  @override
  String get landedTestEmpty =>
      'No landed costs made from WPC yet. Open a confirmed test bill that has landed-cost lines and tap \"Create landed cost\".';

  @override
  String landedComputeFailed(String error) {
    return 'Saved, but Odoo couldn\'t spread the cost: $error';
  }

  @override
  String landedReceivedOn(String day) {
    return 'received $day';
  }

  @override
  String landedEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String landedNewTitle(String bill) {
    return 'Landed cost from $bill';
  }

  @override
  String get landedSplitLabel => 'Split by';

  @override
  String get landedNeedAmounts => 'Every cost needs an amount (0 or more).';

  @override
  String landedReceiptsTitle(int n) {
    return 'Transfers the cost goes on ($n picked)';
  }

  @override
  String get landedReceiptsHint =>
      'Received receipts of the bill\'s company; those of the bill\'s purchase orders first. Usually the At Sea receipt of the shipment.';

  @override
  String get landedNeedReceipts => 'Pick at least one received transfer.';

  @override
  String get landedReceiptSearch => 'Search receipt, order, vendor or product';

  @override
  String get landedNoReceipts => 'No received receipts found.';

  @override
  String landedMoreReceipts(int n) {
    return '$n more – search to narrow the list';
  }

  @override
  String get landedSaveCompute => 'Save and compute';

  @override
  String get landedCreateCompute => 'Create and compute';

  @override
  String get landedPosted => 'Posted';

  @override
  String get landedNotComputed => 'Not computed';

  @override
  String get landedValidate => 'Validate';

  @override
  String get landedValidateAsk =>
      'Validate this landed cost? Odoo adds it to the stock value of the products.';

  @override
  String get landedCancelAsk => 'Cancel this landed cost?';

  @override
  String get landedColCost => 'Cost';

  @override
  String get landedTabProducts => 'Products';

  @override
  String get landedNoSplitYet =>
      'Odoo hasn\'t spread this cost over the products yet. Edit and save to compute again.';

  @override
  String get landedColBefore => 'Value before';

  @override
  String get landedColAdded => 'Added';

  @override
  String get landedColAfter => 'Value after';

  @override
  String get landedSplitEqual => 'Equal';

  @override
  String get landedSplitQty => 'By quantity';

  @override
  String get landedSplitCost => 'By current cost';

  @override
  String get landedSplitWeight => 'By weight';

  @override
  String get landedSplitVolume => 'By volume';

  @override
  String get payJournalsFailed =>
      'Couldn\'t read the bank and cash journals from Odoo.';

  @override
  String get payJournal => 'Pay from (journal)';

  @override
  String get payNeedJournal => 'Pick the bank or cash journal';

  @override
  String get payPickCompanyFirst => 'Pick the company first';

  @override
  String get payDate => 'Payment date';

  @override
  String get payAmount => 'Amount';

  @override
  String get payNeedAmount => 'Enter the amount';

  @override
  String get payOverDue => 'More than the amount due';

  @override
  String payDueHint(String amount) {
    return 'Due: $amount';
  }

  @override
  String get payMemo => 'Memo';

  @override
  String get payConfirmTitle => 'Pay the vendor?';

  @override
  String get payNoUndo =>
      'Odoo keeps payments in its audit trail: WPC can\'t take this payment back. A mistake has to be fixed in Odoo.';

  @override
  String get payConfirm => 'Yes, pay';

  @override
  String payBillTitle(String bill) {
    return 'Pay $bill';
  }

  @override
  String payPartial(String amount) {
    return '$amount stays open on the bill.';
  }

  @override
  String get payPay => 'Pay';

  @override
  String payAsk(String amount, String vendor) {
    return 'Pay $amount to $vendor?';
  }

  @override
  String get payNewTitle => 'Payment without a bill';

  @override
  String get payOnAccountHint =>
      'Like Odoo\'s vendor payment: the amount stays \"on account\" with the vendor until it is matched to a bill in Odoo.';

  @override
  String get payTestTitle => 'Test vendor payments';

  @override
  String get payWithoutBill => 'Payment without a bill';

  @override
  String get payTestEmpty =>
      'No payments made from WPC yet. Open a confirmed test bill and tap \"Pay\", or pay a vendor without a bill.';

  @override
  String get payOnAccount => 'On account';

  @override
  String get payInProcess => 'In process';

  @override
  String get payPaid => 'Paid';

  @override
  String get payRejected => 'Rejected';

  @override
  String get payMethod => 'Method';

  @override
  String get payTabPayments => 'Payments';

  @override
  String get atSeaTitle => 'At sea';

  @override
  String get atSeaHint =>
      'Shipments on the way to Saudi Warehouse: Odoo\'s open \"At Sea - KSA\" receipts (ETA = the receipt\'s scheduled date), and per product the Saudi Warehouse\'s incoming quantity.';

  @override
  String atSeaShipments(int n) {
    return 'Shipments ($n)';
  }

  @override
  String atSeaProducts(int n) {
    return 'Products ($n)';
  }

  @override
  String get atSeaSearch => 'Search shipment, order, vendor or product';

  @override
  String atSeaLateCount(int n) {
    return '$n past their ETA – update the date in Odoo or receive them';
  }

  @override
  String get atSeaNone => 'Nothing at sea.';

  @override
  String atSeaQty(String qty) {
    return '$qty units';
  }

  @override
  String atSeaEta(String day) {
    return 'ETA $day';
  }

  @override
  String atSeaEtaPassed(int n) {
    return '$n days late';
  }

  @override
  String invPdfTab(int n) {
    return 'Invoices ($n)';
  }

  @override
  String get invPdfTabPlain => 'Invoices';

  @override
  String get invPdfSearch => 'Search invoice, order or product';

  @override
  String get invPdfUnpaid => 'Unpaid only';

  @override
  String invPdfDownload(int n) {
    return 'Download PDFs ($n)';
  }

  @override
  String invPdfHasPdf(int a, int b) {
    return '$a of $b have a PDF in Odoo (made when the invoice is printed or sent from Odoo)';
  }

  @override
  String invPdfTooMany(int n) {
    return 'Up to $n at a time: the first $n are downloaded';
  }

  @override
  String invPdfSelectAll(int n) {
    return 'Select all ($n)';
  }

  @override
  String get invPdfNoPdf => 'No PDF in Odoo yet';

  @override
  String get invPdfOpen => 'PDF';

  @override
  String get invPdfEmpty => 'No confirmed invoices.';

  @override
  String invPdfReading(int done, int total) {
    return 'Reading PDFs from Odoo… $done of $total';
  }

  @override
  String get invPdfNone => 'No PDF downloaded';

  @override
  String invPdfSome(int n, int total) {
    return '$n of $total PDFs downloaded';
  }

  @override
  String invPdfMissing(int n) {
    return '$n have no PDF in Odoo yet. Odoo makes it when the invoice is printed or sent; print or send it from Odoo, then try again:';
  }

  @override
  String invPdfFailed(int n) {
    return '$n couldn\'t be read from Odoo (try again):';
  }

  @override
  String notifKamTaskAdded(String name, String task) {
    return '$name added a task: “$task”';
  }

  @override
  String notifKamTaskReopened(String name, String task) {
    return '$name opened “$task” again';
  }

  @override
  String get kamTaskAddedByKam => 'Added by the KAM';

  @override
  String kamTaskAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get kamTaskNew => 'New task';

  @override
  String get kamTaskMeetingLabel => 'Meeting';

  @override
  String get kamTaskTextLabel => 'Task';

  @override
  String get kamTaskAddedSaved => 'Task added';

  @override
  String get kamTaskReopenedSaved => 'Task opened again';

  @override
  String get kamTaskDeleteConfirm => 'Delete this task?';

  @override
  String get kamTaskOpenMeeting => 'Open meeting';

  @override
  String get kamTaskStatusOpen => 'Open';

  @override
  String get kamTaskStatusDone => 'Done';

  @override
  String get kamTaskNoMeeting => 'No meeting – my own task';

  @override
  String get kamTaskEdit => 'Edit task';

  @override
  String get kamTaskSaved => 'Task saved';

  @override
  String get waTitle => 'WhatsApp';

  @override
  String get waNoChats =>
      'No chats yet. Messages sent to the connected WhatsApp numbers appear here.';

  @override
  String get waPickChat => 'Pick a chat on the left.';

  @override
  String get waSearch => 'Search name, number or client';

  @override
  String get waTypeMessage => 'Type a message';

  @override
  String get waSend => 'Send';

  @override
  String get waWindowClosed =>
      'The customer\'s last message was more than 24 hours ago. WhatsApp now allows only an approved template message (coming in a later step).';

  @override
  String waWindowOpen(String time) {
    return 'You can reply freely until $time';
  }

  @override
  String waMediaSaving(String type) {
    return 'Saving the $type…';
  }

  @override
  String waMediaNotKept(String type) {
    return '$type – file not kept';
  }

  @override
  String waMediaFailed(String type) {
    return '$type – couldn\'t be saved';
  }

  @override
  String waMediaTooBig(String type) {
    return '$type – too big to keep';
  }

  @override
  String get waVoiceMessage => 'Voice message';

  @override
  String get waTypeImage => 'Photo';

  @override
  String get waTypeVideo => 'Video';

  @override
  String get waTypeAudio => 'Audio';

  @override
  String get waTypeSticker => 'Sticker';

  @override
  String get waTypeDocument => 'Document';

  @override
  String get waPlay => 'Play';

  @override
  String get waStop => 'Stop';

  @override
  String get waOpenFull => 'Open';

  @override
  String get waPause => 'Pause';

  @override
  String get waReply => 'Reply';

  @override
  String get waForward => 'Forward';

  @override
  String get waCopy => 'Copy';

  @override
  String get waDownload => 'Download';

  @override
  String get waDelete => 'Delete';

  @override
  String get waCopied => 'Copied';

  @override
  String get waYou => 'You';

  @override
  String get waSomeone => 'Someone';

  @override
  String get waForwarded => 'Forwarded';

  @override
  String get waQuoteMissing => 'Original message not shown';

  @override
  String get waDeletedShort => 'Deleted message';

  @override
  String waDeletedBy(String name, String time) {
    return 'Deleted in WPC by $name · $time';
  }

  @override
  String get waDeleteTitle => 'Delete this message?';

  @override
  String get waDeleteBody =>
      'It is removed from WPC with its file, and a line \"deleted by you\" stays in the chat. The customer still has it on their phone: WhatsApp doesn\'t let businesses take back a message.';

  @override
  String waActionFailed(String error) {
    return 'Didn\'t work: $error';
  }

  @override
  String get waForwardTitle => 'Forward to';

  @override
  String get waSearchChats => 'Search chats';

  @override
  String get waForwardHint =>
      'Only chats where the customer wrote in the last 24 hours can get it (WhatsApp\'s rule).';

  @override
  String get waForwardWindowClosed => '24 hours passed';

  @override
  String waForwardTo(int count) {
    return 'Forward ($count)';
  }

  @override
  String waForwardSent(int count) {
    return 'Sent to $count chats';
  }

  @override
  String waForwardClosed(int count) {
    return '$count skipped: 24 hours passed';
  }

  @override
  String waReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get waZoomIn => 'Zoom in (+)';

  @override
  String get waZoomOut => 'Zoom out (−)';

  @override
  String get waSendOnWhatsapp => 'Send on WhatsApp';

  @override
  String get waSendDocTitle => 'Send on WhatsApp';

  @override
  String get waNoNumbersYet => 'No WhatsApp number is connected yet.';

  @override
  String get waSendTo => 'Send to';

  @override
  String get waOtherNumber => 'Other number';

  @override
  String get waPhoneNumber => 'WhatsApp number';

  @override
  String get waPhoneHint => '05… or with + and the country code';

  @override
  String get waPhoneBad => 'Not a WhatsApp number';

  @override
  String get waSendFrom => 'Send from';

  @override
  String get waGreetName => 'Customer name (in the greeting)';

  @override
  String get waGoesAsMessage =>
      'The customer wrote in the last 24 hours: this goes as a normal message.';

  @override
  String get waGoesAsTemplate =>
      'No message from the customer in the last 24 hours: this goes as the approved template.';

  @override
  String get waParamNumber => 'Number';

  @override
  String get waParamValidUntil => 'Valid until';

  @override
  String get waParamDate => 'Date';

  @override
  String get waParamAmount => 'Amount';

  @override
  String get waParamBalance => 'Balance';

  @override
  String get waParamMessage => 'Message';

  @override
  String get waTplNotCreated => 'Not created';

  @override
  String get waTplApproved => 'Approved';

  @override
  String get waTplPending => 'Waiting for Meta\'s review';

  @override
  String get waTplRejected => 'Rejected';

  @override
  String get waTemplateLabel => 'Template';

  @override
  String get waSentAsTemplate => 'Sent as a template';

  @override
  String get waSentAsMessage => 'Sent';

  @override
  String get waOpenChat => 'Open chat';

  @override
  String get waTemplateNotApprovedYet =>
      'Meta hasn\'t approved this template yet, and the customer hasn\'t written in the last 24 hours.';

  @override
  String get waRefresh => 'Refresh';

  @override
  String get waTemplatesTitle => 'Message templates';

  @override
  String get waTemplatesIntro =>
      'Templates let you send quotations, invoices, statements and news to customers who haven\'t written in the last 24 hours. Meta reviews each template (minutes to a day). Quotation, invoice and statement are utility messages; news is marketing: it costs more and goes only to customers who haven\'t pressed \"Stop updates\".';

  @override
  String get waCreateTemplates => 'Create in Meta';

  @override
  String get waTemplatesSent => 'Sent to Meta for review';

  @override
  String get waTemplatesAllSent => 'Every template has been sent to Meta.';

  @override
  String get waTemplateTexts => 'Template texts';

  @override
  String get waTemplateCol => 'Template';

  @override
  String get waTemplateKind => 'Kind';

  @override
  String get waTplQuotation => 'Quotation';

  @override
  String get waTplInvoice => 'Invoice';

  @override
  String get waTplStatement => 'Statement';

  @override
  String get waTplNews => 'News and updates';

  @override
  String get waTplUtility => 'Utility';

  @override
  String get waTplMarketing => 'Marketing';

  @override
  String get waTplPhotoOnTop => 'Photo';

  @override
  String get waTplPdfOnTop => 'PDF file';

  @override
  String get waNewsTitle => 'Send news';

  @override
  String get waNewsIntro =>
      'A photo with a short text, sent to each customer in their language (English or Arabic) with the approved news template. Customers can press \"Stop updates\" and then get no more news.';

  @override
  String get waNewsBadPhoto => 'This photo can\'t be read';

  @override
  String get waNewsPickPhoto => 'Choose a photo';

  @override
  String get waNewsChangePhoto => 'Change the photo';

  @override
  String get waNewsTextEn => 'Text in English';

  @override
  String get waNewsTextAr => 'Text in Arabic';

  @override
  String get waNewsOneLine =>
      'WhatsApp templates take no line breaks: lines are joined with spaces.';

  @override
  String get waNewsPreview => 'What customers get';

  @override
  String get waNewsChatOnly => 'WhatsApp chat, not a client';

  @override
  String get waNewsOptedOut => 'Stopped updates';

  @override
  String get waNewsMessageTab => 'Message';

  @override
  String get waNewsConfirmBody =>
      'Each message is a paid marketing message from Meta. It can\'t be taken back once sent.';

  @override
  String waTemplateNotReady(String lang, String status) {
    return 'The customer hasn\'t written in the last 24 hours, so this needs the $lang template, which is: $status.';
  }

  @override
  String waNewsConfirmTitle(int count) {
    return 'Send the news to $count people?';
  }

  @override
  String waNewsProgress(int done, int count) {
    return 'Sent $done of $count';
  }

  @override
  String waNewsSendTo(int count) {
    return 'Send to $count';
  }

  @override
  String waNewsSelectShown(int count) {
    return 'Select all shown ($count)';
  }

  @override
  String waNewsPicked(int count) {
    return 'Recipients ($count)';
  }

  @override
  String waNewsSent(int count) {
    return 'Sent to $count';
  }

  @override
  String waNewsSkippedOptOut(int count) {
    return '$count skipped: stopped updates';
  }

  @override
  String waNewsNotApproved(int count) {
    return '$count not sent: template not approved';
  }

  @override
  String waNewsFailed(int count) {
    return '$count failed';
  }

  @override
  String get waPanelTitle => 'Client records';

  @override
  String get waPanelQuotations => 'Quotations';

  @override
  String get waPanelOrders => 'Sales orders';

  @override
  String get waPanelInvoices => 'Invoices';

  @override
  String get waPanelVisits => 'Visits and calls';

  @override
  String get waPanelStatement => 'Statement';

  @override
  String get waPanelStatementRow => 'Statement of account';

  @override
  String get waPanelStatementHint => 'Read from Odoo when you send it';

  @override
  String get waPanelDragHint =>
      'Drag a document onto the chat to send it as a PDF';

  @override
  String get waPanelNoPdf =>
      'Odoo has no PDF for this one yet: print or send it in Odoo first';

  @override
  String waDropHere(String name) {
    return 'Drop to send $name';
  }

  @override
  String waPreparingDoc(String name) {
    return 'Preparing $name…';
  }

  @override
  String get waMarkRead => 'Mark as read';

  @override
  String waMarkAllRead(int n) {
    return 'Mark all as read ($n)';
  }

  @override
  String get waPanelNone => 'None yet';

  @override
  String get waPanelShowLess => 'Show less';

  @override
  String get waLocation => 'Location';

  @override
  String get waOpenInMaps => 'Open in Maps';

  @override
  String waPanelShowAll(int n) {
    return 'Show all ($n)';
  }

  @override
  String get waAllNumbers => 'All numbers';

  @override
  String waOnNumber(String name, String phone) {
    return 'on $name ($phone)';
  }

  @override
  String get waNumberName => 'Name of this number';

  @override
  String get waNumberNameHint => 'e.g. Showroom Riyadh, Wissam, Marketing';

  @override
  String get waBroadcastNumber => 'Send news from this number';

  @override
  String get waBroadcastNumberHelp =>
      'Only one number sends news to customers; turning it on here turns it off on the others.';

  @override
  String get waBroadcastLocked =>
      'News always goes from this number. Change it on the WhatsApp numbers page.';

  @override
  String get waBroadcastPickHint =>
      'Tip: choose one number for news on the WhatsApp numbers page.';

  @override
  String get reorderInTransfer => 'In transfer between our warehouses';

  @override
  String get reorderInTransferNote =>
      'Odoo holds this stock for transfers between our own locations (for example KSA/Input → KSA/Stock). It is promised to no customer, so it counts as free here.';

  @override
  String get waFromPhone => 'sent from the phone';

  @override
  String get waFromHistory => 'chat history';

  @override
  String get waOpenClient => 'Open client';

  @override
  String get waNotAClient => 'No client with this number';

  @override
  String waSeveralClients(int n) {
    return '$n clients have this number';
  }

  @override
  String waSendFailed(String error) {
    return 'Not sent: $error';
  }

  @override
  String waAttachment(String type) {
    return '$type – file not kept';
  }

  @override
  String get waToday => 'Today';

  @override
  String get waYesterday => 'Yesterday';

  @override
  String get waNumbersTitle => 'WhatsApp numbers';

  @override
  String get waConnect => 'Connect WhatsApp';

  @override
  String get waConnecting => 'Connecting…';

  @override
  String get waConnectWebOnly =>
      'Numbers are connected from the web dashboard.';

  @override
  String get waLoadingSignup => 'Loading Meta\'s sign-up…';

  @override
  String get waNoNumbers => 'No WhatsApp number is connected yet.';

  @override
  String get waChangeConfigId => 'Change the Embedded Signup configuration ID';

  @override
  String get waConfigMissingTitle => 'Embedded Signup isn\'t set up yet';

  @override
  String get waConfigMissingHelp =>
      'In the Meta app: Facebook Login for Business → Configurations → Create configuration, login variation \"WhatsApp Embedded Signup\". Paste its configuration ID here.';

  @override
  String get waConfigIdLabel => 'Configuration ID';

  @override
  String get waConfigIdHint => 'e.g. 1234567890123456';

  @override
  String get waConnectIntro =>
      'Meta\'s sign-up opens in a pop-up. Sign in with the Facebook account that manages the company\'s WhatsApp, pick the business portfolio and the number, and finish every step.';

  @override
  String get waModeCoexistence =>
      'Keep using the WhatsApp Business app on the phone';

  @override
  String get waModeCoexistenceHelp =>
      'Recommended. The salesperson keeps chatting on the phone; every message also comes to WPC, with the last 6 months of chats.';

  @override
  String get waModeApiOnly => 'WPC only (new number)';

  @override
  String get waModeApiOnlyHelp =>
      'For a number that isn\'t on WhatsApp yet. It can then be used only from WPC, not from a WhatsApp app.';

  @override
  String get waNumberUsedBy => 'Used by';

  @override
  String get waNobody => 'Nobody';

  @override
  String get waConnectPopupNote =>
      'Allow pop-ups for this site if the browser asks.';

  @override
  String get waContinueWithMeta => 'Continue with Meta';

  @override
  String get waConnectCancelled =>
      'The sign-up was closed before it finished. Nothing was connected.';

  @override
  String waConnectMetaError(String error) {
    return 'Meta stopped the sign-up: $error';
  }

  @override
  String get waConnectFailed => 'Not connected';

  @override
  String get waConnectedTitle => 'Number connected';

  @override
  String get waConnectedWithProblems => 'Connected, but some steps failed';

  @override
  String get waConnectedByHand =>
      'Connected by hand in Meta (e.g. the test number)';

  @override
  String waConnectedOn(String time) {
    return 'Connected $time';
  }

  @override
  String waLastMessageAt(String time) {
    return 'Last message event $time';
  }

  @override
  String get waStepSubscribe => 'Messages come to WPC';

  @override
  String get waStepContacts => 'Contacts shared';

  @override
  String get waStepHistory => 'Chat history requested';

  @override
  String get waStepRegister => 'Number registered';

  @override
  String get poke => 'Poke';

  @override
  String pokeTooltip(String name) {
    return 'Poke $name: a loud alert on their phone';
  }

  @override
  String pokeSent(String name) {
    return '$name was poked – their phone rings loudly now.';
  }

  @override
  String pokeTooSoon(int min) {
    return 'Poked a moment ago. You can poke again in $min min.';
  }

  @override
  String pokeBanner(String names) {
    return '$names is waiting for you – please check in.';
  }

  @override
  String get pokeYourManager => 'Your manager';

  @override
  String get pokeOnMyWay => 'I\'m on my way';

  @override
  String notifPoke(String name) {
    return '$name is waiting for you – please check in now.';
  }

  @override
  String notifPokeGeneral(String name) {
    return '$name is asking for you – please answer now.';
  }

  @override
  String pokeBannerGeneral(String names) {
    return '$names is asking for you – please answer now.';
  }

  @override
  String notifPokeReply(String name) {
    return '$name is on the way.';
  }

  @override
  String pokedBy(String name, String time) {
    return 'Poked by $name at $time';
  }

  @override
  String get pokeNoteLate =>
      'Poke rings their phone loudly (alarm volume on Android), once every 5 minutes.';

  @override
  String get pokeTitle => 'Your manager poked you';

  @override
  String get srRules => 'Rules';

  @override
  String srRulesCount(int n) {
    return 'Rules ($n)';
  }

  @override
  String get srAddRule => 'Add rule';

  @override
  String get srNoRules =>
      'No rules yet. A rule keeps only some customers, countries, salespeople … or leaves them out of the report.';

  @override
  String get srRuleKeepOnly => 'Keep only';

  @override
  String get srRuleLeaveOut => 'Leave out';

  @override
  String srRuleOnly(String field, String values) {
    return '$field: only $values';
  }

  @override
  String srRuleWithout(String field, String values) {
    return '$field: without $values';
  }

  @override
  String srMoreValues(int n) {
    return '+$n more';
  }

  @override
  String get srSelectAll => 'Select all';

  @override
  String get srClearValues => 'Clear';

  @override
  String get srOnlyThis => 'Only';

  @override
  String get srAllValues => 'All';

  @override
  String srPickedOf(int picked, int total) {
    return '$picked of $total';
  }

  @override
  String get srSearchValues => 'Search';

  @override
  String get srApply => 'Apply';

  @override
  String get srDeleteRule => 'Delete rule';

  @override
  String get srEditRule => 'Edit rule';

  @override
  String get srRuleField => 'Field';

  @override
  String get srPickValue => 'Tick at least one value';

  @override
  String get srSplitBy => 'Split by';

  @override
  String get srCountry => 'Country';

  @override
  String get srState => 'State / region';

  @override
  String get srRuleOff => 'Switched off';

  @override
  String get srRulesNote =>
      'Rules apply to the pivot, the list and the graph, and are kept in favorites.';

  @override
  String get peopleMap => 'People map';

  @override
  String get pmLiveNow => 'Live now';

  @override
  String get pmNotLive => 'Not live';

  @override
  String get pmPhoneProblem => 'Phone problem';

  @override
  String get pmAllDepartments => 'All departments';

  @override
  String get pmPhoneAllGood => 'Phone: all good';

  @override
  String get pmOpenGoogleMaps => 'Google Maps';

  @override
  String get waNoNumberForYou =>
      'No company WhatsApp number is connected for you yet. Ask your manager to connect it.';

  @override
  String waViewOnly(String name) {
    return 'You can read this chat. Only $name answers from this number.';
  }

  @override
  String get scoreTime => 'Time with clients';

  @override
  String get scoreSalesValue => 'Sales value';

  @override
  String get scoreOrders => 'Sales orders';

  @override
  String get scoreVisitsHow =>
      'Visits + calls ÷ target. A target on the person\'s user form wins.';

  @override
  String get scoreTimeHow => 'Hours at clients measured by GPS ÷ target.';

  @override
  String get scoreNewClientsHow =>
      'Clients they added that have had a visit, a call or an order ÷ target.';

  @override
  String get scoreSalesValueHow =>
      'Confirmed orders of their clients in SAR, before VAT ÷ target.';

  @override
  String get scoreOrdersHow =>
      'Number of confirmed orders of their clients ÷ target.';

  @override
  String get scoreTimeHours => 'Time with clients (hours)';

  @override
  String get scoreSalesValueSar => 'Sales value (SAR before VAT)';

  @override
  String get scoreSettings => 'Score';

  @override
  String get scoreSettingsSubtitle =>
      'Points and monthly targets of the Reports score';

  @override
  String get scorePoints => 'Points';

  @override
  String get scorePointsHelp =>
      'The points of each part when its target is reached. They must add up to 100; 0 leaves a part out.';

  @override
  String scorePointsTotal(int n) {
    return 'Total: $n of 100';
  }

  @override
  String get scoreTargets => 'Monthly targets';

  @override
  String get scoreTargetsHelp =>
      'What a full month of work needs for all the points. Shorter periods, holidays and leave lower the targets.';

  @override
  String get scorePersonSales => 'Sales target per person';

  @override
  String get scorePersonSalesHelp =>
      'SAR a month before VAT. Empty = the monthly target above.';

  @override
  String get scoreDoneTarget => 'Done / target';

  @override
  String scoreNoSales(int max) {
    return 'You have no access to sales orders, so the score is out of $max.';
  }

  @override
  String get rsTitle => 'Sales orders by salesperson';

  @override
  String get rsHelp =>
      'A sale counts for the client\'s salesperson in WPC CRM on the day of the order, whoever is on it in Odoo.';

  @override
  String get rsCrmSalesperson => 'Salesperson in WPC';

  @override
  String get rsOdooSalesperson => 'Salesperson in Odoo';

  @override
  String get rsNobody => 'Nobody';

  @override
  String get rsSame => 'Same';

  @override
  String get rsDifferent => 'Different in Odoo';

  @override
  String get rsNoOwner => 'Client has no salesperson';

  @override
  String get rsNoClient => 'Not linked to a WPC client';

  @override
  String rsIssuesCount(int n) {
    return 'To check ($n)';
  }

  @override
  String get rsNoAccess => 'You have no access to sales orders.';

  @override
  String rsWarning(int n, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n orders are',
      one: '1 order is',
    );
    return '$_temp0 under another name in Odoo (SAR $value)';
  }

  @override
  String rsUnassigned(int n, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n orders count',
      one: '1 order counts',
    );
    return '$_temp0 for nobody (SAR $value)';
  }

  @override
  String rsOrdersShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n orders',
      one: '1 order',
    );
    return '$_temp0';
  }

  @override
  String get rsColumn => 'Sales (SAR)';
}
