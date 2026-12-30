import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../data/services/pdf_generator.dart';
import '../../../../data/services/update_service.dart';
import '../../../../domain/models/estimate_models.dart';
import '../../../core/app_diagnostics.dart';
import '../../../core/estimate_theme.dart';
import '../../../core/house_logo_mark.dart';
import 'image_prep_tab.dart';
import 'more_diagnostics_tab.dart';

class EstimateHomeView extends StatefulWidget {
  const EstimateHomeView({
    super.key,
    this.isDarkMode = true,
    this.onToggleTheme,
    this.updateService,
  });

  final bool isDarkMode;
  final VoidCallback? onToggleTheme;
  final UpdateService? updateService;

  @override
  State<EstimateHomeView> createState() => _EstimateHomeViewState();
}

class _EstimateHomeViewState extends State<EstimateHomeView> {
  late final UpdateService _updateService =
      widget.updateService ?? UpdateService();

  final _tradeSearchCtrl = TextEditingController();
  final _boqSearchCtrl = TextEditingController();
  final _itemTitleCtrl = TextEditingController(text: 'Main Slab & Structure');
  final _qtyCtrl = TextEditingController(text: '1000');
  final _rateCtrl = TextEditingController(text: '1850');
  final _wastageCtrl = TextEditingController(text: '5');
  final _projectCtrl = TextEditingController(text: 'Residential Villa Phase 1');
  final _clientCtrl = TextEditingController(text: 'Client Name');

  int _tab = 0;
  EstimateModule? _moduleFilter;
  TradeCategory _selectedTrade = TradeCategory.residential;
  String _currency = '₹';
  double _contingency = 5;
  double _gst = 18;
  final List<EstimateLineItem> _items = [];
  final List<SavedEstimateProject> _savedProjects = [];

  bool _pdfBuilding = false;
  String? _pdfStatus;
  bool _pdfError = false;

  @override
  void dispose() {
    _tradeSearchCtrl.dispose();
    _boqSearchCtrl.dispose();
    _itemTitleCtrl.dispose();
    _qtyCtrl.dispose();
    _rateCtrl.dispose();
    _wastageCtrl.dispose();
    _projectCtrl.dispose();
    _clientCtrl.dispose();
    super.dispose();
  }

  void _syncTradeSelection(List<TradeCategory> filtered) {
    if (filtered.isNotEmpty && !filtered.contains(_selectedTrade)) {
      _selectedTrade = filtered.first;
      _rateCtrl.text = _selectedTrade.defaultRateInr.toStringAsFixed(0);
    }
  }

