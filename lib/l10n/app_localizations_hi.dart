// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get language => 'भाषा';

  @override
  String get navHome => 'होम';

  @override
  String get navParts => 'पार्ट्स';

  @override
  String get navRacks => 'रैक';

  @override
  String get navData => 'डेटा';

  @override
  String get tagline => 'स्पेयर पार्ट्स, और वे कहाँ रखे हैं';

  @override
  String get stockValue => 'स्टॉक की कीमत';

  @override
  String unpriced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'बिना कीमत वाले $count पार्ट्स शामिल नहीं',
      one: 'बिना कीमत वाला 1 पार्ट शामिल नहीं',
    );
    return '$_temp0';
  }

  @override
  String get statParts => 'पार्ट्स';

  @override
  String get statPieces => 'नग';

  @override
  String get statRacks => 'भरे रैक';

  @override
  String ofTotal(int used, int total) {
    return '$total में से $used';
  }

  @override
  String get addAPart => 'पार्ट जोड़ें';

  @override
  String get findAPart => 'पार्ट खोजें';

  @override
  String get browseRacks => 'रैक देखें';

  @override
  String get addPart => 'पार्ट जोड़ें';

  @override
  String get editPart => 'पार्ट बदलें';

  @override
  String get deletePart => 'पार्ट हटाएँ';

  @override
  String partCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पार्ट्स',
      one: '1 पार्ट',
    );
    return '$_temp0';
  }

  @override
  String rowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लाइनें जोड़ी गईं',
      one: '1 लाइन जोड़ी गई',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'नाम, पार्ट नंबर, ट्रक या रैक';

  @override
  String get noParts => 'कोई पार्ट नहीं मिला';

  @override
  String get qty => 'नग';

  @override
  String get qtyField => 'नग';

  @override
  String get part => 'पार्ट';

  @override
  String fits(String models) {
    return 'इन ट्रकों में: $models';
  }

  @override
  String get out => 'निकालें';

  @override
  String get in_ => 'डालें';

  @override
  String get history => 'इतिहास';

  @override
  String get noChanges => 'अभी कोई बदलाव नहीं';

  @override
  String get stockIn => 'स्टॉक आया';

  @override
  String get stockOut => 'स्टॉक गया';

  @override
  String get corrected => 'सुधारा गया';

  @override
  String onlyOnShelf(int count) {
    return 'इस खाने में सिर्फ़ $count हैं';
  }

  @override
  String get enterOne => '1 या ज़्यादा लिखें';

  @override
  String takeOutOf(String code) {
    return '$code से निकालें';
  }

  @override
  String addTo(String code) {
    return '$code में डालें';
  }

  @override
  String onShelfNow(int count) {
    return 'अभी खाने में $count हैं';
  }

  @override
  String get oneLess => 'एक कम';

  @override
  String get oneMore => 'एक और';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get takeOut => 'निकालें';

  @override
  String get add => 'डालें';

  @override
  String get delete => 'हटाएँ';

  @override
  String get replace => 'बदलें';

  @override
  String get save => 'सेव करें';

  @override
  String racksHelp(String last) {
    return 'ऊपर से नीचे लाइन A से $last. रंगी लाइनों में स्टॉक है';
  }

  @override
  String rackEmpty(int rack) {
    return 'रैक $rack, खाली';
  }

  @override
  String rackFilled(int rack, String rows) {
    return 'रैक $rack, स्टॉक: $rows';
  }

  @override
  String rackTitle(int rack) {
    return 'रैक $rack';
  }

  @override
  String get empty => 'खाली';

  @override
  String get rackLayout => 'रैक की सेटिंग';

  @override
  String get rackLayoutHelp =>
      'इसे अपनी दुकान के हिसाब से रखें. हर रैक में एक जैसी लाइनें होती हैं, A सबसे ऊपर.';

  @override
  String get numberOfRacks => 'कुल रैक';

  @override
  String get lastRow => 'आखिरी लाइन';

  @override
  String racksRange(int max) {
    return '1 से $max तक का नंबर लिखें';
  }

  @override
  String layoutInUse(String places) {
    return 'यहाँ अब भी पार्ट दर्ज हैं: $places. पहले उन्हें हटाएँ या दूसरी जगह रखें, चाहे नग 0 हों.';
  }

  @override
  String andMore(String places, int count) {
    return '$places और $count जगह';
  }

  @override
  String get partNumber => 'पार्ट नंबर';

  @override
  String get name => 'नाम';

  @override
  String get brandOptional => 'ब्रांड (ज़रूरी नहीं)';

  @override
  String get modelsOptional => 'ट्रक मॉडल (ज़रूरी नहीं)';

  @override
  String get commas => 'कॉमा लगाकर अलग करें';

  @override
  String get priceOptional => 'कीमत ₹ में (ज़रूरी नहीं)';

  @override
  String get enterNumber => 'नंबर लिखें';

  @override
  String get required => 'ज़रूरी है';

  @override
  String get pickOne => 'चुनें';

  @override
  String get wholeNumber => 'पूरा नंबर';

  @override
  String get locations => 'जगह';

  @override
  String get rack => 'रैक';

  @override
  String get row => 'लाइन';

  @override
  String get addLocation => 'और जगह जोड़ें';

  @override
  String get removeLocation => 'जगह हटाएँ';

  @override
  String get needLocation => 'कम से कम एक जगह जोड़ें. नग 0 हो सकते हैं.';

  @override
  String get sameTwice => 'एक ही रैक और लाइन दो बार लिखी है.';

  @override
  String get duplicate => 'यह पार्ट नंबर किसी और पार्ट का है.';

  @override
  String get deletePartAsk => 'पार्ट हटाएँ?';

  @override
  String get dataHelp => 'स्टॉक जोड़ें, बैकअप लें या हटाएँ';

  @override
  String get pasteHelp => 'स्प्रेडशीट की लाइनें इसी क्रम में पेस्ट करें';

  @override
  String csvHelp(int racks, String last, String example) {
    return 'आखिरी तीन ज़रूरी नहीं हैं. रैक 1 से $racks तक, लाइन A से $last, जैसे $example. इसे रैक स्क्रीन पर बदल सकते हैं.';
  }

  @override
  String get pasteHere => 'यहाँ पेस्ट करें';

  @override
  String get import_ => 'स्टॉक जोड़ें';

  @override
  String get backup => 'बैकअप';

  @override
  String get backupHelp =>
      'बैकअप फ़ाइल में आपका स्टॉक, उसका इतिहास और रैक की सेटिंग रहती है. इसकी एक कॉपी इस फ़ोन के अलावा कहीं और भी रखें.';

  @override
  String get saveBackup => 'बैकअप फ़ाइल सेव करें';

  @override
  String get restore => 'फ़ाइल से वापस लाएँ';

  @override
  String get copyCsv => 'स्प्रेडशीट (CSV) कॉपी करें';

  @override
  String get loadSample => 'नमूना डेटा डालें';

  @override
  String get deleteAll => 'सारा स्टॉक हटाएँ';

  @override
  String get copied => 'स्टॉक कॉपी हो गया. इसे कहीं सुरक्षित पेस्ट करें.';

  @override
  String get backupSaved => 'बैकअप सेव हो गया';

  @override
  String saveFailed(String error) {
    return 'बैकअप सेव नहीं हुआ. $error';
  }

  @override
  String get notBackup => 'यह Rack Finder की बैकअप फ़ाइल नहीं है.';

  @override
  String openFailed(String error) {
    return 'फ़ाइल नहीं खुली. $error';
  }

  @override
  String get replaceAsk => 'अपना स्टॉक बदलें?';

  @override
  String replaceMessage(String backup, String current) {
    return 'बैकअप में $backup हैं. ये इस फ़ोन के $current और उनके इतिहास की जगह ले लेंगे.';
  }

  @override
  String restored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पार्ट्स वापस आए',
      one: '1 पार्ट वापस आया',
    );
    return '$_temp0';
  }

  @override
  String get damaged => 'बैकअप फ़ाइल खराब है. कुछ नहीं बदला.';

  @override
  String get deleteAllAsk => 'सारा स्टॉक हटाएँ?';

  @override
  String get deleteAllMessage =>
      'इस फ़ोन से हर पार्ट हट जाएगा. इसे वापस नहीं लाया जा सकता.';

  @override
  String get allDeleted => 'सारा स्टॉक हट गया.';

  @override
  String errorNames(int line) {
    return 'लाइन $line: पार्ट नंबर और नाम ज़रूरी हैं';
  }

  @override
  String errorQty(int line, String value) {
    return 'लाइन $line: नग \"$value\" पूरा नंबर नहीं है';
  }

  @override
  String errorRack(
    int line,
    String value,
    int racks,
    String last,
    String example,
  ) {
    return 'लाइन $line: रैक \"$value\" गलत है. रैक 1 से $racks और लाइन A से $last लिखें, जैसे $example';
  }

  @override
  String errorPrice(int line, String value) {
    return 'लाइन $line: कीमत \"$value\" नंबर नहीं है';
  }
}
