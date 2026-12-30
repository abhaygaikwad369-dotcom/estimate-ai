import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/services/pdf_generator.dart';
import '../../../domain/models/interior_studio_models.dart';
import '../../core/app_state.dart';
import '../../core/dialog_helpers.dart';
import '../../core/estimate_theme.dart';
import 'room_visualiser_painter.dart';

class InteriorStudioView extends StatefulWidget {
  const InteriorStudioView({
    super.key,
    required this.state,
    this.initialTab = 0,
  });

  final EstimateAppState state;
  final int initialTab;

  @override
  State<InteriorStudioView> createState() => _InteriorStudioViewState();
}

class _InteriorStudioViewState extends State<InteriorStudioView> {
  static const _tabs = [
    'Categories',
    'Styles',
    'Visualiser',
    'Room Calc',
    'Materials',
    'Cost Est',
    'Saved',
  ];

  late int _tabIndex = widget.initialTab.clamp(0, _tabs.length - 1);
  InteriorCategory _category = InteriorCategory.livingRoom;
  InteriorStyle _style = InteriorStyle.modernIndian;
  InteriorBudgetTier _tier = InteriorBudgetTier.standard;
  LengthUnit _unit = LengthUnit.ft;
  int _variationIndex = 0;
  String _lightingMode = 'Warm Cove (3000K)';
  double _splitFraction = 0.68;
  bool _showAfter = true;
  bool _includeCeilingPaint = true;
  InteriorMaterialCategory? _matFilter;
  String _photoRefNote = '';

  double _wastagePct = 7;
  double _taxPct = 18;
  double _labourShare = 0.22;
  double _installShare = 0.10;
  double _customRateOverride = 0;

  late final _lenCtrl = TextEditingController(text: '16');
  late final _widCtrl = TextEditingController(text: '12');
  late final _hgtCtrl = TextEditingController(text: '10');
  late final _doorWCtrl = TextEditingController(text: '3');
  late final _doorHCtrl = TextEditingController(text: '7');
  late final _doorCntCtrl = TextEditingController(text: '1');
  late final _winWCtrl = TextEditingController(text: '4');
  late final _winHCtrl = TextEditingController(text: '4');
  late final _winCntCtrl = TextEditingController(text: '1');
  late final _extraOpenCtrl = TextEditingController(text: '0');
  late final _matWasteCtrl = TextEditingController(text: '10');

