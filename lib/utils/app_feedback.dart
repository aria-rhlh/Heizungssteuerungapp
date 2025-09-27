import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/semantics.dart';

/// Feedback utilities for subtle haptics and screen-reader announcements.
///
/// Why: provide lightweight, non-visual confirmation for interactions and
/// communicate important changes to assistive technologies when enabled.
class AppFeedback {
  AppFeedback._();

  static Future<void> hapticTap() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  /// Announces [text] to screen readers when accessibility is enabled.
  ///
  /// Note: If a screen reader is not active, this method is a no-op by design
  /// to avoid unexpected spoken output. [languageCode] is reserved for future
  /// enhancement and is currently ignored.
  static void announceOrSpeak(BuildContext context, String text, {String? languageCode}) {
    if (text.trim().isEmpty) return;
    final srOn = SemanticsBinding.instance.semanticsEnabled;
    if (!srOn) return; // intentionally no TTS fallback
    try {
      SemanticsService.announce(text, Directionality.of(context));
    } catch (_) {}
  }
}