  void _addLineItem() {
    final qty = double.tryParse(_qtyCtrl.text.trim());
    final rate = double.tryParse(_rateCtrl.text.trim());
    final waste = double.tryParse(_wastageCtrl.text.trim()) ?? 0;

    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid quantity greater than 0.')),
      );
      return;
    }
    if (rate == null || rate < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid unit rate (0 or higher).')),
      );
      return;
    }

    setState(() {
      _items.add(
        EstimateLineItem(
          id: '${DateTime.now().microsecondsSinceEpoch}',
          title: _itemTitleCtrl.text.trim().isEmpty
              ? _selectedTrade.label
              : _itemTitleCtrl.text.trim(),
          trade: _selectedTrade,
          quantity: qty,
          unit: _selectedTrade.defaultUnit,
          unitRate: rate,
          wastagePercent: waste.clamp(0, 100),
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${_itemTitleCtrl.text.trim().isEmpty ? _selectedTrade.label : _itemTitleCtrl.text.trim()}" to BOQ.')),
    );
  }

  void _addComputedItem({
    required String title,
    required TradeCategory trade,
    required double quantity,
    required double wastagePercent,
  }) {
    setState(() {
      _items.add(
        EstimateLineItem(
          id: '${DateTime.now().microsecondsSinceEpoch}',
          title: title,
          trade: trade,
          quantity: quantity,
          unit: trade.defaultUnit,
          unitRate: trade.defaultRateInr,
          wastagePercent: wastagePercent,
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added $title ($quantity ${trade.defaultUnit}) to BOQ.')),
    );
  }

  Future<void> _editLineItem(EstimateLineItem item) async {
    final titleCtrl = TextEditingController(text: item.title);
    final qtyCtrl = TextEditingController(text: item.quantity.toString());
    final rateCtrl = TextEditingController(text: item.unitRate.toString());
    final wasteCtrl = TextEditingController(text: item.wastagePercent.toString());

    final updated = await showDialog<EstimateLineItem>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Line Item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: qtyCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Qty (${item.unit})'),
              ),
              TextField(
                controller: rateCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Rate ($_currency)'),
              ),
              TextField(
                controller: wasteCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Wastage (%)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final qty = double.tryParse(qtyCtrl.text.trim());
              final rate = double.tryParse(rateCtrl.text.trim());
              final waste = double.tryParse(wasteCtrl.text.trim()) ?? 0;
              if (qty == null || qty <= 0 || rate == null || rate < 0) return;
              Navigator.of(ctx).pop(
                item.copyWith(
                  title: titleCtrl.text.trim().isEmpty
                      ? item.title
                      : titleCtrl.text.trim(),
                  quantity: qty,
                  unitRate: rate,
                  wastagePercent: waste.clamp(0, 100),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    titleCtrl.dispose();
    qtyCtrl.dispose();
    rateCtrl.dispose();
    wasteCtrl.dispose();

    if (updated != null && mounted) {
      setState(() {
        final idx = _items.indexWhere((x) => x.id == item.id);
        if (idx >= 0) _items[idx] = updated;
      });
    }
  }

  void _saveCurrentProject() {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one item before saving a project.')),
      );
      return;
    }
    final snapshot = SavedEstimateProject(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      projectName: _projectCtrl.text.trim().isEmpty
          ? 'Estimate Project'
          : _projectCtrl.text.trim(),
      clientName: _clientCtrl.text.trim().isEmpty
          ? 'Client'
          : _clientCtrl.text.trim(),
      currency: _currency,
      contingencyPercent: _contingency,
      gstPercent: _gst,
      items: List<EstimateLineItem>.from(_items),
      savedAtIso: DateTime.now().toIso8601String(),
    );
    setState(() => _savedProjects.insert(0, snapshot));
    AppDiagnostics.instance.record(
      source: 'projects',
      message: 'Saved snapshot "${snapshot.projectName}" (${snapshot.items.length} items).',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "${snapshot.projectName}" to project history.')),
    );
  }

  void _loadSavedProject(SavedEstimateProject proj) {
    setState(() {
      _projectCtrl.text = proj.projectName;
      _clientCtrl.text = proj.clientName;
      _currency = proj.currency;
      _contingency = proj.contingencyPercent;
      _gst = proj.gstPercent;
      _items
        ..clear()
        ..addAll(proj.items);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Loaded "${proj.projectName}" into BOQ.')),
    );
  }

  void _copyShareSummary(EstimateSummary summary) {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add items to the BOQ before copying summary.')),
      );
      return;
    }
    final text = formatEstimateShareText(
      projectName: _projectCtrl.text.trim().isEmpty
          ? 'Estimate Project'
          : _projectCtrl.text.trim(),
      clientName:
          _clientCtrl.text.trim().isEmpty ? 'Client' : _clientCtrl.text.trim(),
      currency: _currency,
      items: _items,
      summary: summary,
      contingencyPercent: _contingency,
      gstPercent: _gst,
    );
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Estimate summary copied — paste directly into WhatsApp or Email.'),
      ),
    );
  }

  void _copyProjectJson(SavedEstimateProject proj) {
    final jsonStr = const JsonEncoder.withIndent('  ').convert(proj.toJson());
    Clipboard.setData(ClipboardData(text: jsonStr));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Project JSON copied to clipboard.')),
    );
  }

  Future<void> _generatePdf() async {
    if (_items.isEmpty) {
      setState(() {
        _pdfError = true;
        _pdfStatus = 'Add at least one BOQ item before generating a PDF.';
      });
      return;
    }
    setState(() {
      _pdfBuilding = true;
      _pdfStatus = null;
      _pdfError = false;
    });
    try {
      final summary = computeEstimateSummary(
        items: _items,
        contingencyPercent: _contingency,
        gstPercent: _gst,
      );
      final bytes = await buildEstimatePdfBytes(
        projectName: _projectCtrl.text.trim().isEmpty
            ? 'Estimate Project'
            : _projectCtrl.text.trim(),
        clientName:
            _clientCtrl.text.trim().isEmpty ? 'Client' : _clientCtrl.text.trim(),
        currencySymbol: _currency == '₹' ? 'INR ' : 'USD ',
        items: _items,
        summary: summary,
        contingencyPercent: _contingency,
        gstPercent: _gst,
      );
      final hasPdfMagic = bytes.length >= 4 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46;
      AppDiagnostics.instance.record(
        source: 'pdf',
        message:
            'Generated PDF (${bytes.length} bytes, magicValid=$hasPdfMagic).',
      );
      setState(() {
        _pdfError = !hasPdfMagic;
        _pdfStatus = hasPdfMagic
            ? 'Generated valid PDF (${(bytes.length / 1024).toStringAsFixed(1)} KB, %PDF header verified). Use "Copy Summary" to share immediately via WhatsApp/Email; direct Downloads export requires adding the OS file-saver plugin in the next build.'
            : 'PDF output failed header validation.';
      });
    } catch (e, stack) {
      AppDiagnostics.instance.record(
        source: 'pdf',
        level: AppLogSeverity.error,
        message: 'PDF generation failed: $e',
        stackTrace: stack,
      );
      setState(() {
        _pdfError = true;
        _pdfStatus = 'PDF generation failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _pdfBuilding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = computeEstimateSummary(
      items: _items,
      contingencyPercent: _contingency,
      gstPercent: _gst,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HouseLogoMark(size: 26),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'ESTIMATE AI',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (widget.onToggleTheme != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: widget.isDarkMode
                  ? 'Switch to light mode'
                  : 'Switch to dark mode',
              icon: Icon(
                widget.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
              onPressed: widget.onToggleTheme,
            ),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
            ),
            onPressed: () =>
                setState(() => _currency = _currency == '₹' ? '\$' : '₹'),
            child: Text(_currency == '₹' ? 'INR ₹' : 'USD \$'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          _buildCalculatorTab(),
          _buildBoqTab(summary),
          ImagePrepTab(
            currency: _currency,
            onAddComputedItem: _addComputedItem,
          ),
          MoreDiagnosticsTab(
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme ?? () {},
            updateService: _updateService,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            label: 'Calculator',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'BOQ & Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.straighten_outlined),
            label: 'Photo Prep',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            label: 'More',
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatorTab() {
    final filteredTrades = TradeCategory.filter(
      module: _moduleFilter,
      query: _tradeSearchCtrl.text,
    );
    _syncTradeSelection(filteredTrades);
    final activeTrade =
        filteredTrades.contains(_selectedTrade) ? _selectedTrade : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Trade Cost Calculator',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _moduleFilter == null,
                      onSelected: (_) => setState(() => _moduleFilter = null),
                    ),
                    ...EstimateModule.values.map(
                      (m) => ChoiceChip(
                        label: Text(m.label),
                        selected: _moduleFilter == m,
                        onSelected: (_) => setState(() => _moduleFilter = m),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _tradeSearchCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Search trade (e.g. kitchen, slab, lighting)',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                if (filteredTrades.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No trades match your filter. Clear search or switch module.',
                      style: TextStyle(color: EstimateColors.amber, fontSize: 13),
                    ),
                  )
                else
                  DropdownButtonFormField<TradeCategory>(
                    key: ValueKey(
                      '${_moduleFilter?.name ?? "all"}_${activeTrade?.name ?? "none"}_${filteredTrades.length}',
                    ),
                    initialValue: activeTrade,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Industry / Trade',
                      border: OutlineInputBorder(),
                    ),
                    items: filteredTrades
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text('${t.label} (${t.module.label})'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _selectedTrade = v;
                        _rateCtrl.text = v.defaultRateInr.toStringAsFixed(0);
                      });
                    },
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: _itemTitleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Line Item Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Qty (${_selectedTrade.defaultUnit})',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _rateCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Rate ($_currency)',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _wastageCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Wastage (%)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: filteredTrades.isEmpty ? null : _addLineItem,
                  icon: const Icon(Icons.add),
                  label: Text('Add to BOQ (${_items.length} items)'),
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
                  'Project Details (PDF Header & Saved History)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _projectCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Project Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _clientCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Client Name',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBoqTab(EstimateSummary summary) {
    final query = _boqSearchCtrl.text.trim().toLowerCase();
    final visibleItems = _items.where((i) {
      if (query.isEmpty) return true;
      return i.title.toLowerCase().contains(query) ||
          i.trade.label.toLowerCase().contains(query) ||
          i.trade.module.label.toLowerCase().contains(query);
    }).toList();
    final accent =
        widget.isDarkMode ? EstimateColors.goldLight : EstimateColors.navyBase;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_items.isNotEmpty) ...[
          TextField(
            controller: _boqSearchCtrl,
            decoration: const InputDecoration(
              labelText: 'Search BOQ items',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
        ],
        if (_items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No items added yet. Use Calculator or Photo Prep to build your BOQ estimate.',
              ),
            ),
          )
        else if (visibleItems.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No BOQ items match your search.'),
            ),
          )
        else
          ...visibleItems.map(
            (i) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(
                  i.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${i.trade.module.label} · ${i.trade.label} · ${i.quantity} ${i.unit} × $_currency${i.unitRate} (+${i.wastagePercent}% waste)',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$_currency${i.subtotal.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: accent,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit item',
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: () => _editLineItem(i),
                    ),
                    IconButton(
                      tooltip: 'Remove item',
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () =>
                          setState(() => _items.removeWhere((x) => x.id == i.id)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Contingency %', style: TextStyle(fontSize: 12)),
                Wrap(
                  spacing: 6,
                  children: [0.0, 5.0, 10.0]
                      .map(
                        (pct) => ChoiceChip(
                          label: Text('${pct.toStringAsFixed(0)}%'),
                          selected: _contingency == pct,
                          onSelected: (_) => setState(() => _contingency = pct),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 6),
                const Text('GST / Tax %', style: TextStyle(fontSize: 12)),
                Wrap(
                  spacing: 6,
                  children: [0.0, 5.0, 12.0, 18.0]
                      .map(
                        (pct) => ChoiceChip(
                          label: Text('${pct.toStringAsFixed(0)}%'),
                          selected: _gst == pct,
                          onSelected: (_) => setState(() => _gst = pct),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                Text('Base Total: $_currency${summary.baseTotal.toStringAsFixed(2)}'),
                Text('Wastage: $_currency${summary.wastageTotal.toStringAsFixed(2)}'),
                Text(
                  'Contingency (${_contingency.toStringAsFixed(0)}%): $_currency${summary.contingencyAmount.toStringAsFixed(2)}',
                ),
                Text(
                  'GST (${_gst.toStringAsFixed(0)}%): $_currency${summary.gstAmount.toStringAsFixed(2)}',
                ),
                const Divider(),
                Text(
                  'Grand Total: $_currency${summary.grandTotal.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _pdfBuilding ? null : _generatePdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(
                    _pdfBuilding
                        ? 'Building PDF...'
                        : 'Generate Client PDF Report',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _copyShareSummary(summary),
                      icon: const Icon(Icons.share_outlined, size: 17),
                      label: const Text('Copy WhatsApp / Email Summary'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _saveCurrentProject,
                      icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                      label: const Text('Save Project Snapshot'),
                    ),
                  ],
                ),
                if (_pdfStatus != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _pdfStatus!,
                    style: TextStyle(
                      fontSize: 12,
                      color: _pdfError
                          ? EstimateColors.amber
                          : EstimateColors.emerald,
                    ),
                  ),
                ],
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
                Text(
                  'Saved Projects (${_savedProjects.length})',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Stored in session memory. Use Copy JSON to back up externally.',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                if (_savedProjects.isEmpty)
                  const Text(
                    'No saved project snapshots yet.',
                    style: TextStyle(fontSize: 12.5),
                  )
                else
                  ..._savedProjects.map(
                    (proj) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(proj.projectName),
                      subtitle: Text(
                        '${proj.clientName} · ${proj.items.length} item(s) · ${proj.currency}${proj.summary.grandTotal.toStringAsFixed(0)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Load snapshot',
                            icon: const Icon(Icons.restore, size: 18),
                            onPressed: () => _loadSavedProject(proj),
                          ),
                          IconButton(
                            tooltip: 'Copy JSON',
                            icon: const Icon(Icons.code, size: 18),
                            onPressed: () => _copyProjectJson(proj),
                          ),
                          IconButton(
                            tooltip: 'Delete snapshot',
                            icon: const Icon(Icons.delete_outline, size: 18),
                            onPressed: () => setState(
                              () => _savedProjects
                                  .removeWhere((p) => p.id == proj.id),
                            ),
                          ),
                        ],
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
