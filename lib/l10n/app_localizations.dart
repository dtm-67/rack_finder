import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get navParts;

  /// No description provided for @navRacks.
  ///
  /// In en, this message translates to:
  /// **'Racks'**
  String get navRacks;

  /// No description provided for @navData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get navData;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Spare parts, and where they are kept'**
  String get tagline;

  /// No description provided for @stockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock value'**
  String get stockValue;

  /// No description provided for @unpriced.
  ///
  /// In en, this message translates to:
  /// **'Leaves out {count, plural, =1{1 part} other{{count} parts}} with no price'**
  String unpriced(int count);

  /// No description provided for @statParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get statParts;

  /// No description provided for @statPieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get statPieces;

  /// No description provided for @statRacks.
  ///
  /// In en, this message translates to:
  /// **'Racks used'**
  String get statRacks;

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'{used} of {total}'**
  String ofTotal(int used, int total);

  /// No description provided for @addAPart.
  ///
  /// In en, this message translates to:
  /// **'Add a part'**
  String get addAPart;

  /// No description provided for @findAPart.
  ///
  /// In en, this message translates to:
  /// **'Find a part'**
  String get findAPart;

  /// No description provided for @browseRacks.
  ///
  /// In en, this message translates to:
  /// **'Browse racks'**
  String get browseRacks;

  /// No description provided for @addPart.
  ///
  /// In en, this message translates to:
  /// **'Add part'**
  String get addPart;

  /// No description provided for @editPart.
  ///
  /// In en, this message translates to:
  /// **'Edit part'**
  String get editPart;

  /// No description provided for @deletePart.
  ///
  /// In en, this message translates to:
  /// **'Delete part'**
  String get deletePart;

  /// No description provided for @partCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part} other{{count} parts}}'**
  String partCount(int count);

  /// No description provided for @rowCount.
  ///
  /// In en, this message translates to:
  /// **'Imported {count, plural, =1{1 row} other{{count} rows}}'**
  String rowCount(int count);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, part no, truck or rack'**
  String get searchHint;

  /// No description provided for @noParts.
  ///
  /// In en, this message translates to:
  /// **'No parts found'**
  String get noParts;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'qty'**
  String get qty;

  /// No description provided for @qtyField.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qtyField;

  /// No description provided for @part.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get part;

  /// No description provided for @fits.
  ///
  /// In en, this message translates to:
  /// **'Fits {models}'**
  String fits(String models);

  /// No description provided for @out.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get out;

  /// No description provided for @in_.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get in_;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes yet'**
  String get noChanges;

  /// No description provided for @stockIn.
  ///
  /// In en, this message translates to:
  /// **'Stock in'**
  String get stockIn;

  /// No description provided for @stockOut.
  ///
  /// In en, this message translates to:
  /// **'Stock out'**
  String get stockOut;

  /// No description provided for @corrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get corrected;

  /// No description provided for @onlyOnShelf.
  ///
  /// In en, this message translates to:
  /// **'Only {count} on this shelf'**
  String onlyOnShelf(int count);

  /// No description provided for @enterOne.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 or more'**
  String get enterOne;

  /// No description provided for @takeOutOf.
  ///
  /// In en, this message translates to:
  /// **'Take out of {code}'**
  String takeOutOf(String code);

  /// No description provided for @addTo.
  ///
  /// In en, this message translates to:
  /// **'Add to {code}'**
  String addTo(String code);

  /// No description provided for @onShelfNow.
  ///
  /// In en, this message translates to:
  /// **'{count} on the shelf now'**
  String onShelfNow(int count);

  /// No description provided for @oneLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get oneLess;

  /// No description provided for @oneMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get oneMore;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @takeOut.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get takeOut;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @racksHelp.
  ///
  /// In en, this message translates to:
  /// **'Rows A to {last}, top to bottom. Filled rows have stock'**
  String racksHelp(String last);

  /// No description provided for @rackEmpty.
  ///
  /// In en, this message translates to:
  /// **'Rack {rack}, empty'**
  String rackEmpty(int rack);

  /// No description provided for @rackFilled.
  ///
  /// In en, this message translates to:
  /// **'Rack {rack}, stock in {rows}'**
  String rackFilled(int rack, String rows);

  /// No description provided for @rackTitle.
  ///
  /// In en, this message translates to:
  /// **'Rack {rack}'**
  String rackTitle(int rack);

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get empty;

  /// No description provided for @rackLayout.
  ///
  /// In en, this message translates to:
  /// **'Rack layout'**
  String get rackLayout;

  /// No description provided for @rackLayoutHelp.
  ///
  /// In en, this message translates to:
  /// **'Set this to match your shop. Every rack has the same rows, with A at the top.'**
  String get rackLayoutHelp;

  /// No description provided for @numberOfRacks.
  ///
  /// In en, this message translates to:
  /// **'Number of racks'**
  String get numberOfRacks;

  /// No description provided for @lastRow.
  ///
  /// In en, this message translates to:
  /// **'Last row'**
  String get lastRow;

  /// No description provided for @racksRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 1 to {max}'**
  String racksRange(int max);

  /// No description provided for @layoutInUse.
  ///
  /// In en, this message translates to:
  /// **'Parts are still listed at {places}. Move or remove them first, even if the quantity is 0.'**
  String layoutInUse(String places);

  /// No description provided for @andMore.
  ///
  /// In en, this message translates to:
  /// **'{places} and {count} more'**
  String andMore(String places, int count);

  /// No description provided for @partNumber.
  ///
  /// In en, this message translates to:
  /// **'Part number'**
  String get partNumber;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @brandOptional.
  ///
  /// In en, this message translates to:
  /// **'Brand (optional)'**
  String get brandOptional;

  /// No description provided for @modelsOptional.
  ///
  /// In en, this message translates to:
  /// **'Truck models (optional)'**
  String get modelsOptional;

  /// No description provided for @commas.
  ///
  /// In en, this message translates to:
  /// **'Separate with commas'**
  String get commas;

  /// No description provided for @priceOptional.
  ///
  /// In en, this message translates to:
  /// **'Price in ₹ (optional)'**
  String get priceOptional;

  /// No description provided for @enterNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get enterNumber;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @pickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick one'**
  String get pickOne;

  /// No description provided for @wholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Whole number'**
  String get wholeNumber;

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @rack.
  ///
  /// In en, this message translates to:
  /// **'Rack'**
  String get rack;

  /// No description provided for @row.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get row;

  /// No description provided for @addLocation.
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get addLocation;

  /// No description provided for @removeLocation.
  ///
  /// In en, this message translates to:
  /// **'Remove location'**
  String get removeLocation;

  /// No description provided for @needLocation.
  ///
  /// In en, this message translates to:
  /// **'Add at least one location. The quantity can be 0.'**
  String get needLocation;

  /// No description provided for @sameTwice.
  ///
  /// In en, this message translates to:
  /// **'The same rack and row is listed twice.'**
  String get sameTwice;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Another part already has this part number.'**
  String get duplicate;

  /// No description provided for @deletePartAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete part?'**
  String get deletePartAsk;

  /// No description provided for @dataHelp.
  ///
  /// In en, this message translates to:
  /// **'Import, back up or clear your stock'**
  String get dataHelp;

  /// No description provided for @pasteHelp.
  ///
  /// In en, this message translates to:
  /// **'Paste rows from a spreadsheet, in this order'**
  String get pasteHelp;

  /// No description provided for @csvHelp.
  ///
  /// In en, this message translates to:
  /// **'The last three are optional. Racks go from 1 to {racks}, rows A to {last}, like {example}. You can change this on the Racks screen.'**
  String csvHelp(int racks, String last, String example);

  /// No description provided for @pasteHere.
  ///
  /// In en, this message translates to:
  /// **'Paste here'**
  String get pasteHere;

  /// No description provided for @import_.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import_;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupHelp.
  ///
  /// In en, this message translates to:
  /// **'A backup file holds your stock, its history and the rack layout. Keep a copy somewhere other than this phone.'**
  String get backupHelp;

  /// No description provided for @saveBackup.
  ///
  /// In en, this message translates to:
  /// **'Save backup file'**
  String get saveBackup;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get restore;

  /// No description provided for @copyCsv.
  ///
  /// In en, this message translates to:
  /// **'Copy as spreadsheet (CSV)'**
  String get copyCsv;

  /// No description provided for @loadSample.
  ///
  /// In en, this message translates to:
  /// **'Load sample data'**
  String get loadSample;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all stock'**
  String get deleteAll;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Stock copied. Paste it somewhere safe.'**
  String get copied;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the backup. {error}'**
  String saveFailed(String error);

  /// No description provided for @notBackup.
  ///
  /// In en, this message translates to:
  /// **'That file is not a Rack Finder backup.'**
  String get notBackup;

  /// No description provided for @openFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file. {error}'**
  String openFailed(String error);

  /// No description provided for @replaceAsk.
  ///
  /// In en, this message translates to:
  /// **'Replace your stock?'**
  String get replaceAsk;

  /// No description provided for @replaceMessage.
  ///
  /// In en, this message translates to:
  /// **'The backup has {backup}. It replaces the {current} on this device and their history.'**
  String replaceMessage(String backup, String current);

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Restored {count, plural, =1{1 part} other{{count} parts}}'**
  String restored(int count);

  /// No description provided for @damaged.
  ///
  /// In en, this message translates to:
  /// **'That backup is damaged. Nothing was changed.'**
  String get damaged;

  /// No description provided for @deleteAllAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete all stock?'**
  String get deleteAllAsk;

  /// No description provided for @deleteAllMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes every part from this device. It cannot be undone.'**
  String get deleteAllMessage;

  /// No description provided for @allDeleted.
  ///
  /// In en, this message translates to:
  /// **'All stock deleted.'**
  String get allDeleted;

  /// No description provided for @errorNames.
  ///
  /// In en, this message translates to:
  /// **'Row {line}: part number and name are required'**
  String errorNames(int line);

  /// No description provided for @errorQty.
  ///
  /// In en, this message translates to:
  /// **'Row {line}: quantity \"{value}\" is not a whole number'**
  String errorQty(int line, String value);

  /// No description provided for @errorRack.
  ///
  /// In en, this message translates to:
  /// **'Row {line}: rack \"{value}\" should be a rack from 1 to {racks} and a row from A to {last}, like {example}'**
  String errorRack(
    int line,
    String value,
    int racks,
    String last,
    String example,
  );

  /// No description provided for @errorPrice.
  ///
  /// In en, this message translates to:
  /// **'Row {line}: price \"{value}\" is not a number'**
  String errorPrice(int line, String value);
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
      <String>['en', 'hi'].contains(locale.languageCode);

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
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
