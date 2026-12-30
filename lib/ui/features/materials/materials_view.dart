import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/services/pdf_generator.dart';
import '../../../domain/models/material_catalog.dart';
import '../../core/app_state.dart';
import '../../core/dialog_helpers.dart';
import '../../core/estimate_theme.dart';

class MaterialsView extends StatefulWidget {
  const MaterialsView({super.key, required this.state});

  final EstimateAppState state;

  @override
  State<MaterialsView> createState() => _MaterialsViewState();
}

class _MaterialsViewState extends State<MaterialsView> {
  bool _showCalculator = false;
  MaterialCategory? _catFilter;
  final _searchCtrl = TextEditingController();

  // Calculator state
  MaterialCalculatorType _calcType = MaterialCalculatorType.cement;
  final _aCtrl = TextEditingController(text: '10');
  final _bCtrl = TextEditingController(text: '10');
  final _cCtrl = TextEditingController(text: '0.5');
  final _wasteCtrl = TextEditingController(text: '5');

  @override
  void dispose() {
    _searchCtrl.dispose();
    _aCtrl.dispose();
    _bCtrl.dispose();
    _cCtrl.dispose();
    _wasteCtrl.dispose();
    super.dispose();
  }

  Future<void> _editOrAddMaterial(MaterialItem? existing) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final unitCtrl = TextEditingController(text: existing?.unit ?? 'bag');
    final gradeCtrl = TextEditingController(text: existing?.grade ?? '');
    final qtyCtrl = TextEditingController(text: (existing?.quantity ?? 0).toString());
    final rateCtrl = TextEditingController(text: (existing?.unitRate ?? 0).toString());
    final wasteCtrl = TextEditingController(text: (existing?.wastagePercent ?? 5).toString());
    final supCtrl = TextEditingController(text: existing?.supplier ?? '');
    final srcCtrl = TextEditingController(
      text: existing?.priceSource ?? 'Local vendor quote',
    );
    final remCtrl = TextEditingController(text: existing?.remarks ?? '');
    var cat = existing?.category ?? MaterialCategory.cement;

