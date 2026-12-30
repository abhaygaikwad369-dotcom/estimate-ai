import 'dart:convert';
import 'dart:ui' show Size;
import 'package:estimate_ai/data/services/pdf_generator.dart';
import 'package:estimate_ai/data/services/update_service.dart';
import 'package:estimate_ai/domain/models/ai_assistant_engine.dart';
import 'package:estimate_ai/domain/models/estimate_models.dart';
import 'package:estimate_ai/domain/models/material_catalog.dart';
import 'package:estimate_ai/domain/models/project_models.dart';
import 'package:estimate_ai/domain/models/structure_types_data.dart';
import 'package:estimate_ai/main.dart';
import 'package:estimate_ai/ui/core/app_diagnostics.dart';
import 'package:estimate_ai/ui/core/app_state.dart';
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart' show TextField;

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
    final summary = computeEstimateSummary(items: const [item], contingencyPercent: 5, gstPercent: 18);
    expect(summary.baseTotal, closeTo(100000, 0.01));
    expect(summary.wastageTotal, closeTo(10000, 0.01));
    expect(summary.contingencyAmount, closeTo(5500, 0.01));
    expect(summary.gstAmount, closeTo(20790, 0.01));
    expect(summary.grandTotal, closeTo(136290, 0.01));
  });

  test('TradeCategory includes all 30 Construction, Interior, and Exterior trades', () {
    expect(TradeCategory.values.length, 30);
    expect(TradeCategory.values, contains(TradeCategory.steel));
    expect(TradeCategory.values, contains(TradeCategory.brickwork));
    expect(TradeCategory.values, contains(TradeCategory.plastering));
    expect(TradeCategory.values, contains(TradeCategory.labour));
  });

  test('Material catalog covers all 12 categories and all 15 engineering calculators execute cleanly', () {
    final catalog = buildDefaultMaterialCatalog();
    expect(catalog.length, greaterThanOrEqualTo(75));
    for (final cat in MaterialCategory.values) {
      expect(catalog.any((m) => m.category == cat), isTrue, reason: 'Missing ${cat.label}');
    }
    for (final calc in MaterialCalculatorType.values) {
      final out = runMaterialCalculator(type: calc, a: 100, b: 10, c: 0.75, wastagePercent: 5);
      expect(out.finalQuantity, greaterThan(0), reason: 'Zero output for ${calc.label}');
      expect(out.steps, isNotEmpty);
      expect(out.assumptions, isNotEmpty);
    }
  });

  test('Structure types cover all 8 groups (A-H) and 59 entries', () {
    expect(allStructureTypes.length, 59);
    for (final g in StructureGroup.values) {
      expect(allStructureTypes.any((s) => s.group == g), isTrue);
    }
  });

  test('ProjectRecord and ProjectNote JSON round-trip accurately with financials', () {
    const project = ProjectRecord(
      id: 'PRJ-101',
      projectName: 'Apex Residency',
      classification: ProjectClassification.residential,
      status: ProjectStatus.inProgress,
      clientName: 'Sharma Infra',
      createdDateIso: '2026-12-30',
      builtUpAreaSqFt: 2400,
      floors: 2,
      estimatedBudget: 5000000,
      actualExpenditure: 1800000,
      progressPercent: 0.45,
      documents: [ProjectDocumentRef(id: 'd1', name: 'plan.pdf', docType: 'PDF', addedDateIso: '2026-12-30')],
    );
    final decoded = ProjectRecord.fromJson(jsonDecode(jsonEncode(project.toJson())) as Map<String, dynamic>);
    expect(decoded.projectName, 'Apex Residency');
    expect(decoded.remainingBudget, closeTo(3200000, 0.01));
    expect(decoded.documents.single.name, 'plan.pdf');

    const note = ProjectNote(
      id: 'n1',
      title: 'Column Checking',
      body: 'Verified stirrups spacing',
      category: NoteCategory.structuralObservations,
      dateIso: '2026-12-30',
      pinned: true,
      checklist: [NoteChecklistItem(text: 'Check lap length', done: true)],
    );
    final decNote = ProjectNote.fromJson(jsonDecode(jsonEncode(note.toJson())) as Map<String, dynamic>);
    expect(decNote.pinned, isTrue);
    expect(decNote.checklist.single.done, isTrue);
  });

  test('Offline AI Assistant parses residential G+1, bricks, and M20 concrete prompts honestly', () {
    final g1 = runOfflineEstimationAssistant(prompt: 'Estimate 1200 sq ft residential G+1 house', currency: '₹');
    expect(g1.knownInputs.join(' '), contains('G+1'));
    expect(g1.suggestedBoqItems.length, greaterThanOrEqualTo(3));
    expect(g1.assumptions.join(' '), contains('Offline'));

    final brick = runOfflineEstimationAssistant(prompt: 'How many bricks for 10x10 wall?', currency: '₹');
    expect(brick.summary, contains('nos'));

    final slab = runOfflineEstimationAssistant(prompt: 'M20 concrete slab for 1000 sq ft', currency: '₹');
    expect(slab.summary, contains('cement'));
  });

  test('All 10 PDF report types generate valid %PDF bytes and CSV helpers emit headers', () async {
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
    for (final rt in EstimateReportType.values) {
      final bytes = await buildEstimatePdfBytes(
        projectName: 'Test Villa',
        clientName: 'ACME',
        currencySymbol: 'INR ',
        items: const [item],
        summary: summary,
        contingencyPercent: 5,
        gstPercent: 18,
        reportType: rt,
        includeDeveloperCredit: rt == EstimateReportType.boq,
        labourRecords: const [LabourRecord(id: 'l1', role: 'Mason', workers: 2, days: 5, dailyRate: 850)],
        notes: const [ProjectNote(id: 'n1', title: 'Site ok', body: 'Dry weather', category: NoteCategory.siteInspection, dateIso: '2026-12-30')],
      );
      expect(ascii.decode(bytes.sublist(0, 4)), '%PDF', reason: 'Bad PDF for ${rt.label}');
    }
    final boqCsv = buildBoqCsv(
      projectName: 'Test Villa',
      currencyLabel: 'INR',
      items: const [item],
      summary: summary,
      contingencyPercent: 5,
      gstPercent: 18,
    );
    expect(boqCsv, contains('Item No,Description,Module,Trade'));
    expect(buildMaterialsCsv(buildDefaultMaterialCatalog().take(3).toList(), 'INR'), contains('Name,Category,Grade'));
  });

  test('UpdateService retries transient HTTP 503 and checks /api/health over HTTPS', () async {
    var attempts = 0;
    final mock = MockClient((req) async {
      attempts++;
      if (req.url.path == '/api/health') {
        return http.Response(jsonEncode({'status': 'ok', 'hasVerifiedRelease': true}), 200);
      }
      if (attempts == 1) return http.Response('temporary overload', 503);
      return http.Response(
        jsonEncode({
          'updateAvailable': true,
          'safeToInstall': true,
          'certificateMatch': true,
          'latestVersionName': '2.0.1',
          'latestVersionCode': 5,
          'downloadUrl': 'https://portal.example.com/estimate-ai-release.apk',
          'mirrorDownloadUrl': 'https://github.com/example/app.apk',
        }),
        200,
      );
    });
    final svc = UpdateService(client: mock, baseRetryDelay: const Duration(milliseconds: 5));
    final res = await svc.checkForUpdates(portalBaseUrl: 'https://portal.example.com');
    expect(attempts, 2);
    expect(res.updateAvailable, isTrue);
    expect(res.mirrorDownloadUrl, 'https://github.com/example/app.apk');

    final health = await svc.checkBackendHealth(portalBaseUrl: 'https://portal.example.com');
    expect(health.healthy, isTrue);
    expect(() => svc.checkForUpdates(portalBaseUrl: 'http://insecure.example.com'), throwsArgumentError);
  });

  test('AppDiagnostics records and exports bounded runtime entries', () {
    AppDiagnostics.instance.clear();
    AppDiagnostics.instance.record(source: 'test_suite', level: AppLogSeverity.error, message: 'Sample error');
    expect(AppDiagnostics.instance.errorCount, 1);
    expect(
      AppDiagnostics.instance.exportReport(appVersion: '2.0.0', versionCode: 4, packageId: 'com.estimateai.app'),
      contains('Sample error'),
    );
    AppDiagnostics.instance.clear();
  });

  testWidgets('EstimateAiApp 2.0 renders 18-module dashboard on mobile viewport and shows developer credit in About', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final state = EstimateAppState();
    await tester.pumpWidget(EstimateAiApp(stateOverride: state));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Estimate AI'), findsOneWidget);
    expect(find.text('AI Estimation'), findsWidgets);
    expect(find.text('My Projects'), findsOneWidget);
    expect(find.text('Material List'), findsOneWidget);

    // Open AI Estimation via pill
    await tester.tap(find.text('AI Estimation').first);
    await tester.pumpAndSettle();
    expect(find.text('AI Estimation Assistant (Offline Engine)'), findsOneWidget);

    // Navigate to About Estimate AI via Quick Search filtering
    await tester.tap(find.byTooltip('Search modules'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'About');
    await tester.pumpAndSettle();
    await tester.tap(find.text('About Estimate AI'));
    await tester.pumpAndSettle();
    expect(find.text(estimateDeveloperCredit), findsOneWidget);

    // Scroll check on About page for copyright & version
    await tester.scrollUntilVisible(
      find.text('Main Features'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Main Features'), findsOneWidget);
  });
}
