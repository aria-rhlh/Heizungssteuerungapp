// Main screen with left/right controls and a center dial.
// Accessibility: semantics, visible focus, and spoken hints.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:heizungssteureungapp/l10n/app_localizations.dart';
import 'package:heizungssteureungapp/state/app_state.dart';
import 'package:heizungssteureungapp/l10n/app_localizations_en.dart';
import 'dart:math' as math;
import 'package:heizungssteureungapp/utils/app_feedback.dart';
import 'package:volume_listener/volume_listener.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../state/models.dart';
import '../main.dart';


/// Formats the level for display.
/// Uses half steps (1, 1,5, 2 ...) and '*' for off.
String formatLevelDisplay(double level) {
  if (level <= 0) return '*';
  final double v = ((level * 2).round() / 2.0).clamp(0.0, 5.0).toDouble();
  if (v % 1 == 0) return v.toInt().toString();
  return '${v.floor()},5';
}

/// Formats the level for speech.
/// German uses a decimal comma; English uses a point.
String formatLevelForSpeech(BuildContext context, double level) {
  final isGerman = Localizations.localeOf(context).languageCode == 'de';
  if (level <= 0.0) {
    return isGerman ? 'Frostschutzmodus' : 'frost protection mode';
  }
  final base = formatLevelDisplay(level);
  if (isGerman) {
    // Replace comma with space Komma space so TTS reads "Komma" instead of pausing.
    return base.replaceFirst(',', ' Komma ');
  }
  return base.replaceAll(',', '.'); // e.g. "1.5" → "one point five"
}


