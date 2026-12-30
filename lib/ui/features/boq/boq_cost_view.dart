import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/services/pdf_generator.dart';
import '../../../domain/models/estimate_models.dart';
import '../../../domain/models/project_models.dart';
import '../../core/app_state.dart';
import '../../core/dialog_helpers.dart';
import '../../core/estimate_theme.dart';

class BoqCostView extends StatefulWidget {
  const BoqCostView({
    super.key,
    required this.state,
    this.initialSubTab = 0, // 0=Cost Calc, 1=BOQ, 2=Labour
  });

  final EstimateAppState state;
  final int initialSubTab;

  @override
  State<BoqCostView> createState() => _BoqCostViewState();
}

class _BoqCostViewState extends State<BoqCostView> {
  late int _subTab = widget.initialSubTab;
  EstimateModule? _moduleFilter;
  TradeCategory _selectedTrade = TradeCategory.residential;
  final _tradeSearchCtrl = TextEditingController();
  final _itemTitleCtrl = TextEditingController(text: 'Main Slab & Structure');
  final _qtyCtrl = TextEditingController(text: '1000');
  final _rateCtrl = TextEditingController(text: '1850');
  final _wastageCtrl = TextEditingController(text: '5');
  final _boqSearchCtrl = TextEditingController();

  // Labour calculator
  final _roleCtrl = TextEditingController(text: 'Mason');
  final _workersCtrl = TextEditingController(text: '4');
  final _daysCtrl = TextEditingController(text: '10');
  final _dailyRateCtrl = TextEditingController(text: '850');

  @override
  void dispose() {
    _tradeSearchCtrl.dispose();
    _itemTitleCtrl.dispose();
    _qtyCtrl.dispose();
    _rateCtrl.dispose();
    _wastageCtrl.dispose();
    _boqSearchCtrl.dispose();
    _roleCtrl.dispose();
    _workersCtrl.dispose();
    _daysCtrl.dispose();
    _dailyRateCtrl.dispose();
    super.dispose();
  }

