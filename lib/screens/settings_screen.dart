import 'dart:math' as math; // used for responsive text sizing
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:heizungssteureungapp/l10n/app_localizations.dart';
import 'package:heizungssteureungapp/l10n/app_localizations_en.dart';
import '../state/app_state.dart';
import 'package:heizungssteureungapp/utils/app_feedback.dart';
import 'package:flutter/semantics.dart';
import '../main.dart';

// Settings screen with accessibility semantics (labels, values, hints, focus).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _focusedBack = false;
  @override
  void initState() {
    super.initState();
    // Allow system volume keys on this screen
    HeizungssteureungApp.setConsumeVolumeKeys(false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final semanticsOn = SemanticsBinding.instance.semanticsEnabled;
      if (!semanticsOn) return;

      // Announce current settings after the route announcement
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        final appState = context.read<AppState>();
        final l10n = AppLocalizations.of(context) ?? AppLocalizationsEn();
        final isDe = appState.locale.languageCode == 'de';
        final statusVal = appState.atHome ? l10n.statusAtHome : l10n.statusAway;
        final modeVal   = appState.accessibleView ? l10n.viewAccessible : l10n.viewStandard;
        final langVal   = appState.locale.languageCode == 'de' ? l10n.languageGerman : l10n.languageEnglish;
        final prefix = isDe ? 'Aktuelle Einstellung ist: ' : 'Current setting is: ';
        final speech = '$prefix${l10n.status}: $statusVal, ${l10n.view}: $modeVal, ${l10n.language}: $langVal';
        final langCode = isDe ? 'de-DE' : 'en-US';
        AppFeedback.announceOrSpeak(context, speech, languageCode: langCode);
      });
    });
  }

  @override
  void dispose() {
    // Re-enable interception on the main screen
    HeizungssteureungApp.setConsumeVolumeKeys(true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app  = context.watch<AppState>();
    final l10n = AppLocalizations.of(context) ?? AppLocalizationsEn();

    return Semantics(
      namesRoute: true,
      label: l10n.settingsTitle,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.0), // fixed text size (ignores system scale)
        ),
        child: Scaffold(
        
        backgroundColor: Colors.black,
        body: SafeArea(child: LayoutBuilder(builder: (context, c) {
        final H = c.maxHeight;

        // Geometry (same rules you used on Main)
        final headerH = math.max(96.0, 0.12 * H);
        final footerH = math.max(100.0, 0.16 * H);
        final outerPad = 0.0; // make borders of sections touch each other
        final gap = 0.0; // no gap between the three tiles

        return Column(
          children: [
            // Header
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.white, width: 8),
                  left: BorderSide(color: Colors.white, width: 8),
                  right: BorderSide(color: Colors.white, width: 8),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              alignment: Alignment.centerLeft
              , child: Column( // Header contains screen title
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Semantics( // Header semantics
                    header: true,
                    excludeSemantics: true,
                    child: Text(
                      l10n.settingsTitle, // "Settings" / "Einstellungen"
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.visible,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: math.max(60.0, headerH * 0.65),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  //
                ],
              ),
            ),

            // Main content (3 tiles)
            Expanded(
              child: Semantics(
                sortKey: const OrdinalSortKey(2.0),
                child: Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(color: Colors.white, width: 8),
                      right: BorderSide(color: Colors.white, width: 8),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(outerPad),
                    child: Row(
                      children: [
                        // 1) LANGUAGE
                        Expanded(
                          child: _SettingsTile(
                            heading: l10n.language,                                // "Language"
                            current: app.locale.languageCode == 'de'
                                ? l10n.languageGerman                               // "Deutsch"
                                : l10n.languageEnglish,                             // "English"
                            hint: l10n.tapToToggle,                                 // "Tap to switch"
                            bottomLeft: l10n.languageGerman,
                            bottomRight: l10n.languageEnglish,
                            bottomRightIsActive: app.locale.languageCode != 'de',
                            includeLeftBorder: false,
                            appState: app,
                            onTap: () async {
                              context.read<AppState>().toggleLanguage();
                              final appState = context.read<AppState>();
                              final newCode = appState.locale.languageCode;
                              final langCode = newCode == 'de' ? 'de-DE' : 'en-US';
                              final msg = newCode == 'de'
                                  ? 'Sprache geändert zu Deutsch'
                                  : 'Language changed to English';
                              AppFeedback.announceOrSpeak(context, msg, languageCode: langCode);
                            },
                          ),
                        ),
                        // Middle gap
                        Container(width: gap, decoration: const BoxDecoration(border: Border.symmetric(vertical: BorderSide(color: Colors.white, width: 0))),),

                        // 2) VIEW / MODE
                        Expanded(
                          child: _SettingsTile(
                            heading: l10n.view,                                     // "Mode" / "Ansicht"
                            current: app.accessibleView
                                ? l10n.viewAccessible                               // "Accessible" / "Barrierefrei"
                                : l10n.viewStandard,                                // "Standard"
                            hint: l10n.tapToToggle,
                            bottomLeft: l10n.viewAccessible,
                            bottomRight: l10n.viewStandard,
                            bottomRightIsActive: !app.accessibleView,
                            appState: app,
                            onTap: () async {
                              context.read<AppState>().toggleView();
                              final appState = context.read<AppState>();
                              final langCode = appState.locale.languageCode == 'de' ? 'de-DE' : 'en-US';
                              final msg = appState.locale.languageCode == 'de'
                                  ? (context.read<AppState>().accessibleView ? 'Barrierearme Ansicht' : 'Normale Ansicht')
                                  : (context.read<AppState>().accessibleView ? 'Accessible view' : 'Standard view');
                              AppFeedback.announceOrSpeak(context, msg, languageCode: langCode);
                            },
                          ),
                        ),
                        Container(width: gap, decoration: const BoxDecoration(border: Border.symmetric(vertical: BorderSide(color: Colors.white, width: 0))),),

                        // 3) STATE
                        Expanded(
                          child: _SettingsTile(
                            heading: l10n.status,                                   // "State" / "Status"
                            current: app.atHome ? l10n.statusAtHome : l10n.statusAway,
                            hint: l10n.tapToToggle,
                            bottomLeft: l10n.statusAtHome,
                            bottomRight: l10n.statusAway,
                            bottomRightIsActive: !app.atHome,
                            includeRightBorder: false,
                            appState: app,
                            onTap: () async {
                              context.read<AppState>().toggleAtHome();
                              final appState = context.read<AppState>();
                              final langCode = appState.locale.languageCode == 'de' ? 'de-DE' : 'en-US';
                              final isDe = appState.locale.languageCode == 'de';
                              final msg = context.read<AppState>().atHome
                                  ? (isDe ? 'Status: anwesend' : 'Status: at home')
                                  : (isDe ? 'Status: abwesend' : 'Status: away');
                              AppFeedback.announceOrSpeak(context, msg, languageCode: langCode);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Footer: Back
            SizedBox(
              height: footerH,
              child: Semantics(
                sortKey: const OrdinalSortKey(3.0),
                button: true,
                label: l10n.backToMain,
                hint: l10n.localeName == 'de' ? 'tippen um zur Hauptseite zu wechseln' : 'tap to return to main screen',
                enabled: true,
                onTapHint: l10n.localeName == 'de' ? 'Zur Hauptseite zurückkehren' : 'Go back to main',
                container: true,
                excludeSemantics: true,
                child: FocusableActionDetector(
                  onShowFocusHighlight: (v) => setState(() { _focusedBack = v; }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 80),
                    decoration: BoxDecoration(
                      border: _focusedBack ? Border.all(color: Colors.yellowAccent, width: 4) : null,
                    ),
                    child: InkWell(
                      onTap: () async {
                        await AppFeedback.hapticTap();
                        if (!context.mounted) return;
                        final appState = context.read<AppState>();
                        final lang = appState.locale.languageCode == 'de' ? 'de-DE' : 'en-US';
                        AppFeedback.announceOrSpeak(context, l10n.backToMain, languageCode: lang);
                        Navigator.of(context).popUntil((r) => r.isFirst);
                      },
                      child: Container(
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.white, width: 8),
                            left: BorderSide(color: Colors.white, width: 8),
                            right: BorderSide(color: Colors.white, width: 8),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Left-aligned label, like in the screenshot
                            Text(
                              l10n.backToMain, // "Back to Main Menu" / "Zurück zur Hauptseite"
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: math.max(55, footerH * 0.33),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            // Back image to indicate returning to main page
                            Image.asset(
                              'assets/settings/back.png',
                              height: math.max(100, footerH * 0.65),
                              fit: BoxFit.contain,
                              excludeFromSemantics: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]);
      })),
      ),
    ),
  );
  }
}

/// One rectangular tile that looks like the example:
/// Heading (big), current value (big),
/// [icon placeholder area],
/// "Tap to switch" hint (grey),
/// and bottom line "Left | Right" with the active side in bold.
class _SettingsTile extends StatelessWidget {
  final String heading;
  final String current;
  final String hint;
  final String bottomLeft;
  final String bottomRight;
  final bool bottomRightIsActive;
  final VoidCallback onTap;
  final bool includeLeftBorder;
  final bool includeRightBorder;
  final AppState appState;

  const _SettingsTile({
    required this.heading,
    required this.current,
    required this.hint,
    required this.bottomLeft,
    required this.bottomRight,
    required this.bottomRightIsActive,
    required this.onTap,
    required this.appState,
    this.includeLeftBorder = true,
    this.includeRightBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    // Localized onTapHint describing the RESULT of the action, not the gesture
    final bool isDe = appState.locale.languageCode == 'de';
    final String key = heading.toLowerCase();
    String onTapHintText;
    if (key == 'language' || key == 'sprache') {
      onTapHintText = isDe ? 'Sprache wechseln' : 'Switch language';
    } else if (key == 'mode' || key == 'ansicht') {
      onTapHintText = isDe ? 'Ansicht wechseln' : 'Switch view';
    } else if (key == 'status' || key == 'state') {
      onTapHintText = isDe ? 'Status wechseln' : 'Switch status';
    } else {
      onTapHintText = isDe ? 'Umschalten' : 'Switch';
    }
    return _FocusableOutline(
      child: Semantics(
        button: true,
        label: heading,
        value: current,
        hint: hint,
        enabled: true,
        onTapHint: onTapHintText,
        container: true,
        excludeSemantics: true,
        child: Material(
        color: Colors.black,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                top: const BorderSide(color: Colors.white, width: 5),
                bottom: const BorderSide(color: Colors.white, width: 5),
                left: includeLeftBorder ? const BorderSide(color: Colors.white, width: 5) : BorderSide.none,
                right: includeRightBorder ? const BorderSide(color: Colors.white, width: 5) : BorderSide.none,
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
            builder: (context, c) {
              final h = c.maxHeight;
              final textScaler = MediaQuery.textScalerOf(context);
              final headingFS = textScaler.scale(math.max(22.0, h * 0.12));
              final currentFS = textScaler.scale(math.max(22.0, h * 0.11));
              final hintFS    = textScaler.scale(math.max(14.0, h * 0.07));
              final bottomFS  = textScaler.scale(math.max(12.0, h * 0.06));

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Heading (e.g., "Language")
                  Text(
                    heading,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: headingFS,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: h * 0.01),

                  // Current value (e.g., "English")
                  Text(
                    current,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: currentFS,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  // Graphic inside the tile
                  Expanded(
                    child: Center(
                      child: Image.asset(
                        _assetForHeading(heading, appState),
                        width: h * 0.35,
                        height: h * 0.35,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                        errorBuilder: (c, e, s) => const SizedBox.shrink(),
                      ),
                    ),
                  ),

                  // Hint (grey): "Tap to switch"
                  Text(
                    hint,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: hintFS,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: h * 0.008),

                  // Bottom line: "Deutsch | English" with the active one bold
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: bottomFS,
                        fontWeight: FontWeight.w400,
                      ),
                      children: [
                        TextSpan(
                          text: bottomLeft,
                          style: TextStyle(
                            fontWeight: bottomRightIsActive ? FontWeight.w400 : FontWeight.w900,
                          ),
                        ),
                        const TextSpan(text: '  |  '),
                        TextSpan(
                          text: bottomRight,
                          style: TextStyle(
                            fontWeight: bottomRightIsActive ? FontWeight.w900 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    )));
  }
}

class _FocusableOutline extends StatefulWidget {
  final Widget child;
  const _FocusableOutline({required this.child});
  @override
  State<_FocusableOutline> createState() => _FocusableOutlineState();
}

class _FocusableOutlineState extends State<_FocusableOutline> {
  bool _focused = false;
  @override
  Widget build(BuildContext context) {
    // WCAG 2.4.7 Focus Visible: add visible focus border for keyboard/AT focus
    return FocusableActionDetector(
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        decoration: BoxDecoration(
          border: _focused ? Border.all(color: Colors.yellowAccent, width: 4) : null,
        ),
        child: widget.child,
      ),
    );
  }
}

// Map headings to asset images in assets/settings based on current state
String _assetForHeading(String heading, AppState app) {
  final key = heading.toLowerCase();
  if (key == 'language' || key == 'sprache') {
    return app.locale.languageCode == 'de'
        ? 'assets/settings/DE.png'
        : 'assets/settings/EN.png';
  }
  if (key == 'mode' || key == 'ansicht') {
    return app.accessibleView
        ? 'assets/settings/accessible.png'
        : 'assets/settings/accessible.png'; // only one asset provided
  }
  if (key == 'state' || key == 'status') {
    return app.atHome
        ? 'assets/settings/at home.png'
        : 'assets/settings/away.png';
  }
  return 'assets/settings/accessible.png';
}