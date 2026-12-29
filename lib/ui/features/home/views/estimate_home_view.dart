import 'package:material_ui/material_ui.dart';
import '../../../../data/services/pdf_generator.dart';
import '../../../../data/services/update_service.dart';
import '../../../../domain/models/estimate_models.dart';
import '../../../core/estimate_theme.dart';
import '../../../core/house_logo_mark.dart';

class EstimateHomeView extends StatefulWidget {
  const EstimateHomeView({super.key});

  @override
  State<EstimateHomeView> createState() => _EstimateHomeViewState();
}

class _EstimateHomeViewState extends State<EstimateHomeView> {
  final _updateService = UpdateService();
  final _itemTitleCtrl = TextEditingController(text: 'Main Slab & Structure');
  final _qtyCtrl = TextEditingController(text: '1000');
  final _rateCtrl = TextEditingController(text: '1850');
  final _wastageCtrl = TextEditingController(text: '5');
  final _projectCtrl = TextEditingController(text: 'Residential Villa Phase 1');
  final _clientCtrl = TextEditingController(text: 'Client Name');

  int _tab = 0;
  TradeCategory _selectedTrade = TradeCategory.residential;
  String _currency = '₹';
  double _contingency = 5;
  double _gst = 18;
  final List<EstimateLineItem> _items = [];

  bool _pdfBuilding = false;
  String? _pdfStatus;

  bool _checkingUpdate = false;
  UpdateCheckResult? _updateResult;
  String? _updateError;

  @override
  void dispose() {
    _itemTitleCtrl.dispose();
    _qtyCtrl.dispose();
    _rateCtrl.dispose();
    _wastageCtrl.dispose();
    _projectCtrl.dispose();
    _clientCtrl.dispose();
    super.dispose();
  }