  void _addBoq() {
    final qty = double.tryParse(_qtyCtrl.text.trim());
    final rate = double.tryParse(_rateCtrl.text.trim());
    final waste = double.tryParse(_wastageCtrl.text.trim()) ?? 0;
    if (qty == null || qty <= 0 || rate == null || rate < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid quantity (> 0) and unit rate (>= 0).')),
      );
      return;
    }
    widget.state.addBoqItem(
      EstimateLineItem(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        title: _itemTitleCtrl.text.trim().isEmpty ? _selectedTrade.label : _itemTitleCtrl.text.trim(),
        trade: _selectedTrade,
        quantity: qty,
        unit: _selectedTrade.defaultUnit,
        unitRate: rate,
        wastagePercent: waste.clamp(0, 100),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added line item to BOQ.')));
  }

  Future<void> _editBoqItem(EstimateLineItem item) async {
    final titleCtrl = TextEditingController(text: item.title);
    final qtyCtrl = TextEditingController(text: item.quantity.toString());
    final rateCtrl = TextEditingController(text: item.unitRate.toString());
    final wasteCtrl = TextEditingController(text: item.wastagePercent.toString());
    final updated = await showDialog<EstimateLineItem>(
      context: context,
      builder: (ctx) => DialogControllerScope(
        controllers: [titleCtrl, qtyCtrl, rateCtrl, wasteCtrl],
        child: AlertDialog(
          title: const Text('Edit BOQ Item'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Description')),
              TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Qty (${item.unit})')),
              TextField(controller: rateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rate')),
              TextField(controller: wasteCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Wastage (%)')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final q = double.tryParse(qtyCtrl.text.trim());
                final r = double.tryParse(rateCtrl.text.trim());
                final w = double.tryParse(wasteCtrl.text.trim()) ?? 0;
                if (q == null || q <= 0 || r == null || r < 0) return;
                Navigator.of(ctx).pop(item.copyWith(
                  title: titleCtrl.text.trim().isEmpty ? item.title : titleCtrl.text.trim(),
                  quantity: q,
                  unitRate: r,
                  wastagePercent: w.clamp(0, 100),
                ));
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (updated != null) widget.state.updateBoqItem(updated);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(label: const Text('Cost Calculator'), selected: _subTab == 0, onSelected: (_) => setState(() => _subTab = 0)),
            ChoiceChip(label: Text('BOQ (${widget.state.boqItems.length})'), selected: _subTab == 1, onSelected: (_) => setState(() => _subTab = 1)),
            ChoiceChip(label: Text('Labour (${widget.state.labourRecords.length})'), selected: _subTab == 2, onSelected: (_) => setState(() => _subTab = 2)),
          ],
        ),
        const SizedBox(height: 12),
        if (_subTab == 0) _buildCostCalc() else if (_subTab == 1) _buildBoq() else _buildLabour(),
      ],
    );
  }

  Widget _buildCostCalc() {
    final cur = widget.state.settings.currency;
    final filtered = TradeCategory.filter(module: _moduleFilter, query: _tradeSearchCtrl.text);
    if (filtered.isNotEmpty && !filtered.contains(_selectedTrade)) {
      _selectedTrade = filtered.first;
      _rateCtrl.text = _selectedTrade.defaultRateInr.toStringAsFixed(0);
    }
    final active = filtered.contains(_selectedTrade) ? _selectedTrade : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('30-Trade Cost Calculator', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                ChoiceChip(label: const Text('All'), selected: _moduleFilter == null, onSelected: (_) => setState(() => _moduleFilter = null)),
                ...EstimateModule.values.map((m) => ChoiceChip(label: Text(m.label), selected: _moduleFilter == m, onSelected: (_) => setState(() => _moduleFilter = m))),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _tradeSearchCtrl,
              decoration: const InputDecoration(labelText: 'Search trade (steel, brickwork, kitchen…)', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            if (filtered.isEmpty)
              const Text('No trades match filter.', style: TextStyle(color: EstimateColors.amber))
            else
              DropdownButtonFormField<TradeCategory>(
                key: ValueKey('${_moduleFilter?.name}_${active?.name}_${filtered.length}'),
                initialValue: active,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Industry / Trade', border: OutlineInputBorder()),
                items: filtered.map((t) => DropdownMenuItem(value: t, child: Text('${t.label} (${t.module.label})'))).toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _selectedTrade = v;
                    _rateCtrl.text = v.defaultRateInr.toStringAsFixed(0);
                  });
                },
              ),
            const SizedBox(height: 8),
            TextField(controller: _itemTitleCtrl, decoration: const InputDecoration(labelText: 'BOQ Description', border: OutlineInputBorder())),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: _qtyCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Qty (${_selectedTrade.defaultUnit})', border: const OutlineInputBorder()))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _rateCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Rate ($cur)', border: const OutlineInputBorder()))),
            ]),
            const SizedBox(height: 8),
            TextField(controller: _wastageCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Wastage (%)', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: filtered.isEmpty ? null : _addBoq, icon: const Icon(Icons.add), label: Text('Add to BOQ (${widget.state.boqItems.length} items)')),
          ],
        ),
      ),
    );
  }

  Widget _buildBoq() {
    final cur = widget.state.settings.currency;
    final summary = widget.state.activeBoqSummary;
    final q = _boqSearchCtrl.text.trim().toLowerCase();
    final items = widget.state.boqItems.where((i) => q.isEmpty || i.title.toLowerCase().contains(q) || i.trade.label.toLowerCase().contains(q)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _boqSearchCtrl,
          decoration: const InputDecoration(labelText: 'Search BOQ items', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('No BOQ items yet. Use Cost Calculator, Interior/Exterior, or AI Estimation to add items.')))
        else
          ...items.asMap().entries.map((e) {
            final i = e.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('#${e.key + 1} · ${i.title}', style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${i.trade.module.label} · ${i.quantity} ${i.unit} × $cur${i.unitRate} (+${i.wastagePercent}% waste)'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('$cur${i.subtotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: EstimateColors.goldPrimary)),
                  IconButton(icon: const Icon(Icons.edit_outlined, size: 18), onPressed: () => _editBoqItem(i)),
                  IconButton(icon: const Icon(Icons.delete_outline, size: 18), onPressed: () => widget.state.removeBoqItem(i.id)),
                ]),
              ),
            );
          }),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Contingency %', style: TextStyle(fontSize: 12)),
                Wrap(
                  spacing: 6,
                  children: [0.0, 5.0, 10.0].map((p) => ChoiceChip(
                    label: Text('${p.toStringAsFixed(0)}%'),
                    selected: widget.state.settings.defaultContingencyPercent == p,
                    onSelected: (_) => widget.state.updateSettings(widget.state.settings.copyWith(defaultContingencyPercent: p)),
                  )).toList(),
                ),
                const SizedBox(height: 4),
                const Text('GST / Tax % (Configurable)', style: TextStyle(fontSize: 12)),
                Wrap(
                  spacing: 6,
                  children: [0.0, 5.0, 12.0, 18.0, 28.0].map((p) => ChoiceChip(
                    label: Text('${p.toStringAsFixed(0)}%'),
                    selected: widget.state.settings.defaultGstPercent == p,
                    onSelected: (_) => widget.state.updateSettings(widget.state.settings.copyWith(defaultGstPercent: p)),
                  )).toList(),
                ),
                const Divider(),
                Text('Material/BOQ Base: $cur${summary.baseTotal.toStringAsFixed(2)}'),
                Text('Wastage: $cur${summary.wastageTotal.toStringAsFixed(2)}'),
                Text('Contingency: $cur${summary.contingencyAmount.toStringAsFixed(2)}'),
                Text('GST: $cur${summary.gstAmount.toStringAsFixed(2)}'),
                Text('Labour Records Total: $cur${widget.state.labourTotal.toStringAsFixed(2)}'),
                const Divider(),
                Text(
                  'Combined Total: $cur${(summary.grandTotal + widget.state.labourTotal).toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: EstimateColors.goldPrimary),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: widget.state.boqItems.isEmpty
                          ? null
                          : () {
                              widget.state.saveActiveBoqAsProject();
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved BOQ snapshot to My Projects!')));
                            },
                      icon: const Icon(Icons.save_outlined, size: 17),
                      label: const Text('Save to Projects'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        final csv = buildBoqCsv(
                          projectName: widget.state.activeProjectName,
                          currencyLabel: cur == '₹' ? 'INR' : 'USD',
                          items: widget.state.boqItems,
                          summary: summary,
                          contingencyPercent: widget.state.settings.defaultContingencyPercent,
                          gstPercent: widget.state.settings.defaultGstPercent,
                        );
                        Clipboard.setData(ClipboardData(text: csv));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('BOQ Excel CSV copied to clipboard.')));
                      },
                      icon: const Icon(Icons.table_view_outlined, size: 17),
                      label: const Text('Copy Excel CSV'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        final txt = formatEstimateShareText(
                          projectName: widget.state.activeProjectName,
                          clientName: widget.state.activeClientName,
                          currency: cur,
                          items: widget.state.boqItems,
                          summary: summary,
                          contingencyPercent: widget.state.settings.defaultContingencyPercent,
                          gstPercent: widget.state.settings.defaultGstPercent,
                        );
                        Clipboard.setData(ClipboardData(text: txt));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Summary copied for WhatsApp / Email.')));
                      },
                      icon: const Icon(Icons.share_outlined, size: 17),
                      label: const Text('Copy Summary'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabour() {
    final cur = widget.state.settings.currency;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Labour Cost Calculator', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(controller: _roleCtrl, decoration: const InputDecoration(labelText: 'Trade / Role (Mason, Helper, Electrician…)', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: TextField(controller: _workersCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Workers', border: OutlineInputBorder()))),
                  const SizedBox(width: 6),
                  Expanded(child: TextField(controller: _daysCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Days', border: OutlineInputBorder()))),
                  const SizedBox(width: 6),
                  Expanded(child: TextField(controller: _dailyRateCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Rate/day ($cur)', border: const OutlineInputBorder()))),
                ]),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () {
                    final w = double.tryParse(_workersCtrl.text) ?? 0;
                    final d = double.tryParse(_daysCtrl.text) ?? 0;
                    final r = double.tryParse(_dailyRateCtrl.text) ?? 0;
                    if (w <= 0 || d <= 0 || r <= 0) return;
                    widget.state.addLabourRecord(LabourRecord(
                      id: '${DateTime.now().microsecondsSinceEpoch}',
                      role: _roleCtrl.text.trim().isEmpty ? 'Mason' : _roleCtrl.text.trim(),
                      workers: w,
                      days: d,
                      dailyRate: r,
                    ));
                  },
                  icon: const Icon(Icons.engineering_outlined),
                  label: const Text('Add Labour Crew'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              'Total Labour Cost: $cur${widget.state.labourTotal.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: EstimateColors.goldPrimary),
            ),
          ),
        ),
        ...widget.state.labourRecords.map((l) => Card(
              margin: const EdgeInsets.only(top: 8),
              child: ListTile(
                title: Text(l.role),
                subtitle: Text('${l.workers} worker(s) × ${l.days} day(s) × $cur${l.dailyRate}/day'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('$cur${l.totalCost.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.delete_outline, size: 18), onPressed: () => widget.state.removeLabourRecord(l.id)),
                ]),
              ),
            )),
      ],
    );
  }
}
