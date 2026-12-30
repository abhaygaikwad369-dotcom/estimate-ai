import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../domain/models/estimate_models.dart';
import '../../domain/models/interior_studio_models.dart';
import '../../domain/models/material_catalog.dart';
import '../../domain/models/project_models.dart';

enum EstimateReportType {
  projectReport('Project Report'),
  costEstimate('Cost Estimate'),
  boq('Bill of Quantities (BOQ)'),
  materialList('Material List'),
  labourReport('Labour Report'),
  interiorEstimate('Interior Estimate'),
  interiorDesignConcept('Interior Design Concept PDF'),
  exteriorEstimate('Exterior Estimate'),
  progressReport('Project Progress Report'),
  expenditureReport('Project Expenditure Report'),
  siteInspectionReport('Site Inspection Report');

  const EstimateReportType(this.label);
  final String label;
}

String _csvEscape(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

String buildBoqCsv({
  required String projectName,
  required String currencyLabel,
  required List<EstimateLineItem> items,
  required EstimateSummary summary,
  required double contingencyPercent,
  required double gstPercent,
}) {
  final buf = StringBuffer()
    ..writeln('Item No,Description,Module,Trade,Qty,Unit,Rate ($currencyLabel),Wastage %,Amount ($currencyLabel)');
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    buf.writeln([
      '${i + 1}',
      _csvEscape(item.title),
      _csvEscape(item.trade.module.label),
      _csvEscape(item.trade.label),
      item.quantity.toStringAsFixed(2),
      _csvEscape(item.unit),
      item.unitRate.toStringAsFixed(2),
      item.wastagePercent.toStringAsFixed(1),
      item.subtotal.toStringAsFixed(2),
    ].join(','));
  }
  buf
    ..writeln(',,,,,,,Base Total,${summary.baseTotal.toStringAsFixed(2)}')
    ..writeln(',,,,,,,Wastage Total,${summary.wastageTotal.toStringAsFixed(2)}')
    ..writeln(',,,,,,,Contingency (${contingencyPercent.toStringAsFixed(1)}%),${summary.contingencyAmount.toStringAsFixed(2)}')
    ..writeln(',,,,,,,GST (${gstPercent.toStringAsFixed(1)}%),${summary.gstAmount.toStringAsFixed(2)}')
    ..writeln(',,,,,,,Grand Total (${_csvEscape(projectName)}),${summary.grandTotal.toStringAsFixed(2)}');
  return buf.toString();
}

String buildMaterialsCsv(List<MaterialItem> materials, String currencyLabel) {
  final buf = StringBuffer()
    ..writeln('Name,Category,Grade,Unit,Qty,Rate ($currencyLabel),Wastage %,Total ($currencyLabel),Supplier,Price Date,Source');
  for (final m in materials) {
    buf.writeln([
      _csvEscape(m.name),
      _csvEscape(m.category.label),
      _csvEscape(m.grade),
      _csvEscape(m.unit),
      m.quantity.toStringAsFixed(2),
      m.unitRate.toStringAsFixed(2),
      m.wastagePercent.toStringAsFixed(1),
      m.totalAmount.toStringAsFixed(2),
      _csvEscape(m.supplier),
      _csvEscape(m.priceDate),
      _csvEscape(m.priceSource),
    ].join(','));
  }
  return buf.toString();
}