    final res = await showDialog<MaterialItem>(
      context: context,
      builder: (ctx) => DialogControllerScope(
        controllers: [nameCtrl, unitCtrl, gradeCtrl, qtyCtrl, rateCtrl, wasteCtrl, supCtrl, srcCtrl, remCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDlg) => AlertDialog(
          title: Text(existing == null ? 'Add Custom Material' : 'Edit Material & Price'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Material Name')),
                DropdownButtonFormField<MaterialCategory>(
                  initialValue: cat,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: MaterialCategory.values
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlg(() => cat = v);
                  },
                ),
                TextField(controller: gradeCtrl, decoration: const InputDecoration(labelText: 'Grade / Spec')),
                TextField(controller: unitCtrl, decoration: const InputDecoration(labelText: 'Unit')),
                Row(children: [
                  Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: rateCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Unit Rate'))),
                ]),
                TextField(controller: wasteCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Wastage (%)')),
                TextField(controller: supCtrl, decoration: const InputDecoration(labelText: 'Supplier')),
                TextField(controller: srcCtrl, decoration: const InputDecoration(labelText: 'Price Source')),
                TextField(controller: remCtrl, decoration: const InputDecoration(labelText: 'Remarks')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                Navigator.of(ctx).pop(
                  MaterialItem(
                    id: existing?.id ?? 'mat_${DateTime.now().microsecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    category: cat,
                    description: existing?.description ?? 'User-added material',
                    unit: unitCtrl.text.trim().isEmpty ? 'unit' : unitCtrl.text.trim(),
                    grade: gradeCtrl.text.trim(),
                    quantity: double.tryParse(qtyCtrl.text) ?? 0,
                    unitRate: double.tryParse(rateCtrl.text) ?? 0,
                    wastagePercent: double.tryParse(wasteCtrl.text) ?? 5,
                    supplier: supCtrl.text.trim(),
                    priceDate: DateTime.now().toIso8601String().split('T').first,
                    priceSource: srcCtrl.text.trim(),
                    remarks: remCtrl.text.trim(),
                    isCustom: existing?.isCustom ?? true,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
      ),
    );

    if (res != null && mounted) {
      widget.state.upsertMaterial(res);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated "${res.name}".')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: Text('Material List (${widget.state.materials.length})'),
              selected: !_showCalculator,
              onSelected: (_) => setState(() => _showCalculator = false),
            ),
            ChoiceChip(
              label: const Text('15 Material Calculators'),
              selected: _showCalculator,
              onSelected: (_) => setState(() => _showCalculator = true),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_showCalculator) _buildCalculator() else _buildList(),
      ],
    );
  }

  Widget _buildCalculator() {
    final result = runMaterialCalculator(
      type: _calcType,
      a: double.tryParse(_aCtrl.text) ?? 0,
      b: double.tryParse(_bCtrl.text) ?? 10,
      c: double.tryParse(_cCtrl.text) ?? 0.5,
      wastagePercent: double.tryParse(_wasteCtrl.text) ?? 5,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Engineering Material Calculator', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                DropdownButtonFormField<MaterialCalculatorType>(
                  initialValue: _calcType,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Calculator', border: OutlineInputBorder()),
                  items: MaterialCalculatorType.values
                      .map((c) => DropdownMenuItem(value: c, child: Text('${c.label} (${c.inputHint})')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _calcType = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _aCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: 'Primary (${_calcType.inputHint.split(" ").first})', border: const OutlineInputBorder()),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _bCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Width / H (ft)', border: OutlineInputBorder()),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Depth / Thk / Steel%', border: OutlineInputBorder()),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _wasteCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Wastage (%)', border: OutlineInputBorder()),
                        onChanged: (_) => setState(() {}),
                      ),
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
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${result.finalQuantity.toStringAsFixed(2)} ${result.unit}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: EstimateColors.goldPrimary),
                ),
                Text('Unit conversion: ${result.convertedLabel}', style: const TextStyle(fontSize: 12.5)),
                const Divider(),
                Text('Formula: ${result.formula}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                ...result.steps.map((s) => Text(s, style: const TextStyle(fontSize: 12, height: 1.4))),
                const SizedBox(height: 8),
                Text(result.assumptions, style: const TextStyle(fontSize: 11.5, color: EstimateColors.amber)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildList() {
    final cur = widget.state.settings.currency;
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = widget.state.materials.where((m) {
      if (_catFilter != null && m.category != _catFilter) return false;
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q) ||
          m.category.label.toLowerCase().contains(q) ||
          m.grade.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Editable reference rates only — not guaranteed live market prices. Tap any item to update price, source, and date.',
          style: TextStyle(fontSize: 11.5, color: EstimateColors.amber),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                decoration: const InputDecoration(
                  labelText: 'Search 12 material categories',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Copy Materials CSV (Excel)',
              icon: const Icon(Icons.table_view_outlined),
              onPressed: () {
                final csv = buildMaterialsCsv(
                  filtered,
                  cur == '₹' ? 'INR' : 'USD',
                );
                Clipboard.setData(ClipboardData(text: csv));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Materials CSV copied — paste into Excel/Sheets.')),
                );
              },
            ),
            FilledButton(
              onPressed: () => _editOrAddMaterial(null),
              child: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _catFilter == null,
                onSelected: (_) => setState(() => _catFilter = null),
              ),
              ...MaterialCategory.values.map((c) => Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(c.label, style: const TextStyle(fontSize: 11.5)),
                      selected: _catFilter == c,
                      onSelected: (_) => setState(() => _catFilter = c),
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ...filtered.map(
          (m) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${m.category.label}${m.grade.isNotEmpty ? " · ${m.grade}" : ""} · $cur${m.unitRate}/${m.unit} · Date: ${m.priceDate}',
                style: const TextStyle(fontSize: 11.5),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (m.isCustom)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () => widget.state.deleteCustomMaterial(m.id),
                    ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    onPressed: () => _editOrAddMaterial(m),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
