import 'package:flutter/foundation.dart';

enum AppLogSeverity { info, warning, error }

class DiagnosticEntry {
  const DiagnosticEntry({
    required this.timestamp,
    required this.level,
    required this.source,
    required this.message,
    this.stackTrace,
  });

  final DateTime timestamp;
  final AppLogSeverity level;
  final String source;
  final String message;
  final String? stackTrace;

  String formatLine() {
    final time = timestamp.toIso8601String();
    final lvl = level.name.toUpperCase();
    final stackPart =
        stackTrace == null || stackTrace!.isEmpty ? '' : '\n$stackTrace';
    return '[$time] [$lvl] [$source] $message$stackPart';
  }
}

class AppDiagnostics {
  AppDiagnostics._();

  static final AppDiagnostics instance = AppDiagnostics._();

  static const int _maxEntries = 100;
  final List<DiagnosticEntry> _entries = [];

  List<DiagnosticEntry> get entries => List.unmodifiable(_entries.reversed);

  int get errorCount =>
      _entries.where((e) => e.level == AppLogSeverity.error).length;

  void record({
    required String source,
    required String message,
    AppLogSeverity level = AppLogSeverity.info,
    Object? stackTrace,
  }) {
    final rawStack = stackTrace?.toString();
    final truncatedStack = rawStack == null
        ? null
        : (rawStack.length > 600 ? '${rawStack.substring(0, 600)}...' : rawStack);

    if (_entries.length >= _maxEntries) {
      _entries.removeAt(0);
    }
    _entries.add(
      DiagnosticEntry(
        timestamp: DateTime.now().toUtc(),
        level: level,
        source: source,
        message: message,
        stackTrace: truncatedStack,
      ),
    );
    if (kDebugMode) {
      debugPrint('[ESTIMATE AI][$source][${level.name}] $message');
    }
  }

  void clear() {
    _entries.clear();
    record(source: 'diagnostics', message: 'Diagnostic log cleared by user.');
  }

  String exportReport({
    required String appVersion,
    required int versionCode,
    required String packageId,
  }) {
    final buf = StringBuffer()
      ..writeln('ESTIMATE AI Diagnostic Report')
      ..writeln('Package: $packageId')
      ..writeln('Version: $appVersion (Build $versionCode)')
      ..writeln('Generated: ${DateTime.now().toUtc().toIso8601String()}')
      ..writeln('Entries: ${_entries.length} (Errors: $errorCount)')
      ..writeln('---');
    for (final entry in _entries.reversed) {
      buf.writeln(entry.formatLine());
    }
    return buf.toString();
  }
}
