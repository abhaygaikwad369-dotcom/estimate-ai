import 'package:material_ui/material_ui.dart';
import '../../core/app_state.dart';
import '../../core/estimate_theme.dart';

/// Dedicated Theme Customisation screen (Parts 2 & 3).
/// Uses a draft buffer so users can preview any theme before applying it.
class ThemeCustomiserView extends StatefulWidget {
  const ThemeCustomiserView({super.key, required this.state});

  final EstimateAppState state;

  @override
  State<ThemeCustomiserView> createState() => _ThemeCustomiserViewState();
}

class _ThemeCustomiserViewState extends State<ThemeCustomiserView> {
  late EstimateThemePreset _draftPreset;
  late AccentPaletteOption _draftAccent;
  late FontScaleOption _draftFontScale;
  late TextAppearanceOption _draftTextApp;
  late String _draftMode;

  @override
  void initState() {
    super.initState();
    _syncFromState();
  }

  void _syncFromState() {
    final s = widget.state.settings;
    _draftPreset = themePresetFromName(s.themePresetName, fallbackDark: s.darkMode);
    _draftAccent = accentOptionFromName(s.accentName);
    _draftFontScale = fontScaleFromName(s.fontScaleName);
    _draftTextApp = textAppearanceFromName(s.textAppearanceName);
    _draftMode = s.themeModeSetting;
  }

  bool get _hasPendingChanges {
    final s = widget.state.settings;
    return _draftPreset.name != s.themePresetName ||
        _draftAccent.name != s.accentName ||
        _draftFontScale.name != s.fontScaleName ||
        _draftTextApp.name != s.textAppearanceName ||
        _draftMode != s.themeModeSetting;
  }

  void _applyDraft() {
    final nextDark = _draftMode == 'dark' ||
        (_draftMode == 'system' && _draftPreset.brightness == Brightness.dark);
    widget.state.updateSettings(
      widget.state.settings.copyWith(
        darkMode: nextDark,
        themePresetName: _draftPreset.name,
        accentName: _draftAccent.name,
        fontScaleName: _draftFontScale.name,
        textAppearanceName: _draftTextApp.name,
        themeModeSetting: _draftMode,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Applied "${_draftPreset.label}" theme live (no restart).')),
    );
  }

  void _resetDefaults() {
    widget.state.resetThemeDefaults();
    setState(_syncFromState);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Themes reset to default Luxury Gold.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewAccent = _draftAccent.color ?? _draftPreset.accent;
    final previewOnAccent =
        ThemeData.estimateBrightnessForColor(previewAccent) == Brightness.dark
            ? Colors.white
            : const Color(0xFF0A0F1A);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Live miniature preview box
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _draftPreset.background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _draftPreset.border, width: 1.4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: previewAccent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'LIVE PREVIEW · ${_draftPreset.label}',
                      style: TextStyle(
                        color: _draftPreset.onSurface,
                        fontWeight: _draftTextApp.headingWeight,
                        letterSpacing: _draftTextApp.letterSpacing,
                        fontSize: 12 * _draftFontScale.factor,
                      ),
                    ),
                  ),
                  Text(
                    _draftPreset.brightness == Brightness.dark ? 'DARK' : 'LIGHT',
                    style: TextStyle(color: previewAccent, fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _draftPreset.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _draftPreset.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimated Value',
                            style: TextStyle(
                              color: _draftPreset.onSurface.withValues(alpha: 0.7),
                              fontWeight: _draftTextApp.bodyWeight,
                              fontSize: 11 * _draftFontScale.factor,
                            ),
                          ),
                          Text(
                            '₹28,45,000',
                            style: TextStyle(
                              color: _draftPreset.onSurface,
                              fontWeight: _draftTextApp.headingWeight,
                              fontSize: 16 * _draftFontScale.factor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: previewAccent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Action',
                        style: TextStyle(
                          color: previewOnAccent,
                          fontSize: 11.5 * _draftFontScale.factor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _hasPendingChanges ? _applyDraft : null,
                      icon: const Icon(Icons.check_circle_outline, size: 17),
                      label: Text(_hasPendingChanges ? 'Apply Theme' : 'Active'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: _resetDefaults,
                    child: const Text('Reset Default'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text('Mode (Light / Dark / System)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Light Mode'),
              selected: _draftMode == 'light',
              onSelected: (_) {
                setState(() {
                  _draftMode = 'light';
                  if (_draftPreset.brightness == Brightness.dark) {
                    _draftPreset = EstimateThemePreset.premiumLight;
                  }
                });
              },
            ),
            ChoiceChip(
              label: const Text('Dark Mode'),
              selected: _draftMode == 'dark',
              onSelected: (_) {
                setState(() {
                  _draftMode = 'dark';
                  if (_draftPreset.brightness == Brightness.light) {
                    _draftPreset = EstimateThemePreset.luxuryGold;
                  }
                });
              },
            ),
            ChoiceChip(
              label: const Text('System Auto'),
              selected: _draftMode == 'system',
              onSelected: (_) => setState(() => _draftMode = 'system'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Text('8 Signature Estimate AI Themes', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: EstimateThemePreset.values.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.38,
          ),
          itemBuilder: (ctx, i) {
            final preset = EstimateThemePreset.values[i];
            final selected = preset == _draftPreset;
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() {
                  _draftPreset = preset;
                  _draftMode = preset.brightness == Brightness.dark ? 'dark' : 'light';
                });
              },
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: preset.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? preset.accent : preset.border,
                    width: selected ? 2.4 : 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(width: 14, height: 14, decoration: BoxDecoration(color: preset.card, borderRadius: BorderRadius.circular(4), border: Border.all(color: preset.border))),
                        const SizedBox(width: 4),
                        Container(width: 14, height: 14, decoration: BoxDecoration(color: preset.accent, borderRadius: BorderRadius.circular(4))),
                        const Spacer(),
                        if (selected) Icon(Icons.check_circle, size: 17, color: preset.accent),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          preset.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: preset.onSurface, fontWeight: FontWeight.w800, fontSize: 12.8),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          preset.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: preset.onSurface.withValues(alpha: 0.72), fontSize: 9.8, height: 1.2),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        const Text('Accent Colour Override', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: AccentPaletteOption.values.map((opt) {
            final color = opt.color ?? _draftPreset.accent;
            return ChoiceChip(
              avatar: CircleAvatar(backgroundColor: color, radius: 7),
              label: Text(opt.label, style: const TextStyle(fontSize: 11.5)),
              selected: _draftAccent == opt,
              onSelected: (_) => setState(() => _draftAccent = opt),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        const Text('Font Size', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          children: FontScaleOption.values
              .map(
                (f) => ChoiceChip(
                  label: Text('${f.label} (${(f.factor * 100).round()}%)', style: const TextStyle(fontSize: 11.5)),
                  selected: _draftFontScale == f,
                  onSelected: (_) => setState(() => _draftFontScale = f),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 14),
        const Text('Text Appearance', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: TextAppearanceOption.values
              .map(
                (t) => ChoiceChip(
                  label: Text(t.label, style: const TextStyle(fontSize: 11.5)),
                  selected: _draftTextApp == t,
                  onSelected: (_) => setState(() => _draftTextApp = t),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