/// The main screen layout with three columns (left/center/right).
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static bool _volumeHintSpoken = false;

  // Focus handling for the center dial
  late FocusNode _dialFocusNode;
  bool _dialFocusVisible = false;
  // Use volume keys to adjust level (prevents system volume changes)
  @override
  void initState() {
    _dialFocusNode = FocusNode(debugLabel: 'dial');
    super.initState();
    VolumeListener.addListener(_onVolumeKey);
    HeizungssteureungApp.setConsumeVolumeKeys(true);

    // Announce once that volume keys adjust the level
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_volumeHintSpoken) return;
      final srOn = SemanticsBinding.instance.semanticsEnabled;
      if (!srOn) return;
      _volumeHintSpoken = true;
      final isGerman = Localizations.localeOf(context).languageCode == 'de';
      final msg = isGerman
          ? 'Tipp: Sie können die Lautstärketasten verwenden, um die Stufe zu ändern.'
          : 'Tip: You can use the volume buttons to change the level.';
      final lang = isGerman ? 'de-DE' : 'en-US';
      AppFeedback.announceOrSpeak(context, msg, languageCode: lang);
    });
  }

  @override
  void dispose() {
    _dialFocusNode.dispose();
    try {
      VolumeListener.removeListener();
    } catch (_) {}
    HeizungssteureungApp.setConsumeVolumeKeys(false);
    super.dispose();
  }

  void _announceLevel(BuildContext context) {
    final appState = context.read<AppState>();
    final isGerman = appState.locale.languageCode == 'de';
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsEn();
    final lvlText = formatLevelForSpeech(context, appState.room.level);
    final room = appState.roomNameFor(context);
    final dir = appState.room.direction == DirectionText.steigend ? l10n.rising : l10n.falling;
    final speech = l10n.announceState(room, lvlText, dir);
    final lang = isGerman ? 'de-DE' : 'en-US';
    AppFeedback.announceOrSpeak(context, speech, languageCode: lang);
  }

  void _announceRoom(BuildContext context) {
    final appState = context.read<AppState>();
    final isGerman = appState.locale.languageCode == 'de';
    final lvlText = formatLevelForSpeech(context, appState.room.level);
    final roomName = appState.roomNameFor(context);
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsEn();
    final dir = appState.room.direction == DirectionText.steigend ? l10n.rising : l10n.falling;
    final speech = l10n.announceState(roomName, lvlText, dir);
    final lang = isGerman ? 'de-DE' : 'en-US';
    AppFeedback.announceOrSpeak(context, speech, languageCode: lang);
  }

  void _onVolumeKey(VolumeKey event) async {
    if (!mounted) return;
    if (event == VolumeKey.up) {
      if (context.read<AppState>().canIncrease) {
        context.read<AppState>().increase();
      }
      final isGerman = context.read<AppState>().locale.languageCode == 'de';
      final newLevel = context.read<AppState>().room.level;
      String speech;
      if (newLevel >= 5.0) {
        final lvlNum = formatLevelForSpeech(context, newLevel);
        final lvlText = '${(AppLocalizations.of(context) ?? AppLocalizationsEn()).levelLabel} $lvlNum';
        final reached = isGerman ? 'maximale Stufe erreicht' : 'maximum level reached';
        speech = '$lvlText, $reached';
      } else {
        final lvl = formatLevelForSpeech(context, newLevel);
        final l10nNow = AppLocalizations.of(context) ?? AppLocalizationsEn();
        speech = '${l10nNow.levelLabel} $lvl';
      }
      final lang = isGerman ? 'de-DE' : 'en-US';
      AppFeedback.announceOrSpeak(context, speech, languageCode: lang);
    } else if (event == VolumeKey.down) {
      if (context.read<AppState>().canDecrease) {
        context.read<AppState>().decrease();
      }
      final isGerman = context.read<AppState>().locale.languageCode == 'de';
      final newLevel = context.read<AppState>().room.level;
      String speech;
      if (newLevel <= 0.0) {
        final frost = formatLevelForSpeech(context, newLevel);
        final reached = isGerman ? 'minimale Stufe erreicht' : 'minimum level reached';
        speech = '$frost, $reached';
      } else {
        final lvl = formatLevelForSpeech(context, newLevel);
        final l10nNow = AppLocalizations.of(context) ?? AppLocalizationsEn();
        speech = '${l10nNow.levelLabel} $lvl';
      }
      final lang = isGerman ? 'de-DE' : 'en-US';
      AppFeedback.announceOrSpeak(context, speech, languageCode: lang);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app  = context.watch<AppState>();
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsEn();

    // Action handlers announce changes; an offstage live region mirrors state.

    return Semantics(
      namesRoute: true,
      label: l10n.appTitle,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.0), // fixed text size (ignores system scale)
        ),
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              SafeArea(
                child: Shortcuts(
                  shortcuts: <LogicalKeySet, Intent>{
                    LogicalKeySet(LogicalKeyboardKey.add): const _IncreaseIntent(),
                    LogicalKeySet(LogicalKeyboardKey.equal): const _IncreaseIntent(),
                    LogicalKeySet(LogicalKeyboardKey.minus): const _DecreaseIntent(),
                    LogicalKeySet(LogicalKeyboardKey.arrowLeft): const _PrevRoomIntent(),
                    LogicalKeySet(LogicalKeyboardKey.arrowRight): const _NextRoomIntent(),
                  },
                  child: Actions(
                    actions: <Type, Action<Intent>>{
                      _IncreaseIntent: CallbackAction<_IncreaseIntent>(onInvoke: (_) {
                        final appState = context.read<AppState>();
                        if (appState.canIncrease) {
                          appState.increase();
                          _announceLevel(context);
                        }
                        return null;
                      }),
                      _DecreaseIntent: CallbackAction<_DecreaseIntent>(onInvoke: (_) {
                        final appState = context.read<AppState>();
                        if (appState.canDecrease) {
                          appState.decrease();
                          _announceLevel(context);
                        }
                        return null;
                      }),
                      _PrevRoomIntent: CallbackAction<_PrevRoomIntent>(onInvoke: (_) {
                        context.read<AppState>().prevRoom();
                        _announceRoom(context);
                        return null;
                      }),
                      _NextRoomIntent: CallbackAction<_NextRoomIntent>(onInvoke: (_) {
                        context.read<AppState>().nextRoom();
                        _announceRoom(context);
                        return null;
                      }),
                    },
                    child: Focus( // visible focus
                      autofocus: true,
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final W = c.maxWidth;
                          final H = c.maxHeight;

                          // Sizes based on current screen
                          final headerH = math.max(98.0, 0.15 * H);
                          final footerH = math.max(98.0, 0.15 * H);

                          // Effective text scaling factor (fixed to 1.0)
                          final textScale = MediaQuery.textScalerOf(context).scale(1.0);

                          // Width of side buttons
                          final sideW   = math.max(240.0, 0.22 * W);

                          // Height of the bottom settings button in the center lane
                          final footerBtnH = math.min(1.45 * footerH, 165.0);
                          //math.min(0.98 * footerH, 129.0);

                          // Center lane width = total minus both side bars

                          return Row(
                            children: [
                              // Left side
                              SizedBox(
                                width: sideW,
                                child: Semantics(
                                  sortKey: const OrdinalSortKey(2.0),
                                  child: Column(
                                  children: [
                                    // Top half: previous room
                                    Expanded(
                                      child: Semantics(
                                        sortKey: const OrdinalSortKey(2.1),
                                        child: _SideButton(
                                          label: l10n.prevRoom,
                                          background: Colors.black,
                                          enabled: true,
                                          onTap: () => context.read<AppState>().prevRoom(),
                                          glyph: Icons.chevron_left,
                                          labelFontSize: 60,
                                          labelAlignment: const Alignment(0, -0.65),
                                          semanticsHint: l10n.localeName == 'de' ? 'Doppeltippen, um zum vorherigen Raum zu wechseln' : 'Double tap to go to previous room',
                                          semanticsOnTapHint: l10n.localeName == 'de' ? 'Zum vorherigen Raum wechseln' : 'Go to previous room',
                                          speechBuilder: (ctx) async {
                                            final state = ctx.read<AppState>();
                                            final roomName = state.roomNameFor(ctx);
                                            final levelSpoken = formatLevelForSpeech(ctx, state.room.level);
                                            final isGerman = state.locale.languageCode == 'de';
                                            final isRising = state.room.direction == DirectionText.steigend;
                                            final dirWord = isGerman ? (isRising ? 'wärmer' : 'kälter') : (isRising ? 'warmer' : 'colder');
                                            return isGerman
                                                ? 'Das $roomName hat Stufe $levelSpoken, Heizung wird $dirWord'
                                                : 'The $roomName has level $levelSpoken, heating is getting $dirWord';
                                          },
                                        ),
                                      ),
                                    ),
                                    // Bottom half: decrease (blue)
                                    Expanded(
                                      child: Semantics(
                                        sortKey: const OrdinalSortKey(2.2),
                                        child: _SideButton(
                                          label: app.canDecrease ? l10n.decrease : '${l10n.decrease} (${l10n.disabled})',
                                          // Adjusted for WCAG AA (4.5:1) with white text
                                          background: const Color(0xFF1976D2),
                                          enabled: app.canDecrease,
                                          onTap: () => context.read<AppState>().decrease(),
                                          glyph: Icons.remove,
                                          glyphAlignment: const Alignment(0, -0.8),
                                          labelAlignment: const Alignment(0, 0.65),
                                          labelFontSize: 55,
                                          semanticsHint: l10n.localeName == 'de' ? 'Doppeltippen, um die Temperatur zu senken' : 'Double tap to decrease temperature',
                                          semanticsOnTapHint: l10n.localeName == 'de' ? 'Temperatur senken' : 'Decrease temperature',
                                          speechBuilder: (ctx) async {
                                            final appState = ctx.read<AppState>();
                                            final newLevel = appState.room.level;
                                            final isGerman = appState.locale.languageCode == 'de';
                                            if (newLevel <= 0.0) {
                                              final frost = formatLevelForSpeech(ctx, newLevel); // Frostschutzmodus / frost protection mode
                                              final reached = isGerman ? 'minimale Stufe erreicht' : 'minimum level reached';
                                              return '$frost, $reached';
                                            }
                                            final levelSpoken = formatLevelForSpeech(ctx, newLevel);
                                            return '${l10n.levelLabel} $levelSpoken';
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                ),
                              ),

                              // Center lane (header + square + footer)
                              Expanded(
                                child: Column(
                                  children: [
                                    // -------- header (room name) -----------------
                                    Semantics( // header region
                                      sortKey: const OrdinalSortKey(1.0),
                                      header: true,
                                      excludeSemantics: true,
                                      label: app.roomNameFor(context),
                                      hint: Localizations.localeOf(context).languageCode == 'de' ? 'Aktueller Raum' : 'Current room',
                                      child: Container(
                                        height: headerH,
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          border: Border.all(color: Colors.white, width: 5),
                                        ),
                                        child: Center(
                                          child: Text(
                                            app.roomNameFor(context),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 70 * textScale,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Center square with dial, level, and trend
                                    Expanded(
                                      child: LayoutBuilder(
                                        builder: (context, cc) {
                                          final cw = cc.maxWidth;
                                          final ch = cc.maxHeight;
                                          final squareSide = math.min(cw, ch);

                                          // Dial image matching the level
                                          String levelAsset(double level) {
                                            final index = (level * 2).round().clamp(0, 10);
                                            const names = [
                                              '0',
                                              '0,5',
                                              '1',
                                              '1,5',
                                              '2',
                                              '2,5',
                                              '3',
                                              '3,5',
                                              '4',
                                              '4,5',
                                              '5',
                                            ];
                                        
                                            final name = names[index];
                                          
                                            return 'assets/heating/$name.png';
                                          }

                                          // Strings and sizes for the overlay
                                          final levelText = formatLevelDisplay(app.room.level);
                                          final dirText = app.room.direction == DirectionText.steigend
                                              ? l10n.rising
                                              : l10n.falling;

                                          final textScale = MediaQuery.textScalerOf(context).scale(1.0);

                                          final labelFS = squareSide * 0.13 * textScale;
                                          final valueFS = squareSide * 0.23 * textScale;
                                          final dirFS   = squareSide * 0.1 * textScale;

                                          final arrowIcon = app.room.direction == DirectionText.steigend
                                              ? Icons.arrow_upward
                                              : Icons.arrow_downward;

                                          return Center(
                                            child: SizedBox(
                                              width: cw,
                                              height: squareSide,
                                              child: FocusableActionDetector(
                                                focusNode: _dialFocusNode,
                                                autofocus: false,
                                                onShowFocusHighlight: (visible) {
                                                  if (_dialFocusVisible != visible) {
                                                    setState(() => _dialFocusVisible = visible);
                                                  }
                                                },
                                                child: Semantics( // name/role/action via semantics
                                                  sortKey: const OrdinalSortKey(3.0),
                                                  // Combine label and level so SR says "Level 2.5"
                                                  label: () {
                                                    if (app.room.level <= 0.0) {
                                                      return l10n.frostProtection;
                                                    }
                                                    final localeCode = Localizations.localeOf(context).languageCode;
                                                    final lvlStr = localeCode == 'de'
                                                        ? levelText // "2,5"
                                                        : levelText.replaceAll(',', '.'); // "2.5"
                                                    return '${l10n.levelLabel} $lvlStr';
                                                  }(),
                                                  // Keep value empty to avoid "2.5 level"
                                                  value: '',
                                                  button: true,
                                                  enabled: true,
                                                  container: true,
                                                  hint: Localizations.localeOf(context).languageCode == 'de'
                                                      ? 'Doppeltippen für mehr Informationen'
                                                      : 'Double tap for more information',
                                                  onTapHint: Localizations.localeOf(context).languageCode == 'de'
                                                      ? 'Aktuelle Stufe vorlesen'
                                                      : 'Read current level',
                                                  child: ExcludeSemantics( // avoid double speaking visuals
                                                    child: GestureDetector(
                                              onTap: () async {
                                                final ctx = context;
                                                await AppFeedback.hapticTap();
                                                if (!ctx.mounted) return;
                                                final localeCode = Localizations.localeOf(ctx).languageCode;
                                                final roomName = app.roomNameFor(ctx);
                                                final levelSpoken = formatLevelForSpeech(ctx, app.room.level);
                                                final isGerman = localeCode == 'de';
                                                final isRising = app.room.direction == DirectionText.steigend;
                                                final dirWord = isGerman ? (isRising ? 'wärmer' : 'kälter') : (isRising ? 'warmer' : 'colder');
                                                final suffix = isGerman ? 'von 5 Stufen' : 'out of 5 levels';
                                                final extra = app.room.level > 0.0 ? ', $suffix' : '';
                                                final speech = isGerman
                                                    ? 'Das $roomName hat Stufe $levelSpoken$extra, Heizung wird $dirWord'
                                                    : 'The $roomName has level $levelSpoken$extra, heating is getting $dirWord';
                                                final lang = isGerman ? 'de-DE' : 'en-US';
                                                AppFeedback.announceOrSpeak(ctx, speech, languageCode: lang);
                                              },
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.black,
                                                  border: Border.all(
                                                    color: _dialFocusVisible ? Colors.yellowAccent : Colors.white,
                                                    width: _dialFocusVisible ? 6 : 5,
                                                  ),
                                                ),
                                                child: Stack(
                                                children: [
                                                  // Dial image
                                                  Center(
                                                    child: SizedBox(
                                                      width: squareSide * 0.78,
                                                      height: squareSide * 0.78,
                                                      child: Image.asset(
                                                        levelAsset(app.room.level),
                                                        fit: BoxFit.contain,
                                                        excludeFromSemantics: true,
                                                        errorBuilder: (context, error, stack) => const SizedBox.shrink(),
                                                      ),
                                                    ),
                                                  ),

                                                  // Top-left: label
                                                  Positioned(
                                                    top: squareSide * 0.06,
                                                    left: squareSide * 0.06,
                                                    child: SizedBox(
                                                      width: squareSide * 0.5,
                                                      child: Text(
                                                        l10n.levelLabel,
                                                        maxLines: 2,
                                                        softWrap: true,
                                                        overflow: TextOverflow.visible,
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: labelFS,
                                                          fontWeight: FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                                  // Top-right: level number
                                                  Positioned(
                                                    top: squareSide * 0.04,
                                                    right: squareSide * 0.06,
                                                    child: SizedBox(
                                                      width: squareSide * 0.5,
                                                      child: FittedBox(
                                                        fit: BoxFit.scaleDown,
                                                        alignment: Alignment.centerRight,
                                                        child: Text(
                                                          levelText,
                                                          maxLines: 1,
                                                          softWrap: false,
                                                          textAlign: TextAlign.right,
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: valueFS,
                                                            fontWeight: FontWeight.w900,
                                                            height: 1.0,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                                  // Bottom-left: arrow icon
                                                  Positioned(
                                                    left: squareSide * 0.06,
                                                    bottom: squareSide * 0.06,
                                                    child: Icon(
                                                      arrowIcon,
                                                      size: squareSide * 0.16,
                                                      color: Colors.white,
                                                    ),
                                                  ),

                                                  // Bottom-right: direction text
                                                  Positioned(
                                                    right: squareSide * 0.06,
                                                    bottom: squareSide * 0.06,
                                                    child: ConstrainedBox(
                                                      constraints: BoxConstraints(maxWidth: squareSide * 0.5),
                                                      child: Text(
                                                        dirText,
                                                        softWrap: true,
                                                        maxLines: 2,
                                                        overflow: TextOverflow.visible,
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: dirFS,
                                                          fontWeight: FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          ),
                                        ),
                                      )));
                                    },
                                  ),
                                ),

                                // Footer (fills center lane width)
                                SizedBox(
                                  height: footerBtnH,
                                  child: SizedBox(
                                    width: double.infinity, // spans full center width
                                    height: footerBtnH,

                                    child: Semantics(
                                      sortKey: const OrdinalSortKey(4.0),
                                      button: true,
                                      label: l10n.settings,
                                      hint: l10n.settingsHint,
                                      enabled: true,
                                      onTapHint: Localizations.localeOf(context).languageCode == 'de' ? 'Einstellungen öffnen' : 'Open settings',
                                      excludeSemantics: true,
                                      container: true,
                                      child: _FlatRectButton(
                                        label: l10n.settings,
                                        announce: false, // settings screen will announce
                                        onPressed: () async {
                                          try { VolumeListener.removeListener(); } catch (_) {}
                                          HeizungssteureungApp.setConsumeVolumeKeys(false);
                                          await Navigator.of(context).pushNamed('/settings');
                                          try { VolumeListener.addListener(_onVolumeKey); } catch (_) {}
                                          HeizungssteureungApp.setConsumeVolumeKeys(true);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Right side
                          SizedBox(
                            width: sideW,
                            child: Semantics(
                              sortKey: const OrdinalSortKey(2.0),
                              child: Column(
                                children: [
                                  // Top half: next room
                                  Expanded(
                                    child: Semantics(
                                      sortKey: const OrdinalSortKey(2.3),
                                      child: _SideButton(
                                        label: l10n.nextRoom,
                                        background: Colors.black,
                                        enabled: true,
                                        onTap: () => context.read<AppState>().nextRoom(),
                                        glyph: Icons.chevron_right,
                                        labelAlignment: const Alignment(0, -0.65),
                                        labelFontSize: 60,
                                        semanticsHint: l10n.localeName == 'de' ? 'Doppeltippen, um zum nächsten Raum zu wechseln' : 'Double tap to go to next room',
                                        semanticsOnTapHint: l10n.localeName == 'de' ? 'Zum nächsten Raum wechseln' : 'Go to next room',
                                        speechBuilder: (ctx) async {
                                          final state = ctx.read<AppState>();
                                          final roomName = state.roomNameFor(ctx);
                                          final levelSpoken = formatLevelForSpeech(ctx, state.room.level);
                                          final isGerman = state.locale.languageCode == 'de';
                                          final isRising = state.room.direction == DirectionText.steigend;
                                          final dirWord = isGerman ? (isRising ? 'wärmer' : 'kälter') : (isRising ? 'warmer' : 'colder');
                                          return isGerman
                                              ? 'Das $roomName hat Stufe $levelSpoken, Heizung wird $dirWord'
                                              : 'The $roomName has level $levelSpoken, heating is getting $dirWord';
                                        },
                                      ),
                                    ),
                                  ),
                                  // Bottom half: increase (red)
                                  Expanded(
                                    child: Semantics(
                                      sortKey: const OrdinalSortKey(2.4),
                                      child: _SideButton(
                                        label: app.canIncrease ? l10n.increase : '${l10n.increase} (${l10n.disabled})',
                                        background: const Color(0xFFB60000),
                                        enabled: app.canIncrease,
                                        onTap: () => context.read<AppState>().increase(),
                                        glyph: Icons.add,
                                        glyphAlignment: const Alignment(0, -0.8),
                                        labelAlignment: const Alignment(0, 0.65),
                                        labelFontSize: 55,
                                        semanticsHint: l10n.localeName == 'de' ? 'Doppeltippen, um die Temperatur zu erhöhen' : 'Double tap to increase temperature',
                                        semanticsOnTapHint: l10n.localeName == 'de' ? 'Temperatur erhöhen' : 'Increase temperature',
                                        speechBuilder: (ctx) async {
                                          final appState = ctx.read<AppState>();
                                          final newLevel = appState.room.level;
                                          final isGerman = appState.locale.languageCode == 'de';
                                          if (newLevel >= 5.0) {
                                            final lvlNum = formatLevelForSpeech(ctx, newLevel); // "5"
                                            final lvlText = '${l10n.levelLabel} $lvlNum';
                                            final reached = isGerman ? 'maximale Stufe erreicht' : 'maximum level reached';
                                            return '$lvlText, $reached';
                                          }
                                          final levelSpoken = formatLevelForSpeech(ctx, newLevel);
                                          return '${l10n.levelLabel} $levelSpoken';
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          // Live region: exposes current room + level for screen readers
          Offstage(
            child: Consumer<AppState>(
              builder: (context, app, _) {
                final l10n = AppLocalizations.of(context) ?? AppLocalizationsEn();
                final roomName = app.roomNameFor(context);
                final levelSpoken = formatLevelForSpeech(context, app.room.level);
                final dir = app.room.direction == DirectionText.steigend ? l10n.rising : l10n.falling;
                final msg = l10n.announceState(roomName, levelSpoken, dir);
                return Semantics(
                  liveRegion: true,
                  container: true,
                  label: msg,
                );
              },
            ),
          ),
        ],
      ),
    ),
    ));
  }
}

/// Reusable large rectangular side button (square corners).
/// - Shows a label and an optional big icon (glyph).
/// - Used on left/right columns for navigation and +/- actions.
class _SideButton extends StatefulWidget {
  final String label;
  final Color background;
  final bool enabled;
  final VoidCallback onTap;
  final Future<String?> Function(BuildContext)? speechBuilder;
  final IconData? glyph;
  final Alignment? glyphAlignment;
  final Alignment? labelAlignment;
  final double? labelFontSize;
  final String? semanticsHint;
  // Optional onTapHint to announce the result of activating this button.
  final String? semanticsOnTapHint;

  const _SideButton({
    required this.label,
    required this.background,
    required this.enabled,
    required this.onTap,
    this.speechBuilder,
    this.glyph,
    this.glyphAlignment,
    this.labelAlignment,
    this.labelFontSize,
    this.semanticsHint,
    this.semanticsOnTapHint,
  });

  @override
  State<_SideButton> createState() => _SideButtonState();
}

class _SideButtonState extends State<_SideButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.enabled ? widget.background : widget.background.withValues(alpha: 0.45);

    // WCAG 4.1.2 & 2.4.7: semantics + visible focus
    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.label,
      excludeSemantics: true,
      container: true,
      hint: widget.semanticsHint,
      onTapHint: widget.semanticsOnTapHint,
      child: FocusableActionDetector(
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          decoration: BoxDecoration(
            border: _focused ? Border.all(color: Colors.yellowAccent, width: 4) : null,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Material( // WCAG 2.4.7: keeps focus visible with InkWell + highlight
            color: bg,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
              side: BorderSide(color: Colors.white, width: 5),
            ),
            child: InkWell(
              onTap: widget.enabled
                  ? () async {
                    final ctx = context;
                    await AppFeedback.hapticTap();
                    if (!ctx.mounted) return;
                    // prefetch locale before async gaps
                    final code = Localizations.localeOf(ctx).languageCode;
                    widget.onTap();
                    String? speech;
                    if (widget.speechBuilder != null) {
                      speech = await widget.speechBuilder!(ctx);
                    } else {
                      speech = widget.label;
                    }
                    if (!ctx.mounted) return;
                    final lang = code == 'de' ? 'de-DE' : 'en-US';
                    AppFeedback.announceOrSpeak(ctx, speech ?? '', languageCode: lang);
                  }
                  : null,
              child: LayoutBuilder(
                builder: (context, c) {
                  final minSide = math.min(c.maxWidth, c.maxHeight);
                  final iconSize = minSide * 0.8;

                  if (widget.glyph == null) {
                    return Center(
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: (widget.labelFontSize ?? 55) * MediaQuery.textScalerOf(context).scale(1.0),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }

                  final iconAlignment = widget.glyphAlignment ?? const Alignment(0, 1);
                  final textAlignment = widget.labelAlignment ?? Alignment.center;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: iconAlignment,
                        child: Icon(
                          widget.glyph,
                          size: iconSize,
                          color: Colors.white,
                        ),
                      ),
                      Align(
                        alignment: textAlignment,
                        child: Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: (widget.labelFontSize ?? 40) * MediaQuery.textScalerOf(context).scale(1.0),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ));
  }
}

/// Simple rectangular button for the center footer (square corners).
/// Triggers haptic and, optionally, speech (when announce=true), then calls onPressed.
class _FlatRectButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool announce;

  const _FlatRectButton({required this.label, required this.onPressed, this.announce = true});

  @override
  State<_FlatRectButton> createState() => _FlatRectButtonState();
}

class _FlatRectButtonState extends State<_FlatRectButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    // WCAG 4.1.2 & 2.4.7: semantics + visible focus
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      container: true,
      child: FocusableActionDetector(
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          decoration: BoxDecoration(
            border: _focused ? Border.all(color: Colors.yellowAccent, width: 4) : null,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: TextButton(
              onPressed: () async {
                final ctx = context;
                await AppFeedback.hapticTap();
                if (!ctx.mounted) return;

                if (widget.announce) {
                  // prefetch locale before async gaps
                  final code = Localizations.localeOf(ctx).languageCode;
                  String toSpeak = widget.label;
                  if (!ctx.mounted) return;
                  final lang = code == 'de' ? 'de-DE' : 'en-US';
                  AppFeedback.announceOrSpeak(ctx, toSpeak, languageCode: lang);
                }
                widget.onPressed();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.black,
                side: const BorderSide(color: Colors.white, width: 5),
                padding: EdgeInsets.zero,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
              ),
              child: Center(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 58 * MediaQuery.textScalerOf(context).scale(1.0)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Keyboard intents for alternative input (2.1.1)
class _IncreaseIntent extends Intent { const _IncreaseIntent(); }
class _DecreaseIntent extends Intent { const _DecreaseIntent(); }
class _PrevRoomIntent extends Intent { const _PrevRoomIntent(); }
class _NextRoomIntent extends Intent { const _NextRoomIntent(); }