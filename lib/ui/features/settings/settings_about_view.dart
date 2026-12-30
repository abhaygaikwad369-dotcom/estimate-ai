import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/services/update_service.dart';
import '../../../domain/models/project_models.dart';
import '../../core/app_state.dart';
import '../../core/estimate_theme.dart';
import '../../core/house_logo_mark.dart';
import '../home/views/more_diagnostics_tab.dart';
import 'theme_customiser_view.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key, required this.state});

  final EstimateAppState state;

  @override
  Widget build(BuildContext context) {
    final activePreset = themePresetFromName(
      state.settings.themePresetName,
      fallbackDark: state.settings.darkMode,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: Icon(Icons.palette_outlined, color: Theme.of(context).colorScheme.primary),
            title: const Text('Theme Customisation (8 Themes)', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('Active: ${activePreset.label} · Mode: ${state.settings.themeModeSetting}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (ctx) => Scaffold(
                    appBar: AppBar(title: const Text('Theme Customisation')),
                    body: AnimatedBuilder(
                      animation: state,
                      builder: (_, _) => ThemeCustomiserView(state: state),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Quick Dark / Light Toggle'),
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
    final accent = Theme.of(context).colorScheme.primary;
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
                Text('Smart Construction & Interior Platform', style: TextStyle(fontSize: 12.5, color: accent)),
                const SizedBox(height: 6),
                const Text('Version $currentEstimateVersionName (Build $currentEstimateVersionCode) · com.estimateai.app', style: TextStyle(fontSize: 11.5, color: Colors.grey)),
                const Divider(height: 24),
                Text(
                  estimateDeveloperCredit,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: accent),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Estimate AI is an intelligent construction estimation, interior design visualisation, and project management platform built for homeowners, civil engineers, architects, contractors, and interior designers.',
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
              children: const [
                Text('Main Features', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                SizedBox(height: 6),
                Text(
                  '• 8 Customisable Themes + Accent, Font Scale, Light/Dark/System & Live Preview\n'
                  '• Complete AI Interior Design Studio: 22 rooms, 16 styles & colour palettes\n'
                  '• Interactive Before/After Room Concept Visualiser (offline)\n'
                  '• Unit-converting Room Dimension Calculator (ft/in/m/mm, sq ft/sq m)\n'
                  '• 48 Editable Interior Materials & 16-Category / 4-Tier Cost Estimator\n'
                  '• 18 Construction Dashboard Modules, 12-Category Material DB & 15 Calculators\n'
                  '• 59 Structure Types, Project Notes Notebook & Offline AI Estimation Assistant\n'
                  '• 11 PDF Report Types (incl. Interior Concept PDF) & Excel CSV Export',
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
