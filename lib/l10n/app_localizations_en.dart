// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get navHome => 'Home';

  @override
  String get navParts => 'Parts';

  @override
  String get navRacks => 'Racks';

  @override
  String get navData => 'Data';

  @override
  String get tagline => 'Spare parts, and where they are kept';

  @override
  String get stockValue => 'Stock value';

  @override
  String unpriced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return 'Leaves out $_temp0 with no price';
  }

  @override
  String get statParts => 'Parts';

  @override
  String get statPieces => 'Pieces';

  @override
  String get statRacks => 'Racks used';

  @override
  String ofTotal(int used, int total) {
    return '$used of $total';
  }

  @override
  String get addAPart => 'Add a part';

  @override
  String get findAPart => 'Find a part';

  @override
  String get browseRacks => 'Browse racks';

  @override
  String get addPart => 'Add part';

  @override
  String get editPart => 'Edit part';

  @override
  String get deletePart => 'Delete part';

  @override
  String partCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return '$_temp0';
  }

  @override
  String rowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return 'Imported $_temp0';
  }

  @override
  String get searchHint => 'Name, part no, truck or rack';

  @override
  String get noParts => 'No parts found';

  @override
  String get qty => 'qty';

  @override
  String get qtyField => 'Qty';

  @override
  String get part => 'Part';

  @override
  String fits(String models) {
    return 'Fits $models';
  }

  @override
  String get out => 'Out';

  @override
  String get in_ => 'In';

  @override
  String get history => 'History';

  @override
  String get noChanges => 'No changes yet';

  @override
  String get stockIn => 'Stock in';

  @override
  String get stockOut => 'Stock out';

  @override
  String get corrected => 'Corrected';

  @override
  String onlyOnShelf(int count) {
    return 'Only $count on this shelf';
  }

  @override
  String get enterOne => 'Enter 1 or more';

  @override
  String takeOutOf(String code) {
    return 'Take out of $code';
  }

  @override
  String addTo(String code) {
    return 'Add to $code';
  }

  @override
  String onShelfNow(int count) {
    return '$count on the shelf now';
  }

  @override
  String get oneLess => 'One less';

  @override
  String get oneMore => 'One more';

  @override
  String get cancel => 'Cancel';

  @override
  String get takeOut => 'Take out';

  @override
  String get add => 'Add';

  @override
  String get delete => 'Delete';

  @override
  String get replace => 'Replace';

  @override
  String get save => 'Save';

  @override
  String racksHelp(String last) {
    return 'Rows A to $last, top to bottom. Filled rows have stock';
  }

  @override
  String rackEmpty(int rack) {
    return 'Rack $rack, empty';
  }

  @override
  String rackFilled(int rack, String rows) {
    return 'Rack $rack, stock in $rows';
  }

  @override
  String rackTitle(int rack) {
    return 'Rack $rack';
  }

  @override
  String get empty => 'Empty';

  @override
  String get rackLayout => 'Rack layout';

  @override
  String get rackLayoutHelp =>
      'Set this to match your shop. Every rack has the same rows, with A at the top.';

  @override
  String get numberOfRacks => 'Number of racks';

  @override
  String get lastRow => 'Last row';

  @override
  String racksRange(int max) {
    return 'Enter a number from 1 to $max';
  }

  @override
  String layoutInUse(String places) {
    return 'Parts are still listed at $places. Move or remove them first, even if the quantity is 0.';
  }

  @override
  String andMore(String places, int count) {
    return '$places and $count more';
  }

  @override
  String get partNumber => 'Part number';

  @override
  String get name => 'Name';

  @override
  String get brandOptional => 'Brand (optional)';

  @override
  String get modelsOptional => 'Truck models (optional)';

  @override
  String get commas => 'Separate with commas';

  @override
  String get priceOptional => 'Price in ₹ (optional)';

  @override
  String get enterNumber => 'Enter a number';

  @override
  String get required => 'Required';

  @override
  String get pickOne => 'Pick one';

  @override
  String get wholeNumber => 'Whole number';

  @override
  String get locations => 'Locations';

  @override
  String get rack => 'Rack';

  @override
  String get row => 'Row';

  @override
  String get addLocation => 'Add location';

  @override
  String get removeLocation => 'Remove location';

  @override
  String get needLocation =>
      'Add at least one location. The quantity can be 0.';

  @override
  String get sameTwice => 'The same rack and row is listed twice.';

  @override
  String get duplicate => 'Another part already has this part number.';

  @override
  String get deletePartAsk => 'Delete part?';

  @override
  String get dataHelp => 'Import, back up or clear your stock';

  @override
  String get pasteHelp => 'Paste rows from a spreadsheet, in this order';

  @override
  String csvHelp(int racks, String last, String example) {
    return 'The last three are optional. Racks go from 1 to $racks, rows A to $last, like $example. You can change this on the Racks screen.';
  }

  @override
  String get pasteHere => 'Paste here';

  @override
  String get import_ => 'Import';

  @override
  String get backup => 'Backup';

  @override
  String get backupHelp =>
      'A backup file holds your stock, its history and the rack layout. Keep a copy somewhere other than this phone.';

  @override
  String get saveBackup => 'Save backup file';

  @override
  String get restore => 'Restore from file';

  @override
  String get copyCsv => 'Copy as spreadsheet (CSV)';

  @override
  String get loadSample => 'Load sample data';

  @override
  String get deleteAll => 'Delete all stock';

  @override
  String get copied => 'Stock copied. Paste it somewhere safe.';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String saveFailed(String error) {
    return 'Could not save the backup. $error';
  }

  @override
  String get notBackup => 'That file is not a Rack Finder backup.';

  @override
  String openFailed(String error) {
    return 'Could not open the file. $error';
  }

  @override
  String get replaceAsk => 'Replace your stock?';

  @override
  String replaceMessage(String backup, String current) {
    return 'The backup has $backup. It replaces the $current on this device and their history.';
  }

  @override
  String restored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts',
      one: '1 part',
    );
    return 'Restored $_temp0';
  }

  @override
  String get damaged => 'That backup is damaged. Nothing was changed.';

  @override
  String get deleteAllAsk => 'Delete all stock?';

  @override
  String get deleteAllMessage =>
      'This removes every part from this device. It cannot be undone.';

  @override
  String get allDeleted => 'All stock deleted.';

  @override
  String errorNames(int line) {
    return 'Row $line: part number and name are required';
  }

  @override
  String errorQty(int line, String value) {
    return 'Row $line: quantity \"$value\" is not a whole number';
  }

  @override
  String errorRack(
    int line,
    String value,
    int racks,
    String last,
    String example,
  ) {
    return 'Row $line: rack \"$value\" should be a rack from 1 to $racks and a row from A to $last, like $example';
  }

  @override
  String errorPrice(int line, String value) {
    return 'Row $line: price \"$value\" is not a number';
  }
}
