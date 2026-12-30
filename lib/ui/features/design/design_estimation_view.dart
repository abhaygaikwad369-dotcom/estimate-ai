import 'package:material_ui/material_ui.dart';
import '../../../domain/models/estimate_models.dart';
import '../../core/app_state.dart';
import '../../core/estimate_theme.dart';
import '../home/views/image_prep_tab.dart';

class DesignEstimationView extends StatefulWidget {
  const DesignEstimationView({
    super.key,
    required this.state,
    this.initialMode = 0, // 0=Interior, 1=Exterior, 2=Drawing/Plan
  });

  final EstimateAppState state;
  final int initialMode;

  @override
  State<DesignEstimationView> createState() => _DesignEstimationViewState();
}

class _DesignEstimationViewState extends State<DesignEstimationView> {
  late int _mode = widget.initialMode;

  static const _interiorItems = [
    ('Living Room', TradeCategory.livingRoom, 250.0),
    ('Bedroom', TradeCategory.bedroom, 180.0),
    ('Kitchen / Modular', TradeCategory.modularKitchen, 120.0),
    ('Bathroom', TradeCategory.bathroom, 60.0),
    ('False Ceiling', TradeCategory.falseCeiling, 250.0),
    ('Modular Furniture', TradeCategory.furniture, 120.0),
    ('Wardrobes', TradeCategory.wardrobes, 90.0),
    ('Flooring', TradeCategory.flooring, 250.0),
    ('Wall Painting', TradeCategory.painting, 650.0),
    ('Lighting', TradeCategory.interiorLighting, 16.0),
    ('Electrical', TradeCategory.electrical, 20.0),
    ('Plumbing', TradeCategory.plumbing, 8.0),
  ];

  static const _exteriorItems = [
    ('Building Elevation', TradeCategory.elevation, 400.0),
    ('Exterior Paint', TradeCategory.exteriorPainting, 1200.0),
    ('Landscaping', TradeCategory.landscaping, 350.0),
    ('Compound Wall', TradeCategory.compoundWall, 120.0),
    ('Gates & Parking', TradeCategory.gatesParking, 220.0),
    ('Paving / Paver Blocks', TradeCategory.paving, 300.0),
    ('Roofing', TradeCategory.roofing, 1000.0),
    ('Waterproofing', TradeCategory.waterproofing, 1000.0),
    ('Outdoor Lighting', TradeCategory.outdoorLighting, 10.0),
  ];

  void _quickAdd(String label, TradeCategory trade, double defaultQty) {
    showDialog<EstimateLineItem>(
      context: context,
      builder: (_) => _QuickAddDialog(
        label: label,
        trade: trade,
        defaultQty: defaultQty,
        currency: widget.state.settings.currency,
      ),
    ).then((item) {
      if (item != null && mounted) {
        widget.state.addBoqItem(item);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added $label to BOQ.')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_mode == 2) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _modeChips(),
          ),
          Expanded(
            child: ImagePrepTab(
              currency: widget.state.settings.currency,
              onAddComputedItem: ({required title, required trade, required quantity, required wastagePercent}) {
                widget.state.addBoqItem(EstimateLineItem(
                  id: '${DateTime.now().microsecondsSinceEpoch}',
                  title: title,
                  trade: trade,
                  quantity: quantity,
                  unit: trade.defaultUnit,
                  unitRate: trade.defaultRateInr,
                  wastagePercent: wastagePercent,
                ));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added $title to BOQ.')));
              },
            ),
          ),
        ],
      );
    }

    final list = _mode == 0 ? _interiorItems : _exteriorItems;
    final cur = widget.state.settings.currency;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _modeChips(),
        const SizedBox(height: 10),
        Text(
          _mode == 0
              ? 'Interior Design Estimation (12 Categories) — tap any space to customize dimensions & add to BOQ.'
              : 'Exterior Design Estimation (9 Categories) — tap any element to customize dimensions & add to BOQ.',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: list
              .map(
                (item) => Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _quickAdd(item.$1, item.$2, item.$3),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item.$1, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                          Text(
                            'Ref: $cur${item.$2.defaultRateInr.toStringAsFixed(0)}/${item.$2.defaultUnit}',
                            style: const TextStyle(fontSize: 11, color: EstimateColors.goldPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _modeChips() => Wrap(
        spacing: 8,
        children: [
          ChoiceChip(label: const Text('Interior'), selected: _mode == 0, onSelected: (_) => setState(() => _mode = 0)),
          ChoiceChip(label: const Text('Exterior'), selected: _mode == 1, onSelected: (_) => setState(() => _mode = 1)),
          ChoiceChip(label: const Text('Drawing / Plan Prep'), selected: _mode == 2, onSelected: (_) => setState(() => _mode = 2)),
        ],
      );
}

class _QuickAddDialog extends StatefulWidget {
  const _QuickAddDialog({
    required this.label,
    required this.trade,
    required this.defaultQty,
    required this.currency,
  });

  final String label;
  final TradeCategory trade;
  final double defaultQty;
  final String currency;

  @override
  State<_QuickAddDialog> createState() => _QuickAddDialogState();
}

class _QuickAddDialogState extends State<_QuickAddDialog> {
  late final _qtyCtrl =
      TextEditingController(text: widget.defaultQty.toStringAsFixed(0));
  late final _rateCtrl =
      TextEditingController(text: widget.trade.defaultRateInr.toStringAsFixed(0));

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add ${widget.label}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Quantity (${widget.trade.defaultUnit})',
            ),
          ),
          TextField(
            controller: _rateCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Rate (${widget.currency})'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final q = double.tryParse(_qtyCtrl.text) ?? 0;
            final r = double.tryParse(_rateCtrl.text) ?? 0;
            if (q <= 0 || r < 0) return;
            Navigator.of(context).pop(
              EstimateLineItem(
                id: '${DateTime.now().microsecondsSinceEpoch}',
                title: widget.label,
                trade: widget.trade,
                quantity: q,
                unit: widget.trade.defaultUnit,
                unitRate: r,
                wastagePercent:
                    widget.trade == TradeCategory.flooring ? 10 : 5,
              ),
            );
          },
          child: const Text('Add to BOQ'),
        ),
      ],
    );
  }
}
