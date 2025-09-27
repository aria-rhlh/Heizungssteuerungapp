import 'package:flutter/material.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  Locale _locale = const Locale('de');
  Locale get locale => _locale;

  // Simple options for Settings (in-memory only for this version)
  bool accessibleView = true;
  bool atHome = true;

  // Demo rooms
  final List<Room> rooms = [
    Room(nameDe: 'Küche', nameEn: 'Kitchen', level: 2, direction: DirectionText.sinkend),
    Room(nameDe: 'Wohnzimmer', nameEn: 'Living Room', level: 3, direction: DirectionText.steigend),
    Room(nameDe: 'Schlafzimmer', nameEn: 'Bedroom', level: 0, direction: DirectionText.sinkend),
  ];

  int currentRoomIndex = 0;
  Room get room => rooms[currentRoomIndex];

  // --- Derived convenience ---
  // Use the UI's current locale, not our internal field, to avoid mismatch
  // with MaterialApp localization.
  String roomNameFor(BuildContext context) =>
      room.nameForLocale(Localizations.localeOf(context).languageCode);
  bool get canIncrease => room.level < 5;
  bool get canDecrease => room.level > 0;

  // --- Commands (wired from UI) ---
  void increase() {
    if (!canIncrease) return;
    room.level += .5;
    room.direction = DirectionText.steigend;
    notifyListeners();
  }

  void decrease() {
    if (!canDecrease) return;
    room.level -= .5;
    room.direction = DirectionText.sinkend;
    notifyListeners();
  }

  void nextRoom() {
    currentRoomIndex = (currentRoomIndex + 1) % rooms.length;
    notifyListeners();
  }

  void prevRoom() {
    currentRoomIndex = (currentRoomIndex - 1 + rooms.length) % rooms.length;
    notifyListeners();
  }

  void toggleLanguage() {
    _locale = locale.languageCode == 'de' ? const Locale('en') : const Locale('de');
    notifyListeners();
  }
  void toggleView()   { accessibleView = !accessibleView; notifyListeners(); }
  void toggleAtHome() { atHome = !atHome; notifyListeners(); }
}