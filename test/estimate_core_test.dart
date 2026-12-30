import 'dart:convert';
import 'dart:ui' show Size;
import 'package:estimate_ai/data/services/pdf_generator.dart';
import 'package:estimate_ai/data/services/update_service.dart';
import 'package:estimate_ai/domain/models/estimate_models.dart';
import 'package:estimate_ai/main.dart';
import 'package:estimate_ai/ui/core/app_diagnostics.dart';
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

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
    expect(summary.baseTotal, closeTo(100000, 0.01));
    expect(summary.wastageTotal, closeTo(10000, 0.01));
    expect(summary.contingencyAmount, closeTo(5500, 0.01));
    expect(summary.gstAmount, closeTo(20790, 0.01));
    expect(summary.grandTotal, closeTo(136290, 0.01));
  });

  test('TradeCategory filter covers Construction, Interior, and Exterior modules', () {
    final construction = TradeCategory.filter(module: EstimateModule.construction);
    final interior = TradeCategory.filter(module: EstimateModule.interior);
    final exterior = TradeCategory.filter(module: EstimateModule.exterior);
    expect(construction.length, greaterThanOrEqualTo(6));
    expect(interior.length, greaterThanOrEqualTo(8));
    expect(exterior.length, greaterThanOrEqualTo(5));

    final kitchen = TradeCategory.filter(query: 'kitchen');
    expect(kitchen, contains(TradeCategory.modularKitchen));
    expect(kitchen, isNot(contains(TradeCategory.compoundWall)));
  });

  test('SavedEstimateProject JSON round-trip preserves items and totals', () {
    const orig = SavedEstimateProject(
      id: 'p1',
      projectName: 'Skyline Villa',
      clientName: 'Patel Infra',
      currency: '₹',
      contingencyPercent: 5,
      gstPercent: 18,
      savedAtIso: '2026-12-30T00:00:00.000Z',
      items: [
        EstimateLineItem(
          id: 'i1',
          title: 'Modular Kitchen Units',
          trade: TradeCategory.modularKitchen,
          quantity: 120,
          unit: 'sq ft',
          unitRate: 2200,
          wastagePercent: 5,
        ),
      ],
    );
    final decoded = SavedEstimateProject.fromJson(
      jsonDecode(jsonEncode(orig.toJson())) as Map<String, dynamic>,
    );
    expect(decoded.projectName, 'Skyline Villa');
    expect(decoded.items.length, 1);
    expect(decoded.items.first.trade, TradeCategory.modularKitchen);
    expect(decoded.summary.grandTotal, closeTo(orig.summary.grandTotal, 0.01));
  });

  test('computeRoomPrepQuantities computes wall/floor/ceiling and paint accurately', () {
    final q = computeRoomPrepQuantities(
      lengthFt: 14,
      widthFt: 12,
      heightFt: 10,
      openingsDeductionPercent: 15,
    );
    // Floor = 168; Perimeter = 52; Gross wall = 520; Net wall = 442; Paint = (442+168)/120 = 5.083
    expect(q.floorAreaSqFt, closeTo(168, 0.01));
    expect(q.perimeterRft, closeTo(52, 0.01));
    expect(q.grossWallAreaSqFt, closeTo(520, 0.01));
    expect(q.netWallAreaSqFt, closeTo(442, 0.01));
    expect(q.estimatedPaintLitresTwoCoats, closeTo(5.083, 0.01));
  });

  test('formatEstimateShareText includes preliminary disclaimer and totals', () {
    const item = EstimateLineItem(
      id: '1',
      title: 'Compound Wall East',
      trade: TradeCategory.compoundWall,
      quantity: 50,
      unit: 'rft',
      unitRate: 1850,
      wastagePercent: 5,
    );
    final summary = computeEstimateSummary(items: const [item]);
    final text = formatEstimateShareText(
      projectName: 'Farmhouse Boundary',
      clientName: 'Rao',
      currency: '₹',
      items: const [item],
      summary: summary,
      contingencyPercent: 5,
      gstPercent: 18,
    );
    expect(text, contains('ESTIMATE AI'));
    expect(text, contains('Compound Wall East'));
    expect(text, contains('Preliminary estimate only'));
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

  test('UpdateCheckResult rejects non-HTTPS downloadUrl and cert mismatch', () {
    final mismatch = UpdateCheckResult.fromJson({
      'updateAvailable': true,
      'safeToInstall': false,
      'certificateMatch': false,
      'latestVersionName': '2.0.0',
      'latestVersionCode': 3,
      'downloadUrl': null,
    });
    expect(mismatch.safeToInstall, isFalse);
    expect(mismatch.certificateMatch, isFalse);

    final insecure = UpdateCheckResult.fromJson({
      'updateAvailable': true,
      'safeToInstall': true,
      'certificateMatch': true,
      'downloadUrl': 'http://insecure.example.com/app.apk',
    });
    expect(insecure.downloadUrl, isNull);
    expect(insecure.safeToInstall, isFalse);
  });

  test('AppDiagnostics records and exports bounded runtime entries', () {
    AppDiagnostics.instance.clear();
    AppDiagnostics.instance.record(
      source: 'test_suite',
      level: AppLogSeverity.error,
      message: 'Sample error event',
    );
    final report = AppDiagnostics.instance.exportReport(
      appVersion: '1.0.1',
      versionCode: 2,
      packageId: 'com.estimateai.app',
    );
    expect(AppDiagnostics.instance.errorCount, 1);
    expect(report, contains('ESTIMATE AI Diagnostic Report'));
    expect(report, contains('Sample error event'));
    AppDiagnostics.instance.clear();
  });

  testWidgets('EstimateAiApp boots cleanly on mobile viewport, navigates all 4 tabs, adds BOQ item, saves snapshot, and toggles theme', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const EstimateAiApp());
    await tester.pumpAndSettle();

    expect(find.text('ESTIMATE AI'), findsOneWidget);
    expect(find.text('Trade Cost Calculator'), findsOneWidget);

    // Filter to Interior module and add item
    await tester.tap(find.text('Interior'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('Add to BOQ'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Add to BOQ'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Add to BOQ (1 items)'), findsOneWidget);

    // Switch to BOQ & Saved tab
    await tester.tap(find.text('BOQ & Saved'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Grand Total:'), findsOneWidget);
    await tester.ensureVisible(find.text('Save Project Snapshot'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Project Snapshot'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Projects (1)'), findsOneWidget);

    // Switch to Photo Prep tab
    await tester.tap(find.text('Photo Prep'));
    await tester.pumpAndSettle();
    expect(find.text('AI Photo Estimation — Honest Status'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Floor / Ceiling Area: 168.0 sq ft'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Floor / Ceiling Area: 168.0 sq ft'), findsOneWidget);

    // Switch to More tab & verify version + diagnostics
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.textContaining('v1.0.2 (Build 3)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Startup & Runtime Diagnostics'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Startup & Runtime Diagnostics'), findsOneWidget);

    // Toggle theme to Light mode
    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
  });

  test('TradeCategory includes all 30 Construction, Interior, and Exterior items including steel, brickwork, plastering, and labour', () {
    expect(TradeCategory.values.length, 30);
    expect(TradeCategory.values, contains(TradeCategory.steel));
    expect(TradeCategory.values, contains(TradeCategory.brickwork));
    expect(TradeCategory.values, contains(TradeCategory.plastering));
    expect(TradeCategory.values, contains(TradeCategory.labour));
  });

  test('UpdateService retries transient HTTP 503 and checks /api/health over HTTPS', () async {
    var attempts = 0;
    final mock = MockClient((req) async {
      attempts++;
      if (req.url.path == '/api/health') {
        return http.Response(
          jsonEncode({'status': 'ok', 'hasVerifiedRelease': true}),
          200,
        );
      }
      if (attempts == 1) {
        return http.Response('temporary overload', 503);
      }
      return http.Response(
        jsonEncode({
          'updateAvailable': true,
          'safeToInstall': true,
          'certificateMatch': true,
          'latestVersionName': '1.0.3',
          'latestVersionCode': 4,
          'downloadUrl': 'https://portal.example.com/estimate-ai-release.apk',
          'mirrorDownloadUrl': 'https://github.com/example/app.apk',
        }),
        200,
      );
    });
    final svc = UpdateService(
      client: mock,
      baseRetryDelay: const Duration(milliseconds: 5),
    );
    final res = await svc.checkForUpdates(portalBaseUrl: 'https://portal.example.com');
    expect(attempts, 2);
    expect(res.updateAvailable, isTrue);
    expect(res.mirrorDownloadUrl, 'https://github.com/example/app.apk');

    final health = await svc.checkBackendHealth(portalBaseUrl: 'https://portal.example.com');
    expect(health.healthy, isTrue);
    expect(health.hasVerifiedRelease, isTrue);

    expect(
      () => svc.checkForUpdates(portalBaseUrl: 'http://insecure.example.com'),
      throwsArgumentError,
    );
  });
}
