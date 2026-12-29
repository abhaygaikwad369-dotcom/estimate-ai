import 'dart:convert';
import 'package:estimate_ai/data/services/pdf_generator.dart';
import 'package:estimate_ai/domain/models/estimate_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('computeEstimateSummary calculates wastage, contingency, and GST accurately', () {
    const item = EstimateLineItem(
      id: '1',
      title: 'RCC Slab',
      trade: TradeCategory.residential,
      quantity: 100,
      unit: 'sq ft',
      unitRate: 1000,
      wastagePercent: 10,
    );
    final summary = computeEstimateSummary(
      items: const [item],
      contingencyPercent: 5,
      gstPercent: 18,
    );
    // Base = 100,000; waste = 10,000; subtotal = 110,000; contingency = 5,500; taxable = 115,500; GST = 20,790; grand = 136,290
    expect(summary.baseTotal, closeTo(100000, 0.01));
    expect(summary.wastageTotal, closeTo(10000, 0.01));
    expect(summary.contingencyAmount, closeTo(5500, 0.01));
    expect(summary.gstAmount, closeTo(20790, 0.01));
    expect(summary.grandTotal, closeTo(136290, 0.01));
  });

  test('buildEstimatePdfBytes produces genuine PDF bytes starting with %PDF', () async {
    const item = EstimateLineItem(
      id: '1',
      title: 'Electrical Wiring',
      trade: TradeCategory.electrical,
      quantity: 20,
      unit: 'point',
      unitRate: 1150,
      wastagePercent: 5,
    );
    final summary = computeEstimateSummary(items: const [item]);
    final bytes = await buildEstimatePdfBytes(
      projectName: 'Test Villa',
      clientName: 'ACME Builders',
      currencySymbol: 'INR ',
      items: const [item],
      summary: summary,
      contingencyPercent: 5,
      gstPercent: 18,
    );
    expect(bytes.length, greaterThan(500));
    expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
  });

  test('UpdateCheckResult parses certificate mismatch as unsafe to install', () {
    final res = UpdateCheckResult.fromJson({
      'updateAvailable': true,
      'safeToInstall': false,
      'certificateMatch': false,
      'latestVersionName': '2.0.0',
      'latestVersionCode': 2,
      'downloadUrl': null,
    });
    expect(res.updateAvailable, isTrue);
    expect(res.certificateMatch, isFalse);
    expect(res.safeToInstall, isFalse);
    expect(res.downloadUrl, isNull);
  });
}
