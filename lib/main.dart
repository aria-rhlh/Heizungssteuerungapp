import 'package:flutter/material.dart';
import 'package:heizungssteureungapp/l10n/app_localizations.dart';
import 'package:heizungssteureungapp/state/app_state.dart';
import 'package:provider/provider.dart';
import 'screens/settings_screen.dart';
import 'screens/main_screen.dart';
import 'package:flutter/services.dart';



void main() {
  // Wire up app state provider at the root without altering runtime behavior.
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const HeizungssteureungApp(),
    ),
  );
}
class HeizungssteureungApp extends StatelessWidget {
  const HeizungssteureungApp({super.key});

  // Platform channel used by Android volume key handling in screens.
  static const MethodChannel _volumeChannel = MethodChannel('app/volume_control');
  static Future<void> setConsumeVolumeKeys(bool consume) async {
    try {
      await _volumeChannel.invokeMethod('setConsumeVolumeKeys', { 'consume': consume });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return MaterialApp(
      builder: (context, child) {
        // Force fixed text size for consistent layout regardless of system scale.
        final fixed = MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.0),
        );
        return MediaQuery(data: fixed, child: child!);
      },
      debugShowCheckedModeBanner: false,
      title: 'Heizung',

      // Theme: dark, high-contrast inspired
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        textTheme: Typography.whiteMountainView,
      ),

      // Localization delegates and supported locales
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: app.locale,

      // Named routes
      initialRoute: '/',
      routes: {
        '/': (context) => const MainScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}


  
