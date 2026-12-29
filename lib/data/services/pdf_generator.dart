import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../domain/models/estimate_models.dart';

Future<Uint8List> buildEstimatePdfBytes({
  required String projectName,
  required String clientName,
  required String currencySymbol,
  required List<EstimateLineItem> items,
  required EstimateSummary summary,
  required double contingencyPercent,
  required double gstPercent,
}) async {
  final doc = pw.Document();
  final navy = PdfColor.fromHex('#0B1B3A');
  final gold = PdfColor.fromHex('#D4AF37');

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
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
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Project Cost Estimate & BOQ Report',
                    style: const pw.TextStyle(color: PdfColors.white, fontSize: 11),
                  ),
                ],
              ),
              pw.Text(
                DateTime.now().toIso8601String().split('T').first,
                style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 10),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 16),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Project: $projectName', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text('Client: $clientName'),
          ],
        ),
        pw.SizedBox(height: 14),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
          headerDecoration: pw.BoxDecoration(color: navy),
          cellPadding: const pw.EdgeInsets.all(6),
          headers: const ['Item', 'Trade', 'Qty', 'Rate', 'Wastage', 'Subtotal'],
          data: items
              .map(
                (i) => [
                  i.title,
                  i.trade.label,
                  '${i.quantity.toStringAsFixed(1)} ${i.unit}',
                  '$currencySymbol${i.unitRate.toStringAsFixed(2)}',
                  '${i.wastagePercent.toStringAsFixed(1)}%',
                  '$currencySymbol${i.subtotal.toStringAsFixed(2)}',
                ],
              )
              .toList(),
        ),
        pw.SizedBox(height: 16),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Container(
            width: 240,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: gold),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                _row('Base Total', '$currencySymbol${summary.baseTotal.toStringAsFixed(2)}'),
                _row('Wastage', '$currencySymbol${summary.wastageTotal.toStringAsFixed(2)}'),
                _row(
                  'Contingency (${contingencyPercent.toStringAsFixed(1)}%)',
                  '$currencySymbol${summary.contingencyAmount.toStringAsFixed(2)}',
                ),
                _row(
                  'GST / Tax (${gstPercent.toStringAsFixed(1)}%)',
                  '$currencySymbol${summary.gstAmount.toStringAsFixed(2)}',
                ),
                pw.Divider(color: gold),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Grand Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(
                      '$currencySymbol${summary.grandTotal.toStringAsFixed(2)}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: navy),
                    ),
                  ],
                ),
              ],
            ),
          ),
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
