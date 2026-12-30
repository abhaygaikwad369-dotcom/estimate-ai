import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/services/update_service.dart';
import '../../../domain/models/project_models.dart';
import '../../core/app_state.dart';
import '../../core/estimate_theme.dart';
import '../../core/house_logo_mark.dart';
import '../home/views/more_diagnostics_tab.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key, required this.state});

  final EstimateAppState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Dark Theme (Navy & Gold)'),
                subtitle: Text(state.settings.darkMode ? 'Dark mode active' : 'Light mode active'),
                value: state.settings.darkMode,
                onChanged: (_) => state.toggleTheme(),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Default Currency'),
                subtitle: Text(state.settings.currency == '₹' ? 'INR (₹)' : 'USD (\$)'),
                trailing: TextButton(
                  onPressed: state.toggleCurrency,
                  child: Text(state.settings.currency == '₹' ? 'Switch to USD' : 'Switch to INR'),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Developer Credit in PDF Footer'),
                subtitle: const Text('Optional footer setting for exported PDF reports'),
                value: state.settings.includeDeveloperCreditInPdf,
                onChanged: (v) => state.updateSettings(
                  state.settings.copyWith(includeDeveloperCreditInPdf: v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Developer Information', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text(estimateDeveloperCredit, style: TextStyle(fontSize: 13)),
                const SizedBox(height: 4),
                Text('Workspace Save Status: ${state.lastSavedLabel}', style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Reuse verified update checker, health latency check, and startup diagnostics
        SizedBox(
          height: 520,
          child: MoreDiagnosticsTab(
            isDarkMode: state.settings.darkMode,
            onToggleTheme: state.toggleTheme,
            updateService: state.updateService,
          ),
        ),
      ],
    );
  }
}

class AboutEstimateAiView extends StatelessWidget {
  const AboutEstimateAiView({super.key, required this.state});

  final EstimateAppState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const HouseLogoMark(size: 64),
                const SizedBox(height: 10),
                const Text('Estimate AI', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                const Text('Smart Construction Platform', style: TextStyle(fontSize: 12.5, color: EstimateColors.goldPrimary)),
                const SizedBox(height: 6),
                const Text('Version $currentEstimateVersionName (Build $currentEstimateVersionCode) · com.estimateai.app', style: TextStyle(fontSize: 11.5, color: Colors.grey)),
                const Divider(height: 24),
                const Text(
                  estimateDeveloperCredit,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: EstimateColors.goldLight),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Estimate AI is an intelligent construction estimation and project management platform designed to simplify construction calculations, material management, project planning, cost estimation, and interior & exterior estimation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, height: 1.45),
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
                const Text('Main Features', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 6),
                const Text(
                  '• 18 integrated dashboard modules\n'
                  '• Project Management with full specs, financials, progress & archive\n'
                  '• 12-category Construction Material List (editable rates, source & date)\n'
                  '• 15 formula-based Material Calculators with unit conversion\n'
                  '• 59 Structure Types, Systems, Foundations & Roofs\n'
                  '• Digital Project Notes notebook with 12 categories & checklists\n'
                  '• 30-trade Cost Calculator, BOQ Generator & Labour Calculator\n'
                  '• Interior, Exterior & Drawing/Plan Estimation Prep\n'
                  '• Offline AI Estimation Assistant\n'
                  '• 10 structured PDF Reports & Excel CSV export',
                  style: TextStyle(fontSize: 12.5, height: 1.5),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Support Email'),
                subtitle: Text(state.settings.supportEmail),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: state.settings.supportEmail));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Support email copied.')));
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.public_outlined),
                title: const Text('Official Download Portal'),
                subtitle: const Text(defaultEstimatePortalUrl),
                onTap: () {
                  Clipboard.setData(const ClipboardData(text: '$defaultEstimatePortalUrl/download'));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Portal URL copied.')));
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy Policy & Terms'),
                subtitle: const Text('Tap to copy Privacy Policy URL'),
                onTap: () {
                  Clipboard.setData(const ClipboardData(text: '$defaultEstimatePortalUrl/privacy'));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Privacy Policy URL copied.')));
                },
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.copyright_outlined),
                title: Text('Copyright'),
                subtitle: Text('© 2026 Estimate AI · $estimateDeveloperCredit'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
