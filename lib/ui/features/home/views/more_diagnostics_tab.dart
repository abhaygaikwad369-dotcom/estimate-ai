import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/services/update_service.dart';
import '../../../../domain/models/estimate_models.dart';
import '../../../core/app_diagnostics.dart';
import '../../../core/estimate_theme.dart';

class MoreDiagnosticsTab extends StatefulWidget {
  const MoreDiagnosticsTab({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.updateService,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final UpdateService updateService;

  @override
  State<MoreDiagnosticsTab> createState() => _MoreDiagnosticsTabState();
}

class _MoreDiagnosticsTabState extends State<MoreDiagnosticsTab> {
  bool _checkingUpdate = false;
  UpdateCheckResult? _updateResult;
  String? _updateError;

  bool _checkingHealth = false;
  BackendHealthResult? _healthResult;
  String? _healthError;

  Future<void> _checkHealth() async {
    setState(() {
      _checkingHealth = true;
      _healthError = null;
    });
    try {
      final res = await widget.updateService.checkBackendHealth();
      AppDiagnostics.instance.record(
        source: 'health',
        message: res.message,
      );
      if (mounted) {
        setState(() => _healthResult = res);
      }
    } catch (e, stack) {
      AppDiagnostics.instance.record(
        source: 'health',
        level: AppLogSeverity.warning,
        message: 'Backend health check failed: $e',
        stackTrace: stack,
      );
      if (mounted) {
        setState(
          () => _healthError =
              'Offline or unreachable ($e). Calculators, BOQ, and PDF reports still work offline.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _checkingHealth = false);
      }
    }
  }

  Future<void> _checkUpdates() async {
    setState(() {
      _checkingUpdate = true;
      _updateError = null;
    });
    AppDiagnostics.instance.record(
      source: 'update_check',
      message:
          'Checking for verified updates against $defaultEstimatePortalUrl',
    );
    try {
      final res = await widget.updateService.checkForUpdates();
      AppDiagnostics.instance.record(
        source: 'update_check',
        message:
            'Update check completed: updateAvailable=${res.updateAvailable}, safeToInstall=${res.safeToInstall}, latest=${res.latestVersionName ?? "none"}',
      );
      if (mounted) {
        setState(() => _updateResult = res);
      }
    } catch (e, stack) {
      AppDiagnostics.instance.record(
        source: 'update_check',
        level: AppLogSeverity.warning,
        message: 'Could not reach update server: $e',
        stackTrace: stack,
      );
      if (mounted) {
        setState(
          () => _updateError =
              'Could not reach update server ($e). Offline calculations and PDF generation continue to work normally.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _checkingUpdate = false);
      }
    }
  }

  void _copyText(String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = AppDiagnostics.instance.entries;
    final errorCount = AppDiagnostics.instance.errorCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ESTIMATE AI v$currentEstimateVersionName (Build $currentEstimateVersionCode)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Package: com.estimateai.app · Min SDK 24 (Android 7.0) · Target SDK 36',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 4),
                const SelectableText(
                  'Release Cert SHA-256: $defaultSigningCertSha256',
                  style: TextStyle(fontSize: 11, fontFamily: 'monospace'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _checkingUpdate ? null : _checkUpdates,
                      icon: const Icon(Icons.verified_user_outlined),
                      label: Text(
                        _checkingUpdate ? 'Checking...' : 'Check for Verified Updates',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _checkingHealth ? null : _checkHealth,
                      icon: const Icon(Icons.network_check_outlined),
                      label: Text(
                        _checkingHealth ? 'Testing...' : 'Test Backend Health',
                      ),
                    ),
                  ],
                ),
                if (_healthResult != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _healthResult!.message,
                    style: TextStyle(
                      fontSize: 12,
                      color: _healthResult!.healthy
                          ? EstimateColors.emerald
                          : EstimateColors.amber,
                    ),
                  ),
                ],
                if (_healthError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _healthError!,
                    style: const TextStyle(color: EstimateColors.amber, fontSize: 12),
                  ),
                ],
                if (_updateError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _updateError!,
                    style: const TextStyle(color: EstimateColors.amber, fontSize: 12),
                  ),
                ],
                if (_updateResult != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _updateResult!.updateAvailable
                        ? 'Update available: v${_updateResult!.latestVersionName} (Certificate match: ${_updateResult!.certificateMatch}, Safe to install: ${_updateResult!.safeToInstall})'
                        : 'You are up to date on v$currentEstimateVersionName.',
                    style: TextStyle(
                      fontSize: 13,
                      color: _updateResult!.updateAvailable &&
                              !_updateResult!.safeToInstall
                          ? EstimateColors.danger
                          : EstimateColors.emerald,
                    ),
                  ),
                  if (_updateResult!.message != null &&
                      _updateResult!.message!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _updateResult!.message!,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                  if (_updateResult!.updateAvailable &&
                      _updateResult!.safeToInstall &&
                      _updateResult!.hasHttpsDownloadUrl) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _copyText(
                            _updateResult!.downloadUrl!,
                            'Primary APK download link',
                          ),
                          icon: const Icon(Icons.link),
                          label: const Text('Copy Primary APK Link'),
                        ),
                        if (_updateResult!.mirrorDownloadUrl != null)
                          OutlinedButton.icon(
                            onPressed: () => _copyText(
                              _updateResult!.mirrorDownloadUrl!,
                              'Mirror 2 GitHub CDN link',
                            ),
                            icon: const Icon(Icons.cloud_download_outlined),
                            label: const Text('Copy Mirror 2 Link'),
                          ),
                      ],
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            title: const Text('Dark Theme (Navy & Gold)'),
            subtitle: Text(
              widget.isDarkMode
                  ? 'Using high-contrast midnight navy theme.'
                  : 'Using clean light theme.',
            ),
            secondary: Icon(
              widget.isDarkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            ),
            value: widget.isDarkMode,
            onChanged: (_) => widget.onToggleTheme(),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Privacy, Security & Installation Notes',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                const Text(
                  '• Offline-first calculations: Your BOQ items, measurements, and PDF reports are computed locally on your device.\n'
                  '• Encrypted transport: Update checks use HTTPS only with cleartext HTTP disabled.\n'
                  '• Backup protection: Android cloud auto-backup and device extraction are disabled for app data.\n'
                  '• Play Protect notice: Apps downloaded outside Google Play display a standard Android install prompt. Never disable Google Play Protect.\n'
                  '• Portal & Policies: Privacy Policy and Terms are published at the official ESTIMATE AI download portal.',
                  style: TextStyle(fontSize: 12.2, height: 1.45),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _copyText(
                        '$defaultEstimatePortalUrl/privacy',
                        'Privacy Policy URL',
                      ),
                      icon: const Icon(Icons.privacy_tip_outlined, size: 17),
                      label: const Text('Copy Privacy URL'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _copyText(
                        '$defaultEstimatePortalUrl/terms',
                        'Terms URL',
                      ),
                      icon: const Icon(Icons.description_outlined, size: 17),
                      label: const Text('Copy Terms URL'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _copyText(
                        '$defaultEstimatePortalUrl/download',
                        'Download Portal URL',
                      ),
                      icon: const Icon(Icons.share_outlined, size: 17),
                      label: const Text('Copy Download Link'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Standalone Build Scope',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 6),
                const Text(
                  'This signed standalone APK includes offline Construction, Interior, and Exterior calculators, Photo Prep measurement helpers, in-session Saved Projects with JSON export, PDF report generation (%PDF verified), shareable text summaries, Light/Dark themes, crash recovery, and HTTPS certificate-pinned update checks. '
                  'Cloud login (Firebase Auth/Firestore), direct OS file-picker/share sheet plugins, and live Vision AI photo analysis require backend API keys and additional native plugins not bundled in this lightweight build.',
                  style: TextStyle(fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Startup & Runtime Diagnostics',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                    Chip(
                      label: Text(
                        errorCount == 0 ? '0 Errors' : '$errorCount Error(s)',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => setState(() {}),
                      icon: const Icon(Icons.refresh, size: 17),
                      label: const Text('Refresh'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _copyText(
                        AppDiagnostics.instance.exportReport(
                          appVersion: currentEstimateVersionName,
                          versionCode: currentEstimateVersionCode,
                          packageId: 'com.estimateai.app',
                        ),
                        'Diagnostic report',
                      ),
                      icon: const Icon(Icons.copy_outlined, size: 17),
                      label: const Text('Copy Log'),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        AppDiagnostics.instance.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.delete_sweep_outlined, size: 17),
                      label: const Text('Clear'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (entries.isEmpty)
                  const Text('No diagnostic events recorded yet.', style: TextStyle(fontSize: 12))
                else
                  ...entries.take(15).map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: SelectableText(
                            e.formatLine(),
                            style: TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              color: e.level == AppLogSeverity.error
                                  ? EstimateColors.danger
                                  : e.level == AppLogSeverity.warning
                                      ? EstimateColors.amber
                                      : null,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
