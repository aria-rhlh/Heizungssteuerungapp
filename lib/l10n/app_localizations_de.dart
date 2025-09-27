// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Heizung';

  @override
  String get prevRoom => 'Vorheriger Raum';

  @override
  String get nextRoom => 'Nächster Raum';

  @override
  String get decrease => 'Senken ';

  @override
  String get increase => 'Erhöhen ';

  @override
  String get settings => 'Einstellungen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get levelLabel => 'Stufe';

  @override
  String get rising => 'steigend';

  @override
  String get falling => 'senkend';

  @override
  String get frostProtection => 'Frostschutz';

  @override
  String get language => 'Sprache';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageEnglish => 'Englisch';

  @override
  String get view => 'Ansicht';

  @override
  String get viewAccessible => 'Barrierearm';

  @override
  String get viewStandard => 'Normal';

  @override
  String get status => 'Status';

  @override
  String get statusAtHome => 'Anwesend';

  @override
  String get statusAway => 'Abwesend';

  @override
  String get backToMain => 'Zurück zur Hauptseite';

  @override
  String get tapToToggle => 'Zum Wechseln tippen';

  @override
  String get disabled => 'deaktiviert';

  @override
  String get settingsHint => 'Doppeltippen, um die Einstellungen zu öffnen';

  @override
  String announceState(String room, String level, String direction) {
    return 'Raum $room, Stufe $level, $direction';
  }
}