Future<Uint8List> buildEstimatePdfBytes({
  required String projectName,
  required String clientName,
  required String currencySymbol,
  required List<EstimateLineItem> items,
  required EstimateSummary summary,
  required double contingencyPercent,
  required double gstPercent,
  EstimateReportType reportType = EstimateReportType.costEstimate,
  String? reportNumber,
  bool includeDeveloperCredit = false,
  List<MaterialItem> materials = const [],
  List<LabourRecord> labourRecords = const [],
  List<ProjectNote> notes = const [],
  ProjectRecord? project,
}) async {
  final doc = pw.Document();
  final navy = PdfColor.fromHex('#0B1B3A');
  final gold = PdfColor.fromHex('#D4AF37');
  final dateStr = DateTime.now().toIso8601String().split('T').first;
  final rptNo = reportNumber ??
      'EAI-${dateStr.replaceAll('-', '')}-${DateTime.now().millisecond.toString().padLeft(3, '0')}';
  final safeCurrency = currencySymbol == '₹'
      ? 'INR '
      : currencySymbol == '\$'
          ? 'USD '
          : currencySymbol;

  final filteredItems = switch (reportType) {
    EstimateReportType.interiorEstimate =>
      items.where((i) => i.trade.module == EstimateModule.interior).toList(),
    EstimateReportType.exteriorEstimate =>
      items.where((i) => i.trade.module == EstimateModule.exterior).toList(),
    _ => items,
  };
  final effectiveSummary = (reportType == EstimateReportType.interiorEstimate ||
          reportType == EstimateReportType.exteriorEstimate)
      ? computeEstimateSummary(
          items: filteredItems,
          contingencyPercent: contingencyPercent,
          gstPercent: gstPercent,
        )
      : summary;

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      footer: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(top: 8),
        decoration: const pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              includeDeveloperCredit
                  ? 'ESTIMATE AI | $estimateDeveloperCreditAscii'
                  : 'ESTIMATE AI | Preliminary Estimate Report',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
            pw.Text(
              'Page ${context.pageNumber} / ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          ],
        ),
      ),
      build: (context) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(18),
          decoration: pw.BoxDecoration(
            color: navy,
            borderRadius: pw.BorderRadius.circular(10),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ESTIMATE AI',
                    style: pw.TextStyle(
                      color: gold,
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    reportType.label,
                    style: const pw.TextStyle(color: PdfColors.white, fontSize: 12),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Report #: $rptNo',
                    style: const pw.TextStyle(color: PdfColors.grey200, fontSize: 9),
                  ),
                  pw.Text(
                    'Date: $dateStr',
                    style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 9),
                  ),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 14),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Project: $projectName',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
            ),
            pw.Text('Client: $clientName', style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
        if (project != null) ...[
          pw.SizedBox(height: 6),
          pw.Text(
            'Class: ${project.classification.label} | Status: ${project.status.label} | Progress: ${(project.progressPercent * 100).toStringAsFixed(0)}% | Area: ${project.builtUpAreaSqFt.toStringAsFixed(0)} sq ft | Floors: ${project.floors}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
          ),
        ],
        pw.SizedBox(height: 14),
        if (reportType == EstimateReportType.materialList) ...[
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 9),
            headerDecoration: pw.BoxDecoration(color: navy),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            headers: const ['Material', 'Category', 'Grade', 'Unit', 'Qty', 'Rate', 'Amount'],
            data: (materials.isEmpty ? buildDefaultMaterialCatalog().take(15) : materials.take(40))
                .map((m) => [
                      m.name,
                      m.category.label,
                      m.grade,
                      m.unit,
                      m.quantity.toStringAsFixed(1),
                      '$safeCurrency${m.unitRate.toStringAsFixed(2)}',
                      '$safeCurrency${m.totalAmount.toStringAsFixed(2)}',
                    ])
                .toList(),
          ),
        ] else if (reportType == EstimateReportType.labourReport) ...[
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 9),
            headerDecoration: pw.BoxDecoration(color: navy),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headers: const ['Role', 'Workers', 'Days', 'Daily Rate', 'Total'],
            data: labourRecords
                .map((l) => [
                      l.role,
                      l.workers.toStringAsFixed(1),
                      l.days.toStringAsFixed(1),
                      '$safeCurrency${l.dailyRate.toStringAsFixed(2)}',
                      '$safeCurrency${l.totalCost.toStringAsFixed(2)}',
                    ])
                .toList(),
          ),
        ] else if (reportType == EstimateReportType.siteInspectionReport) ...[
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 9),
            headerDecoration: pw.BoxDecoration(color: navy),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            headers: const ['Date', 'Category', 'Title', 'Observation'],
            data: notes
                .map((n) => [n.dateIso, n.category.label, n.title, n.body])
                .toList(),
          ),
        ] else ...[
          if (filteredItems.isNotEmpty)
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 9),
              headerDecoration: pw.BoxDecoration(color: navy),
              cellPadding: const pw.EdgeInsets.all(5),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              headers: const ['#', 'Item', 'Trade', 'Qty', 'Rate', 'Waste', 'Subtotal'],
              data: [
                for (var idx = 0; idx < filteredItems.length; idx++)
                  [
                    '${idx + 1}',
                    filteredItems[idx].title,
                    filteredItems[idx].trade.label,
                    '${filteredItems[idx].quantity.toStringAsFixed(1)} ${filteredItems[idx].unit}',
                    '$safeCurrency${filteredItems[idx].unitRate.toStringAsFixed(2)}',
                    '${filteredItems[idx].wastagePercent.toStringAsFixed(1)}%',
                    '$safeCurrency${filteredItems[idx].subtotal.toStringAsFixed(2)}',
                  ],
              ],
            )
          else
            pw.Text(
              'No matching line items recorded for ${reportType.label}.',
              style: const pw.TextStyle(fontSize: 10),
            ),
          pw.SizedBox(height: 14),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 245,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: gold),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  _row('Base Total', '$safeCurrency${effectiveSummary.baseTotal.toStringAsFixed(2)}'),
                  _row('Wastage', '$safeCurrency${effectiveSummary.wastageTotal.toStringAsFixed(2)}'),
                  _row(
                    'Contingency (${contingencyPercent.toStringAsFixed(1)}%)',
                    '$safeCurrency${effectiveSummary.contingencyAmount.toStringAsFixed(2)}',
                  ),
                  _row(
                    'GST / Tax (${gstPercent.toStringAsFixed(1)}%)',
                    '$safeCurrency${effectiveSummary.gstAmount.toStringAsFixed(2)}',
                  ),
                  pw.Divider(color: gold),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Grand Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(
                        '$safeCurrency${effectiveSummary.grandTotal.toStringAsFixed(2)}',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: navy),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        if (reportType == EstimateReportType.expenditureReport && project != null) ...[
          pw.SizedBox(height: 14),
          pw.Text(
            'Budget: $safeCurrency${project.estimatedBudget.toStringAsFixed(2)} | Actual Spent: $safeCurrency${project.actualExpenditure.toStringAsFixed(2)} | Remaining: $safeCurrency${project.remainingBudget.toStringAsFixed(2)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
        pw.SizedBox(height: 12),
        pw.Text(
          'Disclaimer: Preliminary estimate generated from user inputs and editable reference rates. Verify all quantities, structural designs, and local quotes before construction.',
          style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
        ),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _row(String label, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
        pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
      ],
    ),
  );
}

