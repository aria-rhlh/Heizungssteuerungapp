// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Heating';

  @override
  String get prevRoom => 'Previous room';

  @override
  String get nextRoom => 'Next room';

  @override
  String get decrease => 'Decrease ';

  @override
  String get increase => 'Increase ';

  @override
  String get settings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get levelLabel => 'Level';

  @override
  String get rising => 'rising';

  @override
  String get falling => 'falling';

  @override
  String get frostProtection => 'Frost protection';

  @override
  String get language => 'Language';

  @override
  String get languageGerman => 'German';

  @override
  String get languageEnglish => 'English';

  @override
  String get view => 'Mode';

  @override
  String get viewAccessible => 'Accessible';

  @override
  String get viewStandard => 'Standard';

  @override
  String get status => 'State';

  @override
  String get statusAtHome => 'At Home';

  @override
  String get statusAway => 'Away';

  @override
  String get backToMain => 'Back to Main Menu';

  @override
  String get tapToToggle => 'Tap to switch';

  @override
  String get disabled => 'disabled';

  @override
  String get settingsHint => 'Double tap to open settings';

  @override
  String announceState(String room, String level, String direction) {
    return 'Room $room, level $level, $direction';
  }
}
