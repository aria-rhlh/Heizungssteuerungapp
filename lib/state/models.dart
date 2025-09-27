
import 'package:heizungssteureungapp/l10n/app_localizations.dart';
import 'package:heizungssteureungapp/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
enum DirectionText { steigend, sinkend }

class Room {
  final String nameDe;
  final String nameEn;
  double level; // 0..5 in 0.5 steps (0 maps to "*" / Frostschutz)
  DirectionText direction;

  Room({
    required this.nameDe,
    required this.nameEn,
    required this.level,
    required this.direction,
  });

  String nameForLocale(String code) => code.startsWith('de') ? nameDe : nameEn;
}
String directionText(BuildContext context, Room room) {
  final l10n = AppLocalizations.of(context) ?? AppLocalizationsEn();
  return room.direction == DirectionText.steigend
      ? l10n.rising   // comes from .arb file
      : l10n.falling; // comes from .arb file
}