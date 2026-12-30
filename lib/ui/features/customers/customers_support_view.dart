import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/services/update_service.dart';
import '../../../domain/models/project_models.dart';
import '../../core/app_state.dart';
import '../../core/estimate_theme.dart';

class CustomersSupportView extends StatefulWidget {
  const CustomersSupportView({super.key, required this.state});

  final EstimateAppState state;

  @override
  State<CustomersSupportView> createState() => _CustomersSupportViewState();
}

class _CustomersSupportViewState extends State<CustomersSupportView> {
  late final _nameCtrl = TextEditingController(text: widget.state.profile.fullName);
  late final _companyCtrl = TextEditingController(text: widget.state.profile.companyName);
  late final _roleCtrl = TextEditingController(text: widget.state.profile.role);
  late final _emailCtrl = TextEditingController(text: widget.state.profile.email);
  late final _phoneCtrl = TextEditingController(text: widget.state.profile.phone);
  late final _cityCtrl = TextEditingController(text: widget.state.profile.city);
  final _feedbackCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _companyCtrl.dispose();
    _roleCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteAll() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete All Local Data?'),
        content: const Text(
          'This permanently deletes all saved projects, custom materials, notes, BOQs, labour records, profile, and settings from this device.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: EstimateColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      await widget.state.deleteAllLocalData();
      _nameCtrl.clear();
      _companyCtrl.clear();
      _emailCtrl.clear();
      _phoneCtrl.clear();
      _cityCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local data erased.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Customer & Business Profile (Local)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text(
                  'Stored locally on-device. Cloud login / registration (Firebase Auth) is not active in this standalone build.',
                  style: TextStyle(fontSize: 11.5, color: EstimateColors.amber),
                ),
                const SizedBox(height: 10),
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: _companyCtrl, decoration: const InputDecoration(labelText: 'Company / Firm', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: _roleCtrl, decoration: const InputDecoration(labelText: 'Role (Engineer, Contractor, Homeowner…)', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()))),
                ]),
                const SizedBox(height: 8),
                TextField(controller: _cityCtrl, decoration: const InputDecoration(labelText: 'City', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () {
                    widget.state.updateProfile(CustomerProfile(
                      fullName: _nameCtrl.text.trim(),
                      companyName: _companyCtrl.text.trim(),
                      role: _roleCtrl.text.trim(),
                      email: _emailCtrl.text.trim(),
                      phone: _phoneCtrl.text.trim(),
                      city: _cityCtrl.text.trim(),
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved locally.')));
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save Profile'),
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
                const Text('Customer Support & Feedback', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Support Email: ${widget.state.settings.supportEmail}', style: const TextStyle(fontSize: 12.5)),
                const Text('Portal: $defaultEstimatePortalUrl/download', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                TextField(
                  controller: _feedbackCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Write feedback or support message',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        final body = 'ESTIMATE AI Feedback (${widget.state.profile.fullName}):\n${_feedbackCtrl.text.trim()}';
                        Clipboard.setData(ClipboardData(text: body));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feedback message copied — send via email or WhatsApp.')));
                      },
                      icon: const Icon(Icons.copy_outlined, size: 17),
                      label: const Text('Copy Feedback'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(const ClipboardData(text: '$defaultEstimatePortalUrl/privacy'));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Privacy Policy URL copied.')));
                      },
                      icon: const Icon(Icons.privacy_tip_outlined, size: 17),
                      label: const Text('Privacy Policy'),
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Privacy Controls & Data Deletion', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 6),
                Text(
                  'Stored locally: ${widget.state.projects.length} project(s), ${widget.state.boqItems.length} BOQ item(s), ${widget.state.notes.length} note(s). Nothing is sent to external servers.',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: EstimateColors.danger),
                  onPressed: _confirmDeleteAll,
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: const Text('Delete All Local Account Data'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