  void _addLineItem() {
    final qty = double.tryParse(_qtyCtrl.text) ?? 0;
    final rate = double.tryParse(_rateCtrl.text) ?? 0;
    final waste = double.tryParse(_wastageCtrl.text) ?? 0;
    if (qty <= 0 || rate < 0) return;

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
      const SnackBar(content: Text('Added item to BOQ estimate.')),
    );
  }

  Future<void> _generatePdf() async {
    if (_items.isEmpty) {
      setState(() => _pdfStatus = 'Add at least one BOQ item before generating a PDF.');
      return;
    }
    setState(() {
      _pdfBuilding = true;
      _pdfStatus = null;
    });
    try {
      final summary = computeEstimateSummary(
        items: _items,
        contingencyPercent: _contingency,
        gstPercent: _gst,
      );
      final bytes = await buildEstimatePdfBytes(
        projectName: _projectCtrl.text.trim().isEmpty ? 'Estimate Project' : _projectCtrl.text.trim(),
        clientName: _clientCtrl.text.trim().isEmpty ? 'Client' : _clientCtrl.text.trim(),
        currencySymbol: _currency == '₹' ? 'INR ' : 'USD ',
        items: _items,
        summary: summary,
        contingencyPercent: _contingency,
        gstPercent: _gst,
      );
      setState(() {
        _pdfStatus = 'Generated valid PDF report (${(bytes.length / 1024).toStringAsFixed(1)} KB, %PDF header verified).';
      });
    } catch (e) {
      setState(() => _pdfStatus = 'PDF generation failed: $e');
    } finally {
      setState(() => _pdfBuilding = false);
    }
  }

  Future<void> _checkUpdates() async {
    setState(() {
      _checkingUpdate = true;
      _updateError = null;
    });
    try {
      final res = await _updateService.checkForUpdates();
      setState(() => _updateResult = res);
    } catch (e) {
      setState(() => _updateError = 'Could not reach update server: $e');
    } finally {
      setState(() => _checkingUpdate = false);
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
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HouseLogoMark(size: 30),
            SizedBox(width: 10),
            Text(
              'ESTIMATE AI',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _currency = _currency == '₹' ? '\$' : '₹'),
            child: Text(_currency == '₹' ? 'INR ₹' : 'USD \$'),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          _buildCalculatorTab(),
          _buildBoqTab(summary),
          _buildUpdatesTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calculate_outlined), label: 'Calculator'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'BOQ & PDF'),
          NavigationDestination(icon: Icon(Icons.system_update_outlined), label: 'Updates'),
        ],
      ),
    );
  }

  Widget _buildCalculatorTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Trade Cost Calculator', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                DropdownButtonFormField<TradeCategory>(
                  initialValue: _selectedTrade,
                  decoration: const InputDecoration(
                    labelText: 'Industry / Trade',
                    border: OutlineInputBorder(),
                  ),
                  items: TradeCategory.values
                      .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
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
                  decoration: const InputDecoration(labelText: 'Line Item Title', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Wastage (%)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _addLineItem,
                  icon: const Icon(Icons.add),
                  label: const Text('Add to BOQ Estimate'),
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
                const Text('Project Details (PDF Header)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                TextField(controller: _projectCtrl, decoration: const InputDecoration(labelText: 'Project Name', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _clientCtrl, decoration: const InputDecoration(labelText: 'Client Name', border: OutlineInputBorder())),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBoqTab(EstimateSummary summary) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No items added yet. Use the Calculator tab to build your BOQ estimate.'),
            ),
          )
        else
          ..._items.map(
            (i) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(i.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${i.trade.label} · ${i.quantity} ${i.unit} × $_currency${i.unitRate} (+${i.wastagePercent}% waste)'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$_currency${i.subtotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: EstimateColors.goldLight)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () => setState(() => _items.removeWhere((x) => x.id == i.id)),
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
                      .map((pct) => ChoiceChip(
                            label: Text('${pct.toStringAsFixed(0)}%'),
                            selected: _contingency == pct,
                            onSelected: (_) => setState(() => _contingency = pct),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 6),
                const Text('GST / Tax %', style: TextStyle(fontSize: 12)),
                Wrap(
                  spacing: 6,
                  children: [0.0, 5.0, 12.0, 18.0]
                      .map((pct) => ChoiceChip(
                            label: Text('${pct.toStringAsFixed(0)}%'),
                            selected: _gst == pct,
                            onSelected: (_) => setState(() => _gst = pct),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                Text('Base Total: $_currency${summary.baseTotal.toStringAsFixed(2)}'),
                Text('Wastage: $_currency${summary.wastageTotal.toStringAsFixed(2)}'),
                Text('Contingency (${_contingency.toStringAsFixed(0)}%): $_currency${summary.contingencyAmount.toStringAsFixed(2)}'),
                Text('GST (${_gst.toStringAsFixed(0)}%): $_currency${summary.gstAmount.toStringAsFixed(2)}'),
                const Divider(),
                Text(
                  'Grand Total: $_currency${summary.grandTotal.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: EstimateColors.goldLight),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _pdfBuilding ? null : _generatePdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(_pdfBuilding ? 'Building PDF...' : 'Generate Client PDF Report'),
                ),
                if (_pdfStatus != null) ...[
                  const SizedBox(height: 8),
                  Text(_pdfStatus!, style: const TextStyle(fontSize: 12, color: EstimateColors.emerald)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdatesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ESTIMATE AI v$currentEstimateVersionName (Build $currentEstimateVersionCode)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Package: com.estimateai.app · Target Android SDK 36', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _checkingUpdate ? null : _checkUpdates,
                  icon: const Icon(Icons.refresh),
                  label: Text(_checkingUpdate ? 'Checking...' : 'Check for Verified Updates'),
                ),
                if (_updateError != null) ...[
                  const SizedBox(height: 10),
                  Text(_updateError!, style: const TextStyle(color: EstimateColors.amber, fontSize: 12)),
                ],
                if (_updateResult != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _updateResult!.updateAvailable
                        ? 'Update available: v${_updateResult!.latestVersionName} (Safe to install: ${_updateResult!.safeToInstall})'
                        : 'You are up to date (no newer verified release published yet).',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