Future<Uint8List> buildInteriorConceptPdfBytes({
  required InteriorConceptRecord concept,
  required String projectName,
  required String clientName,
  required String currencySymbol,
  required List<InteriorMaterialItem> materials,
  bool includeDeveloperCredit = true,
  double wastagePercent = 7,
  double taxPercent = 18,
}) async {
  final doc = pw.Document();
  final navy = PdfColor.fromHex('#0B1B3A');
  final gold = PdfColor.fromHex('#D4AF37');
  final dateStr = DateTime.now().toIso8601String().split('T').first;
  final rptNo = 'EAI-INT-${dateStr.replaceAll('-', '')}';
  final isUsd = currencySymbol == '\$';
  final safeCur = isUsd ? 'USD ' : 'INR ';
  final fx = isUsd ? (1.0 / 84.0) : 1.0;

  final dims = concept.dimensions;
  final activeBreakdown = computeInteriorCostBreakdown(
    category: concept.category,
    areaSqFt: dims.floorAreaSqFt,
    tier: concept.tier,
    customBaseRatePerSqFt:
        concept.customRateOverride > 0 ? concept.customRateOverride : null,
    wastagePercent: wastagePercent,
    taxPercent: taxPercent,
  );
  final allTiers = InteriorBudgetTier.values
      .map(
        (t) => computeInteriorCostBreakdown(
          category: concept.category,
          areaSqFt: dims.floorAreaSqFt,
          tier: t,
          customBaseRatePerSqFt:
              concept.customRateOverride > 0 ? concept.customRateOverride : null,
          wastagePercent: wastagePercent,
          taxPercent: taxPercent,
        ),
      )
      .toList();

  final paletteHexStrings = concept.style.paletteHex
      .map((argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}')
      .toList();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      footer: (ctx) => pw.Container(
        padding: const pw.EdgeInsets.only(top: 6),
        decoration: const pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              includeDeveloperCredit
                  ? 'ESTIMATE AI Interior Studio | $estimateDeveloperCreditAscii'
                  : 'ESTIMATE AI Interior Studio | Design Concept Report',
              style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
            ),
            pw.Text(
              'Page ${ctx.pageNumber} / ${ctx.pagesCount}',
              style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
            ),
          ],
        ),
      ),
      build: (ctx) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
            color: navy,
            borderRadius: pw.BorderRadius.circular(10),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ESTIMATE AI',
                    style: pw.TextStyle(color: gold, fontSize: 20, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Interior Design Concept & Cost Report',
                    style: const pw.TextStyle(color: PdfColors.white, fontSize: 11),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(rptNo, style: const pw.TextStyle(color: PdfColors.grey200, fontSize: 9)),
                  pw.Text('Date: $dateStr', style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 8.5)),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Text(
          'Concept: ${concept.name} | Room: ${concept.category.label} | Style: ${concept.style.label} | Tier: ${concept.tier.label}',
          style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          'Project: $projectName | Client: $clientName',
          style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey800),
        ),
        pw.SizedBox(height: 10),
        pw.Text('Style Palette & Finish Direction', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: navy)),
        pw.SizedBox(height: 5),
        pw.Row(
          children: [
            for (final hex in paletteHexStrings)
              pw.Expanded(
                child: pw.Container(
                  margin: const pw.EdgeInsets.only(right: 6),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(
                        height: 24,
                        decoration: pw.BoxDecoration(
                          color: PdfColor.fromHex(hex),
                          borderRadius: pw.BorderRadius.circular(4),
                          border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(hex, style: const pw.TextStyle(fontSize: 8)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          'Description: ${concept.style.description}\n'
          'Flooring: ${concept.flooringChoice} | Walls: ${concept.wallChoice} | Ceiling: ${concept.ceilingChoice}\n'
          'Lighting: ${concept.lightingMode} | Furniture: ${concept.furnitureNote.isEmpty ? concept.style.furniture : concept.furnitureNote}',
          style: const pw.TextStyle(fontSize: 8.5, height: 1.4),
        ),
        pw.SizedBox(height: 10),
        pw.Text('Room Dimensions & Calculated Quantities', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: navy)),
        pw.SizedBox(height: 4),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 8.5),
          headerDecoration: pw.BoxDecoration(color: navy),
          cellStyle: const pw.TextStyle(fontSize: 8.2),
          headers: const ['Metric', 'Imperial (ft / sq ft)', 'Metric (m / sq m)'],
          data: [
            ['Room L x W x H', '${dims.lengthFt.toStringAsFixed(1)} x ${dims.widthFt.toStringAsFixed(1)} x ${dims.heightFt.toStringAsFixed(1)} ft', '${(dims.lengthFt * 0.3048).toStringAsFixed(2)} x ${(dims.widthFt * 0.3048).toStringAsFixed(2)} x ${(dims.heightFt * 0.3048).toStringAsFixed(2)} m'],
            ['Floor / Ceiling Area', '${dims.floorAreaSqFt.toStringAsFixed(1)} sq ft', '${dims.floorAreaSqM.toStringAsFixed(2)} sq m'],
            ['Net Wall Area (minus openings)', '${dims.netWallAreaSqFt.toStringAsFixed(1)} sq ft', '${(dims.netWallAreaSqFt * 0.09290304).toStringAsFixed(2)} sq m'],
            ['Paintable Area (incl. ceiling)', '${dims.paintableAreaSqFt.toStringAsFixed(1)} sq ft', '${dims.paintableAreaSqM.toStringAsFixed(2)} sq m'],
            ['Flooring Qty (+10% waste)', '${dims.flooringQtySqFt.toStringAsFixed(1)} sq ft (~${dims.tileBoxes16SqFt} boxes)', '${dims.flooringQtySqM.toStringAsFixed(2)} sq m'],
            ['Skirting Length', '${dims.skirtingLengthFt.toStringAsFixed(1)} rft', '${(dims.skirtingLengthFt * 0.3048).toStringAsFixed(2)} m'],
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Text('16-Category Interior Cost Breakdown (${concept.tier.label} Tier)', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: navy)),
        pw.SizedBox(height: 4),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 8.5),
          headerDecoration: pw.BoxDecoration(color: navy),
          cellStyle: const pw.TextStyle(fontSize: 8),
          headers: const ['#', 'Category', 'Share %', 'Estimated Amount'],
          data: [
            for (var i = 0; i < InteriorCostBucket.values.length; i++)
              [
                '${i + 1}',
                InteriorCostBucket.values[i].label,
                '${(InteriorCostBucket.values[i].defaultShare * 100).toStringAsFixed(1)}%',
                '$safeCur${((activeBreakdown.bucketAmounts[InteriorCostBucket.values[i]] ?? 0) * fx).toStringAsFixed(0)}',
              ],
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Material: $safeCur${(activeBreakdown.materialCost * fx).toStringAsFixed(0)} | Labour: $safeCur${(activeBreakdown.labourCost * fx).toStringAsFixed(0)} | Install/Equip: $safeCur${(activeBreakdown.equipmentInstallationCost * fx).toStringAsFixed(0)}', style: const pw.TextStyle(fontSize: 8.2)),
            pw.Text('Total (incl. waste & tax): $safeCur${(activeBreakdown.totalProjectCost * fx).toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: navy)),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Text('4-Tier Budget Comparison', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold, color: navy)),
        pw.SizedBox(height: 4),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 8.5),
          headerDecoration: pw.BoxDecoration(color: navy),
          cellStyle: const pw.TextStyle(fontSize: 8),
          headers: const ['Tier', 'Scope Summary', 'Estimated Total'],
          data: allTiers
              .map(
                (t) => [
                  t.tier.label,
                  t.tier.summary,
                  '$safeCur${(t.totalProjectCost * fx).toStringAsFixed(0)}',
                ],
              )
              .toList(),
        ),
        pw.SizedBox(height: 10),
        pw.Text('Reference Interior Material List (Sample)', style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold, color: navy)),
        pw.SizedBox(height: 4),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 8),
          headerDecoration: pw.BoxDecoration(color: navy),
          cellStyle: const pw.TextStyle(fontSize: 7.5),
          headers: const ['Material', 'Category', 'Grade', 'Unit', 'Rate'],
          data: materials
              .take(18)
              .map(
                (m) => [
                  m.name,
                  m.category.label,
                  m.grade,
                  m.unit,
                  '$safeCur${(m.rateInr * fx).toStringAsFixed(0)}',
                ],
              )
              .toList(),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          'Terms & Assumptions: Visualisation and cost outputs are preliminary design concepts only, NOT working construction drawings or guaranteed market quotes. Confirm site dimensions, MEP routing, structural safety, and vendor rates before execution.',
          style: const pw.TextStyle(fontSize: 7.8, color: PdfColors.grey700),
        ),
      ],
    ),
  );

  return doc.save();
}
