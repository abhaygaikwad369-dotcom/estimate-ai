import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'data/services/update_service.dart';
import 'ui/core/app_diagnostics.dart';
import 'ui/core/estimate_theme.dart';
import 'ui/features/home/views/estimate_home_view.dart';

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
  const EstimateAiApp({super.key});

  @override
  State<EstimateAiApp> createState() => _EstimateAiAppState();
}

class _EstimateAiAppState extends State<EstimateAiApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ESTIMATE AI',
      debugShowCheckedModeBanner: false,
      theme: buildEstimateTheme(brightness: Brightness.light),
      darkTheme: buildEstimateTheme(brightness: Brightness.dark),
      themeMode: _themeMode,
      home: EstimateHomeView(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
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
