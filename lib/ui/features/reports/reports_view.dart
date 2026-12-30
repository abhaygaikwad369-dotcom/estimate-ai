import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../data/services/pdf_generator.dart';
import '../../../domain/models/estimate_models.dart';
import '../../../domain/models/interior_studio_models.dart';
import '../../core/app_diagnostics.dart';
import '../../core/app_state.dart';
import '../../core/estimate_theme.dart';

class ReportsView extends StatefulWidget {
  const ReportsView({super.key, required this.state});

  final EstimateAppState state;

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  EstimateReportType _selectedType = EstimateReportType.costEstimate;
  bool _busy = false;
  String? _status;
  bool _isError = false;

  Future<void> _buildPdf() async {
    setState(() {
      _busy = true;
      _status = null;
      _isError = false;
    });
    try {
      final bytes = _selectedType == EstimateReportType.interiorDesignConcept
          ? await buildInteriorConceptPdfBytes(
              concept: widget.state.interiorConcepts.isNotEmpty
                  ? widget.state.interiorConcepts.first
                  : InteriorConceptRecord(
                      id: 'IC-DEFAULT',
                      name: 'Living Room Concept',
                      category: InteriorCategory.livingRoom,
                      style: InteriorStyle.modernIndian,
                      length: 16,
                      width: 12,
                      height: 10,
                      unit: LengthUnit.ft,
                      tier: InteriorBudgetTier.standard,
                      createdAtIso: DateTime.now().toIso8601String().split('T').first,
                    ),
              projectName: widget.state.activeProjectName,
              clientName: widget.state.activeClientName,
              currencySymbol: widget.state.settings.currency,
              materials: widget.state.interiorMaterials,
              includeDeveloperCredit: widget.state.settings.includeDeveloperCreditInPdf,
            )
          : await buildEstimatePdfBytes(
              projectName: widget.state.activeProjectName,
              clientName: widget.state.activeClientName,
              currencySymbol: widget.state.settings.currency,
              items: widget.state.boqItems,
              summary: widget.state.activeBoqSummary,
              contingencyPercent: widget.state.settings.defaultContingencyPercent,
              gstPercent: widget.state.settings.defaultGstPercent,
              reportType: _selectedType,
              includeDeveloperCredit: widget.state.settings.includeDeveloperCreditInPdf,
              materials: widget.state.materials,
              labourRecords: widget.state.labourRecords,
              notes: widget.state.notes,
              project: widget.state.projects.isNotEmpty ? widget.state.projects.first : null,
            );
      final valid = bytes.length >= 4 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46;
      AppDiagnostics.instance.record(
        source: 'pdf',
        message: 'Generated ${_selectedType.label} (${bytes.length} bytes, valid=$valid)',
      );
      setState(() {
        _isError = !valid;
        _status = valid
            ? 'Verified ${_selectedType.label} PDF generated (${(bytes.length / 1024).toStringAsFixed(1)} KB, %PDF header OK). Developer footer credit: ${widget.state.settings.includeDeveloperCreditInPdf ? "ON" : "OFF"}. Use "Copy Share Summary" or "Copy Excel CSV" below for instant sharing.'
            : 'PDF header validation failed.';
      });
    } catch (e, stack) {
      AppDiagnostics.instance.record(
        source: 'pdf',
        level: AppLogSeverity.error,
        message: 'PDF error: $e',
        stackTrace: stack,
      );
      setState(() {
        _isError = true;
        _status = 'Report generation failed: $e';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cur = widget.state.settings.currency;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Reports & Documents Center', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('All 11 structured Estimate AI PDF reports (incl. Interior Design Concept PDF) with optional developer credit footer.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 12),
                DropdownButtonFormField<EstimateReportType>(
                  initialValue: _selectedType,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Select Report Type', border: OutlineInputBorder()),
                  items: EstimateReportType.values
                      .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedType = v);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include Developer Credit in PDF Footer', style: TextStyle(fontSize: 13)),
                  subtitle: const Text('Optional footer setting'),
                  value: widget.state.settings.includeDeveloperCreditInPdf,
                  onChanged: (v) => widget.state.updateSettings(
                    widget.state.settings.copyWith(includeDeveloperCreditInPdf: v),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : _buildPdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(_busy ? 'Generating PDF...' : 'Generate ${_selectedType.label}'),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        final csv = _selectedType == EstimateReportType.materialList
                            ? buildMaterialsCsv(widget.state.materials, cur == '₹' ? 'INR' : 'USD')
                            : buildBoqCsv(
                                projectName: widget.state.activeProjectName,
                                currencyLabel: cur == '₹' ? 'INR' : 'USD',
                                items: widget.state.boqItems,
                                summary: widget.state.activeBoqSummary,
                                contingencyPercent: widget.state.settings.defaultContingencyPercent,
                                gstPercent: widget.state.settings.defaultGstPercent,
                              );
                        Clipboard.setData(ClipboardData(text: csv));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excel CSV copied to clipboard.')));
                      },
                      icon: const Icon(Icons.table_chart_outlined, size: 17),
                      label: const Text('Copy Excel CSV'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        final txt = formatEstimateShareText(
                          projectName: widget.state.activeProjectName,
                          clientName: widget.state.activeClientName,
                          currency: cur,
                          items: widget.state.boqItems,
                          summary: widget.state.activeBoqSummary,
                          contingencyPercent: widget.state.settings.defaultContingencyPercent,
                          gstPercent: widget.state.settings.defaultGstPercent,
                        );
                        Clipboard.setData(ClipboardData(text: txt));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report summary copied for WhatsApp / Email.')));
                      },
                      icon: const Icon(Icons.share_outlined, size: 17),
                      label: const Text('Copy Share Summary'),
                    ),
                  ],
                ),
                if (_status != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _status!,
                    style: TextStyle(fontSize: 12, color: _isError ? EstimateColors.amber : EstimateColors.emerald),
                  ),
                ],
                const SizedBox(height: 8),
                const Text(
                  'Note: Direct OS print/file-saver dialog requires adding native printing/share plugins in a future device-tested build.',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