  @override
  void dispose() {
    for (final c in [
      _lenCtrl,
      _widCtrl,
      _hgtCtrl,
      _doorWCtrl,
      _doorHCtrl,
      _doorCntCtrl,
      _winWCtrl,
      _winHCtrl,
      _winCntCtrl,
      _extraOpenCtrl,
      _matWasteCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c, double fallback) =>
      double.tryParse(c.text.trim()) ?? fallback;

  String _fmtMoney(double inr) {
    final isUsd = widget.state.settings.currency == '\$';
    final v = isUsd ? inr / 84.0 : inr;
    return isUsd
        ? '\$${v.toStringAsFixed(0)}'
        : '₹${v.toStringAsFixed(0)}';
  }

  RoomDimensionResult get _dims => computeDetailedRoomDimensions(
        RoomDimensionInput(
          length: _num(_lenCtrl, 16),
          width: _num(_widCtrl, 12),
          height: _num(_hgtCtrl, 10),
          unit: _unit,
          doorWidth: _num(_doorWCtrl, 3),
          doorHeight: _num(_doorHCtrl, 7),
          doorCount: _num(_doorCntCtrl, 1).round(),
          windowWidth: _num(_winWCtrl, 4),
          windowHeight: _num(_winHCtrl, 4),
          windowCount: _num(_winCntCtrl, 1).round(),
          extraOpeningSqFt: _num(_extraOpenCtrl, 0),
          wastagePercent: _num(_matWasteCtrl, 10),
          includeCeilingPaint: _includeCeilingPaint,
        ),
      );

  InteriorConceptRecord _buildDraftConcept({String? id, String? name}) =>
      InteriorConceptRecord(
        id: id ?? 'IC-${DateTime.now().microsecondsSinceEpoch % 10000000}',
        name: name ?? '${_category.label} · ${_style.label}',
        category: _category,
        style: _style,
        length: _num(_lenCtrl, 16),
        width: _num(_widCtrl, 12),
        height: _num(_hgtCtrl, 10),
        unit: _unit,
        tier: _tier,
        variationIndex: _variationIndex,
        lightingMode: _lightingMode,
        flooringChoice: _style.flooring,
        wallChoice: _style.wallTreatment,
        ceilingChoice: 'Gypsum Drop + $_lightingMode',
        furnitureNote: _style.furniture,
        photoRef: _photoRefNote,
        customRateOverride: _customRateOverride,
        createdAtIso: DateTime.now().toIso8601String().split('T').first,
      );

  Future<void> _saveConceptDialog({InteriorConceptRecord? existing}) async {
    final nameCtrl = TextEditingController(
      text: existing?.name ?? '${_category.label} · ${_style.label}',
    );
    final photoCtrl = TextEditingController(
      text: existing?.photoRef ?? _photoRefNote,
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => DialogControllerScope(
        controllers: [nameCtrl, photoCtrl],
        child: AlertDialog(
          title: Text(existing == null ? 'Save Interior Concept' : 'Rename Concept'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Concept Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: photoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Room Photo / Reference Note (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) {
      final nm = nameCtrl.text.trim().isEmpty
          ? '${_category.label} · ${_style.label}'
          : nameCtrl.text.trim();
      final pRef = photoCtrl.text.trim();
      final record = existing != null
          ? existing.copyWith(name: nm, photoRef: pRef)
          : _buildDraftConcept(name: nm).copyWith(photoRef: pRef);
      _photoRefNote = pRef;
      widget.state.upsertInteriorConcept(record);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "$nm" to AI Studio.')),
      );
    }
  }

  Future<void> _exportConceptPdf(InteriorConceptRecord concept) async {
    try {
      final bytes = await buildInteriorConceptPdfBytes(
        concept: concept,
        projectName: widget.state.activeProjectName,
        clientName: widget.state.activeClientName,
        currencySymbol: widget.state.settings.currency,
        materials: widget.state.interiorMaterials,
        includeDeveloperCredit: widget.state.settings.includeDeveloperCreditInPdf,
        wastagePercent: _wastagePct,
        taxPercent: _taxPct,
      );
      final valid = bytes.length >= 4 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            valid
                ? 'Verified Interior Design Concept PDF (${(bytes.length / 1024).toStringAsFixed(1)} KB, %PDF OK).'
                : 'PDF generation failed header verification.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF error: $e')),
      );
    }
  }

  void _copyConceptSummary(InteriorConceptRecord c) {
    final d = c.dimensions;
    final b = c.costBreakdown;
    final text = 'ESTIMATE AI — Interior Design Concept\n'
        'Name: ${c.name}\n'
        'Room: ${c.category.label} | Style: ${c.style.label} | Tier: ${c.tier.label}\n'
        'Size: ${c.length} × ${c.width} × ${c.height} ${c.unit.symbol} (${d.floorAreaSqFt.toStringAsFixed(1)} sq ft / ${d.floorAreaSqM.toStringAsFixed(1)} sq m)\n'
        'Lighting: ${c.lightingMode}\n'
        'Estimated Total (incl. waste & tax): ${_fmtMoney(b.totalProjectCost)}\n'
        'Note: Concept preview & preliminary estimate — not construction drawings.';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Interior concept summary copied for sharing.')),
    );
  }

  Future<void> _editInteriorMaterial(InteriorMaterialItem item) async {
    final rateCtrl = TextEditingController(text: item.rateInr.toStringAsFixed(0));
    final qtyCtrl = TextEditingController(text: item.quantity.toStringAsFixed(0));
    final brandCtrl = TextEditingController(text: item.brand);
    final supplierCtrl = TextEditingController(text: item.supplier);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => DialogControllerScope(
        controllers: [rateCtrl, qtyCtrl, brandCtrl, supplierCtrl],
        child: AlertDialog(
          title: Text('Edit ${item.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: rateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Rate (INR / ${item.unit})',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Quantity (${item.unit})',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: brandCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Brand',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: supplierCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Supplier / Source',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Update')),
          ],
        ),
      ),
    );
    if (ok == true && mounted) {
      widget.state.upsertInteriorMaterial(
        item.copyWith(
          rateInr: double.tryParse(rateCtrl.text.trim()) ?? item.rateInr,
          quantity: double.tryParse(qtyCtrl.text.trim()) ?? item.quantity,
          brand: brandCtrl.text.trim().isEmpty ? item.brand : brandCtrl.text.trim(),
          supplier: supplierCtrl.text.trim().isEmpty ? item.supplier : supplierCtrl.text.trim(),
        ),
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Column(
      children: [
        // Active concept header chip strip
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: 0.45)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: accent, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'AI Interior Studio · ${_category.label} · ${_style.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _saveConceptDialog(),
                    icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                    label: const Text('Save', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < _tabs.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(
                            i == 6
                                ? 'Saved (${widget.state.interiorConcepts.length})'
                                : _tabs[i],
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: _tabIndex == i,
                          onSelected: (_) => setState(() => _tabIndex = i),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: KeyedSubtree(
            key: ValueKey('int_tab_$_tabIndex'),
            child: switch (_tabIndex) {
              0 => _buildCategoriesTab(),
              1 => _buildStylesTab(),
              2 => _buildVisualiserTab(),
              3 => _buildRoomCalcTab(),
              4 => _buildMaterialsTab(),
              5 => _buildCostTab(),
              _ => _buildSavedConceptsTab(),
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesTab() {
    final accent = Theme.of(context).colorScheme.primary;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const Text(
          '22 Dedicated Interior Design Workspaces',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tap any room or commercial space to load its default dimensions and open the visualiser.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: InteriorCategory.values.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.42,
          ),
          itemBuilder: (ctx, i) {
            final cat = InteriorCategory.values[i];
            final selected = cat == _category;
            return Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: selected ? accent : Theme.of(context).dividerColor,
                  width: selected ? 1.8 : 1.0,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  setState(() {
                    _category = cat;
                    _unit = LengthUnit.ft;
                    _lenCtrl.text = cat.defaultLengthFt.toStringAsFixed(0);
                    _widCtrl.text = cat.defaultWidthFt.toStringAsFixed(0);
                    _tabIndex = 2; // Open visualiser directly
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            selected ? Icons.check_circle : Icons.chair_outlined,
                            size: 18,
                            color: selected ? accent : null,
                          ),
                          const Spacer(),
                          Text(
                            '${_fmtMoney(cat.baseRatePerSqFt)}/sf',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: accent),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cat.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.8, height: 1.15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cat.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStylesTab() {
    final accent = Theme.of(context).colorScheme.primary;
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: InteriorStyle.values.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final st = InteriorStyle.values[i];
        final selected = st == _style;
        return Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? accent : Theme.of(context).dividerColor,
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() {
                _style = st;
                _tabIndex = 2;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          st.label,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(st.budgetCategory, style: const TextStyle(fontSize: 10.5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: st.paletteHex
                        .map(
                          (hex) => Expanded(
                            child: Container(
                              height: 22,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: BoxDecoration(
                                color: Color(hex),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: Colors.black26, width: 0.6),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(st.description, style: const TextStyle(fontSize: 12.2)),
                  const SizedBox(height: 6),
                  Text(
                    'Materials: ${st.materials}\n'
                    'Furniture: ${st.furniture}\n'
                    'Lighting: ${st.lighting}\n'
                    'Flooring: ${st.flooring} · Walls: ${st.wallTreatment}',
                    style: const TextStyle(fontSize: 11.2, color: Colors.grey, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVisualiserTab() {
    final draft = _buildDraftConcept();
    final dims = draft.dimensions;
    final breakdown = draft.costBreakdown;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 225,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: RoomVisualiserPainter(
                      category: _category,
                      style: _style,
                      showAfter: _showAfter,
                      variationIndex: _variationIndex,
                      lightingMode: _lightingMode,
                      splitFraction: _splitFraction,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text('Before', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                    Expanded(
                      child: Slider(
                        value: _splitFraction,
                        onChanged: _showAfter ? (v) => setState(() => _splitFraction = v) : null,
                      ),
                    ),
                    const Text('After', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                    Switch(
                      value: _showAfter,
                      onChanged: (v) => setState(() => _showAfter = v),
                    ),
                  ],
                ),
                const Text(
                  'Wall & Ceiling Concept Variation',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final entry in const [
                      (0, 'Fluted Accent'),
                      (1, 'Arched Niche'),
                      (2, 'Classic Panel'),
                    ])
                      ChoiceChip(
                        label: Text(entry.$2, style: const TextStyle(fontSize: 11.5)),
                        selected: _variationIndex == entry.$1,
                        onSelected: (_) => setState(() => _variationIndex = entry.$1),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Lighting Ambience',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: const [
                    'Warm Cove (3000K)',
                    'Daylight (5000K)',
                    'Gallery Accent',
                  ]
                      .map(
                        (m) => ChoiceChip(
                          label: Text(m, style: const TextStyle(fontSize: 11.5)),
                          selected: _lightingMode == m,
                          onSelected: (_) => setState(() => _lightingMode = m),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: _style.paletteHex
                      .map(
                        (hex) => Expanded(
                          child: Column(
                            children: [
                              Container(
                                height: 22,
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  color: Color(hex),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: Colors.black26, width: 0.6),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '#${(hex & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
                                style: const TextStyle(fontSize: 9.5, fontFamily: 'monospace'),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                Text(
                  'Est. ${dims.floorAreaSqFt.toStringAsFixed(0)} sq ft · ${_tier.label} Tier: ${_fmtMoney(breakdown.totalProjectCost)}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _saveConceptDialog(),
                      icon: const Icon(Icons.save_outlined, size: 17),
                      label: const Text('Save Concept'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        widget.state.pushInteriorConceptToBoq(draft);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Concept pushed to Active BOQ Generator.')),
                        );
                      },
                      icon: const Icon(Icons.receipt_long_outlined, size: 17),
                      label: const Text('Add to BOQ'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _exportConceptPdf(draft),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                      label: const Text('Export PDF'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: EstimateColors.amber),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Honest Visualisation Notice',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'This interactive 2D architectural concept preview runs 100% offline using each style\'s curated colour palette, lighting mood, and room typology. '
                  'Generated concepts are design inspirations — NOT working construction drawings or guaranteed site dimensions.\n'
                  'Photorealistic AI room-photo rendering requires a server-side Vision/Image-Gen API key and native camera/gallery picker plugin not bundled in this standalone APK.',
                  style: TextStyle(fontSize: 11.6, height: 1.4, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoomCalcTab() {
    final d = _dims;
    Widget numField(String label, TextEditingController ctrl) => Expanded(
          child: TextField(
            controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: label,
              isDense: true,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Room Dimension & Area Calculator', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: LengthUnit.values
                      .map(
                        (u) => ChoiceChip(
                          label: Text(u.symbol),
                          selected: _unit == u,
                          onSelected: (_) => setState(() => _unit = u),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  numField('Length (${_unit.symbol})', _lenCtrl),
                  const SizedBox(width: 8),
                  numField('Width (${_unit.symbol})', _widCtrl),
                  const SizedBox(width: 8),
                  numField('Height (${_unit.symbol})', _hgtCtrl),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  numField('Door W', _doorWCtrl),
                  const SizedBox(width: 8),
                  numField('Door H', _doorHCtrl),
                  const SizedBox(width: 8),
                  numField('Doors #', _doorCntCtrl),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  numField('Win W', _winWCtrl),
                  const SizedBox(width: 8),
                  numField('Win H', _winHCtrl),
                  const SizedBox(width: 8),
                  numField('Win #', _winCntCtrl),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  numField('Extra Open (sf)', _extraOpenCtrl),
                  const SizedBox(width: 8),
                  numField('Waste %', _matWasteCtrl),
                ]),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include Ceiling in Paintable Area', style: TextStyle(fontSize: 12.5)),
                  value: _includeCeilingPaint,
                  onChanged: (v) => setState(() => _includeCeilingPaint = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Calculated Quantities', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 8),
                _kv('Floor Area', '${d.floorAreaSqFt.toStringAsFixed(2)} sq ft (${d.floorAreaSqM.toStringAsFixed(2)} sq m)'),
                _kv('Ceiling Area', '${d.ceilingAreaSqFt.toStringAsFixed(2)} sq ft (${d.ceilingAreaSqM.toStringAsFixed(2)} sq m)'),
                _kv('Gross Wall Area', '${d.grossWallAreaSqFt.toStringAsFixed(2)} sq ft'),
                _kv('Openings Deducted', '−${d.openingsAreaSqFt.toStringAsFixed(2)} sq ft'),
                _kv('Net Wall Area', '${d.netWallAreaSqFt.toStringAsFixed(2)} sq ft'),
                _kv('Skirting Length', '${d.skirtingLengthFt.toStringAsFixed(2)} rft (${(d.skirtingLengthFt * 0.3048).toStringAsFixed(2)} m)'),
                _kv('Paintable Area', '${d.paintableAreaSqFt.toStringAsFixed(2)} sq ft (${d.paintableAreaSqM.toStringAsFixed(2)} sq m)'),
                _kv('Flooring Qty (+waste)', '${d.flooringQtySqFt.toStringAsFixed(2)} sq ft (~${d.tileBoxes16SqFt} boxes)'),
                _kv('Ceiling Material Qty', '${d.ceilingQtySqFt.toStringAsFixed(2)} sq ft'),
                const Divider(height: 18),
                const Text('Formulas & Calculation Steps', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                const SizedBox(height: 4),
                ...d.formulas.map((f) => Text('• $f', style: const TextStyle(fontSize: 11.2, color: Colors.grey))),
                const SizedBox(height: 6),
                ...d.steps.map((s) => Text('→ $s', style: const TextStyle(fontSize: 11.2))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialsTab() {
    final items = widget.state.interiorMaterials
        .where((m) => _matFilter == null || m.category == _matFilter)
        .toList();
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text('All (${widget.state.interiorMaterials.length})'),
                  selected: _matFilter == null,
                  onSelected: (_) => setState(() => _matFilter = null),
                ),
              ),
              ...InteriorMaterialCategory.values.map(
                (cat) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(cat.label),
                    selected: _matFilter == cat,
                    onSelected: (_) => setState(() => _matFilter = cat),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: items.length,
            itemBuilder: (ctx, i) {
              final m = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  subtitle: Text(
                    '${m.category.label} · ${m.grade} · ${m.specification}\n'
                    'Brand: ${m.brand} · Supplier: ${m.supplier} · Waste: ${m.wastagePercent.toStringAsFixed(0)}%',
                    style: const TextStyle(fontSize: 11.3),
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${_fmtMoney(m.rateInr)}/${m.unit}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                      Text('Total ${_fmtMoney(m.totalAmount)}', style: const TextStyle(fontSize: 10.2, color: Colors.grey)),
                    ],
                  ),
                  onTap: () => _editInteriorMaterial(m),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCostTab() {
    final area = _dims.floorAreaSqFt;
    final active = computeInteriorCostBreakdown(
      category: _category,
      areaSqFt: area,
      tier: _tier,
      customBaseRatePerSqFt: _customRateOverride > 0 ? _customRateOverride : null,
      wastagePercent: _wastagePct,
      taxPercent: _taxPct,
      labourShareOverride: _labourShare,
      installShareOverride: _installShare,
    );
    final accent = Theme.of(context).colorScheme.primary;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const Text('4-Tier Cost Estimate Comparison', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 8),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.55,
          children: InteriorBudgetTier.values.map((t) {
            final b = computeInteriorCostBreakdown(
              category: _category,
              areaSqFt: area,
              tier: t,
              customBaseRatePerSqFt: _customRateOverride > 0 ? _customRateOverride : null,
              wastagePercent: _wastagePct,
              taxPercent: _taxPct,
            );
            final sel = t == _tier;
            return Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: sel ? accent : Theme.of(context).dividerColor, width: sel ? 1.8 : 1),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _tier = t),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t.label, style: TextStyle(fontWeight: FontWeight.w800, color: sel ? accent : null)),
                      Text(_fmtMoney(b.totalProjectCost), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(t.summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.8, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Editable Cost Assumptions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                const SizedBox(height: 6),
                Text(
                  _customRateOverride <= 0
                      ? 'Base Rate: ${_fmtMoney(_category.baseRatePerSqFt)}/sf (Category Default)'
                      : 'Base Rate Override: ${_fmtMoney(_customRateOverride)}/sf',
                  style: const TextStyle(fontSize: 12),
                ),
                Slider(
                  min: 0,
                  max: 4500,
                  divisions: 45,
                  value: _customRateOverride.clamp(0, 4500),
                  onChanged: (v) => setState(() => _customRateOverride = v),
                ),
                Text('Wastage: ${_wastagePct.toStringAsFixed(0)}%  ·  GST / Tax: ${_taxPct.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
                Slider(min: 0, max: 20, divisions: 20, value: _wastagePct, onChanged: (v) => setState(() => _wastagePct = v)),
                Slider(min: 0, max: 28, divisions: 28, value: _taxPct, onChanged: (v) => setState(() => _taxPct = v)),
                Text('Labour Share: ${(_labourShare * 100).toStringAsFixed(0)}%  ·  Install/Equipment: ${(_installShare * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
                Slider(min: 0.08, max: 0.40, divisions: 16, value: _labourShare, onChanged: (v) => setState(() => _labourShare = v)),
                Slider(min: 0.04, max: 0.25, divisions: 21, value: _installShare, onChanged: (v) => setState(() => _installShare = v)),
                const Divider(),
                _kv('Material Cost', _fmtMoney(active.materialCost)),
                _kv('Labour Cost', _fmtMoney(active.labourCost)),
                _kv('Equipment & Installation', _fmtMoney(active.equipmentInstallationCost)),
                _kv('Wastage Allowance', _fmtMoney(active.wastageCost)),
                _kv('Tax / GST', _fmtMoney(active.taxAmount)),
                _kv('Total Project Cost', _fmtMoney(active.totalProjectCost), bold: true),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('16-Category Breakdown (${_tier.label})', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 8),
                ...InteriorCostBucket.values.map((b) {
                  final amt = active.bucketAmounts[b] ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                b.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('${_fmtMoney(amt)} (${(b.defaultShare * 100).toStringAsFixed(1)}%)', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 3),
                        LinearProgressIndicator(
                          value: (b.defaultShare / 0.16).clamp(0.05, 1.0),
                          minHeight: 5,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSavedConceptsTab() {
    final concepts = widget.state.interiorConcepts;
    if (concepts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome_outlined, size: 42, color: Colors.grey),
              const SizedBox(height: 10),
              const Text('No saved interior concepts yet.', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Configure a room in the Visualiser tab and tap Save Concept.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => setState(() => _tabIndex = 2),
                icon: const Icon(Icons.palette_outlined),
                label: const Text('Open Visualiser'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: concepts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final c = concepts[i];
        return Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                          Text(
                            '${c.category.label} · ${c.style.label} · ${c.tier.label} · ${c.dimensions.floorAreaSqFt.toStringAsFixed(0)} sq ft',
                            style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Text(_fmtMoney(c.costBreakdown.totalProjectCost), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: c.style.paletteHex
                      .map(
                        (h) => Container(
                          width: 24,
                          height: 12,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(color: Color(h), borderRadius: BorderRadius.circular(3)),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _category = c.category;
                          _style = c.style;
                          _tier = c.tier;
                          _unit = c.unit;
                          _lenCtrl.text = c.length.toStringAsFixed(1);
                          _widCtrl.text = c.width.toStringAsFixed(1);
                          _hgtCtrl.text = c.height.toStringAsFixed(1);
                          _variationIndex = c.variationIndex;
                          _lightingMode = c.lightingMode;
                          _photoRefNote = c.photoRef;
                          _tabIndex = 2;
                        });
                      },
                      child: const Text('Load', style: TextStyle(fontSize: 11.5)),
                    ),
                    OutlinedButton(
                      onPressed: () => _saveConceptDialog(existing: c),
                      child: const Text('Rename', style: TextStyle(fontSize: 11.5)),
                    ),
                    OutlinedButton(
                      onPressed: () => widget.state.duplicateInteriorConcept(c),
                      child: const Text('Duplicate', style: TextStyle(fontSize: 11.5)),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        widget.state.pushInteriorConceptToBoq(c);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Added to Active BOQ.')),
                        );
                      },
                      child: const Text('To BOQ', style: TextStyle(fontSize: 11.5)),
                    ),
                    OutlinedButton(
                      onPressed: () => _exportConceptPdf(c),
                      child: const Text('PDF', style: TextStyle(fontSize: 11.5)),
                    ),
                    OutlinedButton(
                      onPressed: () => _copyConceptSummary(c),
                      child: const Text('Share', style: TextStyle(fontSize: 11.5)),
                    ),
                    TextButton(
                      onPressed: () => widget.state.deleteInteriorConcept(c.id),
                      child: const Text('Delete', style: TextStyle(fontSize: 11.5, color: EstimateColors.danger)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _kv(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label, style: TextStyle(fontSize: 12.2, fontWeight: bold ? FontWeight.w800 : FontWeight.w400))),
            const SizedBox(width: 8),
            Text(value, style: TextStyle(fontSize: 12.2, fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
          ],
        ),
      );
}
