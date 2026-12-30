import 'estimate_models.dart';
import 'material_catalog.dart';

class AiSuggestionItem {
  const AiSuggestionItem({
    required this.title,
    required this.trade,
    required this.quantity,
    required this.wastagePercent,
  });

  final String title;
  final TradeCategory trade;
  final double quantity;
  final double wastagePercent;
}

class AiAssistantReply {
  const AiAssistantReply({
    required this.summary,
    required this.knownInputs,
    required this.assumptions,
    required this.missingInfo,
    required this.formulaExplanation,
    required this.suggestedBoqItems,
  });

  final String summary;
  final List<String> knownInputs;
  final List<String> assumptions;
  final List<String> missingInfo;
  final String formulaExplanation;
  final List<AiSuggestionItem> suggestedBoqItems;
}

/// Transparent local engineering estimation engine (works 100% offline).
/// Clearly separates known user inputs, assumed thumb rules, and missing site data.
AiAssistantReply runOfflineEstimationAssistant({
  required String prompt,
  required String currency,
  double? imageAreaHintSqFt,
}) {
  final lower = prompt.toLowerCase();
  final numMatches = RegExp(r'(\d+(?:\.\d+)?)').allMatches(prompt).toList();
  final parsedNums =
      numMatches.map((m) => double.tryParse(m.group(1) ?? '') ?? 0).where((v) => v > 0).toList();

  final known = <String>[];
  final assumed = <String>[
    'Offline Engineering Assistant active (cloud LLM / live Vision API not configured in this APK).',
  ];
  final missing = <String>[];
  final boq = <AiSuggestionItem>[];
  var formula = 'Preliminary Cost = Area × Reference Trade Rate × (1 + Wastage%)';

  if (imageAreaHintSqFt != null && imageAreaHintSqFt > 0) {
    assumed.add(
      'Image-based area hint (${imageAreaHintSqFt.toStringAsFixed(0)} sq ft) is an approximation only — verify with tape/laser on site.',
    );
  }

  // Detect floor multiplier e.g. G+1 -> 2, G+2 -> 3
  var floors = 1;
  final gPlus = RegExp(r'g\s*\+\s*(\d+)').firstMatch(lower);
  if (gPlus != null) {
    floors = 1 + (int.tryParse(gPlus.group(1) ?? '0') ?? 0);
    known.add('Floors detected: G+${floors - 1} ($floors slab levels)');
  }

  // Case 1: Brick / wall question (e.g. "10x10 wall bricks")
  if (lower.contains('brick') || lower.contains('aac') || lower.contains('block')) {
    final l = parsedNums.isNotEmpty ? parsedNums[0] : 10.0;
    final h = parsedNums.length >= 2 ? parsedNums[1] : 10.0;
    final tFt = lower.contains('4 inch') || lower.contains('4"') ? 0.375 : 0.75;
    if (parsedNums.length >= 2) {
      known.add('Wall dimensions parsed: $l ft × $h ft');
    } else {
      assumed.add('Defaulted wall size to $l ft × $h ft (please enter actual L × H).');
      missing.add('Exact wall length, height, thickness (4.5" or 9"), and door/window openings.');
    }
    final isBlock = lower.contains('aac') || lower.contains('block');
    final calc = runMaterialCalculator(
      type: isBlock ? MaterialCalculatorType.block : MaterialCalculatorType.brick,
      a: l,
      b: h,
      c: tFt,
      wastagePercent: 5,
    );
    formula = calc.formula;
    boq.add(
      AiSuggestionItem(
        title: isBlock ? 'AAC Block Masonry ($l×$h ft)' : 'Brickwork Masonry ($l×$h ft)',
        trade: TradeCategory.brickwork,
        quantity: double.parse((l * h * tFt).toStringAsFixed(1)),
        wastagePercent: 5,
      ),
    );
    return AiAssistantReply(
      summary:
          'Estimated ${calc.finalQuantity.toStringAsFixed(0)} ${calc.unit} for a $l×$h ft wall (${tFt == 0.75 ? "9 in" : "4.5 in"} thick, +5% wastage).',
      knownInputs: known,
      assumptions: [...assumed, calc.assumptions],
      missingInfo: missing.isEmpty ? ['Door & window opening deductions'] : missing,
      formulaExplanation: '${calc.formula}\n${calc.steps.join('\n')}',
      suggestedBoqItems: boq,
    );
  }

  // Case 2: Concrete / M20 / cement question
  if (lower.contains('m20') || lower.contains('cement') || lower.contains('concrete') || lower.contains('slab')) {
    final area = parsedNums.isNotEmpty ? parsedNums.first : (imageAreaHintSqFt ?? 1000);
    if (parsedNums.isNotEmpty) {
      known.add('Area/volume value parsed: ${area.toStringAsFixed(0)}');
    } else {
      assumed.add('Defaulted slab area to ${area.toStringAsFixed(0)} sq ft.');
    }
    final isVolume = lower.contains('m3') || lower.contains('cu m') || lower.contains('cubic');
    final volM3 = isVolume ? area : (area * 0.4167) / 35.3147; // 5-inch slab default
    if (!isVolume) {
      assumed.add('Assumed 5-inch (0.127 m) RCC slab thickness -> ${volM3.toStringAsFixed(2)} m³ wet concrete.');
    }
    final cem = runMaterialCalculator(type: MaterialCalculatorType.cement, a: volM3, wastagePercent: 5);
    final sand = runMaterialCalculator(type: MaterialCalculatorType.sand, a: volM3, wastagePercent: 5);
    final agg = runMaterialCalculator(type: MaterialCalculatorType.aggregate, a: volM3, wastagePercent: 5);
    final steel = runMaterialCalculator(type: MaterialCalculatorType.steel, a: volM3, c: 0.85, wastagePercent: 5);
    boq.addAll([
      AiSuggestionItem(
        title: 'RCC Concrete & Formwork (${volM3.toStringAsFixed(1)} m³)',
        trade: TradeCategory.civil,
        quantity: double.parse((volM3 * 35.3147).toStringAsFixed(1)),
        wastagePercent: 5,
      ),
      AiSuggestionItem(
        title: 'TMT Steel (~0.85% slab thumb rule)',
        trade: TradeCategory.steel,
        quantity: double.parse(steel.finalQuantity.toStringAsFixed(0)),
        wastagePercent: 5,
      ),
    ]);
    return AiAssistantReply(
      summary:
          'For ${volM3.toStringAsFixed(2)} m³ of M20 (1:1.5:3) RCC: ≈ ${cem.finalQuantity.toStringAsFixed(0)} bags cement, ${sand.finalQuantity.toStringAsFixed(0)} cu ft sand, ${agg.finalQuantity.toStringAsFixed(0)} cu ft aggregate, and ${steel.finalQuantity.toStringAsFixed(0)} kg TMT steel (0.85% slab thumb rule).',
      knownInputs: known,
      assumptions: [...assumed, 'M20 nominal mix (1:1.5:3) & 5% wastage. Verify structural steel against licensed BBS.'],
      missingInfo: ['Exact slab thickness & beam drops', 'Soil report & structural engineer BBS', 'Local vendor quotes'],
      formulaExplanation: 'Dry Vol = Wet × 1.54 | Cement = (Dry/5.5)/0.035 bags | Sand = Dry×(1.5/5.5) | Agg = Dry×(3/5.5)',
      suggestedBoqItems: boq,
    );
  }

  // Case 3: General building / interior / exterior cost estimate
  final area = parsedNums.isNotEmpty ? parsedNums.first : (imageAreaHintSqFt ?? 1000);
  if (parsedNums.isNotEmpty) {
    known.add('Area parsed: ${area.toStringAsFixed(0)} sq ft');
  } else {
    assumed.add('No explicit area found; defaulted to ${area.toStringAsFixed(0)} sq ft.');
    missing.add('Total plot area and built-up area per floor.');
  }
  final totalArea = area * floors;

  TradeCategory primary = TradeCategory.residential;
  if (lower.contains('commercial') || lower.contains('office') || lower.contains('shop')) {
    primary = TradeCategory.commercial;
  } else if (lower.contains('industrial') || lower.contains('warehouse') || lower.contains('shed')) {
    primary = TradeCategory.industrial;
  } else if (lower.contains('kitchen')) {
    primary = TradeCategory.modularKitchen;
  } else if (lower.contains('interior') || lower.contains('living') || lower.contains('bedroom')) {
    primary = TradeCategory.interior;
  } else if (lower.contains('paint')) {
    primary = lower.contains('exterior') ? TradeCategory.exteriorPainting : TradeCategory.painting;
  } else if (lower.contains('elevation') || lower.contains('exterior')) {
    primary = TradeCategory.elevation;
  }

  final estCost = totalArea * primary.defaultRateInr;
  boq.add(
    AiSuggestionItem(
      title: '${primary.label} (${totalArea.toStringAsFixed(0)} ${primary.defaultUnit})',
      trade: primary,
      quantity: totalArea,
      wastagePercent: 5,
    ),
  );
  if (primary == TradeCategory.residential || primary == TradeCategory.commercial) {
    boq.addAll([
      AiSuggestionItem(
        title: 'Electrical Allowance (~1 pt / 30 sq ft)',
        trade: TradeCategory.electrical,
        quantity: double.parse((totalArea / 30).ceilToDouble().toStringAsFixed(0)),
        wastagePercent: 5,
      ),
      AiSuggestionItem(
        title: 'Plumbing Allowance (~1 pt / 100 sq ft)',
        trade: TradeCategory.plumbing,
        quantity: double.parse((totalArea / 100).ceilToDouble().toStringAsFixed(0)),
        wastagePercent: 5,
      ),
    ]);
  }
  missing.addAll([
    'Architectural floor plan & soil bearing capacity',
    'Specification tier (economy / standard / luxury finishes)',
    'Local municipal approvals, transport & current vendor rates',
  ]);
  assumed.add('Reference base rate: $currency${primary.defaultRateInr.toStringAsFixed(0)} / ${primary.defaultUnit} (editable in BOQ).');

  return AiAssistantReply(
    summary:
        'Preliminary ${primary.label} estimate for ${totalArea.toStringAsFixed(0)} ${primary.defaultUnit}: $currency${estCost.toStringAsFixed(0)} base (before wastage, contingency, GST & MEP additions). Use the buttons below to send suggested items to your BOQ.',
    knownInputs: known,
    assumptions: assumed,
    missingInfo: missing,
    formulaExplanation: formula,
    suggestedBoqItems: boq,
  );
}
