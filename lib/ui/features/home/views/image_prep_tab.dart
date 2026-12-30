import 'package:material_ui/material_ui.dart';
import '../../../../domain/models/estimate_models.dart';
import '../../../core/estimate_theme.dart';

class ImagePrepTab extends StatefulWidget {
  const ImagePrepTab({
    super.key,
    required this.currency,
    required this.onAddComputedItem,
  });

  final String currency;
  final void Function({
    required String title,
    required TradeCategory trade,
    required double quantity,
    required double wastagePercent,
  }) onAddComputedItem;

  @override
  State<ImagePrepTab> createState() => _ImagePrepTabState();
}

class _ImagePrepTabState extends State<ImagePrepTab> {
  final _roomNameCtrl = TextEditingController(text: 'Master Bedroom');
  final _lengthCtrl = TextEditingController(text: '14');
  final _widthCtrl = TextEditingController(text: '12');
  final _heightCtrl = TextEditingController(text: '10');
  final _openingPctCtrl = TextEditingController(text: '15');

  final Set<String> _observedElements = {
    'Flooring / Tiles',
    'Interior Walls',
    'Ceiling',
  };

  static const _elementOptions = [
    'Flooring / Tiles',
    'Interior Walls',
    'Ceiling',
    'False Ceiling',
    'Electrical Points',
    'Plumbing Fixtures',
    'Waterproofing',
    'Exterior Elevation',
  ];

  @override
  void dispose() {
    _roomNameCtrl.dispose();
    _lengthCtrl.dispose();
    _widthCtrl.dispose();
    _heightCtrl.dispose();
    _openingPctCtrl.dispose();
    super.dispose();
  }

  RoomPrepQuantities _compute() {
    return computeRoomPrepQuantities(
      lengthFt: double.tryParse(_lengthCtrl.text.trim()) ?? 0,
      widthFt: double.tryParse(_widthCtrl.text.trim()) ?? 0,
      heightFt: double.tryParse(_heightCtrl.text.trim()) ?? 0,
      openingsDeductionPercent:
          double.tryParse(_openingPctCtrl.text.trim()) ?? 15,
    );
  }

  void _pushItem(String label, TradeCategory trade, double qty) {
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid positive room dimensions first.'),
        ),
      );
      return;
    }
    final room = _roomNameCtrl.text.trim().isEmpty
        ? 'Site Area'
        : _roomNameCtrl.text.trim();
    widget.onAddComputedItem(
      title: '$room — $label',
      trade: trade,
      quantity: double.parse(qty.toStringAsFixed(1)),
      wastagePercent: trade == TradeCategory.flooring ? 10 : 5,
    );
  }

  @override
  Widget build(BuildContext context) {
    final qty = _compute();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentText = isDark ? EstimateColors.goldLight : EstimateColors.navyBase;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: EstimateColors.amber, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'AI Photo Estimation — Honest Status',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: accentText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Live AI vision photo analysis requires a configured server-side Vision API key and is not active in this standalone APK. '
                  'No photo can guarantee exact structural dimensions or final contractor costs without on-site measurements.',
                  style: TextStyle(fontSize: 12.5, height: 1.4),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Use the site measurement helper below to enter missing dimensions, tag visible elements, and send accurate calculated quantities straight to your BOQ.',
                  style: TextStyle(fontSize: 12.5, height: 1.4),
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
                const Text(
                  'Site / Room Measurement Helper',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _roomNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Room / Elevation Name',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _lengthCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Length (ft)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _widthCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Width (ft)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _heightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Height (ft)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _openingPctCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Door / Window Opening Deduction (%)',
                    helperText: 'Clamped between 0% and 60% for realistic wall area.',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Observed Elements (Checklist)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _elementOptions.map((el) {
                    final selected = _observedElements.contains(el);
                    return FilterChip(
                      label: Text(el, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _observedElements.add(el);
                          } else {
                            _observedElements.remove(el);
                          }
                        });
                      },
                    );
                  }).toList(),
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
                Text(
                  'Calculated Quantities (Preliminary)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: accentText,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Floor / Ceiling Area: ${qty.floorAreaSqFt.toStringAsFixed(1)} sq ft'),
                Text('Perimeter: ${qty.perimeterRft.toStringAsFixed(1)} rft'),
                Text('Gross Wall Area: ${qty.grossWallAreaSqFt.toStringAsFixed(1)} sq ft'),
                Text('Net Wall Area (after openings): ${qty.netWallAreaSqFt.toStringAsFixed(1)} sq ft'),
                Text(
                  'Approx. Interior Paint (2 coats, walls + ceiling): ${qty.estimatedPaintLitresTwoCoats.toStringAsFixed(1)} L',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => _pushItem(
                        'Flooring',
                        TradeCategory.flooring,
                        qty.floorAreaSqFt,
                      ),
                      icon: const Icon(Icons.add_box_outlined, size: 18),
                      label: const Text('Add Flooring'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _pushItem(
                        'Wall & Ceiling Paint',
                        TradeCategory.painting,
                        qty.netWallAreaSqFt + qty.ceilingAreaSqFt,
                      ),
                      icon: const Icon(Icons.format_paint_outlined, size: 18),
                      label: const Text('Add Painting'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _pushItem(
                        'False Ceiling',
                        TradeCategory.falseCeiling,
                        qty.ceilingAreaSqFt,
                      ),
                      icon: const Icon(Icons.layers_outlined, size: 18),
                      label: const Text('Add False Ceiling'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _pushItem(
                        'Waterproofing',
                        TradeCategory.waterproofing,
                        qty.floorAreaSqFt,
                      ),
                      icon: const Icon(Icons.water_drop_outlined, size: 18),
                      label: const Text('Add Waterproofing'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _pushItem(
                        'Elevation Cladding',
                        TradeCategory.elevation,
                        qty.netWallAreaSqFt,
                      ),
                      icon: const Icon(Icons.architecture_outlined, size: 18),
                      label: const Text('Add Elevation'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Assumptions: Rectangular space, standard 2-coat emulsion (~120 sq ft/L combined), 10% wastage added for flooring and 5% for other trades. Adjust unit rates in the BOQ tab to match local quotes.',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
