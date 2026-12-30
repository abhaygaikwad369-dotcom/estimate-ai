import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'data/services/update_service.dart';
import 'ui/core/app_diagnostics.dart';
import 'ui/core/app_state.dart';
import 'ui/core/estimate_theme.dart';
import 'ui/features/home/views/dashboard_shell_view.dart';

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();

      AppDiagnostics.instance.record(
        source: 'startup',
        message:
            'Starting ESTIMATE AI v$currentEstimateVersionName (Build $currentEstimateVersionCode)',
      );

      FlutterError.onError = (FlutterErrorDetails details) {
        AppDiagnostics.instance.record(
          source: 'flutter_error',
          level: AppLogSeverity.error,
          message: details.exceptionAsString(),
          stackTrace: details.stack,
        );
        FlutterError.presentError(details);
      };

      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        AppDiagnostics.instance.record(
          source: 'platform_error',
          level: AppLogSeverity.error,
          message: error.toString(),
          stackTrace: stack,
        );
        return true;
      };

      ErrorWidget.builder = (FlutterErrorDetails details) {
        return _RecoveryErrorView(message: details.exceptionAsString());
      };

      runApp(const EstimateAiApp());
    },
    (Object error, StackTrace stack) {
      AppDiagnostics.instance.record(
        source: 'zoned_error',
        level: AppLogSeverity.error,
        message: error.toString(),
        stackTrace: stack,
      );
    },
  );
}

class EstimateAiApp extends StatefulWidget {
  const EstimateAiApp({super.key, this.stateOverride});

  final EstimateAppState? stateOverride;

  @override
  State<EstimateAiApp> createState() => _EstimateAiAppState();
}

class _EstimateAiAppState extends State<EstimateAiApp> {
  late final EstimateAppState _state = widget.stateOverride ?? EstimateAppState();

  @override
  void initState() {
    super.initState();
    _state.addListener(_onState);
    if (widget.stateOverride == null) {
      // Non-blocking load so the dashboard opens immediately offline without waiting on disk/network.
      _state.initialize();
    }
  }

  void _onState() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _state.removeListener(_onState);
    if (widget.stateOverride == null) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _state.settings;
    final activePreset = themePresetFromName(s.themePresetName, fallbackDark: s.darkMode);
    final accent = accentOptionFromName(s.accentName);
    final fontScale = fontScaleFromName(s.fontScaleName);
    final textApp = textAppearanceFromName(s.textAppearanceName);

    final lightPreset = activePreset.brightness == Brightness.light
        ? activePreset
        : EstimateThemePreset.premiumLight;
    final darkPreset = activePreset.brightness == Brightness.dark
        ? activePreset
        : EstimateThemePreset.luxuryGold;

    final themeMode = switch (s.themeModeSetting) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };

    return MaterialApp(
      title: 'Estimate AI',
      debugShowCheckedModeBanner: false,
      theme: buildEstimateTheme(
        preset: lightPreset,
        accentOverride: accent,
        textAppearance: textApp,
      ),
      darkTheme: buildEstimateTheme(
        preset: darkPreset,
        accentOverride: accent,
        textAppearance: textApp,
      ),
      themeMode: themeMode,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(fontScale.factor)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: DashboardShellView(state: _state),
    );
  }
}

class _RecoveryErrorView extends StatelessWidget {
  const _RecoveryErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EstimateColors.navyDeep,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            color: EstimateColors.navyCard,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Display Recovery Notice',
                    style: TextStyle(
                      color: EstimateColors.goldLight,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'A section of the interface hit an unexpected error. The error has been recorded in Diagnostics.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  SelectableText(
                    message,
                    style: const TextStyle(color: EstimateColors.amber, fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () {
                      final report = AppDiagnostics.instance.exportReport(
                        appVersion: currentEstimateVersionName,
                        versionCode: currentEstimateVersionCode,
                        packageId: 'com.estimateai.app',
                      );
                      Clipboard.setData(ClipboardData(text: report));
                    },
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copy Diagnostic Report'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
